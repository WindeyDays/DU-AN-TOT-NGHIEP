<%@page pageEncoding="UTF-8" %>
<header class="topbar">
    <span class="topbar-title">Nhân viên</span>
    <nav class="topbar-nav">
        <a href="${pageContext.request.contextPath}/employee/OrderListServlet">Đơn hàng</a>
    </nav>
    <span class="topbar-user">
        Xin chào, ${sessionScope.staff.fullName}
        &nbsp;|&nbsp;
        <a href="${pageContext.request.contextPath}/StaffLogoutServlet">Đăng xuất</a>
    </span>
</header>