<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List,java.util.ArrayList,dao.UsuarioDAO,model.Usuario,model.Bitacora,dao.DepartamentoDAO"%>
<%
    if (session.getAttribute("rol") == null) {
        response.sendRedirect(request.getContextPath() + "/views/login.html");
        return;
    }
    String loginNombre = (String) session.getAttribute("nombre");
    String loginRol    = (String) session.getAttribute("rol");
    String iniciales   = "AR";
    if (loginNombre != null && loginNombre.trim().length() >= 2) {
        String[] p = loginNombre.trim().split(" ");
        iniciales = p.length >= 2 ?
            String.valueOf(p[0].charAt(0)) + String.valueOf(p[1].charAt(0)) :
            loginNombre.substring(0,2).toUpperCase();
    }

    UsuarioDAO dao          = new UsuarioDAO();
    DepartamentoDAO depDAO  = new DepartamentoDAO();
    List<String> departamentos = depDAO.listarActivos();
    List<Usuario>  lista    = dao.listarTodos();
    List<Bitacora> bitacora = dao.listarBitacora();

    int activos = 0, inactivos = 0;
    for (int i = 0; i < lista.size(); i++) {
        if ("Activo".equals(lista.get(i).getEstado())) activos++;
        else inactivos++;
    }
    String msg = request.getParameter("msg");
    if (msg == null) msg = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nexora Tech - Usuarios</title>
    <link rel="stylesheet" href="/Proyecto_Progra/css/global.css">
    <link rel="stylesheet" href="/Proyecto_Progra/css/usuarios.css">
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
                <svg width="8" height="8" viewBox="0 0 8 8" fill="currentColor"><circle cx="4" cy="4" r="4"/></svg>
                <%=loginRol%>
            </div>
        </div>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-section-label">Principal</div>
        <a class="nav-item active" data-section="empleados" href="#">
            <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg></span>
            <span class="nav-label">Empleados</span>
        </a>
        <a class="nav-item" data-section="agregar" href="#">
            <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><line x1="19" y1="8" x2="19" y2="14"/><line x1="22" y1="11" x2="16" y2="11"/></svg></span>
            <span class="nav-label">Agregar Empleado</span>
        </a>
        <div class="nav-section-label">Gestion</div>
        <a class="nav-item" data-section="roles" href="#">
            <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg></span>
            <span class="nav-label">Roles</span>
        </a>
        <a class="nav-item" data-section="bitacora" href="#">
            <span class="nav-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg></span>
            <span class="nav-label">Bitacora</span>
        </a>
    </nav>
    <div class="sidebar-toggle" id="sidebarToggle">
        <span class="toggle-icon"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="15 18 9 12 15 6"/></svg></span>
        <span class="toggle-label">Colapsar</span>
    </div>
</aside>

