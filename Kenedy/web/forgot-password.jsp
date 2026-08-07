<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Quên mật khẩu - Kennedy Store</title>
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
      <h1>Quên mật khẩu</h1>
      <p>Nhập email đã đăng ký để lấy link đặt lại mật khẩu</p>
    </div>

    <%
      String error = (String) request.getAttribute("error");
      if (error != null) {
    %>
      <div class="auth-error"><%= error %></div>
    <% } %>

    <% if (request.getAttribute("submitted") != null) { %>

      <% String resetLink = (String) request.getAttribute("resetLink"); %>
      <% if (resetLink != null) { %>
        <div class="auth-notice" style="background:#e8f5e9;border:1px solid #a5d6a7;color:#256029;padding:12px 14px;border-radius:6px;margin-bottom:16px;font-size:14px;">
          Đã tạo link đặt lại mật khẩu (link có hiệu lực trong 30 phút):<br>
          <a href="<%= resetLink %>" style="word-break:break-all;"><%= resetLink %></a>
          <br><small style="color:#5a6b57;">(Ghi chú: hệ thống hiện chưa cấu hình gửi email thật, nên link được hiện trực tiếp ở đây thay vì gửi vào hộp thư của bạn.)</small>
        </div>
      <% } else { %>
        <div class="auth-notice" style="background:#f5f5f5;border:1px solid #ddd;color:#555;padding:12px 14px;border-radius:6px;margin-bottom:16px;font-size:14px;">
          Nếu email này đã được đăng ký, một link đặt lại mật khẩu đã được tạo.
        </div>
      <% } %>

    <% } %>

    <form action="${pageContext.request.contextPath}/ForgotPasswordServlet" method="post">
      <label for="email">Email</label>
      <input type="email" id="email" name="email" placeholder="Nhập email đã đăng ký" required>

      <button type="submit" class="btn-primary" style="margin-top:16px;">Lấy link đặt lại mật khẩu</button>
    </form>

    <p style="margin-top:16px;text-align:center;">
      <a href="${pageContext.request.contextPath}/login.jsp" class="link-accent">Quay lại đăng nhập</a>
    </p>

  </div>
</section>

<jsp:include page="includes/footer.jsp"/>
</body>
</html>
