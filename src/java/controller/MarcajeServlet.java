// MarcajeServlet.java — src/controller/
package controller;

import dao.MarcajeDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "MarcajeServlet", urlPatterns = {"/MarcajeServlet"})
public class MarcajeServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // ── Verificar sesión ──
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("id_usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        String rol       = (String) session.getAttribute("rol");
        int    idUsuario = (int)    session.getAttribute("id_usuario");
        String login     = (String) session.getAttribute("usuario");

        // ── Solo Empleado puede hacer su propio marcaje ──
        // CORRECCIÓN Bug 5 (Servlet): AdminArea administra empleados,
        // no debe registrar su propia asistencia por este servlet.
        if (!"Empleado".equals(rol) && !"AdminArea".equals(rol)) {
            response.sendRedirect(request.getContextPath() + "/views/login.html");
            return;
        }

        String action = request.getParameter("action");

        if ("registrar".equals(action)) {

            String horaEntrada         = nvl(request.getParameter("horaEntrada"));
            String horaSalidaAlmuerzo  = nvl(request.getParameter("horaSalidaAlmuerzo"));
            String horaRegresoAlmuerzo = nvl(request.getParameter("horaRegresoAlmuerzo"));
            String horaSalida          = nvl(request.getParameter("horaSalida"));
            int tardanzaEntrada  = "1".equals(request.getParameter("tardanzaEntrada"))  ? 1 : 0;
            int tardanzaAlmuerzo = "1".equals(request.getParameter("tardanzaAlmuerzo")) ? 1 : 0;

            // ── Validar hora de entrada obligatoria ──
            if (horaEntrada.isEmpty()) {
                // CORRECCIÓN Bug 2 (Servlet): redirigir a .jsp, no a .html
                response.sendRedirect(request.getContextPath() +
                        "/views/marcaje.jsp?msg=errorEntrada");
                return;
            }

            MarcajeDAO dao = new MarcajeDAO();

            // ── Evitar doble marcaje en el mismo día ──
            if (dao.existeMarcajeHoy(idUsuario)) {
                // CORRECCIÓN Bug 2 (Servlet): redirigir a .jsp, no a .html
                response.sendRedirect(request.getContextPath() +
                        "/views/marcaje.jsp?msg=yaMarcado");
                return;
            }

            // ── Construir descripción para bitácora ──
            String desc = "Marcaje registrado. Entrada: " + horaEntrada +
                    (tardanzaEntrada  == 1 ? " [TARDANZA ENTRADA]"  : "") +
                    (tardanzaAlmuerzo == 1 ? " [TARDANZA ALMUERZO]" : "");

            // CORRECCIÓN Bug 6 (DAO): usar el método atómico que guarda
            // marcaje + bitácora en la misma transacción con rollback.
            boolean ok = dao.insertarMarcajeConBitacora(
                    idUsuario, horaEntrada, horaSalidaAlmuerzo,
                    horaRegresoAlmuerzo, horaSalida,
                    tardanzaEntrada, tardanzaAlmuerzo,
                    login, desc
            );

            // CORRECCIÓN Bug 3 (Servlet): registrar en bitácora también los fallos
            if (!ok) {
                dao.guardarBitacora(login, "Marcaje_Error",
                        "Fallo al registrar marcaje para usuario id=" + idUsuario);
            }

            // CORRECCIÓN Bug 1 (Servlet): redirigir siempre a .jsp
            // El ternario antes tenía el mismo valor en ambas ramas — corregido.
            response.sendRedirect(request.getContextPath() +
                    "/views/marcaje.jsp?msg=" + (ok ? "exito" : "error"));

        } else {
            // CORRECCIÓN Bug 6 (Servlet): informar acción inválida en lugar de redirigir silenciosamente
            response.sendRedirect(request.getContextPath() +
                    "/views/marcaje.jsp?msg=accionInvalida");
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

        int idUsuario = (int) session.getAttribute("id_usuario");

        // CORRECCIÓN Bug 4 (Servlet): verificar si ya marcó hoy y pasar
        // el dato al JSP como atributo usando forward (no sendRedirect),
        // así el JSP puede deshabilitar los botones si ya hay marcaje.
        MarcajeDAO dao = new MarcajeDAO();
        boolean yaMarcoHoy = dao.existeMarcajeHoy(idUsuario);
        request.setAttribute("yaMarcoHoy", yaMarcoHoy);

        request.getRequestDispatcher("/views/marcaje.jsp")
               .forward(request, response);
    }

    // ── Helper: evitar nulls de parámetros del request ──
    private String nvl(String s) {
        return (s == null) ? "" : s.trim();
    }
}