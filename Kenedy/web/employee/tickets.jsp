<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="Models.SupportTicket" %>
<%@ page import="Models.Users" %>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <%
        Users currentStaff = (Users) session.getAttribute("staff");
        boolean isAdmin = currentStaff != null && currentStaff.getRoleID() == 1;
    %>
    <title>Hỗ trợ khách hàng - <%= isAdmin ? "Quản trị" : "Nhân viên" %></title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>

<% if (isAdmin) { %>
<jsp:include page="/admin/_nav.jsp" />
<% } else { %>
<jsp:include page="/employee/_nav.jsp" />
<% } %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
    <div class="alert-error">${error}</div>
    <% } %>

    <%
        String statusFilter = (String) request.getAttribute("statusFilter");
        String currentFilter = statusFilter != null ? statusFilter : "";
    %>
    <div class="filter-tabs">
        <a class="<%= currentFilter.isEmpty() ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/TicketListServlet">Tất cả</a>
        <a class="<%= "OPEN".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/TicketListServlet?status=OPEN">Chưa xử lý</a>
        <a class="<%= "IN_PROGRESS".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/TicketListServlet?status=IN_PROGRESS">Đang xử lý</a>
        <a class="<%= "RESOLVED".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/TicketListServlet?status=RESOLVED">Đã xử lý</a>
    </div>

    <table class="data-table">
        <thead>
        <tr>
            <th>Khách hàng</th>
            <th>Tiêu đề</th>
            <th>Nội dung</th>
            <th>Người xử lý</th>
            <th>Ngày gửi</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<SupportTicket> tickets = (List<SupportTicket>) request.getAttribute("tickets");
            if (tickets == null || tickets.isEmpty()) {
        %>
        <tr>
            <td colspan="7" class="empty-row">Không có ticket nào.</td>
        </tr>
        <%
            } else {
                for (SupportTicket t : tickets) {
                    String badgeClass = "RESOLVED".equals(t.getStatus()) ? "status-active" : "status-inactive";
        %>
        <tr>
            <td><%= t.getCustomerName() %></td>
            <td><%= t.getTitle() %></td>
            <td style="max-width:280px;"><%= t.getContent() %></td>
            <td><%= t.getEmployeeName() != null ? t.getEmployeeName() : "&#8212;" %></td>
            <td><%= t.getCreatedDate() != null ? t.getCreatedDate().toLocalDate() : "" %></td>
            <td><span class="status-badge <%= badgeClass %>"><%= t.getStatus() %></span></td>
            <td class="actions">
                <% if ("OPEN".equals(t.getStatus())) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/TicketListServlet" style="display:inline;">
                    <input type="hidden" name="id" value="<%= t.getTicketID() %>">
                    <input type="hidden" name="action" value="claim">
                    <button type="submit" class="btn-small">Nhận xử lý</button>
                </form>
                <% } else if ("IN_PROGRESS".equals(t.getStatus())) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/TicketListServlet" style="display:inline;">
                    <input type="hidden" name="id" value="<%= t.getTicketID() %>">
                    <input type="hidden" name="action" value="resolve">
                    <button type="submit" class="btn-small">Đánh dấu đã xử lý</button>
                </form>
                <% } %>
            </td>
        </tr>
        <%
                }
            }
        %>
        </tbody>
    </table>
</main>
</body>
</html>
