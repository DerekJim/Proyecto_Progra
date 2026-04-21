<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, dao.TurnoDAO, model.Usuario"%>
<%
    if (session.getAttribute("rol") == null) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }
    String rol         = (String) session.getAttribute("rol");
    String loginNombre = (String) session.getAttribute("nombre");
    String loginUser   = (String) session.getAttribute("usuario");

    if (!"Empleado".equals(rol) && !"AdminArea".equals(rol)) {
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

    TurnoDAO dao            = new TurnoDAO();
    List<Usuario> empleados = dao.listarEmpleadosActivos();
    List<String[]> vigentes = dao.listarVigentes();
    List<String[]> historial= dao.listarHistorial();
    int totalActivos        = dao.contarEmpleadosActivos();

    // ── CORRECCIÓN: turnos dinámicos desde BD ──
    List<String[]> turnos   = dao.listarTodosParaCombo();

    String msg = request.getParameter("msg");
    if (msg == null) msg = "";
    String sec = request.getParameter("sec");
    if (sec == null) sec = "asignar";

    // Íconos y colores por posición (se reutilizan cíclicamente si hay más de 4 turnos)
    String[] iconos  = {"&#127774;", "&#127751;", "&#9728;",  "&#127762;"};
    String[] clases  = {"bt-matutino","bt-vespertino","bt-diurno","bt-mixto"};
    String[] siClase = {"si-orange",  "si-blue",     "si-green", "si-purple"};
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nexora Tech S.A. &#8211; Asignacion de Turnos</title>
    <link rel="stylesheet" href="/Proyecto_Progra/css/global.css">
    <link rel="stylesheet" href="/Proyecto_Progra/css/turnos.css">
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
                <span class="nav-icon">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <circle cx="12" cy="12" r="10"/>
                        <polyline points="12 6 12 12 16 14"/>
                    </svg>
                </span>
                <span class="nav-label">Marcaje</span>
            </a>
            <div class="nav-section-label">Gestion</div>
            <a class="nav-item <%="asignar".equals(sec)?"active":""%>" data-section="asignar" href="#" onclick="mostrarSeccion('asignar');return false;">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg></span>
                <span class="nav-label">Asignar Turno</span>
            </a>
            <a class="nav-item <%="historial".equals(sec)?"active":""%>" data-section="historial" href="#" onclick="mostrarSeccion('historial');return false;">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
                <span class="nav-label">Historial</span>
            </a>
            <div class="nav-section-label">Solicitudes</div>
            <a class="nav-item" href="/Proyecto_Progra/views/solicitudes.jsp">
                <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg></span>
                <span class="nav-label">Solicitudes</span>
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
                <div class="topbar-title" id="topbarTitle"><%="historial".equals(sec)?"Historial de Asignaciones":"Asignar Turno"%></div>
                <div class="topbar-breadcrumb">Inicio / <span id="breadcrumbSub"><%="historial".equals(sec)?"Historial":"Asignacion de Turnos"%></span></div>
            </div>
            <div class="topbar-right">
                <div class="topbar-date" id="topbarDate"></div>
                <div class="topbar-btn" onclick="window.location.href='/Proyecto_Progra/LoginServlet?action=logout'" title="Cerrar sesion">
                    <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                </div>
            </div>
        </div>

        <div class="content-area">

            <!-- SECCION ASIGNAR -->
            <div class="section <%="asignar".equals(sec)?"active":""%>" id="sec-asignar">

                <% if ("exito".equals(msg)) { %>
                <div style="padding:12px 16px;background:rgba(5,150,105,0.10);border:1px solid rgba(5,150,105,0.25);border-radius:10px;color:#34d399;margin-bottom:16px;">
                    &#10003; Turno asignado correctamente.
                </div>
                <% } else if (msg.startsWith("error")) { %>
                <div style="padding:12px 16px;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.2);border-radius:10px;color:#f87171;margin-bottom:16px;">
                    &#9888; Error al guardar la asignacion. Verifica los campos.
                </div>
                <% } %>

                <!-- Stats: primer card fijo (total activos) + uno por cada turno dinámico -->
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon si-purple">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                        </div>
                        <div><div class="stat-value"><%=totalActivos%></div><div class="stat-label">Empleados Activos</div></div>
                    </div>
                    <%
                    // ── Un stat-card por cada turno en BD ──
                    for (int ti = 0; ti < turnos.size(); ti++) {
                        String[] t  = turnos.get(ti);
                        String tNombre = t[0];
                        String tHoras  = t[1] + " – " + t[2];
                        int    tCount  = dao.contarPorTurno(tNombre);
                        String tSiCls  = siClase[ti % siClase.length];
                    %>
                    <div class="stat-card">
                        <div class="stat-icon <%=tSiCls%>">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                        </div>
                        <div>
                            <div class="stat-value"><%=tCount%></div>
                            <div class="stat-label"><%=tNombre%> <span style="font-size:0.65rem;opacity:0.6;">(<%=tHoras%>)</span></div>
                        </div>
                    </div>
                    <% } %>
                </div>

                <div class="turnos-grid">
                    <div class="t-card">
                        <div class="t-card-header"><div class="t-card-title">Nueva Asignacion de Turno</div></div>
                        <div class="t-card-body">
                            <form id="formTurno" action="/Proyecto_Progra/TurnoServlet" method="POST" novalidate>
                                <input type="hidden" name="action" value="asignar">
                                <input type="hidden" name="turnoSeleccionado" id="turnoSeleccionado">
                                <div class="form-grid-2">
                                    <div class="form-group full">
                                        <label class="form-label">Empleado <span style="color:#f87171">*</span></label>
                                        <select name="idEmpleado" id="f-empleado" class="form-select">
                                            <option value="">Seleccionar empleado</option>
                                            <% for (Usuario u : empleados) { %>
                                            <option value="<%=u.getIdUsuario()%>"><%=u.getNombre()%> — <%=u.getArea()%></option>
                                            <% } %>
                                        </select>
                                        <span class="form-field-error" id="err-empleado"></span>
                                    </div>

                                    <div class="form-group full">
                                        <label class="form-label">Turno <span style="color:#f87171">*</span> &nbsp;<span style="color:rgba(156,233,251,0.4);font-size:0.65rem;">(RN02: Max 8 horas)</span></label>

                                        <!-- ── CORRECCIÓN: botones generados dinámicamente desde BD ── -->
                                        <div class="turno-selector" id="turnoSelector">
                                        <%
                                        for (int ti = 0; ti < turnos.size(); ti++) {
                                            String[] t     = turnos.get(ti);
                                            String tNombre = t[0];
                                            String tHoraI  = t[1];
                                            String tHoraF  = t[2];
                                            String tIcono  = iconos[ti % iconos.length];
                                            String tClase  = clases[ti % clases.length];
                                        %>
                                        <div class="turno-option"
                                             id="opt-<%=tNombre.toLowerCase().replace(" ","-")%>"
                                             data-turno="<%=tNombre%>"
                                             data-horario="<%=tHoraI%> – <%=tHoraF%>"
                                             onclick="seleccionarTurno('<%=tNombre%>', '<%=tClase%>', this)">
                                            <div class="turno-icon <%=tClase%>"><%=tIcono%></div>
                                            <span class="turno-name"><%=tNombre%></span>
                                            <span class="turno-hours"><%=tHoraI%> &#8211; <%=tHoraF%></span>
                                        </div>
                                        <% } %>
                                        </div>
                                        <span class="form-field-error" id="err-turno"></span>
                                    </div>

                                    <div class="form-group">
                                        <label class="form-label">Fecha Inicio <span style="color:#f87171">*</span></label>
                                        <input type="date" name="fechaInicio" id="f-fechaInicio" class="form-input">
                                        <span class="form-field-error" id="err-fechaInicio"></span>
                                    </div>
                                    <div class="form-group">
                                        <label class="form-label">Fecha Fin <span style="color:#f87171">*</span></label>
                                        <input type="date" name="fechaFin" id="f-fechaFin" class="form-input">
                                        <span class="form-field-error" id="err-fechaFin"></span>
                                    </div>
                                    <div class="alerta-rn02">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="flex-shrink:0;margin-top:1px"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
                                        <span><strong>RN02:</strong> Cada turno tiene una duracion maxima de 8 horas.</span>
                                    </div>
                                    <div class="form-actions-row">
                                        <button type="button" class="btn-cancel" onclick="limpiarFormulario()">Limpiar</button>
                                        <button type="submit" class="btn-submit">Guardar Asignacion</button>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>

                    <div style="display:flex;flex-direction:column;gap:16px;">
                        <!-- Resumen dinámico -->
                        <div class="t-card" id="resumenTurno" style="display:none;">
                            <div class="t-card-header"><div class="t-card-title">Resumen</div></div>
                            <div class="t-card-body" style="display:flex;flex-direction:column;gap:10px;">
                                <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 14px;background:rgba(255,255,255,0.03);border-radius:10px;border:1px solid rgba(255,255,255,0.06);">
                                    <span style="font-size:0.78rem;color:rgba(255,255,255,0.4);">Empleado</span>
                                    <span style="font-size:0.82rem;font-weight:600;color:#fff;" id="resEmpleado">—</span>
                                </div>
                                <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 14px;background:rgba(255,255,255,0.03);border-radius:10px;border:1px solid rgba(255,255,255,0.06);">
                                    <span style="font-size:0.78rem;color:rgba(255,255,255,0.4);">Turno</span>
                                    <span id="resTurno">—</span>
                                </div>
                                <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 14px;background:rgba(255,255,255,0.03);border-radius:10px;border:1px solid rgba(255,255,255,0.06);">
                                    <span style="font-size:0.78rem;color:rgba(255,255,255,0.4);">Horario</span>
                                    <span style="font-size:0.78rem;font-weight:600;color:#9ce9fb;" id="resHorario">—</span>
                                </div>
                                <div style="display:flex;justify-content:space-between;align-items:center;padding:10px 14px;background:rgba(255,255,255,0.03);border-radius:10px;border:1px solid rgba(255,255,255,0.06);">
                                    <span style="font-size:0.78rem;color:rgba(255,255,255,0.4);">Periodo</span>
                                    <span style="font-size:0.78rem;font-weight:600;color:#9ce9fb;" id="resPeriodo">—</span>
                                </div>
                            </div>
                        </div>

                        <!-- Asignaciones vigentes -->
                        <div class="t-card">
                            <div class="t-card-header"><div class="t-card-title">Asignaciones Vigentes</div></div>
                            <div style="display:flex;flex-direction:column;gap:6px;padding:14px;">
                                <% if (vigentes.isEmpty()) { %>
                                <div style="text-align:center;color:rgba(255,255,255,0.3);padding:16px;font-size:0.85rem;">No hay asignaciones vigentes.</div>
                                <% } %>
                                <% for (String[] v : vigentes) {
                                    String nombre = v[0]; String turnoN = v[2];
                                    String fIni   = v[3]; String fFin   = v[4];
                                    String[] np = nombre.trim().split(" ");
                                    String av = np.length >= 2 ?
                                        String.valueOf(np[0].charAt(0)) + String.valueOf(np[1].charAt(0)) :
                                        nombre.substring(0,Math.min(2,nombre.length())).toUpperCase();
                                    // Buscar ícono y clase del turno en la lista dinámica
                                    String bc = "bt-diurno"; String em = "&#9728;";
                                    for (int ti = 0; ti < turnos.size(); ti++) {
                                        if (turnos.get(ti)[0].equals(turnoN)) {
                                            bc = clases[ti % clases.length];
                                            em = iconos[ti % iconos.length];
                                            break;
                                        }
                                    }
                                %>
                                <div style="display:flex;align-items:center;gap:10px;padding:10px 12px;background:rgba(255,255,255,0.02);border:1px solid rgba(255,255,255,0.05);border-radius:10px;">
                                    <div class="user-avatar"><%=av%></div>
                                    <div style="flex:1;">
                                        <div style="font-size:0.82rem;font-weight:600;color:#fff;"><%=nombre%></div>
                                        <div style="font-size:0.7rem;color:rgba(255,255,255,0.3);"><%=fIni%> &#8211; <%=fFin%></div>
                                    </div>
                                    <span class="badge-turno <%=bc%>"><%=em%> <%=turnoN%></span>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- SECCION HISTORIAL -->
            <div class="section <%="historial".equals(sec)?"active":""%>" id="sec-historial">
                <div class="t-card">
                    <div class="t-card-header">
                        <div class="t-card-title">Historial de Asignaciones</div>
                        <div style="display:flex;gap:10px;flex-wrap:wrap;">
                            <div class="search-box">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                                <input type="text" id="buscarHistorial" placeholder="Buscar empleado...">
                            </div>
                            <!-- ── Filtro de turnos dinámico ── -->
                            <select class="filter-select" id="filtroTurno">
                                <option value="">Todos los turnos</option>
                                <% for (String[] t : turnos) { %>
                                <option value="<%=t[0]%>"><%=t[0]%></option>
                                <% } %>
                            </select>
                        </div>
                    </div>
                    <table class="data-table">
                        <thead>
                            <tr><th>Empleado</th><th>Turno</th><th>Fecha Inicio</th><th>Fecha Fin</th><th>Asignado por</th><th>Estado</th></tr>
                        </thead>
                        <tbody id="tbodyHistorial">
                        <% for (String[] h : historial) {
                            String nombre  = h[0]; String turnoN = h[1];
                            String fIni    = h[2]; String fFin   = h[3];
                            String asigPor = h[5] != null ? h[5] : "—";
                            // Ícono y clase dinámica
                            String bc = "bt-diurno"; String em = "&#9728;";
                            for (int ti = 0; ti < turnos.size(); ti++) {
                                if (turnos.get(ti)[0].equals(turnoN)) {
                                    bc = clases[ti % clases.length];
                                    em = iconos[ti % iconos.length];
                                    break;
                                }
                            }
                            boolean vigente = fFin != null && fFin.compareTo(
                                new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date())) >= 0;
                            String[] np = nombre.trim().split(" ");
                            String av = np.length >= 2 ?
                                String.valueOf(np[0].charAt(0)) + String.valueOf(np[1].charAt(0)) :
                                nombre.substring(0,Math.min(2,nombre.length())).toUpperCase();
                        %>
                        <tr>
                            <td><div class="user-cell"><div class="user-avatar"><%=av%></div><span class="user-name"><%=nombre%></span></div></td>
                            <td><span class="badge-turno <%=bc%>"><%=em%> <%=turnoN%></span></td>
                            <td><%=fIni%></td><td><%=fFin%></td><td><%=asigPor%></td>
                            <td><% if (vigente) { %><span class="badge-estado be-activo">Activo</span><% } else { %><span class="badge-estado be-inactivo">Vencido</span><% } %></td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                    <div class="table-footer"><div class="table-info">Mostrando <%=historial.size()%> asignaciones</div></div>
                </div>
            </div>

        </div>
    </div>
</div>

<div id="toastContainer"></div>
<script src="/Proyecto_Progra/js/main.js"></script>
<script>
// Mapa de turnos generado desde servidor para uso en JS
var turnosData = {
    <%
    for (int ti = 0; ti < turnos.size(); ti++) {
        String[] t = turnos.get(ti);
    %>
    "<%=t[0]%>": { horario: "<%=t[1]%> – <%=t[2]%>", clase: "<%=clases[ti % clases.length]%>", icono: "<%=iconos[ti % iconos.length]%>" }<%=ti < turnos.size()-1 ? "," : ""%>
    <% } %>
};

function mostrarSeccion(sec) {
    var labels = { asignar:'Asignar Turno', historial:'Historial de Asignaciones' };
    document.querySelectorAll('.section').forEach(function(s){ s.classList.remove('active'); });
    var el = document.getElementById('sec-' + sec);
    if (el) el.classList.add('active');
    document.querySelectorAll('.nav-item[data-section]').forEach(function(item){
        item.classList.toggle('active', item.getAttribute('data-section') === sec);
    });
    document.getElementById('topbarTitle').textContent   = labels[sec] || sec;
    document.getElementById('breadcrumbSub').textContent = labels[sec] || sec;
}

function seleccionarTurno(nombre, clase, el) {
    document.querySelectorAll('.turno-option').forEach(function(o){ o.classList.remove('selected'); });
    el.classList.add('selected');
    document.getElementById('turnoSeleccionado').value = nombre;
    actualizarResumen();
}

function actualizarResumen() {
    var resumen  = document.getElementById('resumenTurno');
    var empleado = document.getElementById('f-empleado');
    var turno    = document.getElementById('turnoSeleccionado').value;
    var fInicio  = document.getElementById('f-fechaInicio').value;
    var fFin     = document.getElementById('f-fechaFin').value;
    if (!turno && !empleado.value) return;
    resumen.style.display = 'block';
    var empText = empleado.options[empleado.selectedIndex].text;
    document.getElementById('resEmpleado').textContent = empleado.value ? empText.split(' —')[0] : '—';
    if (turno && turnosData[turno]) {
        var td = turnosData[turno];
        document.getElementById('resTurno').innerHTML =
            '<span class="badge-turno ' + td.clase + '">' + td.icono + ' ' + turno + '</span>';
        document.getElementById('resHorario').textContent = td.horario;
    } else {
        document.getElementById('resTurno').innerHTML = '—';
        document.getElementById('resHorario').textContent = '—';
    }
    if (fInicio && fFin) {
        document.getElementById('resPeriodo').textContent = fInicio + ' al ' + fFin;
    }
}

function limpiarFormulario() {
    document.getElementById('formTurno').reset();
    document.querySelectorAll('.turno-option').forEach(function(o){ o.classList.remove('selected'); });
    document.getElementById('turnoSeleccionado').value = '';
    document.getElementById('resumenTurno').style.display = 'none';
}

document.getElementById('f-empleado').addEventListener('change', actualizarResumen);
document.getElementById('f-fechaInicio').addEventListener('change', actualizarResumen);
document.getElementById('f-fechaFin').addEventListener('change', actualizarResumen);

document.getElementById('formTurno').addEventListener('submit', function(e) {
    var valido   = true;
    var empleado = document.getElementById('f-empleado').value;
    var turno    = document.getElementById('turnoSeleccionado').value;
    var fInicio  = document.getElementById('f-fechaInicio').value;
    var fFin     = document.getElementById('f-fechaFin').value;
    ['err-empleado','err-turno','err-fechaInicio','err-fechaFin'].forEach(function(id){
        document.getElementById(id).textContent = '';
    });
    if (!empleado) { document.getElementById('err-empleado').textContent = 'Selecciona un empleado.';      valido = false; }
    if (!turno)    { document.getElementById('err-turno').textContent    = 'Selecciona un turno.';         valido = false; }
    if (!fInicio)  { document.getElementById('err-fechaInicio').textContent = 'Ingresa la fecha de inicio.'; valido = false; }
    if (!fFin)     { document.getElementById('err-fechaFin').textContent    = 'Ingresa la fecha de fin.';    valido = false; }
    if (fInicio && fFin && fFin < fInicio) {
        document.getElementById('err-fechaFin').textContent = 'La fecha fin debe ser mayor a la fecha inicio.';
        valido = false;
    }
    if (!valido) e.preventDefault();
});

document.getElementById('buscarHistorial').addEventListener('input', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyHistorial tr').forEach(function(row){
        row.style.display = row.textContent.toLowerCase().includes(val) ? '' : 'none';
    });
});
document.getElementById('filtroTurno').addEventListener('change', function(){
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyHistorial tr').forEach(function(row){
        row.style.display = (!val || row.textContent.toLowerCase().includes(val)) ? '' : 'none';
    });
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