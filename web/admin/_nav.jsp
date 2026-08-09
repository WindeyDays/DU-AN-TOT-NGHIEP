<%@page pageEncoding="UTF-8" %>
<header class="topbar">
    <span class="topbar-title">Quản trị</span>
    <nav class="topbar-nav">
        <a href="${pageContext.request.contextPath}/admin/DashboardServlet">Dashboard</a>
        <a href="${pageContext.request.contextPath}/admin/ProductListServlet">Sản phẩm</a>
        <a href="${pageContext.request.contextPath}/admin/CategoryServlet">Danh mục</a>
        <a href="${pageContext.request.contextPath}/admin/CouponServlet">Mã giảm giá</a>
        <a href="${pageContext.request.contextPath}/admin/PosterListServlet">Poster/Banner</a>
        <a href="${pageContext.request.contextPath}/admin/FlashSaleServlet">Flash Sale</a>
        <a href="${pageContext.request.contextPath}/admin/reviews.jsp">Đánh giá</a>
        <a href="${pageContext.request.contextPath}/employee/OrderListServlet">Đơn hàng</a>
        <a href="${pageContext.request.contextPath}/employee/TicketListServlet">Hỗ trợ khách hàng</a>
        <a href="${pageContext.request.contextPath}/admin/AccountListServlet">Tài khoản</a>
    </nav>
    <span class="topbar-user">
        <jsp:include page="/includes/notif-bell.jsp"/>
        Xin chào, ${sessionScope.staff.fullName}
        &nbsp;|&nbsp;
        <a href="${pageContext.request.contextPath}/StaffLogoutServlet">Đăng xuất</a>
    </span>
</header>