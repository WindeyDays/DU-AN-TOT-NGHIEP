<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập nội bộ - KENEDY STORE</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/staff-login.css">
</head>
<body>
    <main class="login-box">
        <h1>Cổng nội bộ</h1>
        <p class="subtitle">Dành cho Quản trị viên &amp; Nhân viên</p>

        <% if (request.getAttribute("error") != null) { %>
            <div class="error-msg">${error}</div>
        <% } %>

        <form action="${pageContext.request.contextPath}/StaffLoginServlet" method="post" novalidate>
            <label for="email">Email</label>
            <input type="email" id="email" name="email" required autofocus>

            <label for="password">Mật khẩu</label>
            <input type="password" id="password" name="password" required>

            <button type="submit" name="action" value="Đăng Nhập">Đăng Nhập</button>
        </form>

        <p class="note">Không đăng nhập được? Vui lòng liên hệ cấp trên để được hỗ trợ.</p>
    </main>
</body>
</html>
