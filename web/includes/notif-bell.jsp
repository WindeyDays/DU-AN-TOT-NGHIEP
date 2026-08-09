<%@ page pageEncoding="UTF-8" %>
<%--
    includes/notif-bell.jsp
    Fragment chuông thông báo DÙNG CHUNG — include ở cả header.jsp (khách hàng)
    lẫn admin/_nav.jsp + employee/_nav.jsp (admin/nhân viên). Tự nhận diện vai
    trò qua sessionScope "user"/"staff" nên chỉ cần 1 file, không cần tách 2 bản.
    Dữ liệu (danh sách + số chưa đọc) do assets/js/notifications.js gọi
    NotificationServlet lấy về bằng JSON, không truy vấn DB ngay trong JSP này.
--%>
<%
    Object staffAcc = session.getAttribute("staff");
    Object userAcc = session.getAttribute("user");
    boolean notifLoggedIn = (staffAcc != null || userAcc != null);

    String notifViewAllUrl = request.getContextPath() + "/notifications.jsp";
    if (staffAcc != null) {
        Models.Users staffUser = (Models.Users) staffAcc;
        notifViewAllUrl = request.getContextPath()
                + (staffUser.getRoleID() == 1 ? "/admin/notifications.jsp" : "/employee/notifications.jsp");
    }
%>
<% if (notifLoggedIn) { %>
<link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/notifications.css">
<div class="notif-bell" id="notifBell" data-view-all="<%= notifViewAllUrl %>">
    <button class="notif-bell-btn" type="button" id="notifBellBtn" aria-label="Thông báo">
        <svg viewBox="0 0 24 24" fill="none"><path d="M18 8a6 6 0 10-12 0c0 7-3 9-3 9h18s-3-2-3-9" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><path d="M13.73 21a2 2 0 01-3.46 0" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
        <span class="notif-bell-badge" id="notifBellBadge" hidden>0</span>
    </button>
    <div class="notif-dropdown" id="notifDropdown" hidden>
        <div class="notif-dropdown-head">
            <span>Thông báo</span>
            <button type="button" class="notif-mark-all" id="notifMarkAllBtn">Đánh dấu đã đọc tất cả</button>
        </div>
        <div class="notif-dropdown-list" id="notifDropdownList">
            <p class="notif-empty">Đang tải...</p>
        </div>
        <a class="notif-dropdown-footer" href="<%= notifViewAllUrl %>">Xem tất cả &gt;</a>
    </div>
</div>
<script src="<%= request.getContextPath() %>/assets/js/notifications.js"></script>
<% } %>
