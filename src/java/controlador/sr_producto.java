package controlador;

import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.file.Paths;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.util.HashMap;
import modelo.Producto;

// Quité la anotación @WebServlet porque usas web.xml
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 10,     // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class sr_producto extends HttpServlet {

    Producto producto;

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        producto = new Producto();

        String accion = request.getParameter("btn");

        if (accion != null) {
            // === 1. Llenar datos que no cambian ===
            producto.setProducto(request.getParameter("txt_producto"));
            producto.setId_marca(Integer.parseInt(request.getParameter("drop_marca")));
            producto.setDescripcion(request.getParameter("txt_descripcion"));
            producto.setPrecio_costo(Double.parseDouble(request.getParameter("txt_costo")));
            producto.setPrecio_venta(Double.parseDouble(request.getParameter("txt_venta")));
            producto.setExistencia(Integer.parseInt(request.getParameter("txt_existencia")));

            // === 2. LÓGICA DE IMAGEN ===
            
            String tipoImagen = request.getParameter("tipo_imagen"); // "file" o "url"
            String urlImagen = ""; // Esta será la variable final a guardar

            if ("url".equals(tipoImagen)) {
                // Opción A: El usuario pegó una URL
                urlImagen = request.getParameter("txt_imagen_url");
            
            } else {
                // Opción B: El usuario usó "Subir Archivo"
                
                // 1. CAMBIO: Ruta "hardcodeada" a tu carpeta de proyecto
                // ¡¡IMPORTANTE: Usa dobles barras \\ para las rutas en Java!!
                String uploadPath = "C:\\Users\\etzan\\Documents\\NetBeansProjects\\Sistema3\\web\\assets\\img\\productos";
                
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs();

                String nombreArchivo = "";
                Part filePart = request.getPart("file_imagen");

                if (filePart != null && filePart.getSize() > 0) {
                    // B.1: El usuario subió un archivo NUEVO
                    nombreArchivo = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                    String filePath = uploadPath + File.separator + nombreArchivo;
                    filePart.write(filePath);
                    
                    // 2. CAMBIO: La ruta en la BD sigue siendo la misma (correcta)
                    urlImagen = "assets/img/productos/" + nombreArchivo; 
                
                } else if (accion.equals("Actualizar")) {
                    // B.2: NO subió archivo, pero está actualizando
                    urlImagen = request.getParameter("txt_imagen_actual");
                }
            }

            producto.setImagen_url(urlImagen);

            // === 3. Lógica CRUD (no cambia) ===
            HashMap<String, String> resultado = new HashMap<>();

            switch (accion) {
                case "Agregar":
                    resultado = producto.insertar();
                    break;
                case "Actualizar":
                    if (request.getParameter("id_producto") != null) {
                        producto.setId_producto(Integer.parseInt(request.getParameter("id_producto")));
                        resultado = producto.actualizar();
                    }
                    break;
                case "Eliminar":
                    if (request.getParameter("id_producto") != null) {
                        producto.setId_producto(Integer.parseInt(request.getParameter("id_producto")));
                        resultado = producto.eliminar();
                    }
                    break;
            }
            
            response.sendRedirect("views/productos.jsp");
        } else {
            try (PrintWriter out = response.getWriter()) {
                out.println("<h3>No se recibió ninguna acción válida.</h3>");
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

    @Override
    public String getServletInfo() {
        return "Servlet para el manejo de productos con subida de imágenes";
    }
}