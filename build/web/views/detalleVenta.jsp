<%@ page import="java.sql.*, utils.ConexionDB" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%-- 
    Este es un FRAGMENTO de HTML. 
    Se carga dentro del modal de 'ventas.jsp'.
    No debe contener <html>, <head> o <body>.
--%>

<%
    // 1. CORRECCIÓN: El parámetro se llama "idVenta" (de ventas.jsp), no "id_venta"
    String idVenta = request.getParameter("idVenta");

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // 2. CORRECCIÓN: Validar que el ID no sea nulo o vacío
    if (idVenta == null || idVenta.trim().isEmpty()) {
        out.println("<div class='alert alert-danger'>Error: No se especificó un ID de venta.</div>");
    } else {
        try {
            con = new ConexionDB().getConexion();
            int ventaID = Integer.parseInt(idVenta);

            // --- 1. Consulta de Datos Generales ---
            ps = con.prepareStatement(
                "SELECT v.no_factura, v.serie, v.fecha_venta, v.total, " +
                "c.nombres AS cliente_nombre, c.apellidos AS cliente_apellido, c.nit, " +
                "e.nombres AS empleado_nombre, e.apellidos AS empleado_apellido " +
                "FROM ventas v " +
                "INNER JOIN clientes c ON v.id_cliente = c.id_cliente " +
                // 3. CORRECCIÓN: LEFT JOIN para evitar fallos si el empleado no existe
                "LEFT JOIN empleados e ON v.id_empleado = e.id_empleado " +
                "WHERE v.id_venta = ?"
            );
            ps.setInt(1, ventaID);
            rs = ps.executeQuery();

            if (rs.next()) {
%>
                <div class="border rounded p-3 mb-4 bg-light">
                    <h6 class="text-primary mb-3"><i class="bi bi-info-circle"></i> Datos de la Venta</h6>
                    <div class="row">
                        <div class="col-md-3"><strong>No. Factura:</strong> <%= rs.getString("no_factura") %></div>
                        <div class="col-md-3"><strong>Serie:</strong> <%= rs.getString("serie") %></div>
                        <div class="col-md-3"><strong>Fecha:</strong> <%= rs.getTimestamp("fecha_venta") %></div>
                        <div class="col-md-3"><strong>Total Venta:</strong> Q <%= String.format("%.2f", rs.getDouble("total")) %></div>
                    </div>
                    <div class="row mt-3">
                        <div class="col-md-4"><strong>Cliente:</strong> <%= rs.getString("cliente_nombre") %> <%= rs.getString("cliente_apellido") %></div>
                        <div class="col-md-4"><strong>NIT:</strong> <%= rs.getString("nit") %></div>
                        <%-- 4. MEJORA: Manejar el caso de empleado nulo (por el LEFT JOIN) --%>
                        <div class="col-md-4"><strong>Empleado:</strong> 
                            <%= (rs.getString("empleado_nombre") != null ? rs.getString("empleado_nombre") : "N/A") %> 
                            <%= (rs.getString("empleado_apellido") != null ? rs.getString("empleado_apellido") : "") %>
                        </div>
                    </div>
                </div>
<%
            } else {
                 out.println("<div class='alert alert-warning'>No se encontraron datos para la venta ID: " + ventaID + "</div>");
            }
            
            // 4. CORRECCIÓN: Cerrar los primeros recursos antes de la siguiente consulta
            if (rs != null) rs.close();
            if (ps != null) ps.close();

            // --- 2. Consulta de Detalle de Productos ---
%>
            <h6 class="text-secondary mb-3"><i class="bi bi-box-seam"></i> Productos Vendidos</h6>
            <table class="table table-bordered table-striped align-middle">
                <thead class="text-center">
                    <tr>
                        <th>Producto</th>
                        <th>Cantidad</th>
                        <th>Precio Unitario (Q)</th>
                        <th>Subtotal (Q)</th>
                    </tr>
                </thead>
                <tbody>
<%
            ps = con.prepareStatement(
                "SELECT p.producto, d.cantidad, d.precio_unitario, d.subtotal " +
                "FROM ventas_detalle d " +
                "INNER JOIN productos p ON d.id_producto = p.id_producto " +
                "WHERE d.id_venta = ?"
            );
            ps.setInt(1, ventaID);
            rs = ps.executeQuery();

            double total = 0;
            boolean hayDetalles = false;
            while (rs.next()) {
                hayDetalles = true;
                total += rs.getDouble("subtotal");
%>
                    <tr>
                        <td><%= rs.getString("producto") %></td>
                        <td class="text-center"><%= rs.getInt("cantidad") %></td>
                        <td class="text-end">Q <%= String.format("%.2f", rs.getDouble("precio_unitario")) %></td>
                        <td class="text-end">Q <%= String.format("%.2f", rs.getDouble("subtotal")) %></td>
                    </tr>
<%
            } // fin while
            if (!hayDetalles) {
                out.println("<tr><td colspan='4' class='text-center text-muted'>No se encontraron productos para esta venta.</td></tr>");
            }
%>
                </tbody>
<%          
            // Solo mostrar el pie de página si hay detalles
            if (hayDetalles) {
%>
                <tfoot>
                    <tr>
                        <td colspan="3" class="text-end">Total:</td>
                        <td class="text-end">Q <%= String.format("%.2f", total) %></td>
                    </tr>
                </tfoot>
<%
            }
%>
            </table>
<%
        } catch (Exception e) {
            out.println("<div class='alert alert-danger'>Error al cargar el detalle: " + e.getMessage() + "</div>");
            e.printStackTrace(); // Útil para depurar en la consola del servidor
        } finally {
            // 4. CORRECCIÓN: Asegurar que TODOS los recursos se cierren
            if (rs != null) try { rs.close(); } catch (SQLException ex) {}
            if (ps != null) try { ps.close(); } catch (SQLException ex) {}
            if (con != null) try { con.close(); } catch (SQLException ex) {}
        }
    } // fin del 'else' (validación de idVenta)
%>