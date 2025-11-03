<%@ include file="../WEB-INF/jwtFilter.jsp" %>
<%@ page import="modelo.Producto,modelo.Marca,java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="../includes/menu.jsp" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mantenimiento de Productos</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <style>
        body { background-color: #f8f9fa; }
        .main-content { margin-left: 250px; padding: 25px; }
        tr:hover { background-color: #e8f4ff; cursor: pointer; }
        .product-img { max-width: 80px; height: 80px; object-fit: cover; border-radius: 8px; }
        .product-img-preview { max-width: 200px; max-height: 200px; border-radius: 10px; margin-top: 10px; }
    </style>
</head>

<body>
<%
    String path = request.getContextPath();
%>

<div class="main-content">
    <div class="card shadow-lg">
        <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center">
            <h4 class="mb-0"><i class="bi bi-box-seam"></i> Productos</h4>
            <button class="btn btn-success" onclick="nuevoProducto()">
                <i class="bi bi-plus-circle"></i> Nuevo Producto
            </button>
        </div>

        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover table-striped align-middle text-center" id="tablaProductos">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Imagen</th>
                            <th>Producto</th>
                            <th>Marca</th>
                            <th>Descripción</th>
                            <th>Precio Costo</th>
                            <th>Precio Venta</th>
                            <th>Existencia</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Producto p = new Producto();
                            List<Producto> lista = p.leer();
                            for (Producto prod : lista) {
                        %>
                        <tr onclick="editarProducto(this)"
                            data-id="<%= prod.getId_producto() %>"
                            data-producto="<%= prod.getProducto() %>"
                            data-marca="<%= prod.getId_marca() %>" 
                            data-descripcion="<%= prod.getDescripcion() %>"
                            data-imagen="<%= (prod.getImagen_url() != null ? prod.getImagen_url() : "") %>"
                            data-costo="<%= prod.getPrecio_costo() %>"
                            data-venta="<%= prod.getPrecio_venta() %>"
                            data-existencia="<%= prod.getExistencia() %>">
                            
                            <td><%= prod.getId_producto() %></td>
                            <td>
                                <%-- 1. CAMBIO: Lógica de imagen mejorada para manejar URLs y archivos --%>
                                <% if (prod.getImagen_url() != null && !prod.getImagen_url().isEmpty()) { 
                                        String img_src = prod.getImagen_url();
                                        // Si no es una URL externa, añade el 'path'
                                        if (!img_src.startsWith("http")) {
                                            img_src = path + "/" + img_src;
                                        }
                                %>
                                    <img src="<%= img_src %>" class="product-img" alt="<%= prod.getProducto() %>">
                                <% } else { %>
                                    <span class="text-muted">Sin imagen</span>
                                <% } %>
                            </td>
                            <td><%= prod.getProducto() %></td>
                            <td><%= (prod.getMarca() != null ? prod.getMarca() : "N/A") %></td>
                            <td><%= prod.getDescripcion() %></td>
                            <td>Q<%= String.format("%.2f", prod.getPrecio_costo()) %></td>
                            <td>Q<%= String.format("%.2f", prod.getPrecio_venta()) %></td>
                            <td><%= prod.getExistencia() %></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalProducto" tabindex="-1" data-bs-backdrop="static">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content">
            <form action="../sr_producto" method="post" id="formProducto" enctype="multipart/form-data">
                <div class="modal-header bg-success text-white">
                    <h5 class="modal-title" id="tituloModal"><i class="bi bi-box-seam"></i> Nuevo Producto</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body">
                    <input type="hidden" name="id_producto" id="id_producto">
                    
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label">Nombre del Producto</label>
                            <input type="text" name="txt_producto" id="txt_producto" class="form-control" required>
                        </div>
                        
                        <div class="col-md-6">
                            <label class="form-label">Marca</label>
                            <select name="drop_marca" id="drop_marca" class="form-select" required>
                                <option value="">Seleccione una marca</option>
                                <%
                                    Marca m = new Marca();
                                    List<Marca> marcas = m.leer();
                                    for (Marca marca : marcas) {
                                %>
                                    <option value="<%= marca.getIdmarca() %>"><%= marca.getMarca() %></option>
                                <% } %>
                            </select>
                        </div>
                        
                        <div class="col-md-12">
                            <label class="form-label">Descripción</label>
                            <textarea name="txt_descripcion" id="txt_descripcion" class="form-control" rows="3"></textarea>
                        </div>

                        <%-- 2. CAMBIO: Sección de Imagen rediseñada --%>
                        <div class="col-md-12">
                            <label class="form-label">Imagen del Producto</label>
                            <div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="radio" name="tipo_imagen" id="radio_file" value="file" checked>
                                    <label class="form-check-label" for="radio_file">Subir Archivo</label>
                                </div>
                                <div class="form-check form-check-inline">
                                    <input class="form-check-input" type="radio" name="tipo_imagen" id="radio_url" value="url">
                                    <label class="form-check-label" for="radio_url">Pegar URL</label>
                                </div>
                            </div>

                            <div id="campo_file" class="mt-2">
                                <input type="file" name="file_imagen" id="file_imagen" class="form-control" accept="image/*">
                                <input type="hidden" name="txt_imagen_actual" id="txt_imagen_actual"> 
                            </div>

                            <div id="campo_url" class="mt-2" style="display: none;">
                                <input type="text" name="txt_imagen_url" id="txt_imagen_url" class="form-control" placeholder="https://ejemplo.com/imagen.png">
                            </div>
                            
                            <img id="imgPreview" class="product-img-preview d-none mt-2">
                        </div>


                        <div class="col-md-4">
                            <label class="form-label">Precio Costo</label>
                            <input type="number" name="txt_costo" id="txt_costo" class="form-control" step="0.01" min="0" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Precio Venta</label>
                            <input type="number" name="txt_venta" id="txt_venta" class="form-control" step="0.01" min="0" required>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label">Existencia</label>
                            <input type="number" name="txt_existencia" id="txt_existencia" class="form-control" min="0" required>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="submit" name="btn" value="Agregar" id="btnGuardar" class="btn btn-primary">💾 Guardar</button>
                    <button type="submit" name="btn" value="Actualizar" id="btnActualizar" class="btn btn-warning d-none">🔄 Actualizar</button>
                    <button type="submit" name="btn" value="Eliminar" id="btnEliminar" class="btn btn-danger d-none" onclick="return confirm('¿Eliminar este producto?')">🗑️ Eliminar</button>
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<%-- 3. CAMBIO: JavaScript actualizado para manejar los radios y la vista previa de URL --%>
<script>
    let modalProducto;

    $(document).ready(function() {
        
        modalProducto = new bootstrap.Modal(document.getElementById('modalProducto'));

        // --- Listeners para la Lógica de Imagen ---

        // Listener para los radio buttons
        $('input[name="tipo_imagen"]').on('change', function() {
            if (this.value === 'file') {
                $('#campo_file').show();
                $('#campo_url').hide();
                $('#txt_imagen_url').val(''); // Limpiar URL si cambian a archivo
            } else {
                $('#campo_file').hide();
                $('#campo_url').show();
                $('#file_imagen').val(null); // Limpiar archivo si cambian a URL
            }
            $("#imgPreview").addClass("d-none").attr("src", ""); // Ocultar vista previa
        });

        // Listener para vista previa (Archivo)
        $("#file_imagen").on("change", function(){
            const file = this.files[0];
            if(file){
                const reader = new FileReader();
                reader.onload = function(e){
                    $("#imgPreview").attr("src", e.target.result).removeClass("d-none");
                }
                reader.readAsDataURL(file);
            } else {
                $("#imgPreview").addClass("d-none");
            }
        });

        // Listener para vista previa (URL)
        $("#txt_imagen_url").on("paste keyup", function() {
            const url = $(this).val();
            if (url && (url.startsWith('http://') || url.startsWith('https://'))) {
                 $("#imgPreview").attr("src", url).removeClass("d-none");
            } else {
                 $("#imgPreview").addClass("d-none");
            }
        });
    });

    // 🟢 Nuevo producto
    function nuevoProducto(){
        $("#tituloModal").text("Nuevo Producto");
        $("#formProducto")[0].reset();
        $("#id_producto").val("");
        
        // Resetear la lógica de imagen
        $('#radio_file').prop('checked', true);
        $('#campo_file').show();
        $('#campo_url').hide();
        $("#imgPreview").addClass("d-none").attr("src", "");
        $("#txt_imagen_actual").val("");

        $("#btnGuardar").removeClass("d-none");
        $("#btnActualizar, #btnEliminar").addClass("d-none");
        modalProducto.show();
    }

    // 🟡 Editar producto
    function editarProducto(fila){
        $("#tituloModal").text("Editar Producto");
        
        // Llenar datos básicos
        $("#id_producto").val(fila.dataset.id);
        $("#txt_producto").val(fila.dataset.producto);
        $("#drop_marca").val(fila.dataset.marca);
        $("#txt_descripcion").val(fila.dataset.descripcion);
        $("#txt_costo").val(fila.dataset.costo);
        $("#txt_venta").val(fila.dataset.venta);
        $("#txt_existencia").val(fila.dataset.existencia);

        // --- Lógica de Imagen para EDITAR ---
        const imgUrl = fila.dataset.imagen;
        
        // Guardar la URL/path actual en el hidden
        $("#txt_imagen_actual").val(imgUrl);
        $("#txt_imagen_url").val(""); // Limpiar campo URL
        $("#file_imagen").val(null);  // Limpiar campo file

        if (imgUrl && imgUrl.startsWith('http')) {
            // Es una URL externa
            $('#radio_url').prop('checked', true);
            $('#campo_file').hide();
            $('#campo_url').show();
            $("#txt_imagen_url").val(imgUrl); // Poner la URL en el campo
            $("#imgPreview").attr("src", imgUrl).removeClass("d-none");
        } else {
            // Es un archivo subido (o no hay)
            $('#radio_file').prop('checked', true);
            $('#campo_file').show();
            $('#campo_url').hide();
            
            if (imgUrl && imgUrl !== "null" && imgUrl !== "") {
                // Mostrar vista previa del archivo local
                $("#imgPreview").attr("src", "<%= path %>/" + imgUrl).removeClass("d-none");
            } else {
                // No hay imagen
                $("#imgPreview").addClass("d-none");
            }
        }

        $("#btnGuardar").addClass("d-none");
        $("#btnActualizar, #btnEliminar").removeClass("d-none");
        modalProducto.show();
    }
</script>
</body>
</html>