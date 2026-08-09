<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Users" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa tài khoản - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% Users target = (Users) request.getAttribute("target"); %>

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/AccountEditServlet?id=<%= target.getId() %>">
        <input type="hidden" name="id" value="<%= target.getId() %>">

        <div class="form-row">
            <label for="fullName">Họ tên</label>
            <input type="text" id="fullName" name="fullName" value="<%= target.getFullName() != null ? target.getFullName() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="email">Email</label>
            <input type="email" id="email" name="email" value="<%= target.getEmail() != null ? target.getEmail() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="phone">Số điện thoại</label>
            <input type="text" id="phone" name="phone" value="<%= target.getPhone() != null ? target.getPhone() : "" %>">
        </div>

        <div class="form-row">
            <label for="address">Địa chỉ</label>
            <input type="text" id="address" name="address" value="<%= target.getAddress() != null ? target.getAddress() : "" %>">
        </div>

        <div class="form-row">
            <label for="dateOfBirth">Ngày sinh (tùy chọn)</label>
            <input type="date" id="dateOfBirth" name="dateOfBirth" value="<%= target.getDateOfBirth() != null ? target.getDateOfBirth().toString() : "" %>">
        </div>

        <div class="form-row">
            <label for="status">Trạng thái</label>
            <select id="status" name="status">
                <option value="ACTIVE" <%= "ACTIVE".equals(target.getStatus()) ? "selected" : "" %>>ACTIVE</option>
                <option value="INACTIVE" <%= "INACTIVE".equals(target.getStatus()) ? "selected" : "" %>>INACTIVE</option>
            </select>
        </div>

        <div class="form-row">
            <label for="roleID">Vai trò</label>
            <select id="roleID" name="roleID">
                <option value="1" <%= target.getRoleID() == 1 ? "selected" : "" %>>Quản trị</option>
                <option value="2" <%= target.getRoleID() == 2 ? "selected" : "" %>>Nhân viên</option>
                <option value="3" <%= target.getRoleID() == 3 ? "selected" : "" %>>Khách hàng</option>
            </select>
        </div>

        <div class="form-actions">
            <button type="submit" class="btn-primary">Lưu thay đổi</button>
            <a href="${pageContext.request.contextPath}/admin/AccountListServlet">Hủy</a>
        </div>
    </form>
</main>
</body>
</html>
