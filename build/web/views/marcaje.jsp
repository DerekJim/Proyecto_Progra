<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dao.TurnoDAO"%>
<%@ page import="dao.MarcajeDAO"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>
<%
    if (session.getAttribute("rol") == null) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }

    String rolCheck = (String) session.getAttribute("rol");
    if (!"Empleado".equals(rolCheck) && !"AdminArea".equals(rolCheck)) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }

    int    idUsuario = (int)    session.getAttribute("id_usuario");
    String nombre    = (String) session.getAttribute("nombre");
    String usuario   = (String) session.getAttribute("usuario");
    String rol       = (String) session.getAttribute("rol");

    String area = (String) session.getAttribute("area");
    if (area == null || area.trim().isEmpty()) area = "N/A";

    String iniciales = "EM";
    if (nombre != null && nombre.trim().length() >= 2) {
        String[] partes = nombre.trim().split(" ");
        if (partes.length >= 2) {
            iniciales = String.valueOf(partes[0].charAt(0)) + String.valueOf(partes[1].charAt(0));
        } else {
            iniciales = nombre.substring(0, 2).toUpperCase();
        }
    }

    TurnoDAO  turnoDAO     = new TurnoDAO();
    String[]  turnoCompleto = turnoDAO.obtenerTurnoConHorario(idUsuario);
    String    turnoActual  = turnoCompleto[0];
    String    horaInicio   = turnoCompleto[1];
    String    horaFin      = turnoCompleto[2];

    String badgeClass = "bt-diurno";
    if      ("Matutino".equals(turnoActual))   badgeClass = "bt-matutino";
    else if ("Vespertino".equals(turnoActual)) badgeClass = "bt-vespertino";

    String turnoIcono = "☀️";
    if      ("Matutino".equals(turnoActual))   turnoIcono = "🌞";
    else if ("Vespertino".equals(turnoActual)) turnoIcono = "🌙";

    MarcajeDAO marcajeDAO = new MarcajeDAO();
    Boolean yaMarcoAttr   = (Boolean) request.getAttribute("yaMarcoHoy");
    boolean yaMarcoHoy    = (yaMarcoAttr != null) ? yaMarcoAttr : marcajeDAO.existeMarcajeHoy(idUsuario);

    List<Map<String, String>> historial = marcajeDAO.obtenerHistorialSemanal(idUsuario);

    String msg = request.getParameter("msg");
    if (msg == null) msg = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nexora Tech S.A. &#8211; Marcaje</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/global.css">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/marcaje.css">
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;600;700;800;900&family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body>
<div class="app-layout">

    <aside class="sidebar" id="sidebar">
        <div class="sidebar-logo">
            <img src="<%=request.getContextPath()%>/img/logo_sin_fondo.png" alt="Nexora">
            <div class="sidebar-logo-text">
                <span class="logo-name">NEXORA TECH</span>
                <span class="logo-sub">Control de Turnos</span>
            </div>
        </div>
        <div class="sidebar-profile">
            <div class="profile-avatar"><%=iniciales%></div>
            <div class="profile-info">
                <div class="profile-name"><%=nombre != null ? nombre : "Empleado"%></div>
                <div class="profile-role">
                    <svg width="7" height="7" viewBox="0 0 8 8" fill="currentColor"><circle cx="4" cy="4" r="4"/></svg>
                    <%=rol%>
                </div>
            </div>
        </div>
        <nav class="sidebar-nav">
    <div class="nav-section-label">Mi Turno</div>
    <a class="nav-item active" href="<%=request.getContextPath()%>/views/marcaje.jsp">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
        <span class="nav-label">Marcaje</span>
    </a>

    <% if ("AdminArea".equals(rol)) { %>
    <div class="nav-section-label">Gestion</div>
    <a class="nav-item" href="<%=request.getContextPath()%>/views/turnos.jsp">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
        <span class="nav-label">Asignar Turno</span>
    </a>
    <a class="nav-item" href="<%=request.getContextPath()%>/views/turnos.jsp?sec=historial">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
        <span class="nav-label">Historial</span>
    </a>
    <div class="nav-section-label">Solicitudes</div>
    <a class="nav-item" href="<%=request.getContextPath()%>/views/solicitudes.jsp">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg></span>
        <span class="nav-label">Solicitudes</span>
    </a>
    <% } else { %>
<div class="nav-section-label">Gestiones</div>
<a class="nav-item" href="<%=request.getContextPath()%>/views/gestion_empleado.jsp?sec=gestiones">
    <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg></span>
    <span class="nav-label">Mis Solicitudes</span>
</a>
<a class="nav-item" href="<%=request.getContextPath()%>/views/gestion_empleado.jsp?sec=cambioturno">
    <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/></svg></span>
    <span class="nav-label">Cambio de Turno</span>
</a>
<% } %>
</nav>

        <div class="sidebar-toggle" id="sidebarToggle">
            <span class="toggle-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="15 18 9 12 15 6"/></svg></span>
            <span class="toggle-label">Colapsar</span>
        </div>
    </aside>

    <div class="main-content">
        <div class="topbar">
            <div class="topbar-left">
                <div class="topbar-title">Marcaje</div>
                <div class="topbar-breadcrumb">Inicio / <span>Marcaje del Dia</span></div>
            </div>
            <div class="topbar-right">
                <div class="topbar-date" id="topbarDate"></div>
                <div class="topbar-btn"
                     onclick="window.location.href='<%=request.getContextPath()%>/LoginServlet?action=logout'"
                     title="Cerrar sesion">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                </div>
            </div>
        </div>

        <div class="content-area">
            <div class="marcaje-grid">

                <!-- COLUMNA IZQUIERDA -->
                <div class="timer-section">

                    <div class="empleado-info">
                        <div class="emp-avatar"><%=iniciales%></div>
                        <div class="emp-datos">
                            <div class="emp-nombre"><%=nombre%></div>
                            <div class="emp-detalle">
                                Area: <span><%=area%></span> &nbsp;|&nbsp; Usuario: <span><%=usuario%></span>
                            </div>
                        </div>
                        <div class="emp-turno-badge <%=badgeClass%>">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                            <%=turnoIcono%> <%=turnoActual%>
                        </div>
                    </div>

                    <div class="timer-display-card">
                        <div class="timer-label">Hora Actual del Sistema</div>
                        <div class="timer-clock" id="timerClock">00:00:00</div>
                        <div class="timer-date"  id="timerDate"></div>
                        <div class="timer-status" id="timerStatus">
                            <div class="status-dot"></div>
                            <span class="status-label"><%=yaMarcoHoy ? "MARCAJE COMPLETADO" : "LISTO PARA MARCAR"%></span>
                        </div>
                        <div class="turno-progress">
                            <div class="progress-label">
                                <span>Turno <%=horaInicio%></span>
                                <span id="progressPct">0%</span>
                                <span><%=horaFin%></span>
                            </div>
                            <div class="progress-bar">
                                <div class="progress-fill" id="progressFill"></div>
                            </div>
                        </div>
                    </div>

                    <input type="hidden" id="turnoHoraInicio" value="<%=horaInicio%>">
                    <input type="hidden" id="turnoHoraFin"    value="<%=horaFin%>">
                    <input type="hidden" id="turnoNombre"     value="<%=turnoActual%>">
                    <input type="hidden" id="yaMarcoHoy"      value="<%=yaMarcoHoy%>">

                    <!-- Alerta tardanza entrada -->
                    <div class="alerta-tarde" id="alertaTarde" style="display:none;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="flex-shrink:0;margin-top:1px">
                            <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/>
                            <line x1="12" y1="9" x2="12" y2="13"/>
                            <line x1="12" y1="17" x2="12.01" y2="17"/>
                        </svg>
                        <div>
                            <strong>Entrada con tardanza registrada.</strong><br>
                            <span style="font-size:0.75rem;opacity:0.8;">El ingreso fue despues de las <%=horaInicio%>. Quedara registrado en el sistema.</span>
                        </div>
                    </div>

                    <!-- Alerta tardanza almuerzo -->
                    <div class="alerta-tarde" id="alertaAlmuerzo" style="display:none;background:rgba(239,68,68,0.08);border-color:rgba(239,68,68,0.25);color:#f87171;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="flex-shrink:0;margin-top:1px">
                            <path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/>
                            <line x1="12" y1="9" x2="12" y2="13"/>
                            <line x1="12" y1="17" x2="12.01" y2="17"/>
                        </svg>
                        <div>
                            <strong>Regreso tardio del almuerzo.</strong><br>
                            <span class="alerta-almuerzo-msg" style="font-size:0.75rem;opacity:0.8;">Te excediste del tiempo permitido (1 hora).</span>
                        </div>
                    </div>

                    <div class="mc-card">
                        <div class="mc-card-title">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                            Registrar Marcaje
                        </div>

                        <form id="formMarcaje" action="<%=request.getContextPath()%>/MarcajeServlet" method="POST" style="display:none;">
                            <input type="hidden" name="action"              value="registrar">
                            <input type="hidden" name="horaEntrada"         id="horaEntrada">
                            <input type="hidden" name="horaSalidaAlmuerzo"  id="horaSalidaAlmuerzo">
                            <input type="hidden" name="horaRegresoAlmuerzo" id="horaRegresoAlmuerzo">
                            <input type="hidden" name="horaSalida"          id="horaSalida">
                            <input type="hidden" name="tardanzaEntrada"     id="tardanzaEntrada"  value="0">
                            <input type="hidden" name="tardanzaAlmuerzo"    id="tardanzaAlmuerzo" value="0">
                        </form>

                        <div class="marcaje-btns">

                            <button class="btn-marcaje btn-entrada" id="btnEntrada"
                                    onclick="marcarEntrada()" <%=yaMarcoHoy ? "disabled" : ""%>>
                                <div class="btn-icon-wrap">
                                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                                </div>
                                <span class="btn-name">Entrada</span>
                                <span class="btn-hora" id="horaEntradaDisplay">--:--:--</span>
                            </button>

                            <button class="btn-marcaje btn-descanso" id="btnAlmuerzo"
                                    onclick="marcarAlmuerzo()" disabled>
                                <div class="btn-icon-wrap">
                                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M18 8h1a4 4 0 0 1 0 8h-1"/><path d="M2 8h16v9a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V8z"/><line x1="6" y1="1" x2="6" y2="4"/><line x1="10" y1="1" x2="10" y2="4"/><line x1="14" y1="1" x2="14" y2="4"/></svg>
                                </div>
                                <span class="btn-name" id="lblAlmuerzo">Salida Almuerzo</span>
                                <span class="btn-hora" id="horaAlmuerzoDisplay">--:--:--</span>
                            </button>

                            <button class="btn-marcaje btn-salida" id="btnSalida"
                                    onclick="marcarSalida()" disabled>
                                <div class="btn-icon-wrap">
                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                                </div>
                                <span class="btn-name">Marcar Salida</span>
                                <span class="btn-hora" id="horaSalidaDisplay">--:--:--</span>
                            </button>

                        </div>
                    </div>
                </div>

                <!-- COLUMNA DERECHA -->
                <div class="info-section">

                    <div class="mc-card">
                        <div class="mc-card-title">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                            Estado Hoy
                        </div>
                        <div class="estado-marcajes">

                            <div class="estado-item" id="estado-entrada">
                                <div class="estado-icon ei-active">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                                </div>
                                <div class="estado-info">
                                    <div class="estado-nombre">Entrada</div>
                                    <div class="estado-hora">Pendiente</div>
                                </div>
                                <div class="estado-check check-pending">
                                    <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><circle cx="12" cy="12" r="10"/></svg>
                                </div>
                            </div>

                            <div class="estado-item" id="estado-almuerzo">
                                <div class="estado-icon ei-pending">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 8h1a4 4 0 0 1 0 8h-1"/><path d="M2 8h16v9a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V8z"/><line x1="6" y1="1" x2="6" y2="4"/><line x1="10" y1="1" x2="10" y2="4"/><line x1="14" y1="1" x2="14" y2="4"/></svg>
                                </div>
                                <div class="estado-info">
                                    <div class="estado-nombre">Almuerzo (1 hora)</div>
                                    <div class="estado-hora">Pendiente</div>
                                </div>
                                <div class="estado-check check-pending">
                                    <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><circle cx="12" cy="12" r="10"/></svg>
                                </div>
                            </div>

                            <div class="estado-item" id="estado-salida">
                                <div class="estado-icon ei-pending">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                                </div>
                                <div class="estado-info">
                                    <div class="estado-nombre">Salida</div>
                                    <div class="estado-hora">Pendiente</div>
                                </div>
                                <div class="estado-check check-pending">
                                    <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><circle cx="12" cy="12" r="10"/></svg>
                                </div>
                            </div>

                        </div>
                    </div>

                    <!-- HISTORIAL SEMANAL -->
                    <div class="mc-card">
                        <div class="mc-card-title">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                            Historial Semanal
                        </div>
                        <div class="historial-list">
                            <% if (historial == null || historial.isEmpty()) { %>
                                <div style="text-align:center;color:rgba(255,255,255,0.3);padding:20px;font-size:0.9rem;">
                                    Sin registros esta semana.
                                </div>
                            <% } else {
                                for (Map<String, String> dia : historial) {
                                    String estado   = dia.get("estado");
                                    String claseEst = "hist-completo";
                                    if ("Tardanza".equals(estado))   claseEst = "hist-tarde-est";
                                    if ("Incompleto".equals(estado)) claseEst = "hist-incompleto";
                            %>
                            <div class="historial-item">
                                <div class="hist-fecha"><%=dia.get("fecha")%></div>
                                <div class="hist-dia"><%=dia.get("dia")%></div>
                                <div class="hist-horas">
                                    <% if (!dia.get("entrada").isEmpty()) { %>
                                        <span class="hist-hora-chip chip-entrada <%="1".equals(dia.get("tardanzaEntrada")) ? "chip-tarde" : ""%>">
                                            <%=dia.get("entrada")%><%="1".equals(dia.get("tardanzaEntrada")) ? " ▲" : ""%>
                                        </span>
                                    <% } %>
                                    <% if (!dia.get("salidaAlmuerzo").isEmpty()) { %>
                                        <span class="hist-hora-chip chip-descanso"><%=dia.get("salidaAlmuerzo")%></span>
                                    <% } %>
                                    <% if (!dia.get("regresoAlmuerzo").isEmpty()) { %>
                                        <span class="hist-hora-chip chip-descanso <%="1".equals(dia.get("tardanzaAlmuerzo")) ? "chip-tarde" : ""%>">
                                            <%=dia.get("regresoAlmuerzo")%><%="1".equals(dia.get("tardanzaAlmuerzo")) ? " ▲" : ""%>
                                        </span>
                                    <% } %>
                                    <% if (!dia.get("salida").isEmpty()) { %>
                                        <span class="hist-hora-chip chip-salida"><%=dia.get("salida")%></span>
                                    <% } %>
                                </div>
                                <span class="hist-estado <%=claseEst%>"><%=estado%></span>
                            </div>
                            <% } } %>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </div>
