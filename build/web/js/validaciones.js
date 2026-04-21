/* ============================================================
   validaciones.js - Validacion de formularios del sistema
   Nexora Tech S.A. - Sistema Control de Turnos
   ============================================================ */

/* ── Muestra un mensaje de error en un campo ── */
function mostrarError(inputId, errorId, mensaje) {
    var input = document.getElementById(inputId);
    var error = document.getElementById(errorId);
    if (input) {
        input.classList.add('is-error');
    }
    if (error) {
        error.textContent = mensaje;
    }
}

/* ── Limpia el error de un campo ── */
function limpiarError(inputId, errorId) {
    var input = document.getElementById(inputId);
    var error = document.getElementById(errorId);
    if (input) {
        input.classList.remove('is-error');
    }
    if (error) {
        error.textContent = '';
    }
}

/* ── Valida el formulario de Login ── */
function validarLogin() {
    var valido = true;

    var usuario    = document.getElementById('usuario');
    var contrasena = document.getElementById('contrasena');

    /* Limpiar errores previos */
    limpiarError('usuario',    'error-usuario');
    limpiarError('contrasena', 'error-contrasena');

    /* Validar usuario */
    if (!usuario || usuario.value.trim() === '') {
        mostrarError('usuario', 'error-usuario', 'El usuario es requerido.');
        valido = false;
    } else if (usuario.value.trim().length < 3) {
        mostrarError('usuario', 'error-usuario', 'El usuario debe tener al menos 3 caracteres.');
        valido = false;
    }

    /* Validar contrasena */
    if (!contrasena || contrasena.value.trim() === '') {
        mostrarError('contrasena', 'error-contrasena', 'La contrasena es requerida.');
        valido = false;
    } else if (contrasena.value.length < 4) {
        mostrarError('contrasena', 'error-contrasena', 'La contrasena debe tener al menos 4 caracteres.');
        valido = false;
    }

    return valido;
}

/* ── Valida formulario Agregar Empleado ── */
function validarAgregarEmpleado() {
    var valido = true;

    var campos = [
        { id: 'dpi',         errorId: 'err-dpi',     msg: 'El DPI es requerido.',              min: 13 },
        { id: 'nombre',      errorId: 'err-nombre',  msg: 'El nombre completo es requerido.',  min: 3  },
        { id: 'usuarioNuevo',errorId: 'err-usuario', msg: 'El usuario es requerido.',          min: 3  },
        { id: 'area',        errorId: 'err-area',    msg: 'El area es requerida.',             min: 2  },
        { id: 'contrasenaNew', errorId: 'err-pass',  msg: 'La contrasena es requerida.',       min: 4  }
    ];

    for (var i = 0; i < campos.length; i++) {
        var c     = campos[i];
        var input = document.getElementById(c.id);
        limpiarError(c.id, c.errorId);
        if (!input || input.value.trim() === '') {
            mostrarError(c.id, c.errorId, c.msg);
            valido = false;
        }
    }

    /* Validar turno */
    var turno = document.getElementById('turno');
    limpiarError('turno', 'err-turno');
    if (turno && turno.value === '') {
        mostrarError('turno', 'err-turno', 'Selecciona un turno.');
        valido = false;
    }

    /* Validar correo si fue ingresado */
    var correo = document.getElementById('correo');
    if (correo && correo.value.trim() !== '') {
        var regexEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        limpiarError('correo', 'err-correo');
        if (!regexEmail.test(correo.value.trim())) {
            mostrarError('correo', 'err-correo', 'Ingresa un correo valido.');
            valido = false;
        }
    }

    return valido;
}

/* ── Limpia errores al escribir ── */
function agregarListenerLimpiarError(inputId, errorId) {
    var input = document.getElementById(inputId);
    if (input) {
        input.addEventListener('input', function () {
            limpiarError(inputId, errorId);
            var alertError = document.getElementById('alertError');
            if (alertError) {
                alertError.style.display = 'none';
            }
        });
    }
}

/* ── Inicializar listeners al cargar el DOM ── */
document.addEventListener('DOMContentLoaded', function () {
    /* Login */
    agregarListenerLimpiarError('usuario',    'error-usuario');
    agregarListenerLimpiarError('contrasena', 'error-contrasena');

    /* Agregar empleado (si existen en la pagina) */
    agregarListenerLimpiarError('dpi',          'err-dpi');
    agregarListenerLimpiarError('nombre',        'err-nombre');
    agregarListenerLimpiarError('usuarioNuevo',  'err-usuario');
    agregarListenerLimpiarError('area',          'err-area');
    agregarListenerLimpiarError('correo',        'err-correo');
    agregarListenerLimpiarError('contrasenaNew', 'err-pass');
});