<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm tài khoản - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/AccountAddServlet">

        <div class="form-row">
            <label for="fullName">Họ tên</label>
            <input type="text" id="fullName" name="fullName" required>
        </div>

        <div class="form-row">
            <label for="email">Email</label>
            <input type="email" id="email" name="email" required>
        </div>

        <div class="form-row">
            <label for="password">Mật khẩu</label>
            <input type="password" id="password" name="password" required>
        </div>

        <div class="form-row">
            <label for="phone">Số điện thoại</label>
            <input type="text" id="phone" name="phone">
        </div>

        <div class="form-row">
            <label for="address">Địa chỉ</label>
            <input type="text" id="address" name="address">
        </div>

        <div class="form-row">
            <label for="dateOfBirth">Ngày sinh (tùy chọn)</label>
            <input type="date" id="dateOfBirth" name="dateOfBirth">
        </div>

        <div class="form-row">
            <label for="status">Trạng thái</label>
            <select id="status" name="status">
                <option value="ACTIVE" selected>ACTIVE</option>
                <option value="INACTIVE">INACTIVE</option>
            </select>
        </div>

        <div class="form-row">
            <label for="roleID">Vai trò</label>
            <select id="roleID" name="roleID" required>
                <option value="1">Quản trị</option>
                <option value="2">Nhân viên</option>
                <option value="3" selected>Khách hàng</option>
            </select>
        </div>

        <div class="form-actions">
            <button type="submit" class="btn-primary">Tạo tài khoản</button>
            <a href="${pageContext.request.contextPath}/admin/AccountListServlet">Hủy</a>
        </div>
    </form>
</main>
</body>
</html>
