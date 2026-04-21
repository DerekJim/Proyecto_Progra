package dao;

import config.ConexionDB;
import model.Solicitud;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class SolicitudDAO {

    /* ── Obtener turno actual del empleado desde asignacion_turno ── */
    public String obtenerTurnoActual(int idUsuario) {
        String turno = "Sin turno asignado";
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT t.nombre_turno FROM asignacion_turno a " +
                         "INNER JOIN turno t ON a.id_turno = t.id_turno " +
                         "WHERE a.id_usuario = ? " +
                         "ORDER BY a.fecha_asignacion DESC LIMIT 1";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) turno = rs.getString("nombre_turno");
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.obtenerTurnoActual: " + e);
        }
        return turno;
    }

    /* ── Listar solicitudes del empleado ── */
    public List<Solicitud> listarPorEmpleado(int idUsuario) {
        List<Solicitud> lista = new ArrayList<Solicitud>();
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT * FROM solicitud WHERE id_usuario = ? " +
                         "ORDER BY fecha_creacion DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Solicitud s = new Solicitud();
                s.setIdSolicitud(rs.getInt("id_solicitud"));
                s.setIdUsuario(rs.getInt("id_usuario"));
                s.setTipo(rs.getString("tipo"));
                s.setFechaInicio(rs.getString("fecha_inicio"));
                s.setFechaFin(rs.getString("fecha_fin"));
                s.setMotivo(rs.getString("motivo"));
                s.setTurnoInicial(rs.getString("turno_inicial"));
                s.setTurnoNuevo(rs.getString("turno_nuevo"));
                s.setJustificacion(rs.getString("justificacion"));
                s.setEstado(rs.getString("estado"));
                s.setComentario(rs.getString("comentario"));
                s.setFechaCreacion(rs.getString("fecha_creacion"));
                lista.add(s);
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.listarPorEmpleado: " + e);
        }
        return lista;
    }

    /* ── Agregar solicitud de gestion (vacaciones, permiso, IGSS, etc.) ── */
    public boolean agregarGestion(int idUsuario, String tipo,
                                   String fechaInicio, String fechaFin, String motivo) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "INSERT INTO solicitud (id_usuario, tipo, fecha_inicio, " +
                         "fecha_fin, motivo, estado) VALUES (?, ?, ?, ?, ?, 'Pendiente')";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt   (1, idUsuario);
            ps.setString(2, tipo);
            ps.setString(3, fechaInicio);
            ps.setString(4, fechaFin);
            ps.setString(5, motivo);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.agregarGestion: " + e);
            return false;
        }
    }

    /* ── Agregar solicitud de cambio de turno ── */
    public boolean agregarCambioTurno(int idUsuario, String fechaSolicitud,
                                       String turnoInicial, String fechaNueva,
                                       String turnoNuevo, String justificacion) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "INSERT INTO solicitud (id_usuario, tipo, fecha_inicio, fecha_fin, " +
                         "motivo, turno_inicial, turno_nuevo, justificacion, estado) " +
                         "VALUES (?, 'Cambio Turno', ?, ?, ?, ?, ?, ?, 'Pendiente')";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt   (1, idUsuario);
            ps.setString(2, fechaSolicitud);
            ps.setString(3, fechaNueva);
            ps.setString(4, "Cambio de turno: " + turnoInicial + " a " + turnoNuevo);
            ps.setString(5, turnoInicial);
            ps.setString(6, turnoNuevo);
            ps.setString(7, justificacion);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.agregarCambioTurno: " + e);
            return false;
        }
    }

    /* ── Cancelar solicitud (solo si es Pendiente y pertenece al empleado) ── */
    public boolean cancelar(int idSolicitud, int idUsuario) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "DELETE FROM solicitud WHERE id_solicitud = ? " +
                         "AND id_usuario = ? AND estado = 'Pendiente'";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idSolicitud);
            ps.setInt(2, idUsuario);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.cancelar: " + e);
            return false;
        }
    }

    /* ── Listar todas las solicitudes (para AdminArea) ── */
    public List<Solicitud> listarTodas() {
        List<Solicitud> lista = new ArrayList<Solicitud>();
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT * FROM solicitud ORDER BY fecha_creacion DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs         = ps.executeQuery();
            while (rs.next()) {
                Solicitud s = new Solicitud();
                s.setIdSolicitud(rs.getInt("id_solicitud"));
                s.setIdUsuario(rs.getInt("id_usuario"));
                s.setTipo(rs.getString("tipo"));
                s.setFechaInicio(rs.getString("fecha_inicio"));
                s.setFechaFin(rs.getString("fecha_fin"));
                s.setMotivo(rs.getString("motivo"));
                s.setTurnoInicial(rs.getString("turno_inicial"));
                s.setTurnoNuevo(rs.getString("turno_nuevo"));
                s.setJustificacion(rs.getString("justificacion"));
                s.setEstado(rs.getString("estado"));
                s.setComentario(rs.getString("comentario"));
                s.setFechaCreacion(rs.getString("fecha_creacion"));
                lista.add(s);
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.listarTodas: " + e);
        }
        return lista;
    }

    /* ── Obtener nombre del usuario por id ── */
    public String obtenerNombreUsuario(int idUsuario) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            PreparedStatement ps = conn.prepareStatement(
                "SELECT nombre FROM usuario WHERE id_usuario = ?");
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String n = rs.getString("nombre");
                rs.close(); ps.close(); conn.close();
                return n;
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.obtenerNombreUsuario: " + e);
        }
        return "Empleado";
    }

    /* ── Aprobar solicitud ── */
    public boolean aprobar(int idSolicitud, String comentario, int respondidoPor) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE solicitud SET estado='Aprobada Area', " +
                         "comentario=?, fecha_respuesta=NOW(), respondido_por=? " +
                         "WHERE id_solicitud=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, comentario);
            ps.setInt   (2, respondidoPor);
            ps.setInt   (3, idSolicitud);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.aprobar: " + e);
            return false;
        }
    }

    /* ── Rechazar solicitud ── */
    public boolean rechazar(int idSolicitud, String comentario, int respondidoPor) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE solicitud SET estado='Rechazada Area', " +
                         "comentario=?, fecha_respuesta=NOW(), respondido_por=? " +
                         "WHERE id_solicitud=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, comentario);
            ps.setInt   (2, respondidoPor);
            ps.setInt   (3, idSolicitud);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.rechazar: " + e);
            return false;
        }
    }

    /* ── Guardar en bitacora ── */
    public void guardarBitacora(String login, String tipoOperacion, String descripcion) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "INSERT INTO bitacora (login, tipo_operacion, descripcion) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, login);
            ps.setString(2, tipoOperacion);
            ps.setString(3, descripcion);
            ps.executeUpdate();
            ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.guardarBitacora: " + e);
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // MÉTODOS NUEVOS
    // ══════════════════════════════════════════════════════════════════════════

    /* ── Obtener correo, nombre y tipo de una solicitud para enviar correo ── */
    public String[] obtenerDatosSolicitud(int idSolicitud) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT u.correo, u.nombre, s.tipo " +
                         "FROM solicitud s " +
                         "INNER JOIN usuario u ON s.id_usuario = u.id_usuario " +
                         "WHERE s.id_solicitud = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idSolicitud);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String[] datos = {
                    rs.getString("correo"),  // [0] correo del empleado
                    rs.getString("nombre"),  // [1] nombre del empleado
                    rs.getString("tipo")     // [2] tipo de solicitud
                };
                rs.close(); ps.close(); conn.close();
                return datos;
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.obtenerDatosSolicitud: " + e);
        }
        return null;
    }

    /* ── Obtener correo del AdminRRHH activo para notificarle solicitudes ── */
    public String obtenerCorreoAdminRRHH() {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT u.correo FROM usuario u " +
                         "INNER JOIN rol r ON u.id_rol = r.id_rol " +
                         "WHERE r.nombre_rol = 'AdminRRHH' " +
                         "AND u.estado = 'Activo' LIMIT 1";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String correo = rs.getString("correo");
                rs.close(); ps.close(); conn.close();
                return correo;
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error SolicitudDAO.obtenerCorreoAdminRRHH: " + e);
        }
        return null;
    }
}