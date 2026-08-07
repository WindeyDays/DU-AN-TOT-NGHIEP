<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Đăng nhập - Kennedy Store</title>

  <!-- Import CSS -->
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
      <h1>Đăng nhập tài khoản</h1>
      <p>Chào mừng bạn quay lại Kennedy Store</p>
    </div>

    <%-- Thông báo Lỗi nếu đăng nhập thất bại --%>
    <%
      String error = (String) request.getAttribute("error");
      if (error != null) {
    %>
    <div class="form-error"><%= error %></div>
    <% } %>

    <%-- Thông báo Thành công nếu mới đăng ký xong --%>
    <%
      String message = (String) request.getAttribute("message");
      if (message != null) {
    %>
    <div class="form-success"><%= message %></div>
    <% } %>

    <form action="${pageContext.request.contextPath}/LoginServlet" method="post">
      <%-- Variable ẩn gửi action cho Servlet --%>
      <input type="hidden" name="action" value="Đăng Nhập">

      <div class="field">
        <label for="email">Email <span class="req">*</span></label>
        <input type="email" id="email" name="email" placeholder="ban@email.com" required>
      </div>

      <div class="field">
        <label for="password">Mật khẩu <span class="req">*</span></label>
        <input type="password" id="password" name="password" placeholder="Nhập mật khẩu" required>
      </div>

      <div class="form-row-between">
        <label class="checkbox-line">
          <input type="checkbox" name="remember">
          Ghi nhớ đăng nhập
        </label>
        <a href="${pageContext.request.contextPath}/forgot-password.jsp" class="link-accent">Quên mật khẩu?</a>
      </div>

      <button type="submit" class="btn-primary">Đăng nhập</button>
    </form>

    <div class="auth-divider">hoặc</div>

    <p class="auth-foot">
      Chưa có tài khoản?
      <a href="${pageContext.request.contextPath}/register.jsp" class="link-accent">Đăng ký ngay</a>
    </p>

  </div>
</section>

<jsp:include page="includes/footer.jsp"/>

</body>
</html>