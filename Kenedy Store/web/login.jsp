<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>

<html>
<head>

  <meta charset="UTF-8">

  <title>Đăng Nhập | Kenedy Store</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/login.css">

</head>

<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<div class="login-container">

  <div class="login-box">

    <h1>ĐĂNG NHẬP</h1>

    <!-- Hiển thị lỗi -->
    <%
      String error = (String) request.getAttribute("error");
      if(error != null){
    %>

    <div class="error-message">
      <%= error %>
    </div>

    <%
      }
    %>

    <!-- Hiển thị thông báo -->
    <%
      String message = (String) request.getAttribute("message");
      if(message != null){
    %>

    <div class="success-message">
      <%= message %>
    </div>

    <%
      }
    %>

    <form action="LoginServlet" method="post">

      <input
              type="hidden"
              name="action"
              value="Đăng Nhập">

      <div class="form-group">

        <label>Email <span>*</span></label>

        <input
                type="email"
                name="email"
                placeholder="Nhập Email"
                required>

      </div>

      <div class="form-group">

        <label>Mật khẩu <span>*</span></label>

        <input
                type="password"
                name="password"
                placeholder="Nhập mật khẩu"
                required>

      </div>

      <div class="forgot-password">

        <a href="#">
          Quên mật khẩu?
        </a>

      </div>

      <button
              type="submit"
              class="login-btn">

        Đăng nhập

      </button>

    </form>

    <div class="register-link">

      Bạn chưa có tài khoản?

      <a href="register.jsp">

        Đăng ký tại đây

      </a>

    </div>

    <div class="social-login">

      <button class="google">

        Google

      </button>

      <button class="facebook">

        Facebook

      </button>

    </div>

  </div>

</div>

</body>
</html>