<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Category" %>
<%@ page import="Services.CategoryServices" %>
<%@ page import="java.util.List" %>
<!--
  Trang quản lý danh mục sản phẩm cho Admin. Dữ liệu do Controllers.CategoryServlet nạp sẵn.
  Form thêm/sửa nằm ngay trên cùng trang (không tách trang riêng vì chỉ có 1 field).
-->
<%
    String editIdParam = request.getParameter("edit");
    Category editingCategory = null;
    if (editIdParam != null && !editIdParam.isBlank()) {
        try {
            editingCategory = new CategoryServices().getById(Integer.parseInt(editIdParam));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    boolean isEdit = (editingCategory != null);

    List<Category> categories = (List<Category>) request.getAttribute("categories");
    if (categories == null) {
        // Trang được mở trực tiếp (VD: link "Sửa" trỏ thẳng ?edit=..) chứ không qua CategoryServlet
        // forward -> tự lấy danh sách để bảng vẫn hiển thị đầy đủ.
        try {
            categories = new CategoryServices().getAll();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Danh mục - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/CategoryServlet" style="max-width:420px;">
        <% if (isEdit) { %>
        <input type="hidden" name="categoryID" value="<%= editingCategory.getCategoryID() %>">
        <% } %>
        <div class="form-row">
            <label for="categoryName"><%= isEdit ? "Sửa danh mục #" + editingCategory.getCategoryID() : "Thêm danh mục mới" %></label>
            <input type="text" id="categoryName" name="categoryName"
                   value="<%= isEdit ? editingCategory.getCategoryName() : "" %>"
                   placeholder="VD: Đồ chơi giáo dục" required>
        </div>
        <div class="form-actions">
            <button type="submit" class="btn-primary"><%= isEdit ? "Lưu thay đổi" : "Thêm danh mục" %></button>
            <% if (isEdit) { %>
            <a href="${pageContext.request.contextPath}/admin/CategoryServlet">Hủy</a>
            <% } %>
        </div>
    </form>

    <table class="data-table" style="margin-top:22px;">
        <thead>
        <tr>
            <th>ID</th>
            <th>Tên danh mục</th>
            <th>Số sản phẩm</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            if (categories == null || categories.isEmpty()) {
        %>
        <tr>
            <td colspan="4" class="empty-row">Chưa có danh mục nào.</td>
        </tr>
        <%
            } else {
                CategoryServices countSVc = new CategoryServices();
                for (Category c : categories) {
                    int productCount = 0;
                    try { productCount = countSVc.countProductsInCategory(c.getCategoryID()); } catch (Exception e) { e.printStackTrace(); }
        %>
        <tr>
            <td>#<%= c.getCategoryID() %></td>
            <td><%= c.getCategoryName() %></td>
            <td><%= productCount %></td>
            <td class="actions">
                <a href="${pageContext.request.contextPath}/admin/categories.jsp?edit=<%= c.getCategoryID() %>">Sửa</a>
                <a href="${pageContext.request.contextPath}/admin/CategoryServlet?action=delete&id=<%= c.getCategoryID() %>"
                   class="link-danger"
                   onclick="return confirm('Xoá danh mục #<%= c.getCategoryID() %>? Chỉ xoá được nếu không còn sản phẩm nào.');">Xóa</a>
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
