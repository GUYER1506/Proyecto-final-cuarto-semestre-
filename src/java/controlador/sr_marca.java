package controlador;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.HashMap;
import modelo.Marca;

@WebServlet(name = "sr_marca", urlPatterns = {"/sr_marca"})
public class sr_marca extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        String accion = request.getParameter("btn");
        
        // Objeto Marca
        Marca marca = new Marca();

        if (accion != null) {
            // Poblar objeto con datos del formulario
            marca.setMarca(request.getParameter("txt_marca"));
            
            // 1. CAMBIO: El parámetro del formulario ahora es 'idmarca'
            String idMarcaStr = request.getParameter("idmarca"); 
            
            if (idMarcaStr != null && !idMarcaStr.isEmpty()) {
                // 2. CAMBIO: El método del modelo ahora es 'setIdmarca'
                marca.setIdmarca(Integer.parseInt(idMarcaStr)); 
            }

            HashMap<String, String> resultado;

            switch (accion) {
                case "Agregar":
                    resultado = marca.insertar();
                    // Opcional: Podrías enviar 'resultado' como un atributo
                    break;
                case "Actualizar":
                    resultado = marca.actualizar();
                    break;
                case "Eliminar":
                    resultado = marca.eliminar();
                    // Aquí podrías querer enviar un mensaje de error si no se pudo eliminar
                    if ("0".equals(resultado.get("resultado"))) {
                        // Guardar el mensaje de error en la sesión para mostrarlo
                        request.getSession().setAttribute("errorMsg", resultado.get("mensaje"));
                    }
                    break;
            }

            // Redirigir siempre a la vista
            response.sendRedirect("views/marcas.jsp");

        } else {
            // Acción no válida
             try (PrintWriter out = response.getWriter()) {
                out.println("<h3>Acción no válida.</h3>");
             }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}