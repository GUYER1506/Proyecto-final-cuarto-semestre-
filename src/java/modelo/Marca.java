/* Reemplaza todo el contenido de modelo/Marca.java con esto */
package modelo;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import utils.ConexionDB;

public class Marca {

    // 1. CAMBIO: Renombrada la variable
    private int idmarca;
    private String marca;
    // No necesitamos 'private ConexionDB cn;' aquí

    // Constructores
    public Marca() {}

    // 2. CAMBIO: Renombrado el parámetro
    public Marca(int idmarca, String marca) {
        this.idmarca = idmarca;
        this.marca = marca;
    }

    // Getters y Setters
    // 3. CAMBIO: Renombrados los Getters/Setters
    public int getIdmarca() {
        return idmarca;
    }

    public void setIdmarca(int idmarca) {
        this.idmarca = idmarca;
    }

    public String getMarca() {
        return marca;
    }

    public void setMarca(String marca) {
        this.marca = marca;
    }

    // ==========================================================
    // MÉTODOS CRUD (Corregidos con try-with-resources)
    // ==========================================================

    /**
     * 🔹 LEER TODAS LAS MARCAS
     */
    public List<Marca> leer() {
        List<Marca> lista = new ArrayList<>();
        String sql = "SELECT * FROM marcas ORDER BY marca";

        try (Connection con = new ConexionDB().getConexion();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Marca m = new Marca();
                // 4. CAMBIO: Usar 'idmarca' y el setter 'setIdmarca'
                m.setIdmarca(rs.getInt("idmarca"));
                m.setMarca(rs.getString("marca"));
                lista.add(m);
            }
        } catch (SQLException e) {
            System.out.println("Error al leer marcas: " + e.getMessage());
        }
        return lista; // Devuelve la lista (llena o vacía)
    }

    /** 🔹 INSERTAR MARCA */
    public HashMap<String, String> insertar() {
        HashMap<String, String> resultado = new HashMap<>();
        String sql = "INSERT INTO marcas(marca) VALUES (?);";

        // (Este método no usa el ID, así que no tiene cambios)
        try (Connection con = new ConexionDB().getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, this.getMarca());
            ps.executeUpdate();

            resultado.put("resultado", "1");
            resultado.put("mensaje", "Marca agregada correctamente");
        } catch (SQLException e) {
            resultado.put("resultado", "0");
            resultado.put("mensaje", "Error al insertar marca: " + e.getMessage());
        }
        return resultado;
    }

    /** 🔹 ACTUALIZAR MARCA */
    public HashMap<String, String> actualizar() {
        HashMap<String, String> resultado = new HashMap<>();
        // 5. CAMBIO: SQL usa 'idmarca'
        String sql = "UPDATE marcas SET marca = ? WHERE idmarca = ?;";

        try (Connection con = new ConexionDB().getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, this.getMarca());
            // 6. CAMBIO: Usar el getter 'getIdmarca'
            ps.setInt(2, this.getIdmarca());
            ps.executeUpdate();

            resultado.put("resultado", "1");
            resultado.put("mensaje", "Marca actualizada correctamente");
        } catch (SQLException e) {
            resultado.put("resultado", "0");
            resultado.put("mensaje", "Error al actualizar marca: " + e.getMessage());
        }
        return resultado;
    }

    /** 🔹 ELIMINAR MARCA */
    public HashMap<String, String> eliminar() {
        HashMap<String, String> resultado = new HashMap<>();
        // 7. CAMBIO: SQL usa 'idmarca'
        String sql = "DELETE FROM marcas WHERE idmarca = ?;";

        try (Connection con = new ConexionDB().getConexion();
             PreparedStatement ps = con.prepareStatement(sql)) {

            // 8. CAMBIO: Usar el getter 'getIdmarca'
            ps.setInt(1, this.getIdmarca());
            ps.executeUpdate();

            resultado.put("resultado", "1");
            resultado.put("mensaje", "Marca eliminada correctamente");
        } catch (SQLException e) {
            resultado.put("resultado", "0");
            if (e.getErrorCode() == 1451) { // Error de Llave Foránea
                resultado.put("mensaje", "Error: No se puede eliminar la marca porque está siendo usada por productos.");
            } else {
                resultado.put("mensaje", "Error al eliminar marca: " + e.getMessage());
            }
        }
        return resultado;
    }
}