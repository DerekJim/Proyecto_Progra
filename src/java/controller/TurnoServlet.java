package controller;

import dao.TurnoDAO;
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

@WebServlet(name = "TurnoServlet", urlPatterns = {"/TurnoServlet"})
public class TurnoServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id_usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        String rol     = (String) session.getAttribute("rol");
        int    idAdmin = (int)    session.getAttribute("id_usuario");
        String login   = (String) session.getAttribute("usuario");
        String action  = request.getParameter("action");

        if (!"AdminArea".equals(rol) && !"AdminRRHH".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        // ══════════════════════════════════════════════════════════════════════
        // ASIGNAR TURNO
        // ══════════════════════════════════════════════════════════════════════
        if ("asignar".equals(action)) {
            String idEmpleadoStr     = request.getParameter("idEmpleado");
            String turnoSeleccionado = request.getParameter("turnoSeleccionado");
            String fechaInicio       = request.getParameter("fechaInicio");
            String fechaFin          = request.getParameter("fechaFin");

            if (idEmpleadoStr == null || turnoSeleccionado == null ||
                fechaInicio == null || fechaFin == null ||
                idEmpleadoStr.isEmpty() || turnoSeleccionado.isEmpty() ||
                fechaInicio.isEmpty() || fechaFin.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/views/turnos.jsp?msg=error");
                return;
            }

            try {
                int idEmpleado = Integer.parseInt(idEmpleadoStr);
                TurnoDAO dao   = new TurnoDAO();

                int idTurno = dao.obtenerIdTurno(turnoSeleccionado);
                if (idTurno == -1) {
                    response.sendRedirect(request.getContextPath() + "/views/turnos.jsp?msg=errorTurno");
                    return;
                }

                boolean ok = dao.asignar(idEmpleado, idTurno, fechaInicio, fechaFin, idAdmin);

                if (ok) {
                    dao.guardarBitacora(login, "Asignar Turno",
                        "Turno " + turnoSeleccionado + " asignado a empleado #" + idEmpleado);

                    // ── Correo al empleado notificando asignación de turno ──
                    UsuarioDAO usuarioDao = new UsuarioDAO();
                    Usuario empleado = usuarioDao.buscarPorId(idEmpleado);
                    if (empleado != null && empleado.getCorreo() != null && !empleado.getCorreo().isEmpty()) {
                        Email.enviarAsignacionTurno(
                            empleado.getCorreo(),
                            empleado.getNombre(),
                            turnoSeleccionado
                        );
                    }
                }

                response.sendRedirect(request.getContextPath() +
                    "/views/turnos.jsp?msg=" + (ok ? "exito" : "error"));

            } catch (Exception e) {
                System.err.println("Error TurnoServlet: " + e);
                response.sendRedirect(request.getContextPath() + "/views/turnos.jsp?msg=error");
            }

        } else {
            response.sendRedirect(request.getContextPath() + "/views/turnos.jsp");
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
        response.sendRedirect(request.getContextPath() + "/views/turnos.jsp");
    }
}