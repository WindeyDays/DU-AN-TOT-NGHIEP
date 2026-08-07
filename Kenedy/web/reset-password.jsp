<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Đặt lại mật khẩu - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/login.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<section class="auth-wrap">
  <div class="auth-card">

    <div class="auth-head">
      <div class="mark">KENNEDY <span>STORE</span></div>
      <h1>Đặt lại mật khẩu</h1>
    </div>

    <% if (request.getAttribute("invalidToken") != null) { %>

      <div class="auth-error">Link đặt lại mật khẩu không hợp lệ hoặc đã hết hạn (link chỉ có hiệu lực trong 30 phút).</div>
      <p style="margin-top:16px;text-align:center;">
        <a href="${pageContext.request.contextPath}/forgot-password.jsp" class="link-accent">Lấy link mới</a>
      </p>

    <% } else { %>

      <%
        String error = (String) request.getAttribute("error");
        if (error != null) {
      %>
        <div class="auth-error"><%= error %></div>
      <% } %>

      <form action="${pageContext.request.contextPath}/ResetPasswordServlet" method="post">
        <input type="hidden" name="token" value="<%= request.getAttribute("token") %>">

        <label for="newPassword">Mật khẩu mới</label>
        <input type="password" id="newPassword" name="newPassword" placeholder="Ít nhất 6 ký tự" required minlength="6">

        <label for="confirmPassword">Xác nhận mật khẩu mới</label>
        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Nhập lại mật khẩu mới" required minlength="6">

        <button type="submit" class="btn-primary" style="margin-top:16px;">Đặt lại mật khẩu</button>
      </form>

    <% } %>

  </div>
</section>

<jsp:include page="includes/footer.jsp"/>
</body>
</html>
