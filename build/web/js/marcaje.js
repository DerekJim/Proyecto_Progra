/* ============================================================
   marcaje.js - Logica del Timer y Marcaje
   Nexora Tech S.A. - Sistema Control de Turnos
   RN01: Entrada despues del minuto de inicio del turno = tardanza
   Almuerzo: Salida + Regreso. Si regresa despues de 60 min = tardanza
   ============================================================ */

var estadoMarcaje = {
    entrada:          null,
    almuerzoInicio:   null,
    almuerzoFin:      null,
    salida:           null,
    tardanzaEntrada:  false,
    tardanzaAlmuerzo: false
};

var cronometroAlmuerzo = null;

/* ── Reloj en tiempo real ── */
function iniciarReloj() {
    function actualizar() {
        var ahora = new Date();
        var h = String(ahora.getHours()).padStart(2, '0');
        var m = String(ahora.getMinutes()).padStart(2, '0');
        var s = String(ahora.getSeconds()).padStart(2, '0');

        var reloj = document.getElementById('timerClock');
        if (reloj) reloj.textContent = h + ':' + m + ':' + s;

        var dias  = ['Domingo','Lunes','Martes','Miercoles','Jueves','Viernes','Sabado'];
        var meses = ['Enero','Febrero','Marzo','Abril','Mayo','Junio',
                     'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'];
        var fecha = dias[ahora.getDay()] + ', ' + ahora.getDate() + ' de ' +
                    meses[ahora.getMonth()] + ' ' + ahora.getFullYear();
        var el = document.getElementById('timerDate');
        if (el) el.textContent = fecha;

        actualizarProgreso(ahora);
    }
    actualizar();
    setInterval(actualizar, 1000);
}

/* ── Progreso del turno: usa horas del turno real desde el JSP ──
   NOTA: Esta función puede ser sobreescrita por el JSP si el script
   override se carga ANTES que este archivo (ver marcaje.jsp). */
function actualizarProgreso(ahora) {
    var inicio = new Date(ahora); inicio.setHours(8,  0, 0, 0);
    var fin    = new Date(ahora); fin.setHours(17, 0, 0, 0);
    var total  = fin - inicio;
    var actual = ahora - inicio;
    var pct    = Math.max(0, Math.min(100, (actual / total) * 100));

    var fill = document.getElementById('progressFill');
    if (fill) fill.style.width = pct.toFixed(1) + '%';

    var label = document.getElementById('progressPct');
    if (label) label.textContent = pct.toFixed(0) + '%';
}

/* ── Formatear hora ── */
function formatHora(date) {
    return String(date.getHours()).padStart(2,'0') + ':' +
           String(date.getMinutes()).padStart(2,'0') + ':' +
           String(date.getSeconds()).padStart(2,'0');
}

/* ── Diferencia en minutos ── */
function diffMinutos(inicio, fin) {
    return Math.floor((fin - inicio) / 60000);
}

/* ── Cronometro en boton durante almuerzo ── */
function iniciarCronometroAlmuerzo(inicio) {
    return setInterval(function() {
        var segundos = Math.floor((new Date() - inicio) / 1000);
        var mm       = String(Math.floor(segundos / 60)).padStart(2, '0');
        var ss       = String(segundos % 60).padStart(2, '0');
        var lbl      = document.getElementById('lblAlmuerzo');
        if (lbl) {
            lbl.textContent = 'Regreso (' + mm + ':' + ss + ')';
            lbl.style.color = (Math.floor(segundos / 60) >= 60) ? '#f87171' : '';
        }
    }, 1000);
}

/* ── Validar entrada tarde ──
   CORRECCIÓN Bug 1 (JS): Esta es la versión base con 8am fija.
   El JSP sobreescribe esta función para usar el turno real del empleado.
   Se corrige la condición: >= 1 → > 0 para no marcar tardanza
   en el minuto exacto de inicio del turno (ej: 8:00 no es tardanza). */
function esEntradaTarde(date) {
    return date.getHours() > 8 || (date.getHours() === 8 && date.getMinutes() > 0);
}

/* ── Marcar Entrada ── */
function marcarEntrada() {
    // CORRECCIÓN Bug 3 (JS): verificar si ya existe marcaje del día
    // leyendo el campo hidden que el JSP inyecta desde el servidor.
    var yaExisteEl = document.getElementById('yaMarcoHoy');
    if (yaExisteEl && yaExisteEl.value === 'true') {
        mostrarToast('Ya tienes marcaje registrado hoy.', 'warning');
        return;
    }

    if (estadoMarcaje.entrada) {
        mostrarToast('Ya registraste tu entrada hoy.', 'warning');
        return;
    }

    var ahora = new Date();
    estadoMarcaje.entrada         = ahora;
    estadoMarcaje.tardanzaEntrada = esEntradaTarde(ahora);

    actualizarEstadoItem('estado-entrada', formatHora(ahora), true, estadoMarcaje.tardanzaEntrada);

    document.getElementById('btnEntrada').disabled  = true;
    document.getElementById('btnAlmuerzo').disabled = false;

    var inp = document.getElementById('horaEntrada');
    if (inp) inp.value = formatHora(ahora);

    if (estadoMarcaje.tardanzaEntrada) {
        document.getElementById('alertaTarde').style.display = 'flex';
        setTimerStatus('ENTRADA TARDE', '#fbbf24', 'rgba(245,158,11,0.12)', 'rgba(245,158,11,0.28)');
        mostrarToast('Entrada registrada con tardanza a las ' + formatHora(ahora), 'warning');
    } else {
        setTimerStatus('EN TURNO', null, null, null);
        mostrarToast('Entrada registrada a las ' + formatHora(ahora), 'success');
    }
}

