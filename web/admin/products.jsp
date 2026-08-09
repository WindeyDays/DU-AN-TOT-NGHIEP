<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<!--
  Trang danh sách sản phẩm cho Admin.
  Dữ liệu do Controllers.ProductListServlet nạp sẵn (request attribute "products").
-->
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh sách sản phẩm - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <div class="toolbar">
        <a class="btn-primary" href="${pageContext.request.contextPath}/admin/product-form.jsp">+ Thêm sản phẩm</a>
    </div>

    <table class="data-table">
        <thead>
        <tr>
            <th>ID</th>
            <th>Ảnh</th>
            <th>Tên sản phẩm</th>
            <th>Danh mục</th>
            <th>Giá</th>
            <th>Tồn kho</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Product> products = (List<Product>) request.getAttribute("products");
            NumberFormat currency = NumberFormat.getInstance(new Locale("vi", "VN"));

            if (products == null || products.isEmpty()) {
        %>
        <tr>
            <td colspan="8" class="empty-row">Chưa có sản phẩm nào.</td>
        </tr>
        <%
            } else {
                for (Product p : products) {
                    String statusClass = "ACTIVE".equals(p.getStatus()) ? "status-active" : "status-inactive";
                    boolean lowStock = p.getQuantity() <= 5;
        %>
        <tr>
            <td>#<%= p.getProductID() %></td>
            <td>
                <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                    <img class="thumb-cell" src="<%= p.getImageURL() %>" alt="">
                <% } else { %>
                    <span class="thumb-cell-empty">—</span>
                <% } %>
            </td>
            <td><%= p.getProductName() %></td>
            <td><%= p.getCategoryName() != null ? p.getCategoryName() : "#" + p.getCategoryID() %></td>
            <td><%= currency.format(p.getPrice()) %> đ</td>
            <td<%= lowStock ? " class=\"stock-low\"" : "" %>><%= p.getQuantity() %><%= lowStock ? " (sắp hết)" : "" %></td>
            <td><span class="status-badge <%= statusClass %>"><%= p.getStatus() %></span></td>
            <td class="actions">
                <a href="${pageContext.request.contextPath}/admin/product-form.jsp?id=<%= p.getProductID() %>">Sửa</a>
                <a href="${pageContext.request.contextPath}/admin/ProductDeleteServlet?id=<%= p.getProductID() %>"
                   class="link-danger"
                   onclick="return confirm('Xóa sản phẩm #<%= p.getProductID() %>?');">Xóa</a>
            </td>
        </tr>
        <%
                }
            }
        %>
        </tbody>
    </table>
</main>
</body>
</html>