</div>

<div id="toastContainer" style="position:fixed;bottom:24px;right:24px;display:flex;flex-direction:column;gap:8px;z-index:9999;align-items:flex-end;"></div>

<script>
function actualizarProgreso(ahora) {
    var horaInicioStr = document.getElementById('turnoHoraInicio').value;
    var horaFinStr    = document.getElementById('turnoHoraFin').value;
    var inicio = new Date(ahora);
    var fin    = new Date(ahora);
    var ip = horaInicioStr.split(':');
    var fp = horaFinStr.split(':');
    inicio.setHours(parseInt(ip[0]), parseInt(ip[1]), 0, 0);
    fin.setHours(parseInt(fp[0]),   parseInt(fp[1]), 0, 0);
    var pct = Math.max(0, Math.min(100, ((ahora - inicio) / (fin - inicio)) * 100));
    var fill = document.getElementById('progressFill');
    if (fill) fill.style.width = pct.toFixed(1) + '%';
    var label = document.getElementById('progressPct');
    if (label) label.textContent = pct.toFixed(0) + '%';
}

function esEntradaTarde(date) {
    var horaInicioStr = document.getElementById('turnoHoraInicio').value;
    var p = horaInicioStr.split(':');
    var h = parseInt(p[0]);
    var m = parseInt(p[1]);
    return date.getHours() > h || (date.getHours() === h && date.getMinutes() > m);
}
</script>

