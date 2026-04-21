package dao;

import config.ConexionDB;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class DepartamentoDAO {

    public List<String> listarActivos() {
        List<String> lista = new ArrayList<String>();
        try {
            Connection conn = new ConexionDB().getConnection();
            PreparedStatement ps = conn.prepareStatement(
                "SELECT nombre_departamento FROM departamento " +
                "WHERE estado = 'Activo' ORDER BY nombre_departamento ASC");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                lista.add(rs.getString("nombre_departamento"));
            }
            rs.close(); ps.close(); conn.close();
        } catch (Exception e) {
            System.err.println("Error DepartamentoDAO.listarActivos: " + e);
        }
        return lista;
    }
}