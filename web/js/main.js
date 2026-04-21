/* ============================================================
   main.js - Funciones globales del sistema
   Nexora Tech S.A. - Sistema Control de Turnos
   ============================================================ */

document.addEventListener('DOMContentLoaded', function () {

    /* ══════════════════════════════════════════
       LOGIN - Toggle mostrar/ocultar contrasena
    ══════════════════════════════════════════ */
    var toggleBtn = document.getElementById('togglePass');
    var passInput = document.getElementById('contrasena');
    var eyeIcon   = document.getElementById('eyeIcon');

    if (toggleBtn && passInput) {
        toggleBtn.addEventListener('click', function () {
            var visible = passInput.type === 'text';
            passInput.type = visible ? 'password' : 'text';

            if (eyeIcon) {
                if (visible) {
                    /* Ojo cerrado */
                    eyeIcon.innerHTML =
                        '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"/>' +
                        '<path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/>' +
                        '<line x1="1" y1="1" x2="23" y2="23"/>';
                } else {
                    /* Ojo abierto */
                    eyeIcon.innerHTML =
                        '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>' +
                        '<circle cx="12" cy="12" r="3"/>';
                }
            }
        });
    }

    /* ══════════════════════════════════════════
       LOGIN - Validacion y envio del formulario
    ══════════════════════════════════════════ */
    var loginForm = document.getElementById('loginForm');
    var btnLogin  = document.getElementById('btnLogin');

    if (loginForm) {
        loginForm.addEventListener('submit', function (e) {

            /* Validar antes de enviar */
            if (typeof validarLogin === 'function') {
                var esValido = validarLogin();
                if (!esValido) {
                    e.preventDefault();
                    return;
                }
            }

            /* Mostrar loader en el boton */
            if (btnLogin) {
                var textSpan   = btnLogin.querySelector('.btn-text');
                var loaderSpan = btnLogin.querySelector('.btn-loader');
                var arrowSvg   = btnLogin.querySelector('.btn-arrow');

                if (textSpan)   { textSpan.style.display   = 'none'; }
                if (loaderSpan) { loaderSpan.style.display = 'flex'; }
                if (arrowSvg)   { arrowSvg.style.display   = 'none'; }
                btnLogin.disabled = true;
            }
        });
    }

    /* ══════════════════════════════════════════
       LOGIN - Mostrar alerta si el servlet
       redirige con ?error=1 en la URL
    ══════════════════════════════════════════ */
    var params     = new URLSearchParams(window.location.search);
    var alertError = document.getElementById('alertError');

    if (params.get('error') === '1' && alertError) {
        alertError.style.display = 'flex';
    }

    /* ══════════════════════════════════════════
       FECHA ACTUAL en topbar (si existe)
    ══════════════════════════════════════════ */
    var topbarDate = document.getElementById('topbarDate');
    if (topbarDate) {
        var now     = new Date();
        var opciones = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
        topbarDate.textContent = now.toLocaleDateString('es-GT', opciones);
    }

    /* ══════════════════════════════════════════
       SIDEBAR - Toggle colapsar (si existe)
    ══════════════════════════════════════════ */
    var sidebarToggle = document.getElementById('sidebarToggle');
    var sidebar       = document.getElementById('sidebar');
    var mainContent   = document.getElementById('mainContent');

    if (sidebarToggle && sidebar) {
        sidebarToggle.addEventListener('click', function () {
            sidebar.classList.toggle('collapsed');
            if (mainContent) {
                mainContent.classList.toggle('expanded');
            }
        });
    }

    /* ══════════════════════════════════════════
       SIDEBAR - Navegacion entre secciones
    ══════════════════════════════════════════ */
    var navItems = document.querySelectorAll('.nav-item[data-section]');

    if (navItems.length > 0) {
        navItems.forEach(function (item) {
            item.addEventListener('click', function (e) {
                e.preventDefault();

                var sec = this.getAttribute('data-section');

                /* Quitar activo de todos */
                navItems.forEach(function (n) { n.classList.remove('active'); });
                document.querySelectorAll('.section').forEach(function (s) {
                    s.classList.remove('active');
                });

                /* Activar el seleccionado */
                this.classList.add('active');
                var secEl = document.getElementById('sec-' + sec);
                if (secEl) { secEl.classList.add('active'); }

                /* Actualizar titulo topbar */
                var labels = {
                    agregar:     'Agregar Empleado',
                    consultar:   'Consultar Usuario',
                    solicitudes: 'Solicitudes',
                    roles:       'Gestion de Roles'
                };
                var topbarTitle   = document.getElementById('topbarTitle');
                var breadcrumbSub = document.getElementById('breadcrumbSub');
                if (topbarTitle)   { topbarTitle.textContent   = labels[sec] || sec; }
                if (breadcrumbSub) { breadcrumbSub.textContent = labels[sec] || sec; }
            });
        });
    }

});