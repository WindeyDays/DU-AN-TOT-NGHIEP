<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, Models.SupportTicket, Models.Users, Services.SupportTicketServices" %>
<%
  Users supportUser = (Users) session.getAttribute("user");
  if (supportUser == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }

  List<SupportTicket> myTickets = null;
  try {
    myTickets = new SupportTicketServices().getByCustomer(supportUser.getId());
  } catch (Exception e) {
    e.printStackTrace();
  }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Hỗ trợ khách hàng - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/support.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home.jsp">Trang chủ</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <span class="current">Hỗ trợ khách hàng</span>
</nav>

<main class="support-page">
  <h1 class="support-title">Hỗ trợ khách hàng</h1>
  <p class="support-subtitle">Gặp vấn đề gì khi mua sắm? Gửi yêu cầu, đội ngũ Kennedy Store sẽ phản hồi sớm nhất.</p>

  <% if ("1".equals(request.getParameter("sent"))) { %>
    <div class="support-alert support-alert-success">Đã gửi yêu cầu hỗ trợ! Chúng tôi sẽ xem và phản hồi sớm nhất.</div>
  <% } else if ("1".equals(request.getParameter("error"))) { %>
    <div class="support-alert support-alert-error">Có lỗi xảy ra, vui lòng thử lại.</div>
  <% } %>

  <div class="support-layout">

    <!-- ============================================================
         FORM GỬI YÊU CẦU MỚI
    ============================================================ -->
    <div class="support-card">
      <p class="support-card-title">Gửi yêu cầu mới</p>
      <form action="${pageContext.request.contextPath}/SupportTicketServlet" method="post">
        <div class="field">
          <label for="title">Tiêu đề <span class="req">*</span></label>
          <input type="text" id="title" name="title" placeholder="VD: Đơn hàng #123 chưa nhận được" required>
        </div>
        <div class="field">
          <label for="content">Nội dung chi tiết <span class="req">*</span></label>
          <textarea id="content" name="content" rows="5" placeholder="Mô tả chi tiết vấn đề bạn gặp phải..." required></textarea>
        </div>
        <button type="submit" class="support-submit">Gửi yêu cầu</button>
      </form>
    </div>

    <!-- ============================================================
         DANH SÁCH YÊU CẦU ĐÃ GỬI
    ============================================================ -->
    <div class="support-card">
      <p class="support-card-title">Yêu cầu đã gửi</p>
      <% if (myTickets == null || myTickets.isEmpty()) { %>
        <p style="color:var(--text-muted);font-size:13.5px;">Bạn chưa gửi yêu cầu hỗ trợ nào.</p>
      <% } else { %>
        <% for (SupportTicket t : myTickets) {
             String statusLabel = "OPEN".equals(t.getStatus()) ? "Chưa xử lý"
                     : "IN_PROGRESS".equals(t.getStatus()) ? "Đang xử lý" : "Đã xử lý";
             String badgeClass = "RESOLVED".equals(t.getStatus()) ? "support-badge-done" : "support-badge-pending";
        %>
        <div class="support-ticket-item">
          <div class="support-ticket-head">
            <p class="support-ticket-title"><%= t.getTitle() %></p>
            <span class="support-badge <%= badgeClass %>"><%= statusLabel %></span>
          </div>
          <p class="support-ticket-date"><%= t.getCreatedDate() != null ? t.getCreatedDate().toLocalDate() : "" %></p>
          <p class="support-ticket-content"><%= t.getContent() %></p>
          <% if (t.getReply() != null && !t.getReply().isBlank()) { %>
          <div class="support-ticket-reply">
            <strong>Phản hồi từ cửa hàng<%= t.getEmployeeName() != null ? " (" + t.getEmployeeName() + ")" : "" %>:</strong>
            <p><%= t.getReply() %></p>
            <small><%= t.getRepliedDate() != null ? t.getRepliedDate().toLocalDate() : "" %></small>
          </div>
          <% } %>
        </div>
        <% } %>
      <% } %>
    </div>

  </div>
</main>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
</body>
</html>
