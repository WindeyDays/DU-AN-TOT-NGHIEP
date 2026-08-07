<%@page pageEncoding="UTF-8" %>
<header class="topbar">
    <span class="topbar-title">Nhân viên</span>
    <nav class="topbar-nav">
        <a href="${pageContext.request.contextPath}/employee/DashboardServlet">Dashboard</a>
        <a href="${pageContext.request.contextPath}/employee/OrderListServlet">Đơn hàng</a>
        <a href="${pageContext.request.contextPath}/employee/TicketListServlet">Hỗ trợ khách hàng</a>
    </nav>
    <span class="topbar-user">
        <jsp:include page="/includes/notif-bell.jsp"/>
        Xin chào, ${sessionScope.staff.fullName}
        &nbsp;|&nbsp;
        <a href="${pageContext.request.contextPath}/StaffLogoutServlet">Đăng xuất</a>
    </span>
</header>