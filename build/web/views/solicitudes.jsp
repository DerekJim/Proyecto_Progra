<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, dao.SolicitudDAO, model.Solicitud"%>
<%
    if (session.getAttribute("rol") == null) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }
    String rol         = (String) session.getAttribute("rol");
    String loginNombre = (String) session.getAttribute("nombre");

    if (!"AdminArea".equals(rol) && !"AdminRRHH".equals(rol)) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }

    String iniciales = "AA";
    if (loginNombre != null && loginNombre.trim().length() >= 2) {
        String[] p = loginNombre.trim().split(" ");
        iniciales = p.length >= 2 ?
            String.valueOf(p[0].charAt(0)) + String.valueOf(p[1].charAt(0)) :
            loginNombre.substring(0,2).toUpperCase();
    }

    SolicitudDAO dao = new SolicitudDAO();
    List<Solicitud> todas = dao.listarTodas();

    List<Solicitud> cambios   = new java.util.ArrayList<Solicitud>();
    List<Solicitud> licencias = new java.util.ArrayList<Solicitud>();
    for (Solicitud s : todas) {
        if ("Cambio Turno".equals(s.getTipo())) cambios.add(s);
        else licencias.add(s);
    }

    int pendientes = 0, aprobadas = 0, rechazadas = 0;
    for (Solicitud s : todas) {
        if ("Pendiente".equals(s.getEstado())) pendientes++;
        else if (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) aprobadas++;
        else if (s.getEstado() != null && s.getEstado().startsWith("Rechazada")) rechazadas++;
    }

    String msg = request.getParameter("msg");
    if (msg == null) msg = "";
    String tab = request.getParameter("tab");
    if (tab == null) tab = "cambioturno";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nexora Tech S.A. &#8211; Gestion de Solicitudes</title>
    <link rel="stylesheet" href="/Proyecto_Progra/css/global.css">
    <link rel="stylesheet" href="/Proyecto_Progra/css/solicitudes.css">
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;600;700;800&family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
</head>
<body>
<div class="app-layout">

    <aside class="sidebar" id="sidebar">
        <div class="sidebar-logo">
            <img src="/Proyecto_Progra/img/logo_sin_fondo.png" alt="Nexora">
            <div class="sidebar-logo-text">
                <span class="logo-name">NEXORA TECH</span>
                <span class="logo-sub">Control de Turnos</span>
            </div>
        </div>
        <div class="sidebar-profile">
            <div class="profile-avatar"><%=iniciales%></div>
            <div class="profile-info">
                <div class="profile-name"><%=loginNombre != null ? loginNombre : "Admin"%></div>
                <div class="profile-role">
                    <svg width="7" height="7" viewBox="0 0 8 8" fill="currentColor"><circle cx="4" cy="4" r="4"/></svg>
                    <%=rol%>
                </div>
            </div>
        </div>
        <nav class="sidebar-nav">
    <div class="nav-section-label">Mi Turno</div>
    <a class="nav-item" href="/Proyecto_Progra/views/marcaje.jsp">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
        <span class="nav-label">Marcaje</span>
    </a>
    <div class="nav-section-label">Gestion</div>
    <a class="nav-item" href="/Proyecto_Progra/views/turnos.jsp">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
        <span class="nav-label">Asignar Turno</span>
    </a>
    <a class="nav-item" href="/Proyecto_Progra/views/turnos.jsp?sec=historial">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
        <span class="nav-label">Historial</span>
    </a>
    <div class="nav-section-label">Solicitudes</div>
    <a class="nav-item active">
        <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg></span>
        <span class="nav-label">Solicitudes</span>
        <% if (pendientes > 0) { %><span class="nav-badge"><%=pendientes%></span><% } %>
    </a>
