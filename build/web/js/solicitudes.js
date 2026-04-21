/* ============================================================
   solicitudes.js - Gestion de Solicitudes
   Nexora Tech S.A. - AdminArea
   CU4: Aprobar/Rechazar + notificacion por correo
   ============================================================ */

/* ── Tab activo ── */
var tabActivo = 'cambioturno';

function cambiarTab(tab) {
    tabActivo = tab;

    document.querySelectorAll('.tab-btn').forEach(function(b) { b.classList.remove('active'); });
    document.querySelectorAll('.section').forEach(function(s) { s.classList.remove('active'); });

    document.getElementById('tab-' + tab).classList.add('active');
    document.getElementById('sec-' + tab).classList.add('active');
}

/* ── Modal Aprobar ── */
function abrirModalAprobar(empleado, tipo, detalle) {
    document.getElementById('modalAprobarSubtitle').textContent =
        'Se aprobara la solicitud de ' + empleado;

    document.getElementById('modalAprobarInfo').innerHTML =
        '<div class="modal-info-row"><span class="modal-info-label">Empleado</span><span class="modal-info-value">' + empleado + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Tipo</span><span class="modal-info-value">' + tipo + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Detalle</span><span class="modal-info-value">' + detalle + '</span></div>';

    document.getElementById('comentarioAprobar').value = '';
    document.getElementById('modalAprobar').style.display = 'flex';

    /* Guardar datos en el boton para usarlos al confirmar */
    document.getElementById('modalAprobar').dataset.empleado = empleado;
    document.getElementById('modalAprobar').dataset.tipo     = tipo;
}

function confirmarAprobar() {
    var modal    = document.getElementById('modalAprobar');
    var empleado = modal.dataset.empleado;
    var tipo     = modal.dataset.tipo;

    cerrarModales();

    /* Aqui iria el POST al SolicitudServlet */
    /* fetch('SolicitudServlet?action=aprobar&...') */

    mostrarToast('Solicitud de ' + empleado + ' aprobada. Se notificara por correo.', 'success');
    actualizarContadores(-1);
}

/* ── Modal Rechazar ── */
function abrirModalRechazar(empleado, tipo) {
    document.getElementById('modalRechazarSubtitle').textContent =
        'El empleado ' + empleado + ' sera notificado por correo';

    document.getElementById('modalRechazarInfo').innerHTML =
        '<div class="modal-info-row"><span class="modal-info-label">Empleado</span><span class="modal-info-value">' + empleado + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Tipo</span><span class="modal-info-value">' + tipo + '</span></div>';

    document.getElementById('motivoRechazo').value = '';
    document.getElementById('errMotivo').textContent = '';
    document.getElementById('modalRechazar').style.display = 'flex';

    document.getElementById('modalRechazar').dataset.empleado = empleado;
    document.getElementById('modalRechazar').dataset.tipo     = tipo;
}

function confirmarRechazar() {
    var motivo = document.getElementById('motivoRechazo').value.trim();
    if (!motivo) {
        document.getElementById('errMotivo').textContent = 'El motivo es requerido.';
        return;
    }

    var modal    = document.getElementById('modalRechazar');
    var empleado = modal.dataset.empleado;

    cerrarModales();

    /* Aqui iria el POST al SolicitudServlet */
    mostrarToast('Solicitud de ' + empleado + ' rechazada. Se notificara por correo.', 'warning');
    actualizarContadores(-1);
}

/* ── Modal Ver Detalle ── */
function verDetalle(empleado, tipo, detalle, fecha, motivo) {
    document.getElementById('modalDetalleInfo').innerHTML =
        '<div class="modal-info-row"><span class="modal-info-label">Empleado</span><span class="modal-info-value">' + empleado + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Tipo</span><span class="modal-info-value">' + tipo + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Detalle</span><span class="modal-info-value">' + detalle + '</span></div>' +
        '<div class="modal-info-row"><span class="modal-info-label">Fecha</span><span class="modal-info-value">' + fecha + '</span></div>' +
        '<div class="modal-info-row" style="flex-direction:column;gap:4px;align-items:flex-start;"><span class="modal-info-label">Motivo</span><span class="modal-info-value" style="color:rgba(255,255,255,0.6);font-weight:400;">' + motivo + '</span></div>';

    document.getElementById('modalDetalle').style.display = 'flex';
}

/* ── Cerrar todos los modales ── */
function cerrarModales() {
    document.getElementById('modalAprobar').style.display  = 'none';
    document.getElementById('modalRechazar').style.display = 'none';
    document.getElementById('modalDetalle').style.display  = 'none';
}