<div class="main-content" id="mainContent">
    <div class="topbar">
        <div class="topbar-left">
            <div class="topbar-title" id="topbarTitle">Empleados</div>
            <div class="topbar-breadcrumb">Inicio / <span id="breadcrumbSub">Empleados</span></div>
        </div>
        <div class="topbar-right">
            <div class="topbar-date" id="topbarDate"></div>
            <div class="topbar-btn" onclick="window.location.href='/Proyecto_Progra/LoginServlet?action=logout'">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
            </div>
        </div>
    </div>

    <div class="content-area">

        <!-- SECCIÓN EMPLEADOS -->
        <div class="section active" id="sec-empleados">
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon si-purple"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg></div>
                    <div class="stat-info"><div class="stat-value"><%=lista.size()%></div><div class="stat-label">Total Empleados</div></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon si-green"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="22 4 12 14.01 9 11.01"/></svg></div>
                    <div class="stat-info"><div class="stat-value"><%=activos%></div><div class="stat-label">Activos</div></div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon si-orange"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/></svg></div>
                    <div class="stat-info"><div class="stat-value"><%=inactivos%></div><div class="stat-label">Inactivos</div></div>
                </div>
            </div>

            <% if ("exito".equals(msg)) { %><div style="padding:12px 16px;background:rgba(5,150,105,0.1);border:1px solid rgba(5,150,105,0.25);border-radius:10px;color:#34d399;margin-bottom:16px;">Empleado registrado correctamente.</div>
            <% } else if ("editado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(99,102,241,0.1);border:1px solid rgba(99,102,241,0.25);border-radius:10px;color:#818cf8;margin-bottom:16px;">Empleado actualizado correctamente.</div>
            <% } else if ("eliminado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.2);border-radius:10px;color:#f87171;margin-bottom:16px;">Empleado eliminado correctamente.</div>
            <% } else if ("inactivado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(81,57,196,0.1);border:1px solid rgba(81,57,196,0.25);border-radius:10px;color:#998cf0;margin-bottom:16px;">Empleado inactivado correctamente.</div>
            <% } else if ("reactivado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(5,150,105,0.1);border:1px solid rgba(5,150,105,0.25);border-radius:10px;color:#34d399;margin-bottom:16px;">Empleado reactivado correctamente.</div>
            <% } else if ("rolActualizado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(5,150,105,0.1);border:1px solid rgba(5,150,105,0.25);border-radius:10px;color:#34d399;margin-bottom:16px;">Rol actualizado correctamente.</div>
            <% } else if ("duplicado".equals(msg)) { %><div style="padding:12px 16px;background:rgba(245,158,11,0.08);border:1px solid rgba(245,158,11,0.2);border-radius:10px;color:#fbbf24;margin-bottom:16px;">El usuario ya existe. Elige otro.</div>
            <% } else if ("error".equals(msg)) { %><div style="padding:12px 16px;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.2);border-radius:10px;color:#f87171;margin-bottom:16px;">Error al procesar. Intenta de nuevo.</div>
            <% } %>

            <div class="table-card">
                <div class="table-header">
                    <div><div class="table-title">Lista de Empleados</div></div>
                    <div class="table-actions">
                        <div class="search-box">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                            <input type="text" id="buscarEmpleado" placeholder="Buscar empleado...">
                        </div>
                        <select class="filter-select" id="filtroEstado">
                            <option value="">Todos</option>
                            <option value="Activo">Activo</option>
                            <option value="Inactivo">Inactivo</option>
                        </select>
                        <button class="btn-add" onclick="mostrarSeccion('agregar')">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
                            Nuevo Empleado
                        </button>
                    </div>
                </div>
                <table class="data-table">
                    <thead>
                        <tr><th>Empleado</th><th>DPI</th><th>Area</th><th>Rol</th><th>Estado</th><th>Acciones</th></tr>
                    </thead>
                    <tbody id="tbodyEmpleados">
                    <% for (int i = 0; i < lista.size(); i++) {
                        Usuario u = lista.get(i);
                        String av = "??";
                        String[] pn = u.getNombre().trim().split(" ");
                        if (pn.length >= 2) av = String.valueOf(pn[0].charAt(0)) + String.valueOf(pn[1].charAt(0));
                        else if (u.getNombre().length() >= 2) av = u.getNombre().substring(0,2).toUpperCase();
                        String rc = "badge-empleado";
                        if ("AdminRRHH".equals(u.getNombreRol()))      rc = "badge-rrhh";
                        else if ("AdminArea".equals(u.getNombreRol())) rc = "badge-area";
                        String ec = "Activo".equals(u.getEstado()) ? "badge-activo" : "badge-inactivo";
                        String correoSafe = u.getCorreo() != null ? u.getCorreo().replace("'", "\\'") : "";
                        String areaSafe   = u.getArea()   != null ? u.getArea().replace("'", "\\'")   : "";
                    %>
                    <tr>
                        <td>
                            <div class="user-cell">
                                <div class="user-avatar"><%=av%></div>
                                <div>
                                    <div class="user-name"><%=u.getNombre()%></div>
                                    <div class="user-dpi"><%=u.getUsuario()%></div>
                                </div>
                            </div>
                        </td>
                        <td><%=u.getNoDpi()%></td>
                        <td><%=u.getArea()%></td>
                        <td><span class="badge-rol <%=rc%>"><%=u.getNombreRol()%></span></td>
                        <td><span class="badge-status <%=ec%>"><%=u.getEstado()%></span></td>
                        <td>
                            <div class="action-btns">
                                <% if ("AdminRRHH".equals(loginRol)) { %>
                                <button class="btn-icon"
                                        onclick="abrirModalEditar(<%=u.getIdUsuario()%>,'<%=u.getNombre().replace("'","\\'")%>','<%=u.getNoDpi()%>','<%=u.getUsuario().replace("'","\\'")%>','<%=areaSafe%>','<%=correoSafe%>','<%=u.getEstado()%>','<%=u.getNombreRol()%>')"
                                        title="Editar"
                                        style="background:rgba(99,102,241,0.15);color:#818cf8;">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                </button>
                                <% if ("Activo".equals(u.getEstado())) { %>
                                <button class="btn-icon btn-icon-delete"
                                        onclick="abrirModalInactivar(<%=u.getIdUsuario()%>,'<%=u.getNombre().replace("'","\\'")%>')"
                                        title="Inactivar">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                                </button>
                                <% } else { %>
                                <button class="btn-icon"
                                        onclick="abrirModalReactivar(<%=u.getIdUsuario()%>,'<%=u.getNombre().replace("'","\\'")%>')"
                                        title="Reactivar"
                                        style="background:rgba(5,150,105,0.15);color:#34d399;">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="20 12 20 22 4 22 4 12"/><path d="M12 2v8M8 6l4-4 4 4"/></svg>
                                </button>
                                <% } %>
                                <button class="btn-icon"
                                        onclick="abrirModalEliminar(<%=u.getIdUsuario()%>,'<%=u.getNombre().replace("'","\\'")%>')"
                                        title="Eliminar"
                                        style="background:rgba(239,68,68,0.12);color:#f87171;">
                                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/><path d="M10 11v6M14 11v6"/><path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"/></svg>
                                </button>
                                <% } %>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
                <div class="table-footer">
                    <div class="table-info">Mostrando <%=lista.size()%> empleados</div>
                </div>
            </div>
        </div>

        <!-- SECCIÓN AGREGAR -->
        <div class="section" id="sec-agregar">
            <div class="section-header">
                <div><div class="section-title">Agregar Empleado</div><div class="section-subtitle">Completa todos los campos requeridos</div></div>
            </div>
            <div class="table-card" style="padding:24px;">
                <form id="formAgregar" action="/Proyecto_Progra/EmpleadoServlet" method="POST" novalidate>
                    <input type="hidden" name="action" value="agregar">
                    <div class="form-grid">
                        <div class="form-group">
                            <label class="form-label">Nombre Completo <span class="required">*</span></label>
                            <input type="text" name="nombre" id="f-nombre" class="form-input" placeholder="Ej: Juan Martinez">
                            <span class="form-field-error" id="err-nombre"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">No. DPI <span class="required">*</span></label>
                            <input type="text" name="dpi" id="f-dpi" class="form-input" placeholder="13 digitos" maxlength="13">
                            <span class="form-field-error" id="err-dpi"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Usuario <span class="required">*</span></label>
                            <input type="text" name="usuario" id="f-usuario" class="form-input" placeholder="Ej: juan.martinez">
                            <span class="form-field-error" id="err-usuario"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Contrasena <span class="required">*</span></label>
                            <input type="password" name="contrasena" id="f-contrasena" class="form-input" placeholder="Minimo 4 caracteres">
                            <span class="form-field-error" id="err-contrasena"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Correo</label>
                            <input type="email" name="correo" id="f-correo" class="form-input" placeholder="correo@empresa.com">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Area <span class="required">*</span></label>
                            <select name="area" id="f-area" class="form-select">
                                <option value="">Seleccionar area</option>
                                <% for (String dep : departamentos) { %>
                                <option value="<%=dep%>"><%=dep%></option>
                                <% } %>
                            </select>
                            <span class="form-field-error" id="err-area"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Rol <span class="required">*</span></label>
                            <select name="rol" id="f-rol" class="form-select">
                                <option value="">Seleccionar rol</option>
                                <option value="1">AdminRRHH</option>
                                <option value="2">AdminArea</option>
                                <option value="3">Empleado</option>
                            </select>
                            <span class="form-field-error" id="err-rol"></span>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Estado</label>
                            <select name="estado" class="form-select">
                                <option value="Activo">Activo</option>
                                <option value="Inactivo">Inactivo</option>
                            </select>
                        </div>
                        <div class="form-actions">
                            <button type="button" class="btn-cancel" onclick="mostrarSeccion('empleados')">Cancelar</button>
                            <button type="submit" class="btn-submit">Guardar Empleado</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- SECCIÓN ROLES -->
        <div class="section" id="sec-roles">
            <div class="section-header">
                <div><div class="section-title">Gestion de Roles</div><div class="section-subtitle">Modifica el rol de cada empleado</div></div>
            </div>
            <div class="table-card">
                <div class="table-header"><div class="table-title">Empleados y Roles</div></div>
                <table class="data-table">
                    <thead><tr><th>Empleado</th><th>Usuario</th><th>Area</th><th>Rol Actual</th><th>Cambiar Rol</th></tr></thead>
                    <tbody>
                    <% for (int i = 0; i < lista.size(); i++) {
                        Usuario u = lista.get(i);
                        String rc2 = "badge-empleado";
                        if ("AdminRRHH".equals(u.getNombreRol()))      rc2 = "badge-rrhh";
                        else if ("AdminArea".equals(u.getNombreRol())) rc2 = "badge-area";
                    %>
                    <tr>
                        <td>
                            <div class="user-cell">
                                <div class="user-avatar"><%=u.getNombre().substring(0,1)%></div>
                                <div class="user-name"><%=u.getNombre()%></div>
                            </div>
                        </td>
                        <td><%=u.getUsuario()%></td>
                        <td><%=u.getArea()%></td>
                        <td><span class="badge-rol <%=rc2%>"><%=u.getNombreRol()%></span></td>
                        <td>
                            <% if ("AdminRRHH".equals(loginRol)) { %>
                            <form action="/Proyecto_Progra/EmpleadoServlet" method="POST" style="display:flex;gap:8px;align-items:center;">
                                <input type="hidden" name="action" value="actualizarRol">
                                <input type="hidden" name="idUsuario" value="<%=u.getIdUsuario()%>">
                                <select name="idRol" class="filter-select">
                                    <option value="1" <%=u.getIdRol()==1?"selected":""%>>AdminRRHH</option>
                                    <option value="2" <%=u.getIdRol()==2?"selected":""%>>AdminArea</option>
                                    <option value="3" <%=u.getIdRol()==3?"selected":""%>>Empleado</option>
                                </select>
                                <button type="submit" class="btn-submit" style="padding:7px 14px;font-size:0.78rem;">Actualizar</button>
                            </form>
                            <% } else { %>
                            <span style="color:#64748b;font-size:0.8rem;">Sin permisos</span>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- SECCIÓN BITACORA -->
        <div class="section" id="sec-bitacora">
            <div class="section-header">
                <div><div class="section-title">Bitacora</div><div class="section-subtitle">Registro de operaciones</div></div>
            </div>
            <div class="table-card">
                <div class="table-header"><div class="table-title">Registro de Actividad</div></div>
                <table class="data-table">
                    <thead><tr><th>Usuario</th><th>Fecha y Hora</th><th>Operacion</th><th>Detalle</th></tr></thead>
                    <tbody>
                    <% for (int i = 0; i < bitacora.size(); i++) { Bitacora b = bitacora.get(i); %>
                    <tr>
                        <td><%=b.getLogin()%></td>
                        <td><%=b.getFechaHora()%></td>
                        <td><span class="badge-rol badge-area"><%=b.getTipoOperacion()%></span></td>
                        <td><%=b.getDescripcion()%></td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </div>

    </div>
</div>
</div>

<!-- MODAL EDITAR -->
<div class="modal-overlay" id="modalEditar" style="display:none;">
    <div class="modal" style="max-width:560px;width:95%;">
        <div class="modal-title">Editar Empleado</div>
        <div class="modal-subtitle">Modifica los datos del empleado.</div>
        <form action="/Proyecto_Progra/EmpleadoServlet" method="POST">
            <input type="hidden" name="action"    value="editar">
            <input type="hidden" name="idUsuario" id="editIdUsuario" value="">
            <div class="form-grid" style="grid-template-columns:1fr 1fr;gap:14px;">
                <div class="form-group">
                    <label class="form-label">Nombre Completo <span class="required">*</span></label>
                    <input type="text" name="nombre" id="editNombre" class="form-input" placeholder="Nombre completo">
                </div>
                <div class="form-group">
                    <label class="form-label">No. DPI <span class="required">*</span></label>
                    <input type="text" name="dpi" id="editDpi" class="form-input" maxlength="13" placeholder="13 digitos">
                </div>
                <div class="form-group">
                    <label class="form-label">Usuario <span class="required">*</span></label>
                    <input type="text" name="usuario" id="editUsuario" class="form-input" placeholder="usuario">
                </div>
                <div class="form-group">
                    <label class="form-label">Nueva Contrasena <span style="color:#94a3b8;font-size:0.78rem;">(dejar vacio para no cambiar)</span></label>
                    <input type="password" name="contrasena" id="editContrasena" class="form-input" placeholder="Nueva contrasena">
                </div>
                <div class="form-group">
                    <label class="form-label">Area <span class="required">*</span></label>
                    <select name="area" id="editArea" class="form-select">
                        <option value="">Seleccionar area</option>
                        <% for (String dep : departamentos) { %>
                        <option value="<%=dep%>"><%=dep%></option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Correo</label>
                    <input type="email" name="correo" id="editCorreo" class="form-input" placeholder="correo@empresa.com">
                </div>
                <div class="form-group">
                    <label class="form-label">Estado</label>
                    <select name="estado" id="editEstado" class="form-select">
                        <option value="Activo">Activo</option>
                        <option value="Inactivo">Inactivo</option>
                    </select>
                </div>
                <div class="form-group">
                    <label class="form-label">Rol</label>
                    <select name="rol" id="editRol" class="form-select">
                        <option value="1">AdminRRHH</option>
                        <option value="2">AdminArea</option>
                        <option value="3">Empleado</option>
                    </select>
                </div>
            </div>
            <div class="modal-actions" style="margin-top:20px;">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModalEditar()">Cancelar</button>
                <button type="submit" class="btn-modal-confirm" style="background:#6366f1;">Guardar Cambios</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL INACTIVAR -->
<div class="modal-overlay" id="modalInactivar" style="display:none;">
    <div class="modal">
        <div class="modal-title">Inactivar Empleado</div>
        <div class="modal-subtitle">Esta accion desactivara el acceso del empleado.</div>
        <form action="/Proyecto_Progra/EmpleadoServlet" method="POST">
            <input type="hidden" name="action" value="inactivar">
            <input type="hidden" name="idUsuario" id="modalIdEmpleado" value="">
            <div class="form-group">
                <label class="form-label">Empleado</label>
                <input type="text" class="form-input" id="modalNombreEmpleado" readonly style="opacity:0.6;">
            </div>
            <div class="form-group" style="margin-top:14px;">
                <label class="form-label">Motivo <span class="required">*</span></label>
                <select name="motivo" class="form-select">
                    <option value="">Seleccionar motivo</option>
                    <option value="Permiso Personal">Permiso Personal</option>
                    <option value="Vacaciones">Vacaciones</option>
                    <option value="IGSS">IGSS</option>
                    <option value="Licencia Cumpleanos">Licencia Cumpleanos</option>
                    <option value="Suspension Laboral">Suspension Laboral</option>
                    <option value="Otros">Otros</option>
                </select>
            </div>
            <div class="form-group" style="margin-top:14px;">
                <label class="form-label">Descripcion</label>
                <input type="text" name="descripcion" class="form-input" placeholder="Detalle adicional...">
            </div>
            <div class="modal-actions">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModal()">Cancelar</button>
                <button type="submit" class="btn-modal-confirm">Inactivar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL REACTIVAR -->
<div class="modal-overlay" id="modalReactivar" style="display:none;">
    <div class="modal">
        <div class="modal-title">Reactivar Empleado</div>
        <div class="modal-subtitle">Esta accion reactivara el acceso del empleado.</div>
        <form action="/Proyecto_Progra/EmpleadoServlet" method="POST">
            <input type="hidden" name="action" value="reactivar">
            <input type="hidden" name="idUsuario" id="modalIdEmpleadoReactivar" value="">
            <div class="form-group">
                <label class="form-label">Empleado</label>
                <input type="text" class="form-input" id="modalNombreEmpleadoReactivar" readonly style="opacity:0.6;">
            </div>
            <div class="form-group" style="margin-top:14px;">
                <label class="form-label">Motivo de Reactivacion <span class="required">*</span></label>
                <select name="motivoReactivacion" class="form-select" required>
                    <option value="">Seleccionar motivo</option>
                    <option value="Fin de periodo inactivo">Fin de periodo inactivo</option>
                    <option value="Reincorporacion laboral">Reincorporacion laboral</option>
                    <option value="Correccion de estado">Correccion de estado</option>
                    <option value="Otros">Otros</option>
                </select>
            </div>
            <div class="form-group" style="margin-top:14px;">
                <label class="form-label">Descripcion</label>
                <input type="text" name="descripcionReactivacion" class="form-input" placeholder="Detalle adicional...">
            </div>
            <div class="modal-actions">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModalReactivar()">Cancelar</button>
                <button type="submit" class="btn-modal-confirm" style="background:#059669;">Reactivar</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL ELIMINAR -->
<div class="modal-overlay" id="modalEliminar" style="display:none;">
    <div class="modal">
        <div class="modal-title" style="color:#f87171;">Eliminar Empleado</div>
        <div class="modal-subtitle">Esta accion no se puede deshacer.</div>
        <form action="/Proyecto_Progra/EmpleadoServlet" method="POST">
            <input type="hidden" name="action"    value="eliminar">
            <input type="hidden" name="idUsuario" id="eliminarIdUsuario" value="">
            <div class="form-group">
                <label class="form-label">Empleado a eliminar</label>
                <input type="text" class="form-input" id="eliminarNombreEmpleado" readonly style="opacity:0.6;">
            </div>
            <div style="margin-top:14px;padding:12px 16px;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.2);border-radius:8px;color:#f87171;font-size:0.85rem;">
                ⚠️ El empleado ya no aparecera en el sistema pero quedara registrado en la base de datos.
            </div>
            <div class="modal-actions" style="margin-top:20px;">
                <button type="button" class="btn-modal-cancel" onclick="cerrarModalEliminar()">Cancelar</button>
                <button type="submit" class="btn-modal-confirm" style="background:#dc2626;">Confirmar Eliminar</button>
            </div>
        </form>
    </div>
</div>

<script src="/Proyecto_Progra/js/validaciones.js"></script>
<script src="/Proyecto_Progra/js/main.js"></script>
<script>
function mostrarSeccion(sec) {
    var labels = { empleados:'Empleados', agregar:'Agregar Empleado', roles:'Gestion de Roles', bitacora:'Bitacora' };
    document.querySelectorAll('.nav-item').forEach(function(item) {
        item.classList.remove('active');
        if (item.getAttribute('data-section') === sec) item.classList.add('active');
    });
    document.querySelectorAll('.section').forEach(function(s){ s.classList.remove('active'); });
    var t = document.getElementById('sec-' + sec);
    if (t) t.classList.add('active');
    document.getElementById('topbarTitle').textContent   = labels[sec] || sec;
    document.getElementById('breadcrumbSub').textContent = labels[sec] || sec;
}
document.querySelectorAll('.nav-item[data-section]').forEach(function(item) {
    item.addEventListener('click', function(e) {
        e.preventDefault();
        mostrarSeccion(this.getAttribute('data-section'));
    });
});

/* ── Modal Editar ── */
function abrirModalEditar(id, nombre, dpi, usuario, area, correo, estado, nombreRol) {
    document.getElementById('editIdUsuario').value  = id;
    document.getElementById('editNombre').value     = nombre;
    document.getElementById('editDpi').value        = dpi;
    document.getElementById('editUsuario').value    = usuario;
    document.getElementById('editArea').value       = area;
    document.getElementById('editCorreo').value     = correo;
    document.getElementById('editContrasena').value = '';
    document.getElementById('editEstado').value     = estado;
    var rolMap = { 'AdminRRHH':'1', 'AdminArea':'2', 'Empleado':'3' };
    document.getElementById('editRol').value = rolMap[nombreRol] || '3';
    document.getElementById('modalEditar').style.display = 'flex';
}
function cerrarModalEditar() {
    document.getElementById('modalEditar').style.display = 'none';
}

/* ── Modal Inactivar ── */
function abrirModalInactivar(id, nombre) {
    document.getElementById('modalIdEmpleado').value     = id;
    document.getElementById('modalNombreEmpleado').value = nombre;
    document.getElementById('modalInactivar').style.display = 'flex';
}
function cerrarModal() {
    document.getElementById('modalInactivar').style.display = 'none';
}

/* ── Modal Reactivar ── */
function abrirModalReactivar(id, nombre) {
    document.getElementById('modalIdEmpleadoReactivar').value     = id;
    document.getElementById('modalNombreEmpleadoReactivar').value = nombre;
    document.getElementById('modalReactivar').style.display = 'flex';
}
function cerrarModalReactivar() {
    document.getElementById('modalReactivar').style.display = 'none';
}

/* ── Modal Eliminar ── */
function abrirModalEliminar(id, nombre) {
    document.getElementById('eliminarIdUsuario').value      = id;
    document.getElementById('eliminarNombreEmpleado').value = nombre;
    document.getElementById('modalEliminar').style.display  = 'flex';
}
function cerrarModalEliminar() {
    document.getElementById('modalEliminar').style.display = 'none';
}

/* ── Sidebar toggle ── */
document.getElementById('sidebarToggle').addEventListener('click', function() {
    document.getElementById('sidebar').classList.toggle('collapsed');
});

/* ── Fecha topbar ── */
document.getElementById('topbarDate').textContent = new Date().toLocaleDateString('es-GT', {
    weekday:'long', year:'numeric', month:'long', day:'numeric'
});

/* ── Busqueda ── */
document.getElementById('buscarEmpleado').addEventListener('input', function() {
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyEmpleados tr').forEach(function(row) {
        row.style.display = row.textContent.toLowerCase().includes(val) ? '' : 'none';
    });
});

/* ── Filtro estado ── */
document.getElementById('filtroEstado').addEventListener('change', function() {
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tbodyEmpleados tr').forEach(function(row) {
        row.style.display = (!val || row.textContent.toLowerCase().includes(val)) ? '' : 'none';
    });
});
</script>
</body>
</html>