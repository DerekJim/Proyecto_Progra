package dao;

import config.ConexionDB;
import model.Usuario;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class TurnoDAO {

    /* ── Listar empleados activos para el combo ── */
    public List<Usuario> listarEmpleadosActivos() {
        List<Usuario> lista = new ArrayList<Usuario>();
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(
                "SELECT id_usuario, nombre, area FROM usuario " +
                "WHERE estado = 'Activo' ORDER BY nombre ASC")) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Usuario u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setNombre(rs.getString("nombre"));
                u.setArea(rs.getString("area"));
                lista.add(u);
            }
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.listarEmpleadosActivos: " + e);
        }
        return lista;
    }

    /* ── Contar empleados activos ── */
    public int contarEmpleadosActivos() {
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(
                "SELECT COUNT(*) FROM usuario WHERE estado = 'Activo'")) {
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.contarEmpleadosActivos: " + e);
        }
        return 0;
    }

    /* ── Contar empleados por turno (asignaciones vigentes) ── */
    public int contarPorTurno(String nombreTurno) {
        String sql = "SELECT COUNT(*) FROM asignacion_turno a " +
                     "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                     "WHERE t.nombre_turno = ? AND a.fecha_fin >= CURDATE()";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nombreTurno);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.contarPorTurno: " + e);
        }
        return 0;
    }

    /* ── Listar asignaciones vigentes ── */
    public List<String[]> listarVigentes() {
        List<String[]> lista = new ArrayList<String[]>();
        // CORRECCIÓN: usar la subconsulta que trae solo la asignación
        // más reciente por empleado, evitando duplicados en la vista.
        String sql = "SELECT u.nombre, u.area, t.nombre_turno, " +
                     "a.fecha_inicio, a.fecha_fin " +
                     "FROM asignacion_turno a " +
                     "INNER JOIN usuario u ON a.id_usuario = u.id_usuario " +
                     "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                     "WHERE a.fecha_fin >= CURDATE() " +
                     "AND a.id_asignacion = (" +
                     "  SELECT id_asignacion FROM asignacion_turno a2 " +
                     "  WHERE a2.id_usuario = a.id_usuario " +
                     "  AND a2.fecha_fin >= CURDATE() " +
                     "  ORDER BY a2.fecha_asignacion DESC LIMIT 1" +
                     ") " +
                     "ORDER BY a.fecha_inicio DESC LIMIT 10";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String[] row = {
                    rs.getString("nombre"),
                    rs.getString("area"),
                    rs.getString("nombre_turno"),
                    rs.getString("fecha_inicio"),
                    rs.getString("fecha_fin")
                };
                lista.add(row);
            }
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.listarVigentes: " + e);
        }
        return lista;
    }

    /* ── Listar historial completo de asignaciones ── */
    public List<String[]> listarHistorial() {
        List<String[]> lista = new ArrayList<String[]>();
        String sql = "SELECT u.nombre, t.nombre_turno, a.fecha_inicio, " +
                     "a.fecha_fin, a.fecha_asignacion, " +
                     "asig.usuario AS asignado_por " +
                     "FROM asignacion_turno a " +
                     "INNER JOIN usuario u ON a.id_usuario = u.id_usuario " +
                     "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                     "LEFT JOIN usuario asig ON a.asignado_por = asig.id_usuario " +
                     "ORDER BY a.fecha_asignacion DESC";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String[] row = {
                    rs.getString("nombre"),
                    rs.getString("nombre_turno"),
                    rs.getString("fecha_inicio"),
                    rs.getString("fecha_fin"),
                    rs.getString("fecha_asignacion"),
                    rs.getString("asignado_por")
                };
                lista.add(row);
            }
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.listarHistorial: " + e);
        }
        return lista;
    }

    /* ── Asignar turno ──
       CORRECCIÓN: antes de insertar la nueva asignación, se cierra
       automáticamente cualquier asignación vigente del empleado,
       poniendo su fecha_fin = ayer. Así nunca habrá dos turnos
       activos al mismo tiempo para el mismo empleado. */
    public boolean asignar(int idUsuario, int idTurno, String fechaInicio,
                           String fechaFin, int asignadoPor) {
        Connection conn = null;
        try {
            conn = new ConexionDB().getConnection();
            conn.setAutoCommit(false);

            // 1. Cerrar asignaciones vigentes anteriores del empleado
            String sqlCerrar = "UPDATE asignacion_turno " +
                               "SET fecha_fin = DATE_SUB(?, INTERVAL 1 DAY) " +
                               "WHERE id_usuario = ? " +
                               "AND fecha_fin >= CURDATE() " +
                               "AND fecha_inicio <= CURDATE()";
            try (PreparedStatement psCerrar = conn.prepareStatement(sqlCerrar)) {
                psCerrar.setString(1, fechaInicio);
                psCerrar.setInt   (2, idUsuario);
                psCerrar.executeUpdate();
            }

            // 2. Insertar la nueva asignación
            String sqlInsertar = "INSERT INTO asignacion_turno " +
                                 "(id_usuario, id_turno, fecha_inicio, fecha_fin, asignado_por) " +
                                 "VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement psInsertar = conn.prepareStatement(sqlInsertar)) {
                psInsertar.setInt   (1, idUsuario);
                psInsertar.setInt   (2, idTurno);
                psInsertar.setString(3, fechaInicio);
                psInsertar.setString(4, fechaFin);
                psInsertar.setInt   (5, asignadoPor);
                psInsertar.executeUpdate();
            }

            conn.commit();
            return true;

        } catch (Exception e) {
            System.err.println("Error TurnoDAO.asignar: " + e);
            if (conn != null) {
                try { conn.rollback(); } catch (Exception rb) {
                    System.err.println("Error rollback TurnoDAO.asignar: " + rb);
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (Exception c) {
                    System.err.println("Error cerrando conn TurnoDAO.asignar: " + c);
                }
            }
        }
    }

    /* ── Obtener id_turno por nombre ── */
    public int obtenerIdTurno(String nombreTurno) {
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(
                "SELECT id_turno FROM turno WHERE nombre_turno = ?")) {
            ps.setString(1, nombreTurno);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.obtenerIdTurno: " + e);
        }
        return -1;
    }

    /* ── Obtener turno actual del empleado ── */
    public String obtenerTurnoActualEmpleado(int idUsuario) {
        String sql = "SELECT t.nombre_turno FROM asignacion_turno a " +
                     "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                     "WHERE a.id_usuario = ? " +
                     "AND CURDATE() BETWEEN a.fecha_inicio AND a.fecha_fin " +
                     "ORDER BY a.fecha_asignacion DESC LIMIT 1";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getString("nombre_turno");
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.obtenerTurnoActualEmpleado: " + e);
        }
        return "No asignado";
    }

    /* ── Obtener horario de un turno por nombre ── */
    public String[] obtenerHorarioTurno(String nombreTurno) {
        String[] horario = {"08:00", "17:00"};
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(
                "SELECT hora_inicio, hora_fin FROM turno WHERE nombre_turno = ?")) {
            ps.setString(1, nombreTurno);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                horario[0] = rs.getString("hora_inicio");
                horario[1] = rs.getString("hora_fin");
            }
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.obtenerHorarioTurno: " + e);
        }
        return horario;
    }
    
    /* ── Listar todos los turnos para combo (dropdown) ── */