</nav>
        <div class="sidebar-toggle" id="sidebarToggle">
            <span class="toggle-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="15 18 9 12 15 6"/></svg></span>
            <span class="toggle-label">Colapsar</span>
        </div>
    </aside>

    <div class="main-content">
        <div class="topbar">
            <div class="topbar-left">
                <div class="topbar-title">Gestion de Solicitudes</div>
                <div class="topbar-breadcrumb">Inicio / <span>Solicitudes</span></div>
            </div>
            <div class="topbar-right">
                <div class="topbar-date" id="topbarDate"></div>
                <div class="topbar-btn" onclick="window.location.href='/Proyecto_Progra/LoginServlet?action=logout'" title="Cerrar sesion">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                </div>
            </div>
        </div>

        <div class="content-area">

            <% if ("aprobada".equals(msg)) { %>
            <div style="padding:12px 16px;background:rgba(5,150,105,0.10);border:1px solid rgba(5,150,105,0.25);border-radius:10px;color:#34d399;margin-bottom:16px;">&#10003; Solicitud aprobada correctamente.</div>
            <% } else if ("rechazada".equals(msg)) { %>
            <div style="padding:12px 16px;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.2);border-radius:10px;color:#f87171;margin-bottom:16px;">&#10007; Solicitud rechazada.</div>
            <% } %>

            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon si-orange"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg></div>
                    <div><div class="stat-value"><%=pendientes%></div><div class="stat-label">Pendientes</div></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon si-green"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg></div>
                    <div><div class="stat-value"><%=aprobadas%></div><div class="stat-label">Aprobadas</div></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon si-red"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg></div>
                    <div><div class="stat-value"><%=rechazadas%></div><div class="stat-label">Rechazadas</div></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon si-purple"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg></div>
                    <div><div class="stat-value"><%=todas.size()%></div><div class="stat-label">Total</div></div>
                </div>
            </div>

            <div class="tabs-row">
                <button class="tab-btn <%="cambioturno".equals(tab)?"active":""%>" id="tab-cambioturno" onclick="cambiarTab('cambioturno')">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/></svg>
                    Cambio de Turno <span class="tab-count"><%=cambios.size()%></span>
                </button>
                <button class="tab-btn <%="licencias".equals(tab)?"active":""%>" id="tab-licencias" onclick="cambiarTab('licencias')">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                    Licencias y Vacaciones <span class="tab-count"><%=licencias.size()%></span>
                </button>
            </div>

            <!-- TAB CAMBIO DE TURNO -->
            <div class="section <%="cambioturno".equals(tab)?"active":""%>" id="sec-cambioturno">
                <div class="s-card">
                    <div class="s-card-header">
                        <div class="s-card-title">Solicitudes de Cambio de Turno</div>
                        <div style="display:flex;gap:10px;flex-wrap:wrap;">
                            <div class="search-box">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                                <input type="text" id="buscarCambio" placeholder="Buscar empleado...">
                            </div>
                            <select class="filter-select" id="filtroCambio">
                                <option value="">Todos los estados</option>
                                <option value="Pendiente">Pendiente</option>
                                <option value="Aprobada">Aprobada</option>
                                <option value="Rechazada">Rechazada</option>
                            </select>
                        </div>
                    </div>
                    <table class="data-table">
                        <thead>
                            <tr><th>Empleado</th><th>Turno Actual</th><th>Turno Nuevo</th><th>Fecha</th><th>Justificacion</th><th>Estado</th><th>Acciones</th></tr>
                        </thead>
                        <tbody id="tbodyCambio">
                        <% if (cambios.isEmpty()) { %>
                        <tr><td colspan="7" style="text-align:center;color:rgba(255,255,255,0.3);padding:24px;">No hay solicitudes de cambio de turno.</td></tr>
                        <% } %>
                        <% for (Solicitud s : cambios) {
                            String nombre = dao.obtenerNombreUsuario(s.getIdUsuario());
                            String[] np = nombre.trim().split(" ");
                            String av = np.length >= 2 ?
                                String.valueOf(np[0].charAt(0)) + String.valueOf(np[1].charAt(0)) :
                                nombre.substring(0, Math.min(2, nombre.length())).toUpperCase();
                            String estClase = "be-pendiente";
                            if (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) estClase = "be-aprobada";
                            else if (s.getEstado() != null && s.getEstado().startsWith("Rechazada")) estClase = "be-rechazada";
                            boolean esPendiente = "Pendiente".equals(s.getEstado());
                        %>
                        <tr>
                            <td><div class="user-cell"><div class="user-avatar"><%=av%></div><span class="user-name"><%=nombre%></span></div></td>
                            <td><span class="badge-tipo bt-cambioturno"><%=s.getTurnoInicial() != null ? s.getTurnoInicial() : "—"%></span></td>
                            <td><span class="badge-tipo bt-cambioturno"><%=s.getTurnoNuevo() != null ? s.getTurnoNuevo() : "—"%></span></td>
                            <td><%=s.getFechaInicio()%></td>
                            <td style="max-width:180px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"><%=s.getJustificacion() != null ? s.getJustificacion() : ""%></td>
                            <td><span class="badge-estado <%=estClase%>"><%=s.getEstado()%></span></td>
                            <td>
                                <div class="action-btns">
                                    <button class="btn-ver" onclick="verDetalle('<%=nombre%>','Cambio Turno','<%=s.getTurnoInicial()%> a <%=s.getTurnoNuevo()%>','<%=s.getFechaInicio()%>','<%=s.getJustificacion() != null ? s.getJustificacion().replace("'","\\'") : ""%>')">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                                    </button>
                                    <% if (esPendiente) { %>
                                    <button class="btn-aprobar" onclick="abrirModalAprobar(<%=s.getIdSolicitud()%>,'<%=nombre%>','Cambio de Turno','<%=s.getTurnoInicial()%> a <%=s.getTurnoNuevo()%>')">
                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>
                                        Aprobar
                                    </button>
                                    <button class="btn-rechazar" onclick="abrirModalRechazar(<%=s.getIdSolicitud()%>,'<%=nombre%>','Cambio de Turno')">
                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                                        Rechazar
                                    </button>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                    <div class="table-footer"><div class="table-info">Mostrando <%=cambios.size()%> solicitudes de cambio de turno</div></div>
                </div>
            </div>

            <!-- TAB LICENCIAS Y VACACIONES -->
            <div class="section <%="licencias".equals(tab)?"active":""%>" id="sec-licencias">
                <div class="s-card">
                    <div class="s-card-header">
                        <div class="s-card-title">Solicitudes de Licencias y Vacaciones</div>
                        <div style="display:flex;gap:10px;flex-wrap:wrap;">
                            <div class="search-box">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                                <input type="text" id="buscarLicencia" placeholder="Buscar empleado...">
                            </div>
                            <select class="filter-select" id="filtroTipo">
                                <option value="">Todos los tipos</option>
                                <option>Vacaciones</option>
                                <option>Permiso Personal</option>
                                <option>IGSS</option>
                                <option>Licencia Cumpleanos</option>
                                <option>Suspension Laboral</option>
                                <option>Otros</option>
                            </select>
                            <select class="filter-select" id="filtroEstadoLic">
                                <option value="">Todos los estados</option>
                                <option>Pendiente</option>
                                <option>Aprobada</option>
                                <option>Rechazada</option>
                            </select>
                        </div>
                    </div>
                    <table class="data-table">
                        <thead>
                            <tr><th>Empleado</th><th>Tipo</th><th>Fecha Inicio</th><th>Fecha Fin</th><th>Motivo</th><th>Estado</th><th>Acciones</th></tr>
                        </thead>
                        <tbody id="tbodyLicencias">
                        <% if (licencias.isEmpty()) { %>
                        <tr><td colspan="7" style="text-align:center;color:rgba(255,255,255,0.3);padding:24px;">No hay solicitudes de licencias o vacaciones.</td></tr>
                        <% } %>
                        <% for (Solicitud s : licencias) {
                            String nombre = dao.obtenerNombreUsuario(s.getIdUsuario());
                            String[] np = nombre.trim().split(" ");
                            String av = np.length >= 2 ?
                                String.valueOf(np[0].charAt(0)) + String.valueOf(np[1].charAt(0)) :
                                nombre.substring(0, Math.min(2, nombre.length())).toUpperCase();
                            String estClase = "be-pendiente";
                            if (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) estClase = "be-aprobada";
                            else if (s.getEstado() != null && s.getEstado().startsWith("Rechazada")) estClase = "be-rechazada";
                            boolean esPendiente = "Pendiente".equals(s.getEstado());
                            String tipoClass = "bt-vacaciones";
                            if ("IGSS".equals(s.getTipo())) tipoClass = "bt-igss";
                            else if ("Licencia Cumpleanos".equals(s.getTipo())) tipoClass = "bt-cumple";
                            else if ("Permiso Personal".equals(s.getTipo())) tipoClass = "bt-cambioturno";
                        %>
                        <tr>
                            <td><div class="user-cell"><div class="user-avatar"><%=av%></div><span class="user-name"><%=nombre%></span></div></td>
                            <td><span class="badge-tipo <%=tipoClass%>"><%=s.getTipo()%></span></td>
                            <td><%=s.getFechaInicio()%></td>
                            <td><%=s.getFechaFin()%></td>
                            <td style="max-width:160px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;"><%=s.getMotivo() != null ? s.getMotivo() : ""%></td>
                            <td><span class="badge-estado <%=estClase%>"><%=s.getEstado()%></span></td>
                            <td>
                                <div class="action-btns">
                                    <button class="btn-ver" onclick="verDetalle('<%=nombre%>','<%=s.getTipo()%>','<%=s.getFechaInicio()%> al <%=s.getFechaFin()%>','<%=s.getFechaInicio()%>','<%=s.getMotivo() != null ? s.getMotivo().replace("'","\\'") : ""%>')">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                                    </button>
                                    <% if (esPendiente) { %>
                                    <button class="btn-aprobar" onclick="abrirModalAprobar(<%=s.getIdSolicitud()%>,'<%=nombre%>','<%=s.getTipo()%>','<%=s.getFechaInicio()%> al <%=s.getFechaFin()%>')">
                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 6 9 17 4 12"/></svg>
                                        Aprobar
                                    </button>
                                    <button class="btn-rechazar" onclick="abrirModalRechazar(<%=s.getIdSolicitud()%>,'<%=nombre%>','<%=s.getTipo()%>')">
                                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                                        Rechazar
                                    </button>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                    <div class="table-footer"><div class="table-info">Mostrando <%=licencias.size()%> solicitudes</div></div>
                </div>
            </div>

        </div>
    </div>
</div>

<!-- Modal Aprobar -->
<div class="modal-overlay" id="modalAprobar" style="display:none;">
    <div class="modal">
        <div class="modal-header">
            <div class="modal-icon mi-aprobar"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg></div>
            <div>
                <div class="modal-title">Aprobar Solicitud</div>
                <div class="modal-subtitle" id="modalAprobarSubtitle">Confirma la aprobacion</div>
            </div>
        </div>
        <div class="modal-info" id="modalAprobarInfo"></div>
        <form id="formAprobar" action="/Proyecto_Progra/SolicitudServlet" method="POST">
            <input type="hidden" name="action" value="aprobar">
            <input type="hidden" name="idSolicitud" id="aprobarIdSolicitud" value="">
            <div class="form-group">
                <label class="form-label">Comentario (opcional)</label>
                <textarea class="form-textarea" name="comentario" id="comentarioAprobar" placeholder="Agrega un comentario..."></textarea>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModales()">Cancelar</button>
                <button type="submit" class="btn-modal-aprobar">Confirmar Aprobacion</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Rechazar -->
<div class="modal-overlay" id="modalRechazar" style="display:none;">
    <div class="modal">
        <div class="modal-header">
            <div class="modal-icon mi-rechazar"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg></div>
            <div>
                <div class="modal-title">Rechazar Solicitud</div>
                <div class="modal-subtitle" id="modalRechazarSubtitle">El empleado sera notificado</div>
            </div>
        </div>
        <div class="modal-info" id="modalRechazarInfo"></div>
        <form id="formRechazar" action="/Proyecto_Progra/SolicitudServlet" method="POST">
            <input type="hidden" name="action" value="rechazar">
            <input type="hidden" name="idSolicitud" id="rechazarIdSolicitud" value="">
            <div class="form-group">
                <label class="form-label">Motivo del rechazo <span style="color:#f87171">*</span></label>
                <textarea class="form-textarea" name="comentario" id="motivoRechazo" placeholder="Explica el motivo del rechazo..."></textarea>
                <span style="font-size:0.72rem;color:#f87171;min-height:14px;" id="errMotivo"></span>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModales()">Cancelar</button>
                <button type="button" class="btn-modal-rechazar" onclick="submitRechazar()">Confirmar Rechazo</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Ver Detalle -->
<div class="modal-overlay" id="modalDetalle" style="display:none;">
    <div class="modal">
        <div class="modal-header">
            <div class="modal-icon" style="background:rgba(81,57,196,0.18);color:#998cf0;">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
            </div>
            <div>
                <div class="modal-title">Detalle de Solicitud</div>
                <div class="modal-subtitle">Informacion completa</div>
            </div>
        </div>
        <div class="modal-info" id="modalDetalleInfo"></div>
        <div class="modal-actions">
            <button class="btn-modal-cancel" onclick="cerrarModales()">Cerrar</button>
        </div>
    </div>
</div>

<div id="toastContainer"></div>
<script src="/Proyecto_Progra/js/main.js"></script>
<script>
function cambiarTab(tab) {
    document.querySelectorAll('.tab-btn').forEach(function(b){ b.classList.remove('active'); });
    document.querySelectorAll('.section').forEach(function(s){ s.classList.remove('active'); });
    document.getElementById('tab-' + tab).classList.add('active');
    document.getElementById('sec-' + tab).classList.add('active');
}

function abrirModalAprobar(id, empleado, tipo, detalle) {
    document.getElementById('aprobarIdSolicitud').value = id;
    document.getElementById('modalAprobarSubtitle').textContent = tipo + ' — ' + empleado;
    document.getElementById('modalAprobarInfo').innerHTML =
        '<div style="padding:10px 14px;background:rgba(5,150,105,0.08);border-radius:8px;font-size:0.82rem;color:rgba(255,255,255,0.6);">' + detalle + '</div>';
    document.getElementById('comentarioAprobar').value = '';
    document.getElementById('modalAprobar').style.display = 'flex';
}

function abrirModalRechazar(id, empleado, tipo) {
    document.getElementById('rechazarIdSolicitud').value = id;
    document.getElementById('modalRechazarSubtitle').textContent = tipo + ' — ' + empleado;
    document.getElementById('motivoRechazo').value = '';
    document.getElementById('errMotivo').textContent = '';
    document.getElementById('modalRechazar').style.display = 'flex';
}

function cerrarModales() {
    document.getElementById('modalAprobar').style.display  = 'none';
    document.getElementById('modalRechazar').style.display = 'none';
    document.getElementById('modalDetalle').style.display  = 'none';
}

function submitRechazar() {
    var motivo = document.getElementById('motivoRechazo').value.trim();
    if (!motivo) { document.getElementById('errMotivo').textContent = 'El motivo es obligatorio.'; return; }
    document.getElementById('formRechazar').submit();
}

function verDetalle(empleado, tipo, detalle, fecha, motivo) {
    document.getElementById('modalDetalleInfo').innerHTML =
        '<div style="display:flex;flex-direction:column;gap:8px;font-size:0.84rem;">' +
        '<div style="display:flex;justify-content:space-between;padding:8px 12px;background:rgba(255,255,255,0.03);border-radius:8px;"><span style="color:rgba(255,255,255,0.4);">Empleado</span><span style="color:#fff;font-weight:600;">' + empleado + '</span></div>' +
        '<div style="display:flex;justify-content:space-between;padding:8px 12px;background:rgba(255,255,255,0.03);border-radius:8px;"><span style="color:rgba(255,255,255,0.4);">Tipo</span><span style="color:#998cf0;font-weight:600;">' + tipo + '</span></div>' +
        '<div style="display:flex;justify-content:space-between;padding:8px 12px;background:rgba(255,255,255,0.03);border-radius:8px;"><span style="color:rgba(255,255,255,0.4);">Periodo</span><span style="color:#9ce9fb;">' + detalle + '</span></div>' +
        '<div style="display:flex;justify-content:space-between;padding:8px 12px;background:rgba(255,255,255,0.03);border-radius:8px;"><span style="color:rgba(255,255,255,0.4);">Motivo</span><span style="color:rgba(255,255,255,0.7);">' + motivo + '</span></div>' +
        '</div>';
    document.getElementById('modalDetalle').style.display = 'flex';
}

document.getElementById('buscarCambio').addEventListener('input', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyCambio tr').forEach(function(r){ r.style.display = r.textContent.toLowerCase().includes(val)?'':'none'; });
});
document.getElementById('filtroCambio').addEventListener('change', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyCambio tr').forEach(function(r){ r.style.display = (!val||r.textContent.toLowerCase().includes(val))?'':'none'; });
});
document.getElementById('buscarLicencia').addEventListener('input', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyLicencias tr').forEach(function(r){ r.style.display = r.textContent.toLowerCase().includes(val)?'':'none'; });
});
document.getElementById('filtroTipo').addEventListener('change', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyLicencias tr').forEach(function(r){ r.style.display = (!val||r.textContent.toLowerCase().includes(val))?'':'none'; });
});
document.getElementById('filtroEstadoLic').addEventListener('change', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyLicencias tr').forEach(function(r){ r.style.display = (!val||r.textContent.toLowerCase().includes(val))?'':'none'; });
});

document.addEventListener('DOMContentLoaded', function() {
    var el = document.getElementById('topbarDate');
    if (el) el.textContent = new Date().toLocaleDateString('es-GT', {weekday:'long',year:'numeric',month:'long',day:'numeric'});
    var btn = document.getElementById('sidebarToggle');
    var sb  = document.getElementById('sidebar');
    if (btn && sb) btn.addEventListener('click', function(){ sb.classList.toggle('collapsed'); });
});
</script>
</body>
</html>