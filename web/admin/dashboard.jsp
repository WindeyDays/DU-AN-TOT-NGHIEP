<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.DashboardStats" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Admin</title>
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
        NumberFormat currency = NumberFormat.getInstance(new Locale("vi", "VN"));
    %>

    <% if (stats != null) { %>

    <!-- Vận hành bán hàng: quan trọng nhất, đặt đầu tiên và nổi bật nhất -->
    <section class="stat-section">
        <h2>Vận hành bán hàng</h2>
        <div class="stat-grid">
            <a class="stat-card highlight" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=PENDING">
                <span class="stat-value"><%= stats.getPendingOrders() %></span>
                <span class="stat-label">Đơn chờ xử lý</span>
            </a>
            <a class="stat-card" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=SHIPPING">
                <span class="stat-value"><%= stats.getShippingOrders() %></span>
                <span class="stat-label">Đơn đang giao</span>
            </a>
            <a class="stat-card" href="${pageContext.request.contextPath}/employee/ProductListServlet?filter=lowstock">
                <span class="stat-value"><%= stats.getLowStockProducts() %></span>
                <span class="stat-label">Sản phẩm sắp hết hàng</span>
            </a>
        </div>
    </section>

    <!-- Doanh thu -->
    <section class="stat-section">
        <h2>Doanh thu</h2>
        <div class="stat-grid">
            <div class="stat-card">
                <span class="stat-value"><%= currency.format(stats.getRevenueToday()) %> đ</span>
                <span class="stat-label">Doanh thu hôm nay</span>
            </div>
            <div class="stat-card">
                <span class="stat-value"><%= currency.format(stats.getRevenueThisMonth()) %> đ</span>
                <span class="stat-label">Doanh thu tháng này</span>
            </div>
        </div>
    </section>

    <!-- Chăm sóc khách hàng -->
    <section class="stat-section">
        <h2>Chăm sóc khách hàng</h2>
        <div class="stat-grid">
            <a class="stat-card" href="${pageContext.request.contextPath}/admin/SupportTicketListServlet?status=OPEN">
                <span class="stat-value"><%= stats.getOpenTickets() %></span>
                <span class="stat-label">Ticket hỗ trợ chưa xử lý</span>
            </a>
        </div>
    </section>

    <!-- Tài khoản -->
    <section class="stat-section">
        <h2>Tài khoản</h2>
        <div class="stat-grid">
            <a class="stat-card" href="${pageContext.request.contextPath}/admin/AccountListServlet">
                <span class="stat-value"><%= stats.getTotalAccounts() %></span>
                <span class="stat-label">Tổng số tài khoản</span>
            </a>
            <div class="stat-card">
                <span class="stat-value"><%= stats.getTotalCustomers() %></span>
                <span class="stat-label">Khách hàng</span>
            </div>
            <div class="stat-card">
                <span class="stat-value"><%= stats.getTotalEmployees() %></span>
                <span class="stat-label">Nhân viên</span>
            </div>
        </div>
    </section>

    <% } %>
</main>
</body>
</html>