/* ── Almuerzo (1 hora)
       1er clic = salio a almorzar  → arranca cronometro
       2do clic = regreso           → calcula tiempo, tardanza si > 60 min
   ── */
function marcarAlmuerzo() {
    if (!estadoMarcaje.entrada) {
        mostrarToast('Debe marcar la entrada antes de registrar el almuerzo.', 'error');
        return;
    }

    /* 1er clic: salio a almorzar */
    if (!estadoMarcaje.almuerzoInicio) {
        var ahora = new Date();
        estadoMarcaje.almuerzoInicio = ahora;

        var lbl = document.getElementById('lblAlmuerzo');
        if (lbl) lbl.textContent = 'Regreso (00:00)';

        var item = document.getElementById('estado-almuerzo');
        if (item) {
            item.classList.add('en-curso');
            var horaEl = item.querySelector('.estado-hora');
            if (horaEl) horaEl.textContent = 'Salio: ' + formatHora(ahora);
        }

        cronometroAlmuerzo = iniciarCronometroAlmuerzo(ahora);

        var inp = document.getElementById('horaSalidaAlmuerzo');
        if (inp) inp.value = formatHora(ahora);

        setTimerStatus('EN ALMUERZO', '#fbbf24', 'rgba(245,158,11,0.12)', 'rgba(245,158,11,0.28)');
        mostrarToast('Salio a almorzar a las ' + formatHora(ahora) + '. Tienes 1 hora.', 'warning');
        return;
    }

    /* 2do clic: regreso del almuerzo */
    if (!estadoMarcaje.almuerzoFin) {
        // CORRECCIÓN Bug 2 (JS): renombrado a ahoraRegreso para mayor claridad
        var ahoraRegreso = new Date();
        estadoMarcaje.almuerzoFin = ahoraRegreso;

        if (cronometroAlmuerzo) { clearInterval(cronometroAlmuerzo); cronometroAlmuerzo = null; }

        var minutos   = diffMinutos(estadoMarcaje.almuerzoInicio, ahoraRegreso);
        var horaTexto = formatHora(estadoMarcaje.almuerzoInicio) + ' - ' + formatHora(ahoraRegreso);

        estadoMarcaje.tardanzaAlmuerzo = (minutos > 60);

        actualizarEstadoItem('estado-almuerzo', horaTexto, true, false);

        var item2 = document.getElementById('estado-almuerzo');
        if (item2) {
            var horaEl2 = item2.querySelector('.estado-hora');
            if (horaEl2) {
                horaEl2.textContent = horaTexto + ' (' + minutos + ' min)';
                if (estadoMarcaje.tardanzaAlmuerzo) horaEl2.style.color = '#f87171';
            }
        }

        document.getElementById('btnAlmuerzo').disabled = true;
        document.getElementById('btnSalida').disabled   = false;

        var inp2 = document.getElementById('horaRegresoAlmuerzo');
        if (inp2) inp2.value = formatHora(ahoraRegreso);

        /* Mostrar alerta tardanza almuerzo si aplica */
        if (estadoMarcaje.tardanzaAlmuerzo) {
            var alerta = document.getElementById('alertaAlmuerzo');
            if (alerta) {
                alerta.style.display = 'flex';
                var minExtra = minutos - 60;
                var spanMsg  = alerta.querySelector('.alerta-almuerzo-msg');
                if (spanMsg) spanMsg.textContent =
                    'Te excediste ' + minExtra + ' minuto(s) del tiempo de almuerzo permitido (1 hora).';
            }
        }

        setTimerStatus('EN TURNO', null, null, null);

        if (estadoMarcaje.tardanzaAlmuerzo) {
            mostrarToast('Regreso tardio: ' + minutos + ' min. Te excediste ' + (minutos - 60) + ' min de la hora permitida.', 'error');
        } else {
            mostrarToast('Regreso de almuerzo registrado. Duracion: ' + minutos + ' min.', 'success');
        }
    }
}

