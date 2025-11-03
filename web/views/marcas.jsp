<%@ include file="../WEB-INF/jwtFilter.jsp" %>
<%-- 1. CORRECCIÓN: Importamos el Modelo 'Marca' --%>
<%@ page import="modelo.Marca, java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="../includes/menu.jsp" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Mantenimiento de Marcas</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <style>
        body { background-color: #f8f9fa; }
        .main-content { margin-left: 250px; padding: 25px; }
        .table th, .table td { vertical-align: middle; }
    </style>
</head>

<body>
<div class="main-content">
    <div class="card shadow-lg">
        <div class="card-header bg-primary text-white d-flex justify-content-between align-items-center">
            <h4 class="mb-0"><i class="bi bi-tag-fill"></i> Marcas de Productos</h4>
            <button class="btn btn-success" onclick="nuevaMarca()">
                <i class="bi bi-plus-circle"></i> Nueva Marca
            </button>
        </div>

        <div class="card-body">
            
            <%-- (El código de 'errorMsg' no cambia) --%>
            <%
                String errorMsg = (String) session.getAttribute("errorMsg");
                if (errorMsg != null) {
            %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            <%
                session.removeAttribute("errorMsg");
                }
            %>

            <div class="table-responsive">
                <table class="table table-hover table-striped align-middle text-center" id="tablaMarcas">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Marca</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            // 2. CORRECCIÓN: Usamos el Modelo (ahora funcional)
                            Marca m = new Marca();
                            List<Marca> lista = m.leer();
                            for (Marca marca : lista) {
                        %>
                        <tr>
                            <%-- 3. CORRECCIÓN: Usamos el getter 'getIdmarca()' --%>
                            <td><%= marca.getIdmarca() %></td>
                            <td><%= marca.getMarca() %></td>
                            <td>
                                <button class="btn btn-warning btn-sm" 
                                        <%-- 4. CORRECCIÓN: Usamos el getter 'getIdmarca()' --%>
                                        onclick="editarMarca('<%= marca.getIdmarca() %>', '<%= marca.getMarca() %>')">
                                    <i class="bi bi-pencil-square"></i> Editar
                                </button>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="modalMarca" tabindex="-1" data-bs-backdrop="static">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <form action="../sr_marca" method="post" id="formMarca">
                <div class="modal-header bg-success text-white">
                    <h5 class="modal-title" id="tituloModal"><i class="bi bi-tag"></i> Nueva Marca</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body">
                    <%-- 5. CORRECCIÓN: 'name' y 'id' son 'idmarca' --%>
                    <input type="hidden" name="idmarca" id="idmarca">

                    <div class="mb-3">
                        <label for="txt_marca" class="form-label">Nombre de la Marca</label>
                        <input type="text" name="txt_marca" id="txt_marca" class="form-control" required>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="submit" name="btn" value="Agregar" id="btnGuardar" class="btn btn-primary">💾 Guardar</button>
                    <button type="submit" name="btn" value="Actualizar" id="btnActualizar" class="btn btn-warning d-none">🔄 Actualizar</button>
                    <button type="submit" name="btn" value="Eliminar" id="btnEliminar" class="btn btn-danger d-none" 
                            onclick="return confirm('¿Está seguro de eliminar esta marca? Esta acción no se puede deshacer.')">
                        🗑️ Eliminar
                    </button>
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const modalMarca = new bootstrap.Modal(document.getElementById('modalMarca'));

    // 🟢 Nueva marca
    function nuevaMarca() {
        $("#tituloModal").text("Nueva Marca");
        $("#formMarca")[0].reset();
        <%-- 6. CORRECCIÓN: el ID del input es 'idmarca' --%>
        $("#idmarca").val("");
        
        $("#btnGuardar").removeClass("d-none");
        $("#btnActualizar, #btnEliminar").addClass("d-none");
        
        modalMarca.show();
    }

    // 🟡 Editar marca
    function editarMarca(id, marca) {
        $("#tituloModal").text("Editar Marca");
        <%-- 7. CORRECCIÓN: el ID del input es 'idmarca' --%>
        $("#idmarca").val(id);
        $("#txt_marca").val(marca);

        $("#btnGuardar").addClass("d-none");
        $("#btnActualizar, #btnEliminar").removeClass("d-none");
        
        modalMarca.show();
    }
</script>
</body>
</html>