<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.DashboardStats" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Nhân viên</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <%
        DashboardStats stats = (DashboardStats) request.getAttribute("stats");
    %>

    <% if (stats != null) { %>

    <!-- Chỉ hiển thị số liệu vận hành hàng ngày liên quan tới công việc Nhân viên —
         không hiển thị Doanh thu / Tổng tài khoản (chỉ Admin cần thấy). -->
    <section class="stat-section">
        <h2>Đơn hàng cần xử lý</h2>
        <div class="stat-grid">
            <a class="stat-card highlight" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=PENDING">
                <span class="stat-value"><%= stats.getPendingOrders() %></span>
                <span class="stat-label">Đơn chờ xử lý</span>
            </a>
            <a class="stat-card" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=SHIPPING">
                <span class="stat-value"><%= stats.getShippingOrders() %></span>
                <span class="stat-label">Đơn đang giao</span>
            </a>
        </div>
    </section>

    <section class="stat-section">
        <h2>Chăm sóc khách hàng</h2>
        <div class="stat-grid">
            <a class="stat-card" href="${pageContext.request.contextPath}/employee/TicketListServlet">
                <span class="stat-value"><%= stats.getOpenTickets() %></span>
                <span class="stat-label">Ticket hỗ trợ chưa xử lý</span>
            </a>
        </div>
    </section>

    <section class="stat-section">
        <h2>Kho hàng</h2>
        <div class="stat-grid">
            <div class="stat-card">
                <span class="stat-value"><%= stats.getLowStockProducts() %></span>
                <span class="stat-label">Sản phẩm sắp hết hàng</span>
            </div>
        </div>
    </section>

    <% } %>
</main>
</body>
</html>
