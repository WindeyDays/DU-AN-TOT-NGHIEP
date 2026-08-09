<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Đăng ký - Kennedy Store</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/register.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<section class="auth-wrap">
  <div class="auth-card">
    <div class="auth-head">
      <div class="mark">KENNEDY <span>STORE</span></div>
      <h1>Tạo tài khoản mới</h1>
      <p>Đăng ký để mua sắm và theo dõi đơn hàng dễ dàng hơn</p>
    </div>

    <%-- Thông báo lỗi gửi về từ Servlet --%>
    <%
      String error = (String) request.getAttribute("error");
      if (error != null) {
    %>
    <div class="form-error"><%= error %></div>
    <% } %>

    <form action="${pageContext.request.contextPath}/RegisterServlet" method="post" id="registerForm">
      <%-- Variable ẩn gửi action cho Servlet --%>
      <input type="hidden" name="action" value="Đăng Ký">

      <div class="field">
        <label for="fullName">Họ và tên <span class="req">*</span></label>
        <input type="text" id="fullName" name="Fullname" placeholder="Nguyễn Văn A" required>
      </div>

      <div class="field">
        <label for="email">Email <span class="req">*</span></label>
        <input type="email" id="email" name="email" placeholder="ban@email.com" required>
      </div>

      <div class="field">
        <label for="sdt">Số điện thoại <span class="req">*</span></label>
        <input type="tel" id="sdt" name="sdt" placeholder="09xxxxxxxx" inputmode="numeric" maxlength="10" required>
        <p class="field-hint" id="phoneHint" style="display:none;color:var(--accent);">Số điện thoại phải bắt đầu bằng số 0 và đủ 10 chữ số.</p>
      </div>

      <div class="field-row">
        <div class="field">
          <label for="password">Mật khẩu <span class="req">*</span></label>
          <input type="password" id="password" name="password" placeholder="Tối thiểu 6 ký tự" minlength="6" required>
        </div>
        <div class="field">
          <label for="confirmPassword">Xác nhận mật khẩu <span class="req">*</span></label>
          <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Nhập lại mật khẩu" required>
        </div>
      </div>
      <p class="field-hint" id="passwordMismatchHint" style="display:none;">Mật khẩu xác nhận chưa khớp.</p>

        <div class="form-row-between">
          <label class="checkbox-line">
            <input type="checkbox" id="agree" name="agree" value="on" required>
            Tôi đồng ý với <a href="#" class="link-accent">Điều khoản dịch vụ</a>
          </label>
        </div>

      <button type="submit" class="btn-primary">Đăng ký</button>
    </form>

    <p class="auth-foot">
      Đã có tài khoản?
      <a href="${pageContext.request.contextPath}/login.jsp" class="link-accent">Đăng nhập</a>
    </p>
  </div>
</section>

<jsp:include page="includes/footer.jsp"/>

<script>
  // Kiểm tra trùng khớp mật khẩu phía Client
  // Sửa lại đoạn Script kiểm tra phía Client
  document.getElementById('registerForm').addEventListener('submit', function (e) {
    var pass = document.getElementById('password').value;
    var confirm = document.getElementById('confirmPassword').value;
    var agree = document.getElementById('agree').checked;
    var hint = document.getElementById('passwordMismatchHint');
    var phone = document.getElementById('sdt').value.trim();
    var phoneHint = document.getElementById('phoneHint');

    // 0. Kiểm tra số điện thoại: phải bắt đầu bằng 0 và đủ 10 chữ số
    if (!/^0[0-9]{9}$/.test(phone)) {
      e.preventDefault();
      phoneHint.style.display = 'block';
      document.getElementById('sdt').focus();
      return;
    }
    phoneHint.style.display = 'none';

    // 1. Kiểm tra mật khẩu tối thiểu 6 ký tự
    if (pass.length < 6) {
      e.preventDefault();
      hint.textContent = 'Mật khẩu phải có ít nhất 6 ký tự.';
      hint.style.display = 'block';
      document.getElementById('password').focus();
      return;
    }

    // 2. Kiểm tra mật khẩu trùng khớp
    if (pass !== confirm) {
      e.preventDefault();
      hint.textContent = 'Mật khẩu xác nhận chưa khớp.';
      hint.style.display = 'block';
      return;
    }

    // 3. Kiểm tra việc tích chọn điều khoản
    if (!agree) {
      e.preventDefault();
      hint.textContent = 'Bạn cần đồng ý với Điều khoản dịch vụ để tiếp tục.';
      hint.style.display = 'block';
      return;
    }

    hint.style.display = 'none';
  });
</script>

</body>
</html>