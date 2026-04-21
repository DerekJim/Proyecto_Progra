<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, dao.SolicitudDAO, model.Solicitud"%>
<%@ page import="dao.SolicitudDAO, dao.TurnoDAO, model.Solicitud"%>
<%@ page import="java.util.List"%>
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

    int    idUsuario   = (int)    session.getAttribute("id_usuario");
    String loginNombre = (String) session.getAttribute("nombre");
    String loginRol    = (String) session.getAttribute("rol");

    String iniciales = "EM";
    if (loginNombre != null && loginNombre.trim().length() >= 2) {
        String[] p = loginNombre.trim().split(" ");
        iniciales = p.length >= 2 ?
            String.valueOf(p[0].charAt(0)) + String.valueOf(p[1].charAt(0)) :
            loginNombre.substring(0, 2).toUpperCase();
    }

    SolicitudDAO dao      = new SolicitudDAO();
    String turnoActual    = dao.obtenerTurnoActual(idUsuario);
    TurnoDAO turnoDAO = new TurnoDAO();
    java.util.List<String[]> listaTurnos = turnoDAO.listarTodosParaCombo();
    List<Solicitud> lista = dao.listarPorEmpleado(idUsuario);

    List<Solicitud> gestiones = new java.util.ArrayList<Solicitud>();
    List<Solicitud> cambios   = new java.util.ArrayList<Solicitud>();
    for (Solicitud s : lista) {
        if ("Cambio Turno".equals(s.getTipo())) cambios.add(s);
        else gestiones.add(s);
    }

    String msg = request.getParameter("msg");
    if (msg == null) msg = "";
    String sec = request.getParameter("sec");
    if (sec == null) sec = "gestiones";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nexora Tech S.A. &#8211; Mis Gestiones</title>
    <link rel="stylesheet" href="/Proyecto_Progra/css/global.css">
    <link rel="stylesheet" href="/Proyecto_Progra/css/marcaje.css">
    <link rel="stylesheet" href="/Proyecto_Progra/css/gestion_empleado.css">
    <link href="https://fonts.googleapis.com/css2?family=Orbitron:wght@400;600;700;800;900&family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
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
                <div class="profile-name"><%=loginNombre != null ? loginNombre : "Empleado"%></div>
                <div class="profile-role">
                    <svg width="7" height="7" viewBox="0 0 8 8" fill="currentColor"><circle cx="4" cy="4" r="4"/></svg>
                    <%=loginRol%>
                </div>
            </div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-section-label">Mi Turno</div>
            <a class="nav-item" href="<%=request.getContextPath()%>/views/marcaje.jsp">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
                <span class="nav-label">Marcaje</span>
            </a>
            <div class="nav-section-label">Gestiones</div>
            <a class="nav-item <%="gestiones".equals(sec) ? "active" : ""%>" data-section="gestiones" href="#" onclick="mostrarSeccion('gestiones');return false;">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg></span>
                <span class="nav-label">Mis Solicitudes</span>
            </a>
            <a class="nav-item <%="cambioturno".equals(sec) ? "active" : ""%>" data-section="cambioturno" href="#" onclick="mostrarSeccion('cambioturno');return false;">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/></svg></span>
                <span class="nav-label">Cambio de Turno</span>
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
                <div class="topbar-title" id="topbarTitle"><%="cambioturno".equals(sec) ? "Cambio de Turno" : "Mis Solicitudes"%></div>
                <div class="topbar-breadcrumb">Inicio / <span id="breadcrumbSub"><%="cambioturno".equals(sec) ? "Cambio de Turno" : "Gestiones del Empleado"%></span></div>
            </div>
            <div class="topbar-right">
                <div class="topbar-date" id="topbarDate"></div>
                <div class="topbar-btn" onclick="window.location.href='/Proyecto_Progra/LoginServlet?action=logout'" title="Cerrar sesion">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                </div>
            </div>
        </div>

        <div class="content-area">

            <!-- SECCION: MIS SOLICITUDES -->
            <div class="section <%="gestiones".equals(sec) ? "active" : ""%>" id="sec-gestiones">

                <% if ("exitoGestion".equals(msg)) { %>
                <div class="msg-exito visible">&#10003; Gestion creada con exito.</div>
                <% } else if ("cancelada".equals(msg)) { %>
                <div class="msg-exito visible">&#10003; Solicitud cancelada correctamente.</div>
                <% } else if ("errorGestion".equals(msg)) { %>
                <div class="msg-error visible">&#9888; Error al crear la solicitud.</div>
                <% } %>

                <div class="form-card">
                    <div class="form-card-title">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                        Nueva Solicitud
                    </div>
                    <form action="/Proyecto_Progra/SolicitudServlet" method="POST" id="formGestion">
                        <input type="hidden" name="action"     value="agregarGestion">
                        <input type="hidden" name="tipo"       id="tipoGestionSeleccionado" value="">
                        <input type="hidden" name="motivo"     id="motivoFinal" value="">
                        <input type="hidden" name="fechaInicio" id="fechaInicioFinal" value="">
                        <input type="hidden" name="fechaFin"   id="fechaFinFinal" value="">
                        <div class="form-grid">

                            <!-- TIPO -->
                            <div class="form-group full">
                                <label class="form-label">Tipo de Gestion <span class="required">*</span></label>
                                <div class="tipo-grid">
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'Vacaciones')">🏖️ Vacaciones</div>
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'Permiso Personal')">📋 Permiso Personal</div>
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'IGSS')">🏥 Citas al IGSS</div>
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'Licencia Cumpleanos')">🎂 Licencia Cumpleanos</div>
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'Suspension Laboral')">⚠️ Suspension Laboral</div>
                                    <div class="tipo-chip" onclick="seleccionarTipo(this,'Otros')">📝 Otros</div>
                                </div>
                                <span class="field-error" id="errTipo"></span>
                            </div>

                            <!-- MOTIVO PREDEFINIDO -->
                            <div class="form-group full" id="grupoMotivoPredefinido" style="display:none;">
                                <label class="form-label">Motivo <span class="required">*</span></label>
                                <select class="form-select" id="motivoPredefinido" onchange="onMotivoChange()">
                                    <option value="">Seleccionar motivo...</option>
                                </select>
                                <span class="field-error" id="errMotivo"></span>
                            </div>

                            <!-- LICENCIA CUMPLEANOS AUTO -->
                            <div class="form-group full" id="grupoCumple" style="display:none;">
                                <div style="padding:12px 16px;background:rgba(167,139,250,0.08);border:1px solid rgba(167,139,250,0.2);border-radius:10px;color:#a78bfa;font-size:0.85rem;">
                                    🎂 La licencia por cumpleanos se registrara automaticamente.
                                </div>
                            </div>

                            <!-- TEXTO LIBRE (Otros o cuando elige Otro) -->
                            <div class="form-group full" id="grupoMotivoTexto" style="display:none;">
                                <label class="form-label" id="lblMotivoTexto">Describe el motivo <span class="required">*</span></label>
                                <textarea class="form-textarea" id="gMotivo" placeholder="Describe el motivo de tu solicitud..."></textarea>
                                <span class="field-error" id="errMotivoTexto"></span>
                            </div>

                            <!-- FECHA UNICA (Permiso Personal, IGSS, Licencia Cumpleanos) -->
                            <div class="form-group full" id="grupoFechaUnica" style="display:none;">
                                <label class="form-label" id="lblFechaUnica">Fecha <span class="required">*</span></label>
                                <div class="date-wrap">
                                    <input type="date" class="form-input" id="gFechaUnica">
                                    <span class="cal-icon"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                                </div>
                                <span class="field-error" id="errFechaUnica"></span>
                            </div>

                            <!-- FECHAS RANGO (Vacaciones, Suspension, Otros) -->
                            <div class="form-group" id="grupoFechaInicio" style="display:none;">
                                <label class="form-label" id="lblFechaInicio">Fecha Inicio <span class="required">*</span></label>
                                <div class="date-wrap">
                                    <input type="date" class="form-input" id="gFechaInicio">
                                    <span class="cal-icon"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                                </div>
                                <span class="field-error" id="errFechaInicio"></span>
                            </div>
                            <div class="form-group" id="grupoFechaFin" style="display:none;">
                                <label class="form-label" id="lblFechaFin">Fecha Fin <span class="required">*</span></label>
                                <div class="date-wrap">
                                    <input type="date" class="form-input" id="gFechaFin">
                                    <span class="cal-icon"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                                </div>
                                <span class="field-error" id="errFechaFin"></span>
                            </div>

                            <div class="form-actions">
                                <button type="button" class="btn-cancel" onclick="limpiarGestion()">Limpiar</button>
                                <button type="button" class="btn-submit" onclick="submitGestion()">Guardar Solicitud</button>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- Historial -->
                <div class="form-card">
                    <div class="form-card-title">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                        Mis Solicitudes Enviadas
                    </div>
                    <div class="historial-solicitudes">
                        <% if (gestiones.isEmpty()) { %>
                        <div style="text-align:center;color:#a78bfa;padding:20px;font-size:0.9rem;">No tienes solicitudes enviadas aun.</div>
                        <% } %>
                        <% for (Solicitud s : gestiones) {
                            String estClase = "est-pendiente";
                            if ("Aprobada Area".equals(s.getEstado()) || "Aprobada RRHH".equals(s.getEstado())) estClase = "est-aprobada";
                            else if ("Rechazada Area".equals(s.getEstado()) || "Rechazada RRHH".equals(s.getEstado())) estClase = "est-rechazada";
                            boolean esPendiente = "Pendiente".equals(s.getEstado());
                        %>
                        <div class="solicitud-item" style="flex-direction:column;align-items:flex-start;gap:8px;">
                            <div style="display:flex;justify-content:space-between;align-items:center;width:100%;">
                                <div>
                                    <div class="sol-tipo"><%=s.getTipo()%></div>
                                    <div class="sol-fecha"><%=s.getFechaInicio()%> al <%=s.getFechaFin()%> &nbsp;·&nbsp; <%=s.getMotivo()%></div>
                                </div>
                                <div style="display:flex;align-items:center;gap:10px;">
                                    <span class="sol-estado <%=estClase%>"><%=s.getEstado()%></span>
                                    <% if (esPendiente) { %>
                                    <form action="/Proyecto_Progra/SolicitudServlet" method="POST" style="margin:0">
                                        <input type="hidden" name="action" value="cancelar">
                                        <input type="hidden" name="idSolicitud" value="<%=s.getIdSolicitud()%>">
                                        <input type="hidden" name="sec" value="gestiones">
                                        <button type="button" class="btn-cancelar-sol" onclick="abrirModalCancelar(this.closest('form'))">
                                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                                            Cancelar
                                        </button>
                                    </form>
                                    <% } %>
                                </div>
                            </div>
                            <% if (!esPendiente && s.getComentario() != null && !s.getComentario().trim().isEmpty()) { %>
                            <div style="width:100%;padding:8px 12px;border-radius:8px;font-size:0.8rem;line-height:1.6;
                                background:<%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "rgba(5,150,105,0.08)" : "rgba(239,68,68,0.08)" %>;
                                border-left:3px solid <%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "rgba(52,211,153,0.4)" : "rgba(248,113,113,0.4)" %>;
                                color:<%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "#34d399" : "#f87171" %>;">
                                <strong><%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "Comentario del administrador:" : "Motivo del rechazo:" %></strong><br>
                                <%=s.getComentario()%>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- SECCION: CAMBIO DE TURNO -->
            <div class="section <%="cambioturno".equals(sec) ? "active" : ""%>" id="sec-cambioturno">

                <% if ("exitoCambio".equals(msg)) { %>
                <div class="msg-exito visible">&#10003; Cambio de turno solicitado con exito.</div>
                <% } else if ("mismoTurno".equals(msg)) { %>
                <div class="msg-error visible">&#9888; Ya tienes ese turno. Selecciona uno diferente.</div>
                <% } else if ("cancelada".equals(msg)) { %>
                <div class="msg-exito visible">&#10003; Solicitud cancelada correctamente.</div>
                <% } else if ("errorCambio".equals(msg)) { %>
                <div class="msg-error visible">&#9888; Error al crear la solicitud.</div>
                <% } %>

                <div class="form-card">
                    <div class="form-card-title">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="17 1 21 5 17 9"/><path d="M3 11V9a4 4 0 0 1 4-4h14"/><polyline points="7 23 3 19 7 15"/><path d="M21 13v2a4 4 0 0 1-4 4H3"/></svg>
                        Solicitar Cambio de Turno
                    </div>
                    <form action="/Proyecto_Progra/SolicitudServlet" method="POST" id="formCambio">
                        <input type="hidden" name="action" value="agregarCambioTurno">
                        <div class="form-grid">
                            <div class="form-group">
                                <label class="form-label">Fecha de Solicitud <span class="required">*</span></label>
                                <div class="date-wrap">
                                    <input type="date" class="form-input" name="fechaSolicitud" id="ctFechaInicial">
                                    <span class="cal-icon"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                                </div>
                                <span class="field-error" id="errCtFechaInicial"></span>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Turno Actual</label>
                                <input type="hidden" name="turnoInicial" value="<%=turnoActual%>">
                                <div class="turno-readonly">
                                    <span class="dot"></span>
                                    <span><%=turnoActual%></span>
                                    <span class="lock"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg></span>
                                </div>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Fecha Nueva <span class="required">*</span></label>
                                <div class="date-wrap">
                                    <input type="date" class="form-input" name="fechaNueva" id="ctFechaNueva">
                                    <span class="cal-icon"><svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                                </div>
                                <span class="field-error" id="errCtFechaNueva"></span>
                            </div>
                            <div class="form-group">
                                <label class="form-label">Turno Nuevo <span class="required">*</span></label>
                                
                                <select class="form-select" name="turnoNuevo" id="ctTurnoNuevo" onchange="validarTurnosDiferentes()">
                                <option value="">Seleccionar turno</option>
                                <% for (String[] t : listaTurnos) { %>
                                <option value="<%=t[0]%>" <%=t[0].equals(turnoActual) ? "disabled" : ""%>>
                                <%=t[0]%> (<%=t[1]%> - <%=t[2]%>)
                                </option>
                                <% } %>
                                </select>
                                
                                
                                
                                
                                <span class="field-error" id="errCtTurnoNuevo"></span>
                            </div>
                            <div class="form-group full">
                                <label class="form-label">Justificacion <span class="required">*</span></label>
                                <textarea class="form-textarea" name="justificacion" id="ctJustificacion" placeholder="Explica el motivo del cambio de turno..."></textarea>
                                <span class="field-error" id="errCtJustificacion"></span>
                            </div>
                            <div class="form-actions">
                                <button type="button" class="btn-cancel" onclick="limpiarCambio()">Limpiar</button>
                                <button type="button" class="btn-submit" onclick="submitCambio()">Guardar Solicitud</button>
                            </div>
                        </div>
                    </form>
                </div>

                <div class="form-card">
                    <div class="form-card-title">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                        Mis Solicitudes de Cambio
                    </div>
                    <div class="historial-solicitudes">
                        <% if (cambios.isEmpty()) { %>
                        <div style="text-align:center;color:#a78bfa;padding:20px;font-size:0.9rem;">No tienes solicitudes de cambio aun.</div>
                        <% } %>
                        <% for (Solicitud s : cambios) {
                            String estClase = "est-pendiente";
                            if ("Aprobada Area".equals(s.getEstado())) estClase = "est-aprobada";
                            else if ("Rechazada Area".equals(s.getEstado())) estClase = "est-rechazada";
                            boolean esPendiente = "Pendiente".equals(s.getEstado());
                        %>
                        <div class="solicitud-item" style="flex-direction:column;align-items:flex-start;gap:8px;">
                            <div style="display:flex;justify-content:space-between;align-items:center;width:100%;">
                                <div>
                                    <div class="sol-tipo">Cambio de Turno</div>
                                    <div class="sol-fecha">
                                        <%=s.getFechaInicio()%> &nbsp;·&nbsp;
                                        <%=s.getTurnoInicial() != null ? s.getTurnoInicial() : ""%>
                                        <%=s.getTurnoNuevo() != null ? " → " + s.getTurnoNuevo() : ""%>
                                        &nbsp;·&nbsp; <%=s.getJustificacion() != null ? s.getJustificacion() : ""%>
                                    </div>
                                </div>
                                <div style="display:flex;align-items:center;gap:10px;">
                                    <span class="sol-estado <%=estClase%>"><%=s.getEstado()%></span>
                                    <% if (esPendiente) { %>
                                    <form action="/Proyecto_Progra/SolicitudServlet" method="POST" style="margin:0">
                                        <input type="hidden" name="action" value="cancelar">
                                        <input type="hidden" name="idSolicitud" value="<%=s.getIdSolicitud()%>">
                                        <input type="hidden" name="sec" value="cambioturno">
                                        <button type="button" class="btn-cancelar-sol" onclick="abrirModalCancelar(this.closest('form'))">
                                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                                            Cancelar
                                        </button>
                                    </form>
                                    <% } %>
                                </div>
                            </div>
                            <% if (!esPendiente && s.getComentario() != null && !s.getComentario().trim().isEmpty()) { %>
                            <div style="width:100%;padding:8px 12px;border-radius:8px;font-size:0.8rem;line-height:1.6;
                                background:<%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "rgba(5,150,105,0.08)" : "rgba(239,68,68,0.08)" %>;
                                border-left:3px solid <%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "rgba(52,211,153,0.4)" : "rgba(248,113,113,0.4)" %>;
                                color:<%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "#34d399" : "#f87171" %>;">
                                <strong><%= (s.getEstado() != null && s.getEstado().startsWith("Aprobada")) ? "Comentario del administrador:" : "Motivo del rechazo:" %></strong><br>
                                <%=s.getComentario()%>
                            </div>
                            <% } %>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal cancelar -->
<div class="modal-overlay-cancel" id="modalCancelar">
    <div class="modal-cancel">
        <div class="modal-cancel-title">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
            Cancelar Solicitud
        </div>
        <div class="modal-cancel-sub">¿Estas seguro que deseas cancelar esta solicitud?</div>
        <div class="modal-cancel-actions">
            <button class="btn-no" onclick="cerrarModalCancelar()">No, mantener</button>
            <button class="btn-si-cancelar" onclick="confirmarCancelar()">Si, cancelar</button>
        </div>
    </div>
</div>

<div id="toastContainer" style="position:fixed;bottom:24px;right:24px;display:flex;flex-direction:column;gap:8px;z-index:9999;align-items:flex-end;"></div>
<script src="/Proyecto_Progra/js/main.js"></script>
<script>
var formParaCancelar = null;

/* Tipos con fecha unica vs rango */
var tiposFechaUnica = ['Permiso Personal','IGSS','Licencia Cumpleanos'];
var tiposFechaRango = ['Vacaciones','Suspension Laboral','Otros'];

/* Etiquetas de fecha por tipo */
var etiquetasFecha = {
    'Permiso Personal':   { unica: 'Fecha del Permiso' },
    'IGSS':               { unica: 'Fecha de la Cita' },
    'Licencia Cumpleanos':{ unica: 'Fecha del Cumpleanos' },
    'Vacaciones':         { inicio: 'Fecha Inicio de Vacaciones', fin: 'Fecha Fin de Vacaciones' },
    'Suspension Laboral': { inicio: 'Fecha Inicio',               fin: 'Fecha Fin' },
    'Otros':              { inicio: 'Fecha Inicio',               fin: 'Fecha Fin' }
};

var motivosPorTipo = {
    'Vacaciones': ['Vacaciones anuales','Vacaciones adelantadas','Vacaciones por acumulacion de anos','Vacaciones por maternidad/paternidad','Vacaciones compensatorias por horas extra','Otro'],
    'Permiso Personal': ['Cita medica personal','Tramite personal (banco, gobierno, etc.)','Emergencia familiar','Duelo por fallecimiento de familiar','Mudanza','Otro'],
    'IGSS': ['Cita de control medico','Incapacidad IGSS','Examen medico','Consulta de especialista','Otro'],
    'Suspension Laboral': ['Suspension disciplinaria','Suspension por incapacidad medica','Suspension por acuerdo mutuo','Otro']
};

function seleccionarTipo(chip, tipo) {
    document.querySelectorAll('.tipo-chip').forEach(function(c){ c.classList.remove('selected'); });
    chip.classList.add('selected');
    document.getElementById('tipoGestionSeleccionado').value = tipo;
    document.getElementById('errTipo').textContent = '';

    /* Reset todo */
    document.getElementById('motivoPredefinido').innerHTML = '<option value="">Seleccionar motivo...</option>';
    document.getElementById('motivoFinal').value   = '';
    document.getElementById('gMotivo').value       = '';
    document.getElementById('gFechaUnica').value   = '';
    document.getElementById('gFechaInicio').value  = '';
    document.getElementById('gFechaFin').value     = '';
    document.getElementById('fechaInicioFinal').value = '';
    document.getElementById('fechaFinFinal').value    = '';
    document.getElementById('grupoMotivoPredefinido').style.display = 'none';
    document.getElementById('grupoMotivoTexto').style.display       = 'none';
    document.getElementById('grupoCumple').style.display            = 'none';
    document.getElementById('grupoFechaUnica').style.display        = 'none';
    document.getElementById('grupoFechaInicio').style.display       = 'none';
    document.getElementById('grupoFechaFin').style.display          = 'none';
    ['errMotivo','errMotivoTexto','errFechaUnica','errFechaInicio','errFechaFin'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });

    /* Motivo */
    if (tipo === 'Licencia Cumpleanos') {
        document.getElementById('grupoCumple').style.display = 'block';
        document.getElementById('motivoFinal').value = 'Licencia por cumpleanos';
    } else if (tipo === 'Otros') {
        document.getElementById('grupoMotivoTexto').style.display = 'block';
        document.getElementById('lblMotivoTexto').innerHTML = 'Motivo <span class="required">*</span>';
    } else {
        var motivos = motivosPorTipo[tipo] || [];
        var sel = document.getElementById('motivoPredefinido');
        motivos.forEach(function(m){
            var opt = document.createElement('option');
            opt.value = m; opt.textContent = m;
            sel.appendChild(opt);
        });
        document.getElementById('grupoMotivoPredefinido').style.display = 'block';
    }

    /* Fechas */
    var etiq = etiquetasFecha[tipo] || {};
    if (tiposFechaUnica.indexOf(tipo) !== -1) {
        document.getElementById('lblFechaUnica').innerHTML = (etiq.unica || 'Fecha') + ' <span class="required">*</span>';
        document.getElementById('grupoFechaUnica').style.display = 'block';
    } else {
        document.getElementById('lblFechaInicio').innerHTML = (etiq.inicio || 'Fecha Inicio') + ' <span class="required">*</span>';
        document.getElementById('lblFechaFin').innerHTML    = (etiq.fin    || 'Fecha Fin')    + ' <span class="required">*</span>';
        document.getElementById('grupoFechaInicio').style.display = 'block';
        document.getElementById('grupoFechaFin').style.display    = 'block';
    }
}

function onMotivoChange() {
    var sel = document.getElementById('motivoPredefinido').value;
    document.getElementById('errMotivo').textContent     = '';
    document.getElementById('errMotivoTexto').textContent = '';
    if (sel === 'Otro') {
        document.getElementById('grupoMotivoTexto').style.display = 'block';
        document.getElementById('lblMotivoTexto').innerHTML = 'Especifica el motivo <span class="required">*</span>';
        document.getElementById('gMotivo').value      = '';
        document.getElementById('motivoFinal').value  = '';
    } else {
        document.getElementById('grupoMotivoTexto').style.display = 'none';
        document.getElementById('gMotivo').value      = '';
        document.getElementById('motivoFinal').value  = sel;
    }
}

function submitGestion() {
    var tipo   = document.getElementById('tipoGestionSeleccionado').value;
    var valido = true;

    ['errTipo','errMotivo','errMotivoTexto','errFechaUnica','errFechaInicio','errFechaFin'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });

    if (!tipo) { document.getElementById('errTipo').textContent = 'Selecciona un tipo.'; valido = false; }

    if (tipo) {
        /* Validar motivo */
        if (tipo === 'Licencia Cumpleanos') {
            /* auto */
        } else if (tipo === 'Otros') {
            var txt = document.getElementById('gMotivo').value.trim();
            if (!txt) { document.getElementById('errMotivoTexto').textContent = 'Ingresa el motivo.'; valido = false; }
            else document.getElementById('motivoFinal').value = txt;
        } else {
            var selVal = document.getElementById('motivoPredefinido').value;
            if (!selVal) { document.getElementById('errMotivo').textContent = 'Selecciona un motivo.'; valido = false; }
            else if (selVal === 'Otro') {
                var txt2 = document.getElementById('gMotivo').value.trim();
                if (!txt2) { document.getElementById('errMotivoTexto').textContent = 'Especifica el motivo.'; valido = false; }
                else document.getElementById('motivoFinal').value = txt2;
            } else {
                document.getElementById('motivoFinal').value = selVal;
            }
        }

        /* Validar fechas */
        if (tiposFechaUnica.indexOf(tipo) !== -1) {
            var fu = document.getElementById('gFechaUnica').value;
            if (!fu) { document.getElementById('errFechaUnica').textContent = 'Ingresa la fecha.'; valido = false; }
            else {
                document.getElementById('fechaInicioFinal').value = fu;
                document.getElementById('fechaFinFinal').value    = fu;
            }
        } else {
            var fi = document.getElementById('gFechaInicio').value;
            var ff = document.getElementById('gFechaFin').value;
            if (!fi) { document.getElementById('errFechaInicio').textContent = 'Ingresa la fecha inicio.'; valido = false; }
            if (!ff) { document.getElementById('errFechaFin').textContent    = 'Ingresa la fecha fin.'; valido = false; }
            if (fi && ff && ff < fi) { document.getElementById('errFechaFin').textContent = 'La fecha fin debe ser mayor a la fecha inicio.'; valido = false; }
            if (fi && ff && ff >= fi) {
                document.getElementById('fechaInicioFinal').value = fi;
                document.getElementById('fechaFinFinal').value    = ff;
            }
        }
    }

    if (!valido) return;
    document.getElementById('formGestion').submit();
}

function limpiarGestion() {
    document.querySelectorAll('.tipo-chip').forEach(function(c){ c.classList.remove('selected'); });
    document.getElementById('tipoGestionSeleccionado').value  = '';
    document.getElementById('motivoFinal').value              = '';
    document.getElementById('fechaInicioFinal').value         = '';
    document.getElementById('fechaFinFinal').value            = '';
    document.getElementById('gMotivo').value                  = '';
    document.getElementById('gFechaUnica').value              = '';
    document.getElementById('gFechaInicio').value             = '';
    document.getElementById('gFechaFin').value                = '';
    document.getElementById('motivoPredefinido').innerHTML    = '<option value="">Seleccionar motivo...</option>';
    ['grupoMotivoPredefinido','grupoMotivoTexto','grupoCumple','grupoFechaUnica','grupoFechaInicio','grupoFechaFin'].forEach(function(id){
        document.getElementById(id).style.display = 'none';
    });
    ['errTipo','errMotivo','errMotivoTexto','errFechaUnica','errFechaInicio','errFechaFin'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });
}

