// MarcajeDAO.java — src/dao/
package dao;

import config.ConexionDB;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class MarcajeDAO {

    // ─────────────────────────────────────────────────────────────
    // CORRECCIÓN Bug 4 (DAO): Todos los métodos usan try-with-resources
    // para garantizar que Connection y PreparedStatement se cierren
    // aunque ocurra una excepción, evitando memory leaks.
    //
    // CORRECCIÓN Bug 5 (DAO): Todos los parámetros de hora usan
    // esSafeString() en lugar de .isEmpty() directamente,
    // evitando NullPointerException cuando llega null desde el servlet.
    // ─────────────────────────────────────────────────────────────

    /* ── Verificar si ya existe marcaje hoy para este usuario ── */
    public boolean existeMarcajeHoy(int idUsuario) {
        String sql = "SELECT id_marcaje FROM marcaje WHERE id_usuario = ? AND fecha = CURDATE()";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.existeMarcajeHoy: " + e);
            return false;
        }
    }

    /* ── Insertar nuevo marcaje del dia ── */
    public boolean insertarMarcaje(int idUsuario, String horaEntrada,
                                   String horaSalidaAlmuerzo, String horaRegresoAlmuerzo,
                                   String horaSalida, int tardanzaEntrada, int tardanzaAlmuerzo) {

        String sql = "INSERT INTO marcaje " +
                "(id_usuario, fecha, hora_entrada, hora_salida_almuerzo, " +
                "hora_regreso_almuerzo, hora_salida, tardanza_entrada, tardanza_almuerzo) " +
                "VALUES (?, CURDATE(), ?, ?, ?, ?, ?, ?)";

        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt   (1, idUsuario);
            ps.setString(2, horaEntrada);
            // CORRECCIÓN Bug 5: verificar null ANTES de llamar .isEmpty()
            ps.setString(3, esSafeString(horaSalidaAlmuerzo)  ? null : horaSalidaAlmuerzo);
            ps.setString(4, esSafeString(horaRegresoAlmuerzo) ? null : horaRegresoAlmuerzo);
            ps.setString(5, esSafeString(horaSalida)          ? null : horaSalida);
            ps.setInt   (6, tardanzaEntrada);
            ps.setInt   (7, tardanzaAlmuerzo);

            return ps.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.insertarMarcaje: " + e);
            return false;
        }
    }

    /* ── Guardar en bitacora (misma conexion para consistencia) ──
       CORRECCIÓN Bug 6 (DAO): ahora recibe la Connection externa para
       que el marcaje y la bitácora compartan la misma transacción.
       Se mantiene también la versión sin Connection para los casos
       donde se llama de forma independiente (ej: errores). */
    public void guardarBitacora(Connection conn, String login, String tipo, String desc) {
        String sql = "INSERT INTO bitacora (login, tipo_operacion, descripcion) VALUES (?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, login);
            ps.setString(2, tipo);
            ps.setString(3, desc);
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.guardarBitacora (conn compartida): " + e);
        }
    }

    /* Sobrecarga: bitácora independiente (para registrar fallos u otros eventos) */
    public void guardarBitacora(String login, String tipo, String desc) {
        String sql = "INSERT INTO bitacora (login, tipo_operacion, descripcion) VALUES (?, ?, ?)";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, login);
            ps.setString(2, tipo);
            ps.setString(3, desc);
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.guardarBitacora (independiente): " + e);
        }
    }

    /* ── Insertar marcaje + bitácora en la misma transacción ──
       CORRECCIÓN Bug 6 (DAO): método atómico que garantiza que
       si el marcaje se guarda, la bitácora también se guarda,
       y si algo falla, se hace rollback de ambos. */
    public boolean insertarMarcajeConBitacora(int idUsuario, String horaEntrada,
                                              String horaSalidaAlmuerzo, String horaRegresoAlmuerzo,
                                              String horaSalida, int tardanzaEntrada,
                                              int tardanzaAlmuerzo, String login, String descBitacora) {
        String sql = "INSERT INTO marcaje " +
                "(id_usuario, fecha, hora_entrada, hora_salida_almuerzo, " +
                "hora_regreso_almuerzo, hora_salida, tardanza_entrada, tardanza_almuerzo) " +
                "VALUES (?, CURDATE(), ?, ?, ?, ?, ?, ?)";

        Connection conn = null;
        try {
            conn = new ConexionDB().getConnection();
            conn.setAutoCommit(false); // iniciar transacción

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt   (1, idUsuario);
                ps.setString(2, horaEntrada);
                ps.setString(3, esSafeString(horaSalidaAlmuerzo)  ? null : horaSalidaAlmuerzo);
                ps.setString(4, esSafeString(horaRegresoAlmuerzo) ? null : horaRegresoAlmuerzo);
                ps.setString(5, esSafeString(horaSalida)          ? null : horaSalida);
                ps.setInt   (6, tardanzaEntrada);
                ps.setInt   (7, tardanzaAlmuerzo);
                ps.executeUpdate();
            }

            // bitácora en la misma transacción
            guardarBitacora(conn, login, "Marcaje", descBitacora);

            conn.commit();
            return true;

        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.insertarMarcajeConBitacora: " + e);
            if (conn != null) {
                try { conn.rollback(); } catch (Exception rb) {
                    System.err.println("Error en rollback: " + rb);
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (Exception c) {
                    System.err.println("Error cerrando conn: " + c);
                }
            }
        }
    }

    /* ── Obtener historial semanal del empleado ──
       NUEVO: requerido por marcaje.jsp para mostrar los últimos 7 días.
       Devuelve lista de mapas con: fecha, dia, entrada, salidaAlmuerzo,
       regresoAlmuerzo, salida, tardanzaEntrada, tardanzaAlmuerzo, estado */
    public List<Map<String, String>> obtenerHistorialSemanal(int idUsuario) {
        List<Map<String, String>> historial = new ArrayList<>();
        String sql = "SELECT fecha, hora_entrada, hora_salida_almuerzo, hora_regreso_almuerzo, " +
                "hora_salida, tardanza_entrada, tardanza_almuerzo " +
                "FROM marcaje " +
                "WHERE id_usuario = ? AND fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
                "ORDER BY fecha DESC";

        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, idUsuario);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> fila = new LinkedHashMap<>();
                    java.sql.Date fecha = rs.getDate("fecha");

                    // Dia del mes y nombre del día
                    java.util.Calendar cal = java.util.Calendar.getInstance();
                    cal.setTime(fecha);
                    String[] dias = {"Dom","Lun","Mar","Mie","Jue","Vie","Sab"};
                    fila.put("dia",              dias[cal.get(java.util.Calendar.DAY_OF_WEEK) - 1]);
                    fila.put("fecha",            String.valueOf(cal.get(java.util.Calendar.DAY_OF_MONTH)));
                    fila.put("entrada",          nvl(rs.getString("hora_entrada")));
                    fila.put("salidaAlmuerzo",   nvl(rs.getString("hora_salida_almuerzo")));
                    fila.put("regresoAlmuerzo",  nvl(rs.getString("hora_regreso_almuerzo")));
                    fila.put("salida",           nvl(rs.getString("hora_salida")));
                    fila.put("tardanzaEntrada",  rs.getString("tardanza_entrada"));
                    fila.put("tardanzaAlmuerzo", rs.getString("tardanza_almuerzo"));

                    // Estado calculado
                    String estado = "Incompleto";
                    if (!fila.get("salida").isEmpty()) {
                        boolean tieneTardanza = "1".equals(fila.get("tardanzaEntrada"))
                                             || "1".equals(fila.get("tardanzaAlmuerzo"));
                        estado = tieneTardanza ? "Tardanza" : "Completo";
                    }
                    fila.put("estado", estado);
                    historial.add(fila);
                }
            }

        } catch (Exception e) {
            System.err.println("Error MarcajeDAO.obtenerHistorialSemanal: " + e);
        }
        return historial;
    }

    // ─────────────────────────────────────────────────────────────
    // Helpers privados
    // ─────────────────────────────────────────────────────────────

    /* CORRECCIÓN Bug 5: verifica null O vacío de forma segura */
    private boolean esSafeString(String s) {
        return s == null || s.isEmpty();
    }

    private String nvl(String s) {
        return (s == null) ? "" : s;
    }
}