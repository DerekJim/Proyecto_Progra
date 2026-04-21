package model;

public class Bitacora {
    private int    idBitacora;
    private String login;
    private String fechaHora;
    private String tipoOperacion;
    private String descripcion;

    public Bitacora() {}

    public int    getIdBitacora()     { return idBitacora; }
    public String getLogin()          { return login; }
    public String getFechaHora()      { return fechaHora; }
    public String getTipoOperacion()  { return tipoOperacion; }
    public String getDescripcion()    { return descripcion; }

    public void setIdBitacora(int v)     { this.idBitacora    = v; }
    public void setLogin(String v)       { this.login         = v; }
    public void setFechaHora(String v)   { this.fechaHora     = v; }
    public void setTipoOperacion(String v){ this.tipoOperacion = v; }
    public void setDescripcion(String v) { this.descripcion   = v; }
}