function validarTurnosDiferentes() {
    var turnoActual = '<%=turnoActual%>';
    var tn = document.getElementById('ctTurnoNuevo').value;
    document.getElementById('errCtTurnoNuevo').textContent =
        (tn && tn === turnoActual) ? 'Ya tienes el turno ' + tn + '.' : '';
}

function submitCambio() {
    var fi  = document.getElementById('ctFechaInicial').value;
    var fn  = document.getElementById('ctFechaNueva').value;
    var tn  = document.getElementById('ctTurnoNuevo').value;
    var jus = document.getElementById('ctJustificacion').value.trim();
    var turnoActual = '<%=turnoActual%>';
    var valido = true;
    ['errCtFechaInicial','errCtFechaNueva','errCtTurnoNuevo','errCtJustificacion'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });
    if (!fi)  { document.getElementById('errCtFechaInicial').textContent = 'Ingresa la fecha.'; valido = false; }
    if (!fn)  { document.getElementById('errCtFechaNueva').textContent   = 'Ingresa la fecha nueva.'; valido = false; }
    if (!tn)  { document.getElementById('errCtTurnoNuevo').textContent   = 'Selecciona el turno nuevo.'; valido = false; }
    if (tn && tn === turnoActual) { document.getElementById('errCtTurnoNuevo').textContent = 'Ya tienes el turno ' + tn + '.'; valido = false; }
    if (!jus) { document.getElementById('errCtJustificacion').textContent = 'Ingresa la justificacion.'; valido = false; }
    if (!valido) return;
    document.getElementById('formCambio').submit();
}