/* ── Marcar Salida ── */
function marcarSalida() {
    if (!estadoMarcaje.entrada) {
        mostrarToast('Debe marcar la entrada primero.', 'error');
        return;
    }
    if (!estadoMarcaje.almuerzoFin) {
        mostrarToast('Debe registrar el regreso del almuerzo antes de la salida.', 'error');
        return;
    }
    if (estadoMarcaje.salida) {
        mostrarToast('Ya registraste la salida hoy.', 'warning');
        return;
    }

    var ahora = new Date();
    estadoMarcaje.salida = ahora;

    actualizarEstadoItem('estado-salida', formatHora(ahora), true, false);
    document.getElementById('btnSalida').disabled = true;

    var inp = document.getElementById('horaSalida');
    if (inp) inp.value = formatHora(ahora);

    /* Guardar tardanzas en campos hidden */
    var te = document.getElementById('tardanzaEntrada');
    if (te) te.value = estadoMarcaje.tardanzaEntrada ? '1' : '0';

    var ta = document.getElementById('tardanzaAlmuerzo');
    if (ta) ta.value = estadoMarcaje.tardanzaAlmuerzo ? '1' : '0';

    setTimerStatus('TURNO COMPLETO', '#998cf0', 'rgba(81,57,196,0.12)', 'rgba(81,57,196,0.28)');
    mostrarToast('Salida registrada a las ' + formatHora(ahora) + '. Buen trabajo!', 'success');

    setTimeout(function() {
        var form = document.getElementById('formMarcaje');
        if (form) form.submit();
    }, 1800);
}

/* ── Helper: status badge del timer ── */
function setTimerStatus(texto, color, bg, border) {
    var t = document.getElementById('timerStatus');
    if (!t) return;
    t.querySelector('.status-label').textContent = texto;
    if (color) {
        t.style.color      = color;
        t.style.background = bg;
        t.style.border     = '1px solid ' + border;
        t.querySelector('.status-dot').style.background = color;
    } else {
        t.style.color = t.style.background = t.style.border = '';
        t.querySelector('.status-dot').style.background = '';
    }
}

/* ── Actualizar item de estado visual ── */
function actualizarEstadoItem(id, hora, completado, tarde) {
    var item = document.getElementById(id);
    if (!item) return;

    item.classList.remove('en-curso');
    item.classList.add('completado');

    var horaEl = item.querySelector('.estado-hora');
    if (horaEl) {
        horaEl.textContent = hora;
        horaEl.classList.add('registrada');
        if (tarde) { horaEl.classList.add('tarde'); horaEl.textContent += ' (tarde)'; }
    }

    var check = item.querySelector('.estado-check');
    if (check) {
        check.classList.remove('check-pending');
        check.classList.add('check-done');
        check.innerHTML = '<svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3"><polyline points="20 6 9 17 4 12"/></svg>';
    }

    var icon = item.querySelector('.estado-icon');
    if (icon) {
        icon.classList.remove('ei-pending', 'ei-active');
        icon.classList.add('ei-done');
    }
}

/* ── Toast de notificacion ── */
function mostrarToast(mensaje, tipo) {
    var container = document.getElementById('toastContainer');
    if (!container) return;

    var colores = {
        success: { bg: 'rgba(5,150,105,0.12)',  border: 'rgba(5,150,105,0.3)',  color: '#34d399' },
        warning: { bg: 'rgba(245,158,11,0.12)', border: 'rgba(245,158,11,0.3)', color: '#fbbf24' },
        error:   { bg: 'rgba(239,68,68,0.1)',   border: 'rgba(239,68,68,0.3)',  color: '#f87171' }
    };

    var c   = colores[tipo] || colores.success;
    var div = document.createElement('div');
    div.style.cssText = [
        'background:'       + c.bg,
        'border:1px solid ' + c.border,
        'color:'            + c.color,
        'padding:12px 18px',
        'border-radius:12px',
        'font-family:Outfit,sans-serif',
        'font-size:0.85rem',
        'font-weight:600',
        'backdrop-filter:blur(12px)',
        'box-shadow:0 8px 24px rgba(0,0,0,0.3)',
        'transform:translateX(120%)',
        'transition:transform 0.35s cubic-bezier(0.4,0,0.2,1)',
        'max-width:340px',
        'word-break:break-word'
    ].join(';');
    div.textContent = mensaje;

    container.appendChild(div);
    requestAnimationFrame(function() {
        requestAnimationFrame(function() { div.style.transform = 'translateX(0)'; });
    });

    var duracion = tipo === 'error' ? 6000 : 3500;
    setTimeout(function() {
        div.style.transform = 'translateX(120%)';
        setTimeout(function() { if (div.parentNode) div.parentNode.removeChild(div); }, 400);
    }, duracion);
}

/* ── Fecha topbar ── */
function iniciarFechaTopbar() {
    var el = document.getElementById('topbarDate');
    if (!el) return;
    el.textContent = new Date().toLocaleDateString('es-GT', {
        weekday:'long', year:'numeric', month:'long', day:'numeric'
    });
}

/* ── Sidebar toggle ── */
function iniciarSidebar() {
    var btn     = document.getElementById('sidebarToggle');
    var sidebar = document.getElementById('sidebar');
    if (btn && sidebar) {
        btn.addEventListener('click', function() { sidebar.classList.toggle('collapsed'); });
    }
}

/* ── Init ── */
document.addEventListener('DOMContentLoaded', function() {
    iniciarReloj();
    iniciarFechaTopbar();
    iniciarSidebar();

    var entradaItem = document.getElementById('estado-entrada');
    if (entradaItem) entradaItem.classList.add('en-curso');
});