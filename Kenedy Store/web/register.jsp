<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>

<html>

<head>

  <meta charset="UTF-8">

  <title>Đăng Ký | Kenedy Store</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/register.css">

</head>

<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<div class="register-container">

  <div class="register-box">

    <h1>ĐĂNG KÝ TÀI KHOẢN</h1>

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

    <form action="RegisterServlet" method="post">

      <input
              type="hidden"
              name="action"
              value="Đăng Ký">

      <div class="form-group">

        <label>Họ và tên <span>*</span></label>

        <input
                type="text"
                name="Fullname"
                placeholder="Nhập họ và tên"
                required>

      </div>

      <div class="form-group">

        <label>Email <span>*</span></label>

        <input
                type="email"
                name="email"
                placeholder="Nhập Email"
                required>

      </div>

      <div class="form-group">

        <label>Số điện thoại <span>*</span></label>

        <input
                type="text"
                name="sdt"
                placeholder="Nhập số điện thoại"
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

      <div class="form-group">

        <label>Nhập lại mật khẩu <span>*</span></label>

        <input
                type="password"
                name="confirmPassword"
                placeholder="Nhập lại mật khẩu"
                required>

      </div>

      <button
              type="submit"
              class="register-btn">

        Đăng ký

      </button>

    </form>

    <div class="login-link">

      Đã có tài khoản?

      <a href="login.jsp">

        Đăng nhập ngay

      </a>

    </div>

  </div>

</div>

</body>

</html>