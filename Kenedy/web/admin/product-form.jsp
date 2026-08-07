<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Product" %>
<%@ page import="Services.ProductServices" %>
<%@ page import="Models.Category" %>
<%@ page import="Services.CategoryServices" %>
<%@ page import="java.util.List" %>
<!--
  GHI CHÚ:
  - Form này dùng chung cho cả THÊM và SỬA sản phẩm.
  - Khi sửa (?id=...), trang tự gọi ProductServices.getById() để lấy dữ liệu cũ điền sẵn vào form
    (không cần servlet trung gian, tương tự cách checkout.jsp/profile.jsp tự gọi Service).
  - Ảnh: cho phép chọn file thật từ máy (input type=file), servlet ProductSaveServlet sẽ lưu file
    vào assets/img/products/ trên server. Nếu đang sửa và không chọn ảnh mới, giữ nguyên ảnh cũ
    (qua field ẩn existingImageURL).
-->
<%
    String idParam = request.getParameter("id");
    Product product = null;
    if (idParam != null && !idParam.isBlank()) {
        try {
            product = new ProductServices().getById(Integer.parseInt(idParam));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    boolean isEdit = (product != null);

    List<Category> categoryList = new java.util.ArrayList<>();
    try {
        categoryList = new CategoryServices().getAll();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm / Sửa sản phẩm - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/ProductSaveServlet" enctype="multipart/form-data">

        <% if (isEdit) { %>
        <input type="hidden" name="productID" value="<%= product.getProductID() %>">
        <input type="hidden" name="existingImageURL" value="<%= product.getImageURL() != null ? product.getImageURL() : "" %>">
        <% } %>

        <div class="form-row">
            <label for="productName">Tên sản phẩm</label>
            <input type="text" id="productName" name="productName"
                   value="<%= isEdit ? product.getProductName() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="description">Mô tả</label>
            <textarea id="description" name="description" rows="4"><%= isEdit && product.getDescription() != null ? product.getDescription() : "" %></textarea>
        </div>

        <div class="form-row">
            <label for="price">Giá bán (đ)</label>
            <input type="number" id="price" name="price" min="0" step="1000"
                   value="<%= isEdit ? product.getPrice() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="quantity">Số lượng tồn kho</label>
            <input type="number" id="quantity" name="quantity" min="0"
                   value="<%= isEdit ? product.getQuantity() : 0 %>" required>
        </div>

        <div class="form-row">
            <label for="imageFile">Ảnh sản phẩm</label>
            <% if (isEdit && product.getImageURL() != null && !product.getImageURL().isEmpty()) { %>
                <img src="${pageContext.request.contextPath}<%= product.getImageURL() %>"
                     alt="" style="width:90px;height:90px;object-fit:cover;border-radius:4px;border:1px solid #dde1e8;display:block;margin-bottom:8px;">
                <p style="font-size:12px;color:#7a8095;margin:0 0 8px;">Ảnh hiện tại. Chọn file mới bên dưới nếu muốn thay.</p>
            <% } %>
            <input type="file" id="imageFile" name="imageFile" accept="image/*">
        </div>

        <div class="form-row">
            <label for="categoryID">Danh mục</label>
            <select id="categoryID" name="categoryID" required>
                <% if (categoryList.isEmpty()) { %>
                <option value="">-- Chưa có danh mục nào, vào mục "Danh mục" để thêm --</option>
                <% } %>
                <% for (Category c : categoryList) { %>
                <option value="<%= c.getCategoryID() %>" <%= (isEdit && product.getCategoryID() == c.getCategoryID()) ? "selected" : "" %>><%= c.getCategoryName() %></option>
                <% } %>
            </select>
        </div>

        <div class="form-row">
            <label for="status">Trạng thái</label>
            <select id="status" name="status">
                <option value="ACTIVE" <%= (!isEdit || "ACTIVE".equals(product.getStatus())) ? "selected" : "" %>>ACTIVE</option>
                <option value="INACTIVE" <%= (isEdit && "INACTIVE".equals(product.getStatus())) ? "selected" : "" %>>INACTIVE</option>
            </select>
        </div>

        <div class="form-actions">
            <button type="submit" class="btn-primary"><%= isEdit ? "Lưu thay đổi" : "Tạo sản phẩm" %></button>
            <a href="${pageContext.request.contextPath}/admin/ProductListServlet">Hủy</a>
        </div>
    </form>
</main>
</body>
</html>
