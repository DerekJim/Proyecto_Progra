package dao;

import config.ConexionDB;
import model.Usuario;
import model.Bitacora;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class UsuarioDAO {

    // ── LISTAR TODOS (con filtro por rol del usuario que consulta) ──
    public List<Usuario> listarTodos(String rolUsuario) {
        List<Usuario> lista = new ArrayList<Usuario>();
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();

            String sql;
            PreparedStatement ps;

            // Si es AdminRRHH, ve todos los empleados (activos e inactivos, excepto eliminados)
            if ("AdminRRHH".equals(rolUsuario)) {
                sql = "SELECT id_usuario, no_dpi, nombre, usuario, area, correo, estado, rol " +
                      "FROM usuario " +
                      "WHERE eliminado = 0 " +
                      "ORDER BY nombre ASC";
            } else {
                // AdminArea o Empleado solo ven empleados ACTIVOS
                sql = "SELECT id_usuario, no_dpi, nombre, usuario, area, correo, estado, rol " +
                      "FROM usuario " +
                      "WHERE eliminado = 0 AND estado = 'Activo' " +
                      "ORDER BY nombre ASC";
            }

            ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Usuario u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setNoDpi(rs.getString("no_dpi"));
                u.setNombre(rs.getString("nombre"));
                u.setUsuario(rs.getString("usuario"));
                u.setArea(rs.getString("area"));
                u.setCorreo(rs.getString("correo"));
                u.setEstado(rs.getString("estado"));
                u.setNombreRol(rs.getString("rol"));
                lista.add(u);
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.listarTodos: " + e);
        }
        return lista;
    }

    // ── LISTAR TODOS (sin filtro - sobrecarga para compatibilidad) ──
    public List<Usuario> listarTodos() {
        List<Usuario> lista = new ArrayList<Usuario>();
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();

            String sql = "SELECT id_usuario, no_dpi, nombre, usuario, area, correo, estado, rol " +
                         "FROM usuario " +
                         "WHERE eliminado = 0 " +
                         "ORDER BY nombre ASC";

            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs         = ps.executeQuery();
            while (rs.next()) {
                Usuario u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setNoDpi(rs.getString("no_dpi"));
                u.setNombre(rs.getString("nombre"));
                u.setUsuario(rs.getString("usuario"));
                u.setArea(rs.getString("area"));
                u.setCorreo(rs.getString("correo"));
                u.setEstado(rs.getString("estado"));
                u.setNombreRol(rs.getString("rol"));
                lista.add(u);
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.listarTodos: " + e);
        }
        return lista;
    }

    // ── BUSCAR POR ID ──
    public Usuario buscarPorId(int idUsuario) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT id_usuario, no_dpi, nombre, usuario, " +
                         "area, correo, estado, rol " +
                         "FROM usuario " +
                         "WHERE id_usuario = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Usuario u = new Usuario();
                u.setIdUsuario(rs.getInt("id_usuario"));
                u.setNoDpi(rs.getString("no_dpi"));
                u.setNombre(rs.getString("nombre"));
                u.setUsuario(rs.getString("usuario"));
                u.setArea(rs.getString("area"));
                u.setCorreo(rs.getString("correo"));
                u.setEstado(rs.getString("estado"));
                u.setNombreRol(rs.getString("rol"));
                rs.close(); ps.close(); conn.close();
                return u;
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.buscarPorId: " + e);
        }
        return null;
    }

    // ── AGREGAR ──
    public boolean agregar(Usuario u) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "INSERT INTO usuario (no_dpi, nombre, usuario, contrasena, " +
                         "area, correo, estado, rol) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, u.getNoDpi());
            ps.setString(2, u.getNombre());
            ps.setString(3, u.getUsuario());
            ps.setString(4, u.getContrasena());
            ps.setString(5, u.getArea());
            ps.setString(6, u.getCorreo());
            ps.setString(7, u.getEstado());
            ps.setString(8, u.getNombreRol());   // guardar nombre del rol directamente
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.agregar: " + e);
            return false;
        }
    }

    // ── ACTUALIZAR (sin cambiar contraseña) ──
    public boolean actualizar(Usuario u) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE usuario SET no_dpi=?, nombre=?, usuario=?, " +
                         "area=?, correo=?, estado=?, rol=? WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, u.getNoDpi());
            ps.setString(2, u.getNombre());
            ps.setString(3, u.getUsuario());
            ps.setString(4, u.getArea());
            ps.setString(5, u.getCorreo());
            ps.setString(6, u.getEstado());
            ps.setString(7, u.getNombreRol());   // guardar nombre del rol directamente
            ps.setInt   (8, u.getIdUsuario());
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.actualizar: " + e);
            return false;
        }
    }

    // ── ACTUALIZAR CON CONTRASEÑA ──
    public boolean actualizarConContrasena(Usuario u) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE usuario SET no_dpi=?, nombre=?, usuario=?, contrasena=?, " +
                         "area=?, correo=?, estado=?, rol=? WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, u.getNoDpi());
            ps.setString(2, u.getNombre());
            ps.setString(3, u.getUsuario());
            ps.setString(4, u.getContrasena());
            ps.setString(5, u.getArea());
            ps.setString(6, u.getCorreo());
            ps.setString(7, u.getEstado());
            ps.setString(8, u.getNombreRol());   // guardar nombre del rol directamente
            ps.setInt   (9, u.getIdUsuario());
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.actualizarConContrasena: " + e);
            return false;
        }
    }

    // ── ELIMINAR (borrado lógico) ──
    public boolean eliminar(int idUsuario, int eliminadoPor) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE usuario SET eliminado=1, eliminado_por=?, " +
                         "fecha_eliminacion=NOW() WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, eliminadoPor);
            ps.setInt(2, idUsuario);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.eliminar: " + e);
            return false;
        }
    }

    // ── INACTIVAR ──
    public boolean inactivar(int idUsuario, String motivo, int inactivadoPor) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sqlUpd = "UPDATE usuario SET estado='Inactivo' WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sqlUpd);
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
            ps.close();
            String sqlIna = "INSERT INTO inactivacion (id_usuario, motivo, inactivado_por) VALUES (?, ?, ?)";
            PreparedStatement ps2 = conn.prepareStatement(sqlIna);
            ps2.setInt   (1, idUsuario);
            ps2.setString(2, motivo);
            ps2.setInt   (3, inactivadoPor);
            ps2.executeUpdate();
            ps2.close();
            conn.close();
            return true;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.inactivar: " + e);
            return false;
        }
    }

    // ── REACTIVAR ──
    public boolean reactivar(int idUsuario, String motivo, int reactivadoPor) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sqlUpd = "UPDATE usuario SET estado='Activo' WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sqlUpd);
            ps.setInt(1, idUsuario);
            ps.executeUpdate();
            ps.close();
            String sqlRea = "INSERT INTO inactivacion (id_usuario, motivo, inactivado_por) VALUES (?, ?, ?)";
            PreparedStatement ps2 = conn.prepareStatement(sqlRea);
            ps2.setInt   (1, idUsuario);
            ps2.setString(2, motivo);
            ps2.setInt   (3, reactivadoPor);
            ps2.executeUpdate();
            ps2.close();
            conn.close();
            return true;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.reactivar: " + e);
            return false;
        }
    }

    // ── ACTUALIZAR ROL ──
    // Recibe el nombre del rol (String) porque la BD guarda "AdminRRHH", "AdminArea", "Empleado"
    public boolean actualizarRol(int idUsuario, String nombreRol) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "UPDATE usuario SET rol=? WHERE id_usuario=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, nombreRol);
            ps.setInt   (2, idUsuario);
            int filas = ps.executeUpdate();
            ps.close(); conn.close();
            return filas > 0;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.actualizarRol: " + e);
            return false;
        }
    }

    // ── EXISTE USUARIO ──
    public boolean existeUsuario(String usuario) {
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT id_usuario FROM usuario WHERE usuario=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, usuario);
            ResultSet rs = ps.executeQuery();
            boolean existe = rs.next();
            rs.close(); ps.close(); conn.close();
            return existe;
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.existeUsuario: " + e);
            return false;
        }
    }

    // ── GUARDAR BITACORA ──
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
            System.err.println("Error UsuarioDAO.guardarBitacora: " + e);
        }
    }

    // ── LISTAR BITACORA ──
    public List<Bitacora> listarBitacora() {
        List<Bitacora> lista = new ArrayList<Bitacora>();
        try {
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();
            String sql = "SELECT * FROM bitacora ORDER BY fecha_hora DESC LIMIT 50";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs         = ps.executeQuery();
            while (rs.next()) {
                Bitacora b = new Bitacora();
                b.setIdBitacora(rs.getInt("id_bitacora"));
                b.setLogin(rs.getString("login"));
                b.setFechaHora(rs.getString("fecha_hora"));
                b.setTipoOperacion(rs.getString("tipo_operacion"));
                b.setDescripcion(rs.getString("descripcion"));
                lista.add(b);
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error UsuarioDAO.listarBitacora: " + e);
        }
        return lista;
    }
}