package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class ConexionDB {

    private static final String URL      = "jdbc:mysql://localhost:3308/nexora?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USUARIO  = "root";
    private static final String PASSWORD = "";
    private static final String DRIVER   = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            // Intentar cargar el driver explícitamente
            Class.forName(DRIVER);
            System.out.println("✅ Driver MySQL registrado correctamente (static block)");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ Error registrando driver: " + e.getMessage());
        }
    }

    public static Connection getConnection() throws SQLException {
        try {
            System.out.println("🔵 Intentando conectar a: " + URL);
            System.out.println("🔵 Usuario: " + USUARIO);
            
            Connection conn = DriverManager.getConnection(URL, USUARIO, PASSWORD);
            System.out.println("✅ CONEXIÓN EXITOSA a la base de datos 'nexora'");
            return conn;
            
        } catch (SQLException e) {
            System.err.println("❌ ERROR DE CONEXIÓN:");
            System.err.println("   Mensaje: " + e.getMessage());
            System.err.println("   Código: " + e.getErrorCode());
            
            if (e.getMessage().contains("Unknown database")) {
                System.err.println("👉 LA BASE DE DATOS 'nexora' NO EXISTE");
                System.err.println("   Verifica en phpMyAdmin cuál es el nombre correcto");
            } else if (e.getMessage().contains("Access denied")) {
                System.err.println("👉 USUARIO O CONTRASEÑA INCORRECTOS");
            } else if (e.getMessage().contains("Connection refused")) {
                System.err.println("👉 MYSQL NO ESTÁ CORRIENDO O PUERTO INCORRECTO");
            }
            
            throw e;
        }
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("✅ Conexión cerrada correctamente");
            } catch (SQLException e) {
                System.err.println("❌ Error al cerrar conexion: " + e.getMessage());
            }
        }
    }
    
    // MÉTODO DE PRUEBA - Ejecuta esto directamente
    public static void main(String[] args) {
        System.out.println("=== PRUEBA DE CONEXIÓN DIRECTA ===");
        try {
            Connection conn = getConnection();
            
            // Verificar que podemos consultar
            java.sql.Statement stmt = conn.createStatement();
            java.sql.ResultSet rs = stmt.executeQuery("SELECT DATABASE() as db");
            if (rs.next()) {
                System.out.println("📊 Conectado a la base de datos: " + rs.getString("db"));
            }
            
            rs.close();
            stmt.close();
            closeConnection(conn);
            
        } catch (SQLException e) {
            System.err.println("❌ PRUEBA FALLÓ: " + e.getMessage());
        }
    }
}