function limpiarCambio() {
    ['ctFechaInicial','ctFechaNueva','ctJustificacion'].forEach(function(id){ document.getElementById(id).value = ''; });
    document.getElementById('ctTurnoNuevo').value = '';
    ['errCtFechaInicial','errCtFechaNueva','errCtTurnoNuevo','errCtJustificacion'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });
}

function mostrarSeccion(sec) {
    var titulos = { gestiones:'Mis Solicitudes', cambioturno:'Cambio de Turno' };
    document.querySelectorAll('.section').forEach(function(s){ s.classList.remove('active'); });
    var el = document.getElementById('sec-' + sec);
    if (el) el.classList.add('active');
    document.querySelectorAll('.nav-item[data-section]').forEach(function(item){
        item.classList.toggle('active', item.getAttribute('data-section') === sec);
    });
    document.getElementById('topbarTitle').textContent   = titulos[sec] || sec;
    document.getElementById('breadcrumbSub').textContent = titulos[sec] || sec;
}

function abrirModalCancelar(form) {
    formParaCancelar = form;
    document.getElementById('modalCancelar').classList.add('visible');
}

function cerrarModalCancelar() {
    document.getElementById('modalCancelar').classList.remove('visible');
    formParaCancelar = null;
}

function confirmarCancelar() {
    if (formParaCancelar) formParaCancelar.submit();
    cerrarModalCancelar();
}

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