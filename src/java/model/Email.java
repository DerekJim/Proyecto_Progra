package service;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;

public class Email {

    private static final String REMITENTE  = "jderek980@gmail.com";  // ← pon tu correo Gmail
    private static final String CONTRASENA = "qrzbcobouvctcgxk";    // ← tu App Password

    private static Session getSession() {
        Properties props = new Properties();
        props.put("mail.smtp.auth",            "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host",            "smtp.gmail.com");
        props.put("mail.smtp.port",            "587");
        props.put("mail.smtp.ssl.trust",       "smtp.gmail.com");

        return Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(REMITENTE, CONTRASENA);
            }
        });
    }

    // ── Método base ──────────────────────────────────────────────────────────
    public static boolean enviar(String destinatario, String asunto, String cuerpoHtml) {
        try {
            Session session = getSession();
            Message msg     = new MimeMessage(session);
            msg.setFrom(new InternetAddress(REMITENTE, "Nexora Tech - Control de Turnos"));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(destinatario));
            msg.setSubject(asunto);
            msg.setContent(cuerpoHtml, "text/html; charset=UTF-8");
            Transport.send(msg);
            return true;
        } catch (Exception e) {
            System.err.println("Error Email.enviar: " + e);
            return false;
        }
    }

    // ── AdminRRHH: crea empleado ─────────────────────────────────────────────
    public static void enviarBienvenida(String correo, String nombre, String usuario, String contrasena) {
        String asunto = "Bienvenido a Nexora Tech - Tus credenciales de acceso";
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#818cf8;'>Bienvenido, " + nombre + "!</h2>" +
            "<p>Tu cuenta ha sido creada en el sistema <strong>Nexora Tech</strong>.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Usuario:</strong> " + usuario + "</p>" +
            "<p><strong>Contrasena:</strong> " + contrasena + "</p>" +
            "</div>" +
            "<p style='color:#94a3b8;font-size:0.85rem;'>Por seguridad cambia tu contrasena al ingresar.</p>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }

    // ── AdminRRHH: inactiva empleado ─────────────────────────────────────────
    public static void enviarInactivacion(String correo, String nombre, String motivo) {
        String asunto = "Nexora Tech - Tu cuenta ha sido inactivada";
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#f59e0b;'>Cuenta inactivada</h2>" +
            "<p>Hola <strong>" + nombre + "</strong>, tu acceso al sistema ha sido suspendido temporalmente.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Motivo:</strong> " + motivo + "</p>" +
            "</div>" +
            "<p style='color:#94a3b8;font-size:0.85rem;'>Contacta a RRHH para mas informacion.</p>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }

    // ── AdminRRHH: reactiva empleado ─────────────────────────────────────────
    public static void enviarReactivacion(String correo, String nombre) {
        String asunto = "Nexora Tech - Tu cuenta ha sido reactivada";
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#34d399;'>Cuenta reactivada</h2>" +
            "<p>Hola <strong>" + nombre + "</strong>, tu acceso al sistema ha sido restaurado.</p>" +
            "<p>Ya puedes ingresar con tus credenciales habituales.</p>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }

    // ── AdminRRHH: cambia rol ────────────────────────────────────────────────
    public static void enviarCambioRol(String correo, String nombre, String nuevoRol) {
        String asunto = "Nexora Tech - Tu rol ha sido actualizado";
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#818cf8;'>Cambio de rol</h2>" +
            "<p>Hola <strong>" + nombre + "</strong>, tu rol en el sistema ha sido actualizado.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Nuevo rol:</strong> " + nuevoRol + "</p>" +
            "</div>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }

    // ── AdminArea: envía solicitud → notifica a RRHH ─────────────────────────
    public static void enviarSolicitudRecibida(String correoRRHH, String nombreEmpleado, String tipoSolicitud) {
        String asunto = "Nexora Tech - Nueva solicitud de " + nombreEmpleado;
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#818cf8;'>Nueva solicitud pendiente</h2>" +
            "<p>El empleado <strong>" + nombreEmpleado + "</strong> ha enviado una solicitud.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Tipo:</strong> " + tipoSolicitud + "</p>" +
            "</div>" +
            "<p>Ingresa al sistema para revisarla.</p>" +
            "</div>";
        enviar(correoRRHH, asunto, cuerpo);
    }

    // ── Empleado: recibe respuesta de solicitud ──────────────────────────────
    public static void enviarRespuestaSolicitud(String correo, String nombre, String tipo, String estado) {
        boolean aprobada = "Aprobada".equalsIgnoreCase(estado);
        String color     = aprobada ? "#34d399" : "#f87171";
        String asunto    = "Nexora Tech - Tu solicitud fue " + estado;
        String cuerpo    =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:" + color + ";'>Solicitud " + estado + "</h2>" +
            "<p>Hola <strong>" + nombre + "</strong>, tu solicitud ha sido procesada.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Tipo:</strong> " + tipo + "</p>" +
            "<p><strong>Estado:</strong> <span style='color:" + color + ";'>" + estado + "</span></p>" +
            "</div>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }

    // ── Empleado: recibe asignacion de turno ─────────────────────────────────
    public static void enviarAsignacionTurno(String correo, String nombre, String turno) {
        String asunto = "Nexora Tech - Se te ha asignado un turno";
        String cuerpo =
            "<div style='font-family:Arial,sans-serif;max-width:500px;margin:auto;background:#0f1117;color:#e2e8f0;padding:32px;border-radius:12px;'>" +
            "<h2 style='color:#818cf8;'>Asignacion de turno</h2>" +
            "<p>Hola <strong>" + nombre + "</strong>, se te ha asignado un nuevo turno.</p>" +
            "<div style='background:#1e2130;border-radius:8px;padding:16px;margin:20px 0;'>" +
            "<p><strong>Turno:</strong> " + turno + "</p>" +
            "</div>" +
            "</div>";
        enviar(correo, asunto, cuerpo);
    }
}