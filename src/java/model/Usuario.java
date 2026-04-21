package model;

/**
 * Usuario - Modelo de datos
 * Nexora Tech S.A. - Sistema Control de Turnos
 */
public class Usuario {

    private int    idUsuario;
    private String noDpi;
    private String nombre;
    private String usuario;
    private String contrasena;
    private String area;
    private String correo;
    private String estado;
    private int    idRol;
    private String nombreRol;

    public Usuario() {}

    public Usuario(int idUsuario, String noDpi, String nombre, String usuario,
                   String contrasena, String area, String correo,
                   String estado, int idRol, String nombreRol) {
        this.idUsuario  = idUsuario;
        this.noDpi      = noDpi;
        this.nombre     = nombre;
        this.usuario    = usuario;
        this.contrasena = contrasena;
        this.area       = area;
        this.correo     = correo;
        this.estado     = estado;
        this.idRol      = idRol;
        this.nombreRol  = nombreRol;
    }

    public int    getIdUsuario()  { return idUsuario; }
    public void   setIdUsuario(int v) { this.idUsuario = v; }

    public String getNoDpi()      { return noDpi; }
    public void   setNoDpi(String v) { this.noDpi = v; }

    public String getNombre()     { return nombre; }
    public void   setNombre(String v) { this.nombre = v; }

    public String getUsuario()    { return usuario; }
    public void   setUsuario(String v) { this.usuario = v; }

    public String getContrasena() { return contrasena; }
    public void   setContrasena(String v) { this.contrasena = v; }

    public String getArea()       { return area; }
    public void   setArea(String v) { this.area = v; }

    public String getCorreo()     { return correo; }
    public void   setCorreo(String v) { this.correo = v; }

    public String getEstado()     { return estado; }
    public void   setEstado(String v) { this.estado = v; }

    public int    getIdRol()      { return idRol; }
    public void   setIdRol(int v) { this.idRol = v; }

    public String getNombreRol()  { return nombreRol; }
    public void   setNombreRol(String v) { this.nombreRol = v; }
}
