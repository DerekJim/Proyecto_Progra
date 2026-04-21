package controller;

import config.ConexionDB;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * LoginServlet - Autenticacion contra BD nexora
 * Nexora Tech S.A. - Sistema Control de Turnos
 */
@WebServlet(name = "LoginServlet", urlPatterns = {"/LoginServlet"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String usuario    = request.getParameter("usuario");
        String contrasena = request.getParameter("contrasena");

        /* Validar campos vacios */
        if (usuario == null || usuario.trim().isEmpty() ||
            contrasena == null || contrasena.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/views/login.html?error=1");
            return;
        }

        try {
            /* Conectar a BD usando el mismo estilo del proyecto que funciona */
            ConexionDB conexion = new ConexionDB();
            Connection conn     = conexion.getConnection();

            if (conn == null) {
                System.err.println("Conexion nula - revisar ConexionDB");
                response.sendRedirect(request.getContextPath() + "/views/login.html?error=1");
                return;
            }

            /* Consultar usuario activo con su rol */
            String sql = "SELECT u.id_usuario, u.nombre, u.usuario, u.area, u.rol AS nombre_rol " +
             "FROM usuario u " +
             "WHERE u.usuario = ? AND u.contrasena = ? AND u.estado = 'Activo'";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, usuario.trim());
            ps.setString(2, contrasena.trim());

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                /* Credenciales correctas — crear sesion */
                HttpSession session = request.getSession();
                session.setAttribute("id_usuario", rs.getInt("id_usuario"));
                session.setAttribute("usuario",    rs.getString("usuario"));
                session.setAttribute("nombre",     rs.getString("nombre"));
                session.setAttribute("rol",        rs.getString("nombre_rol"));
                session.setAttribute("area",       rs.getString("area"));
                session.setMaxInactiveInterval(30 * 60);

                /* Guardar en bitacora */
                String sqlBit = "INSERT INTO bitacora (login, tipo_operacion, descripcion) VALUES (?, ?, ?)";
                PreparedStatement psBit = conn.prepareStatement(sqlBit);
                psBit.setString(1, usuario.trim());
                psBit.setString(2, "Login");
                psBit.setString(3, "Inicio de sesion exitoso");
                psBit.executeUpdate();
                psBit.close();

                String rol = rs.getString("nombre_rol");
                rs.close();
                ps.close();
                conn.close();

                /* Redirigir segun rol */
               if ("AdminRRHH".equals(rol)) {
                    response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp");
               } else if ("AdminArea".equals(rol)) {
                    response.sendRedirect(request.getContextPath() + "/views/turnos.jsp");  // ← cambiado
               } else {
                    response.sendRedirect(request.getContextPath() + "/views/marcaje.jsp");    
               }

            } else {
                rs.close();
                ps.close();
                conn.close();
                response.sendRedirect(request.getContextPath() + "/views/login.html?error=1");
            }

        } catch (Exception e) {
            System.err.println("Error en LoginServlet: " + e);
            response.sendRedirect(request.getContextPath() + "/views/login.html?error=1");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/views/login.html");
        } else {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
        }
    }
}