public List<String[]> listarTodosParaCombo() {
    List<String[]> lista = new java.util.ArrayList<String[]>();
    try {
        Connection conn = new ConexionDB().getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT nombre_turno, hora_inicio, hora_fin FROM turno ORDER BY hora_inicio ASC");
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            String[] t = new String[3];
            t[0] = rs.getString("nombre_turno");
            // Formato HH:MM quitando los segundos
            String hi = rs.getString("hora_inicio");
            String hf = rs.getString("hora_fin");
            t[1] = hi != null && hi.length() >= 5 ? hi.substring(0, 5) : hi;
            t[2] = hf != null && hf.length() >= 5 ? hf.substring(0, 5) : hf;
            lista.add(t);
        }
        rs.close(); ps.close(); conn.close();
    } catch (Exception e) {
        System.err.println("Error TurnoDAO.listarTodosParaCombo: " + e);
    }
    return lista;
}

    /* ── Obtener turno actual con horarios completos ──
       CORRECCIÓN: se agrega id_asignacion en el ORDER BY para garantizar
       que ante dos asignaciones con la misma fecha_asignacion, siempre
       se tome la de mayor id (la última registrada). */
    public String[] obtenerTurnoConHorario(int idUsuario) {
        String[] resultado = {"No asignado", "08:00", "17:00"};
        String sql = "SELECT t.nombre_turno, t.hora_inicio, t.hora_fin " +
                     "FROM asignacion_turno a " +
                     "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                     "WHERE a.id_usuario = ? " +
                     "AND CURDATE() BETWEEN a.fecha_inicio AND a.fecha_fin " +
                     "ORDER BY a.fecha_asignacion DESC, a.id_asignacion DESC LIMIT 1";
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                resultado[0] = rs.getString("nombre_turno");
                resultado[1] = rs.getString("hora_inicio");
                resultado[2] = rs.getString("hora_fin");
            }
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.obtenerTurnoConHorario: " + e);
        }
        return resultado;
    }

    /* ── Guardar en bitacora ── */
    public void guardarBitacora(String login, String tipo, String desc) {
        try (Connection conn = new ConexionDB().getConnection();
             PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO bitacora (login, tipo_operacion, descripcion) VALUES (?, ?, ?)")) {
            ps.setString(1, login);
            ps.setString(2, tipo);
            ps.setString(3, desc);
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("Error TurnoDAO.guardarBitacora: " + e);
        }
    }
}