/* Cerrar modal al hacer clic en overlay */
document.querySelectorAll('.modal-overlay').forEach(function(overlay) {
    overlay.addEventListener('click', function(e) {
        if (e.target === this) cerrarModales();
    });
});

/* ── Actualizar contadores de pendientes ── */
function actualizarContadores(delta) {
    var statEl = document.getElementById('statPendientes');
    var navEl  = document.getElementById('navBadge');

    var actual = parseInt(statEl.textContent) + delta;
    if (actual < 0) actual = 0;
    statEl.textContent = actual;

    var navActual = parseInt(navEl.textContent) + delta;
    if (navActual <= 0) {
        navEl.style.display = 'none';
    } else {
        navEl.textContent = navActual;
    }

    /* Actualizar tab counts */
    if (tabActivo === 'cambioturno') {
        var cnt = document.getElementById('cnt-cambioturno');
        var v   = parseInt(cnt.textContent) + delta;
        cnt.textContent = v < 0 ? 0 : v;
    } else {
        var cnt2 = document.getElementById('cnt-licencias');
        var v2   = parseInt(cnt2.textContent) + delta;
        cnt2.textContent = v2 < 0 ? 0 : v2;
    }
}

/* ── Filtros de busqueda ── */
function filtrarTabla(inputId, tablaId) {
    var val = document.getElementById(inputId).value.toLowerCase();
    document.querySelectorAll('#' + tablaId + ' tbody tr').forEach(function(row) {
        row.style.display = row.textContent.toLowerCase().includes(val) ? '' : 'none';
    });
}

document.getElementById('buscarCambio').addEventListener('input', function() {
    filtrarTabla('buscarCambio', 'tablaCambio');
});

document.getElementById('buscarLicencia').addEventListener('input', function() {
    filtrarTabla('buscarLicencia', 'tablaLicencias');
});

document.getElementById('filtroCambio').addEventListener('change', function() {
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tablaCambio tbody tr').forEach(function(row) {
        row.style.display = (!val || row.textContent.toLowerCase().includes(val)) ? '' : 'none';
    });
});

document.getElementById('filtroEstadoLic').addEventListener('change', function() {
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tablaLicencias tbody tr').forEach(function(row) {
        row.style.display = (!val || row.textContent.toLowerCase().includes(val)) ? '' : 'none';
    });
});

document.getElementById('filtroTipo').addEventListener('change', function() {
    var val = this.value.toLowerCase();
    document.querySelectorAll('#tablaLicencias tbody tr').forEach(function(row) {
        row.style.display = (!val || row.textContent.toLowerCase().includes(val)) ? '' : 'none';
    });
});

/* ── Toast ── */
function mostrarToast(mensaje, tipo) {
    var container = document.getElementById('toastContainer');
    var colores   = {
        success: { bg:'rgba(5,150,105,0.12)',  border:'rgba(5,150,105,0.3)',  color:'#34d399' },
        warning: { bg:'rgba(245,158,11,0.12)', border:'rgba(245,158,11,0.3)', color:'#fbbf24' },
        error:   { bg:'rgba(239,68,68,0.1)',   border:'rgba(239,68,68,0.3)',  color:'#f87171' }
    };
    var c   = colores[tipo] || colores.success;
    var div = document.createElement('div');
    div.style.cssText = [
        'background:' + c.bg,
        'border:1px solid ' + c.border,
        'color:' + c.color,
        'padding:12px 18px',
        'border-radius:12px',
        'font-family:Outfit,sans-serif',
        'font-size:0.85rem',
        'font-weight:600',
        'backdrop-filter:blur(12px)',
        'box-shadow:0 8px 24px rgba(0,0,0,0.3)',
        'transform:translateX(120%)',
        'transition:transform 0.35s cubic-bezier(0.4,0,0.2,1)',
        'max-width:340px'
    ].join(';');
    div.textContent = mensaje;
    container.appendChild(div);
    requestAnimationFrame(function() {
        requestAnimationFrame(function() { div.style.transform = 'translateX(0)'; });
    });
    setTimeout(function() {
        div.style.transform = 'translateX(120%)';
        setTimeout(function() { if (div.parentNode) div.parentNode.removeChild(div); }, 400);
    }, 3800);
}

/* ── Init ── */
document.addEventListener('DOMContentLoaded', function() {
    /* Fecha topbar */
    var op = { weekday:'long', year:'numeric', month:'long', day:'numeric' };
    document.getElementById('topbarDate').textContent = new Date().toLocaleDateString('es-GT', op);

    /* Sidebar toggle */
    document.getElementById('sidebarToggle').addEventListener('click', function() {
        document.getElementById('sidebar').classList.toggle('collapsed');
    });
});