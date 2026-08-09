<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="Models.Users" %>
<!--
  Trang tài khoản cá nhân — xử lý bởi Controllers.ProfileServlet.
  Avatar upload thật, yêu cầu đã chạy: ALTER TABLE ACCOUNT ADD AvatarURL VARCHAR(500) NULL;
  Nếu chưa chạy câu SQL đó, phần thông tin khác vẫn lưu bình thường, riêng avatar sẽ báo lỗi.
-->
<%
  Users profileUser = (Users) session.getAttribute("user");
  if (profileUser == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }
  String initial = (profileUser.getFullName() != null && !profileUser.getFullName().isEmpty())
      ? profileUser.getFullName().substring(0, 1).toUpperCase() : "?";

  String updated = request.getParameter("updated");
  String pwUpdated = request.getParameter("pwUpdated");
  String pwError = request.getParameter("pwError");
  String genError = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Tài khoản của tôi - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/profile.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home.jsp">Trang chủ</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <span class="current">Tài khoản của tôi</span>
</nav>

<main class="profile-page">
  <h1 class="profile-title">Tài khoản của tôi</h1>

  <% if ("1".equals(updated)) { %>
    <div class="profile-alert profile-alert-success">Đã cập nhật thông tin tài khoản thành công.</div>
  <% } else if ("1".equals(pwUpdated)) { %>
    <div class="profile-alert profile-alert-success">Đã đổi mật khẩu thành công.</div>
  <% } else if ("wrong".equals(pwError)) { %>
    <div class="profile-alert profile-alert-error">Mật khẩu hiện tại không đúng.</div>
  <% } else if ("mismatch".equals(pwError)) { %>
    <div class="profile-alert profile-alert-error">Mật khẩu mới xác nhận chưa khớp.</div>
  <% } else if ("1".equals(genError)) { %>
    <div class="profile-alert profile-alert-error">Có lỗi xảy ra, vui lòng thử lại.</div>
  <% } %>

  <div class="profile-layout">

    <!-- ============================================================
         SIDEBAR: avatar + menu điều hướng
    ============================================================ -->
    <aside class="profile-side">
      <div class="profile-avatar-wrap">
        <div class="profile-avatar">
          <% if (profileUser.getAvatarURL() != null && !profileUser.getAvatarURL().isEmpty()) { %>
            <img src="${pageContext.request.contextPath}<%= profileUser.getAvatarURL() %>" alt="">
          <% } else { %>
            <%= initial %>
          <% } %>
        </div>
        <button type="button" class="profile-avatar-edit" title="Đổi ảnh đại diện"
                onclick="document.getElementById('avatarFileInput').click();">
          <svg viewBox="0 0 24 24" fill="none"><path d="M4 20l4-1 11-11-3-3L5 16l-1 4Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/></svg>
        </button>
      </div>
      <p class="profile-side-name"><%= profileUser.getFullName() %></p>
      <p class="profile-side-email"><%= profileUser.getEmail() %></p>

      <nav class="profile-nav">
        <a href="${pageContext.request.contextPath}/profile.jsp" class="is-active">
          <svg viewBox="0 0 24 24" fill="none"><circle cx="12" cy="8" r="3.5" stroke="currentColor" stroke-width="1.6"/><path d="M4.5 20c1.5-4 5-5.5 7.5-5.5s6 1.5 7.5 5.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
          Thông tin tài khoản
        </a>
        <a href="${pageContext.request.contextPath}/OrderServlet">
          <svg viewBox="0 0 24 24" fill="none"><rect x="4" y="5" width="16" height="15" rx="2" stroke="currentColor" stroke-width="1.6"/><path d="M8 9h8M8 13h8M8 17h4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
          Đơn hàng của tôi
        </a>
        <a href="${pageContext.request.contextPath}/LogoutServlet" class="logout">
          <svg viewBox="0 0 24 24" fill="none"><path d="M15 17l5-5-5-5M20 12H9M13 5H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h7" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>
          Đăng xuất
        </a>
      </nav>
    </aside>

    <!-- ============================================================
         NỘI DUNG: cập nhật thông tin + đổi mật khẩu
    ============================================================ -->
    <div>
      <div class="profile-card">
        <p class="profile-card-title">Thông tin cá nhân</p>

        <form action="${pageContext.request.contextPath}/ProfileServlet" method="post" id="profileForm" enctype="multipart/form-data">
          <input type="file" id="avatarFileInput" name="avatarFile" accept="image/*" style="display:none;"
                 onchange="document.getElementById('profileForm').submit();">
          <div class="profile-field-row">
            <div class="field">
              <label for="fullName">Họ và tên</label>
              <input type="text" id="fullName" name="fullName" value="<%= profileUser.getFullName() %>" required>
            </div>
            <div class="field">
              <label for="email">Email</label>
              <input type="email" id="email" name="email" value="<%= profileUser.getEmail() %>" readonly
                     style="background:var(--mist);color:var(--text-muted);">
            </div>
          </div>

          <div class="profile-field-row">
            <div class="field">
              <label for="phone">Số điện thoại</label>
              <input type="tel" id="phone" name="phone" inputmode="numeric" pattern="0[0-9]{9}" maxlength="10"
                     value="<%= profileUser.getPhone() != null ? profileUser.getPhone() : "" %>"
                     placeholder="0xxxxxxxxx">
              <p class="field-hint" id="phoneHint" style="display:none;color:var(--accent);">Số điện thoại phải bắt đầu bằng số 0 và đủ 10 chữ số.</p>
            </div>
            <div class="field">
              <label for="dateOfBirth">Ngày sinh</label>
              <input type="date" id="dateOfBirth" name="dateOfBirth"
                     value="<%= profileUser.getDateOfBirth() != null ? profileUser.getDateOfBirth().toString() : "" %>">
            </div>
          </div>

          <div class="field">
            <label for="address">Địa chỉ nhận hàng</label>
            <input type="text" id="address" name="address"
                   value="<%= profileUser.getAddress() != null ? profileUser.getAddress() : "" %>"
                   placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành">
          </div>

          <button type="submit" class="profile-save-btn">Lưu thay đổi</button>
        </form>
      </div>

      <div class="profile-card">
        <p class="profile-card-title">Đổi mật khẩu</p>
        <form action="${pageContext.request.contextPath}/ProfileServlet" method="post">
          <input type="hidden" name="action" value="changePassword">
          <div class="field">
            <label for="currentPassword">Mật khẩu hiện tại</label>
            <input type="password" id="currentPassword" name="currentPassword" required>
          </div>
          <div class="profile-field-row">
            <div class="field">
              <label for="newPassword">Mật khẩu mới</label>
              <input type="password" id="newPassword" name="newPassword" required>
            </div>
            <div class="field">
              <label for="confirmNewPassword">Xác nhận mật khẩu mới</label>
              <input type="password" id="confirmNewPassword" name="confirmNewPassword" required>
            </div>
          </div>
          <button type="submit" class="profile-save-btn">Đổi mật khẩu</button>
        </form>
      </div>
    </div>

  </div>
</main>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/validate.js"></script>
<script>
  attachPhoneValidation('phone', 'phoneHint', 'profileForm');
</script>
</body>
</html>
