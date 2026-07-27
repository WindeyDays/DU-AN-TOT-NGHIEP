<%@page pageEncoding="UTF-8" %>
<header class="topbar">
    <span class="topbar-title">Quản trị</span>
    <nav class="topbar-nav">
        <a href="${pageContext.request.contextPath}/admin/DashboardServlet">Dashboard</a>
        <a href="${pageContext.request.contextPath}/employee/OrderListServlet">Đơn hàng</a>
        <a href="${pageContext.request.contextPath}/admin/AccountListServlet">Tài khoản</a>
    </nav>
    <span class="topbar-user">
        Xin chào, ${sessionScope.staff.fullName}
        &nbsp;|&nbsp;
        <a href="${pageContext.request.contextPath}/StaffLogoutServlet">Đăng xuất</a>
    </span>
</header>