package controller;

import dao.UsuarioDAO;
import service.Email;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Usuario;

@WebServlet(name = "EmpleadoServlet", urlPatterns = {"/EmpleadoServlet"})
public class EmpleadoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        String action    = request.getParameter("action");
        String loginUser = (String) session.getAttribute("usuario");
        String rolSesion = (String) session.getAttribute("rol");
        UsuarioDAO dao   = new UsuarioDAO();

        // ══════════════════════════════════════════════════════════════════════
        // AGREGAR EMPLEADO
        // ══════════════════════════════════════════════════════════════════════
        if ("agregar".equals(action)) {

            String noDpi      = request.getParameter("dpi");
            String nombre     = request.getParameter("nombre");
            String usuario    = request.getParameter("usuario");
            String contrasena = request.getParameter("contrasena");
            String area       = request.getParameter("area");
            String correo     = request.getParameter("correo");
            String estado     = request.getParameter("estado");
            String rolStr     = request.getParameter("rol");  // llega "1", "2" o "3"

            if (noDpi == null || noDpi.trim().isEmpty() ||
                nombre == null || nombre.trim().isEmpty() ||
                usuario == null || usuario.trim().isEmpty() ||
                contrasena == null || contrasena.trim().isEmpty() ||
                area == null || area.trim().isEmpty() ||
                rolStr == null || rolStr.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            if (dao.existeUsuario(usuario.trim())) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=duplicado");
                return;
            }

            // Convertir número de rol → nombre del rol
            int rolNum = Integer.parseInt(rolStr.trim());
            String nombreRol = rolNum == 1 ? "AdminRRHH" : rolNum == 2 ? "AdminArea" : "Empleado";

            Usuario u = new Usuario();
            u.setNoDpi(noDpi.trim());
            u.setNombre(nombre.trim());
            u.setUsuario(usuario.trim());
            u.setContrasena(contrasena.trim());
            u.setArea(area.trim());
            u.setCorreo(correo != null ? correo.trim() : "");
            u.setEstado(estado != null ? estado : "Activo");
            u.setNombreRol(nombreRol);   // guardar nombre, no número

            boolean ok = dao.agregar(u);

            if (ok) {
                dao.guardarBitacora(loginUser, "Crear", "Empleado creado: " + nombre.trim());
                if (correo != null && !correo.trim().isEmpty()) {
                    Email.enviarBienvenida(correo.trim(), nombre.trim(), usuario.trim(), contrasena.trim());
                }
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=exito");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // EDITAR EMPLEADO
        // ══════════════════════════════════════════════════════════════════════
        } else if ("editar".equals(action)) {

            String idStr      = request.getParameter("idUsuario");
            String noDpi      = request.getParameter("dpi");
            String nombre     = request.getParameter("nombre");
            String usuario    = request.getParameter("usuario");
            String area       = request.getParameter("area");
            String correo     = request.getParameter("correo");
            String estado     = request.getParameter("estado");
            String rolStr     = request.getParameter("rol");  // llega "1", "2" o "3"
            String contrasena = request.getParameter("contrasena");

            if (idStr == null || noDpi == null || noDpi.trim().isEmpty() ||
                nombre == null || nombre.trim().isEmpty() ||
                usuario == null || usuario.trim().isEmpty() ||
                area == null || area.trim().isEmpty() ||
                rolStr == null || rolStr.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            int idUsuario = Integer.parseInt(idStr.trim());

            // Convertir número de rol → nombre del rol
            int rolNum = Integer.parseInt(rolStr.trim());
            String nombreRol = rolNum == 1 ? "AdminRRHH" : rolNum == 2 ? "AdminArea" : "Empleado";

            Usuario u = new Usuario();
            u.setIdUsuario(idUsuario);
            u.setNoDpi(noDpi.trim());
            u.setNombre(nombre.trim());
            u.setUsuario(usuario.trim());
            u.setArea(area.trim());
            u.setCorreo(correo != null ? correo.trim() : "");
            u.setEstado(estado != null ? estado : "Activo");
            u.setNombreRol(nombreRol);   // guardar nombre, no número

            boolean ok;
            if (contrasena != null && !contrasena.trim().isEmpty()) {
                u.setContrasena(contrasena.trim());
                ok = dao.actualizarConContrasena(u);
            } else {
                ok = dao.actualizar(u);
            }

            if (ok) {
                dao.guardarBitacora(loginUser, "Editar", "Empleado editado: " + nombre.trim());
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=editado");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // ELIMINAR EMPLEADO (borrado lógico)
        // ══════════════════════════════════════════════════════════════════════
        } else if ("eliminar".equals(action)) {

            String idStr = request.getParameter("idUsuario");

            if (idStr == null || idStr.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            int idUsuario    = Integer.parseInt(idStr.trim());
            Object idSesion  = session.getAttribute("id_usuario");
            int eliminadoPor = (idSesion != null) ? (int) idSesion : 0;

            Usuario empleado = dao.buscarPorId(idUsuario);
            boolean ok = dao.eliminar(idUsuario, eliminadoPor);

            if (ok) {
                dao.guardarBitacora(loginUser, "Eliminar",
                    "Empleado eliminado: " + (empleado != null ? empleado.getNombre() : idUsuario));
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=eliminado");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // INACTIVAR EMPLEADO
        // ══════════════════════════════════════════════════════════════════════
        } else if ("inactivar".equals(action)) {

            String idStr  = request.getParameter("idUsuario");
            String motivo = request.getParameter("motivo");

            if (idStr == null || motivo == null || motivo.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            int idUsuario     = Integer.parseInt(idStr.trim());
            Object idSesion   = session.getAttribute("id_usuario");
            int inactivadoPor = (idSesion != null) ? (int) idSesion : 0;

            Usuario empleado = dao.buscarPorId(idUsuario);
            boolean ok = dao.inactivar(idUsuario, motivo.trim(), inactivadoPor);

            if (ok) {
                dao.guardarBitacora(loginUser, "Inactivar", "Empleado inactivado. Motivo: " + motivo);
                if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                    Email.enviarInactivacion(empleado.getCorreo(), empleado.getNombre(), motivo.trim());
                }
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=inactivado");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // REACTIVAR EMPLEADO
        // ══════════════════════════════════════════════════════════════════════
        } else if ("reactivar".equals(action)) {

            String idStr      = request.getParameter("idUsuario");
            String motivoReac = request.getParameter("motivoReactivacion");

            if (idStr == null || motivoReac == null || motivoReac.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            int idUsuario     = Integer.parseInt(idStr.trim());
            Object idSesion   = session.getAttribute("id_usuario");
            int reactivadoPor = (idSesion != null) ? (int) idSesion : 0;

            Usuario empleado = dao.buscarPorId(idUsuario);
            boolean ok = dao.reactivar(idUsuario, motivoReac.trim(), reactivadoPor);

            if (ok) {
                dao.guardarBitacora(loginUser, "Reactivar", "Empleado reactivado. Motivo: " + motivoReac);
                if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                    Email.enviarReactivacion(empleado.getCorreo(), empleado.getNombre());
                }
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=reactivado");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // ACTUALIZAR ROL (SOLO ADMINRRHH)
        // ══════════════════════════════════════════════════════════════════════
        } else if ("actualizarRol".equals(action)) {

            // Verificar permiso - Solo AdminRRHH puede cambiar roles
            if (!"AdminRRHH".equals(rolSesion)) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=sinPermiso");
                return;
            }

            String idUsuarioStr = request.getParameter("idUsuario");
            String idRolStr     = request.getParameter("idRol");  // llega "1", "2" o "3"

            if (idUsuarioStr == null || idRolStr == null) {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
                return;
            }

            int idUsuario = Integer.parseInt(idUsuarioStr.trim());
            int idRol     = Integer.parseInt(idRolStr.trim());

            // Convertir número de rol → nombre del rol que se guarda en la BD
            String nombreRol = idRol == 1 ? "AdminRRHH" : idRol == 2 ? "AdminArea" : "Empleado";

            Usuario empleado = dao.buscarPorId(idUsuario);
            boolean ok = dao.actualizarRol(idUsuario, nombreRol);  // pasar String, no int

            if (ok) {
                dao.guardarBitacora(loginUser, "Actualizar Rol",
                    "Rol actualizado. Usuario: " + (empleado != null ? empleado.getUsuario() : idUsuario)
                    + " a rol: " + nombreRol);
                if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                    Email.enviarCambioRol(empleado.getCorreo(), empleado.getNombre(), nombreRol);
                }
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=rolActualizado");
            } else {
                response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp?msg=error");
            }

        } else {
            response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("rol") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/views/usuarios.jsp");
    }
}