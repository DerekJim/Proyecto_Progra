package controller;

import dao.SolicitudDAO;
import dao.UsuarioDAO;
import model.Usuario;
import service.Email;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "SolicitudServlet", urlPatterns = {"/SolicitudServlet"})
public class SolicitudServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id_usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        int    idUsuario = (int)    session.getAttribute("id_usuario");
        String login     = (String) session.getAttribute("usuario");
        String nombre    = (String) session.getAttribute("nombre");
        String action    = request.getParameter("action");

        SolicitudDAO dao     = new SolicitudDAO();
        UsuarioDAO usuarioDao = new UsuarioDAO();

        // ══════════════════════════════════════════════════════════════════════
        // AGREGAR GESTIÓN (vacaciones, permiso, IGSS, etc.)
        // ══════════════════════════════════════════════════════════════════════
        if ("agregarGestion".equals(action)) {
            String tipo        = request.getParameter("tipo");
            String fechaInicio = request.getParameter("fechaInicio");
            String fechaFin    = request.getParameter("fechaFin");
            String motivo      = request.getParameter("motivo");

            if (tipo == null || fechaInicio == null || fechaFin == null || motivo == null ||
                tipo.isEmpty() || fechaInicio.isEmpty() || fechaFin.isEmpty() || motivo.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() +
                    "/views/gestion_empleado.jsp?msg=errorGestion");
                return;
            }

            boolean ok = dao.agregarGestion(idUsuario, tipo, fechaInicio, fechaFin, motivo.trim());

            if (ok) {
                dao.guardarBitacora(login, "Solicitud", "Solicitud de " + tipo + " creada");

                // ── Correo de confirmación al empleado ──
                Usuario empleado = usuarioDao.buscarPorId(idUsuario);
                if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                    String asunto = "Nexora Tech - Solicitud de " + tipo + " recibida";
                    String cuerpo =
                        "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
                        "<h2 style='color:#818cf8;'>Solicitud recibida</h2>" +
                        "<p>Hola <strong>" + empleado.getNombre() + "</strong>, tu solicitud ha sido enviada correctamente.</p>" +
                        "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
                        "<p><strong>Tipo:</strong> " + tipo + "</p>" +
                        "<p><strong>Fecha inicio:</strong> " + fechaInicio + "</p>" +
                        "<p><strong>Fecha fin:</strong> " + fechaFin + "</p>" +
                        "<p><strong>Motivo:</strong> " + motivo + "</p>" +
                        "</div>" +
                        "<p style='color:#94a3b8;font-size:0.85rem;'>Te notificaremos cuando sea procesada.</p>" +
                        "</div>";
                    Email.enviar(empleado.getCorreo(), asunto, cuerpo);
                }

                // ── Correo al AdminRRHH notificando nueva solicitud ──
                String correoRRHH = dao.obtenerCorreoAdminRRHH();
                if (correoRRHH != null && !correoRRHH.isEmpty()) {
                    Email.enviarSolicitudRecibida(correoRRHH, nombre != null ? nombre : login, tipo);
                }
            }

            response.sendRedirect(request.getContextPath() +
                "/views/gestion_empleado.jsp?msg=" + (ok ? "exitoGestion" : "errorGestion"));

        // ══════════════════════════════════════════════════════════════════════
        // AGREGAR CAMBIO DE TURNO
        // ══════════════════════════════════════════════════════════════════════
        } else if ("agregarCambioTurno".equals(action)) {
            String fechaSolicitud = request.getParameter("fechaSolicitud");
            String turnoInicial   = request.getParameter("turnoInicial");
            String fechaNueva     = request.getParameter("fechaNueva");
            String turnoNuevo     = request.getParameter("turnoNuevo");
            String justificacion  = request.getParameter("justificacion");

            if (fechaSolicitud == null || turnoInicial == null || fechaNueva == null ||
                turnoNuevo == null || justificacion == null ||
                fechaSolicitud.isEmpty() || turnoInicial.isEmpty() ||
                fechaNueva.isEmpty() || turnoNuevo.isEmpty() || justificacion.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() +
                    "/views/gestion_empleado.jsp?sec=cambioturno&msg=errorCambio");
                return;
            }

            if (turnoInicial.equals(turnoNuevo)) {
                response.sendRedirect(request.getContextPath() +
                    "/views/gestion_empleado.jsp?sec=cambioturno&msg=mismoTurno");
                return;
            }

            boolean ok = dao.agregarCambioTurno(idUsuario, fechaSolicitud,
                             turnoInicial, fechaNueva, turnoNuevo, justificacion.trim());

            if (ok) {
                dao.guardarBitacora(login, "Cambio Turno",
                    "Solicitud cambio turno: " + turnoInicial + " a " + turnoNuevo);

                // ── Correo de confirmación al empleado ──
                Usuario empleado = usuarioDao.buscarPorId(idUsuario);
                if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                    String asunto = "Nexora Tech - Solicitud de cambio de turno recibida";
                    String cuerpo =
                        "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
                        "<h2 style='color:#818cf8;'>Cambio de turno solicitado</h2>" +
                        "<p>Hola <strong>" + empleado.getNombre() + "</strong>, tu solicitud de cambio de turno fue enviada.</p>" +
                        "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
                        "<p><strong>Turno actual:</strong> " + turnoInicial + "</p>" +
                        "<p><strong>Turno solicitado:</strong> " + turnoNuevo + "</p>" +
                        "<p><strong>Justificacion:</strong> " + justificacion + "</p>" +
                        "</div>" +
                        "<p style='color:#94a3b8;font-size:0.85rem;'>Te notificaremos cuando sea procesada.</p>" +
                        "</div>";
                    Email.enviar(empleado.getCorreo(), asunto, cuerpo);
                }

                // ── Correo al AdminRRHH ──
                String correoRRHH = dao.obtenerCorreoAdminRRHH();
                if (correoRRHH != null && !correoRRHH.isEmpty()) {
                    Email.enviarSolicitudRecibida(correoRRHH,
                        nombre != null ? nombre : login, "Cambio de turno");
                }
            }

            response.sendRedirect(request.getContextPath() +
                "/views/gestion_empleado.jsp?sec=cambioturno&msg=" +
                (ok ? "exitoCambio" : "errorCambio"));

        // ══════════════════════════════════════════════════════════════════════
        // CANCELAR SOLICITUD
        // ══════════════════════════════════════════════════════════════════════
        } else if ("cancelar".equals(action)) {
            String idStr = request.getParameter("idSolicitud");
            String sec   = request.getParameter("sec");
            if (sec == null) sec = "gestiones";

            try {
                int idSolicitud = Integer.parseInt(idStr);
                boolean ok = dao.cancelar(idSolicitud, idUsuario);
                if (ok) {
                    dao.guardarBitacora(login, "Cancelar Solicitud",
                        "Solicitud #" + idSolicitud + " cancelada por el empleado");
                }
                response.sendRedirect(request.getContextPath() +
                    "/views/gestion_empleado.jsp?sec=" + sec +
                    "&msg=" + (ok ? "cancelada" : "errorCancelar"));
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() +
                    "/views/gestion_empleado.jsp?sec=" + sec + "&msg=errorCancelar");
            }

        // ══════════════════════════════════════════════════════════════════════
        // APROBAR SOLICITUD  (AdminArea / AdminRRHH)
        // ══════════════════════════════════════════════════════════════════════
        } else if ("aprobar".equals(action)) {
            String idStr      = request.getParameter("idSolicitud");
            String comentario = request.getParameter("comentario");
            if (comentario == null) comentario = "";

            try {
                int idSolicitud = Integer.parseInt(idStr);
                boolean ok = dao.aprobar(idSolicitud, comentario.trim(), idUsuario);

                if (ok) {
                    dao.guardarBitacora(login, "Aprobar Solicitud",
                        "Solicitud #" + idSolicitud + " aprobada");

                    // ── Correo al empleado notificando aprobación ──
                    String[] datosEmpleado = dao.obtenerDatosSolicitud(idSolicitud);
                    if (datosEmpleado != null) {
                        // datosEmpleado[0]=correo, datosEmpleado[1]=nombre, datosEmpleado[2]=tipo
                        Email.enviarRespuestaSolicitud(
                            datosEmpleado[0], datosEmpleado[1], datosEmpleado[2], "Aprobada");
                    }
                }

                response.sendRedirect(request.getContextPath() +
                    "/views/solicitudes.jsp?msg=" + (ok ? "aprobada" : "error"));
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/views/solicitudes.jsp?msg=error");
            }

        // ══════════════════════════════════════════════════════════════════════
        // RECHAZAR SOLICITUD  (AdminArea / AdminRRHH)
        // ══════════════════════════════════════════════════════════════════════
        } else if ("rechazar".equals(action)) {
            String idStr      = request.getParameter("idSolicitud");
            String comentario = request.getParameter("comentario");

            if (comentario == null || comentario.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/solicitudes.jsp?msg=errorMotivo");
                return;
            }

            try {
                int idSolicitud = Integer.parseInt(idStr);
                boolean ok = dao.rechazar(idSolicitud, comentario.trim(), idUsuario);

                if (ok) {
                    dao.guardarBitacora(login, "Rechazar Solicitud",
                        "Solicitud #" + idSolicitud + " rechazada");

                    // ── Correo al empleado notificando rechazo ──
                    String[] datosEmpleado = dao.obtenerDatosSolicitud(idSolicitud);
                    if (datosEmpleado != null) {
                        Email.enviarRespuestaSolicitud(
                            datosEmpleado[0], datosEmpleado[1], datosEmpleado[2], "Rechazada");
                    }
                }

                response.sendRedirect(request.getContextPath() +
                    "/views/solicitudes.jsp?msg=" + (ok ? "rechazada" : "error"));
            } catch (Exception e) {
                response.sendRedirect(request.getContextPath() + "/views/solicitudes.jsp?msg=error");
            }

        } else {
            response.sendRedirect(request.getContextPath() + "/views/gestion_empleado.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id_usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/views/gestion_empleado.jsp");
    }

    private void guardarBitacora(String login, String tipo, String desc) {
        new SolicitudDAO().guardarBitacora(login, tipo, desc);
    }
}