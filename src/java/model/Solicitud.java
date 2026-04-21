package model;

public class Solicitud {
    private int    idSolicitud;
    private int    idUsuario;
    private String tipo;
    private String fechaInicio;
    private String fechaFin;
    private String motivo;
    private String turnoInicial;
    private String turnoNuevo;
    private String justificacion;
    private String estado;
    private String comentario;
    private String fechaCreacion;

    public int    getIdSolicitud()   { return idSolicitud; }
    public void   setIdSolicitud(int v)    { this.idSolicitud = v; }
    public int    getIdUsuario()     { return idUsuario; }
    public void   setIdUsuario(int v)      { this.idUsuario = v; }
    public String getTipo()          { return tipo; }
    public void   setTipo(String v)        { this.tipo = v; }
    public String getFechaInicio()   { return fechaInicio; }
    public void   setFechaInicio(String v) { this.fechaInicio = v; }
    public String getFechaFin()      { return fechaFin; }
    public void   setFechaFin(String v)    { this.fechaFin = v; }
    public String getMotivo()        { return motivo; }
    public void   setMotivo(String v)      { this.motivo = v; }
    public String getTurnoInicial()  { return turnoInicial; }
    public void   setTurnoInicial(String v){ this.turnoInicial = v; }
    public String getTurnoNuevo()    { return turnoNuevo; }
    public void   setTurnoNuevo(String v)  { this.turnoNuevo = v; }
    public String getJustificacion() { return justificacion; }
    public void   setJustificacion(String v){ this.justificacion = v; }
    public String getEstado()        { return estado; }
    public void   setEstado(String v)      { this.estado = v; }
    public String getComentario()    { return comentario; }
    public void   setComentario(String v)  { this.comentario = v; }
    public String getFechaCreacion() { return fechaCreacion; }
    public void   setFechaCreacion(String v){ this.fechaCreacion = v; }
}