<script src="<%=request.getContextPath()%>/js/main.js"></script>
<script src="<%=request.getContextPath()%>/js/marcaje.js"></script>

<% if (!msg.isEmpty()) { %>
<script>
window.addEventListener('DOMContentLoaded', function() {
    var msgs = {
        exito:          ['Marcaje guardado correctamente.', 'success'],
        error:          ['Error al guardar el marcaje. Intenta de nuevo.', 'error'],
        yaMarcado:      ['Ya tienes un marcaje registrado hoy.', 'warning'],
        errorEntrada:   ['La hora de entrada es requerida.', 'error'],
        accionInvalida: ['Accion no reconocida.', 'error']
    };
    var m = msgs['<%=msg%>'];
    if (m && typeof mostrarToast === 'function') mostrarToast(m[0], m[1]);
});
</script>
<% } %>

<% if (yaMarcoHoy) { %>
<script>
window.addEventListener('DOMContentLoaded', function() {
    if (typeof mostrarToast === 'function') {
        mostrarToast('Ya completaste tu marcaje de hoy.', 'warning');
    }
    if (typeof setTimerStatus === 'function') {
        setTimerStatus('TURNO COMPLETADO', '#998cf0', 'rgba(81,57,196,0.12)', 'rgba(81,57,196,0.28)');
    }
});
</script>
<% } %>

</body>
</html>