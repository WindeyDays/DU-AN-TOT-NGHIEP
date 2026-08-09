<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="Models.Orders" %>
<%@ page import="Models.Users" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <%
        Users currentStaff = (Users) session.getAttribute("staff");
        boolean isAdmin = currentStaff != null && currentStaff.getRoleID() == 1;
    %>
    <title><%= isAdmin ? "Quản lý Đơn hàng - Quản trị" : "Quản lý Đơn hàng - Nhân viên" %></title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>

<%-- NHÚNG NAVBAR ĐỘNG THEO VAI TRÒ (ROLE) --%>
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
        <a class="<%= currentFilter.isEmpty() ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet">Tất cả</a>
        <a class="<%= "PENDING".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=PENDING">Chờ xử lý</a>
        <a class="<%= "CONFIRMED".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=CONFIRMED">Đã xác nhận</a>
        <a class="<%= "SHIPPING".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=SHIPPING">Đang giao</a>
        <a class="<%= "COMPLETED".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=COMPLETED">Hoàn tất</a>
        <a class="<%= "CANCELLED".equals(currentFilter) ? "active" : "" %>" href="${pageContext.request.contextPath}/employee/OrderListServlet?status=CANCELLED">Đã hủy</a>
    </div>

    <table class="data-table">
        <thead>
        <tr>
            <th>Mã đơn</th>
            <th>Khách hàng</th>
            <th>Ngày đặt</th>
            <th>Tổng tiền</th>
            <th>Thanh toán</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Orders> orders = (List<Orders>) request.getAttribute("orders");
            NumberFormat currency = NumberFormat.getInstance(new Locale("vi", "VN"));

            if (orders == null || orders.isEmpty()) {
        %>
        <tr>
            <td colspan="7" class="empty-row">Không có đơn hàng nào.</td>
        </tr>
        <%
        } else {
            for (Orders o : orders) {
                String status = o.getOrderStatus();
        %>
        <tr>
            <td>#<%= o.getOrderId() %></td>
            <td><%= o.getCustomerName() %></td>
            <td><%= o.getOrderDate() != null ? o.getOrderDate().toLocalDate() : "" %></td>
            <td>
                <%= currency.format(o.getTotalAmount()) %> đ
                <% if (o.isDiscounted()) { %>
                    <br><span style="text-decoration: line-through; color: #888; font-size: 0.85em;">
                        <%= currency.format(o.getOriginalAmount()) %> đ
                    </span>
                <% } %>
            </td>
            <td>
                <%
                    String pm = o.getPaymentMethod();
                    String pmLabel = "BANK_TRANSFER".equals(pm) ? "Chuyển khoản" : "COD".equals(pm) ? "COD" : (pm != null ? pm : "—");
                    boolean isPaid = "PAID".equals(o.getPaymentStatus());
                %>
                <%= pmLabel %>
                <span class="status-badge <%= isPaid ? "status-active" : "status-inactive" %>" style="margin-left:6px;">
                    <%= isPaid ? "Đã thanh toán" : "Chưa thanh toán" %>
                </span>
                <% if ("BANK_TRANSFER".equals(pm) && !isPaid) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/OrderListServlet" style="margin-top:6px;">
                    <input type="hidden" name="id" value="<%= o.getOrderId() %>">
                    <input type="hidden" name="action" value="confirmPayment">
                    <button type="submit" class="btn-small">Xác nhận đã nhận tiền</button>
                </form>
                <% } %>
            </td>
            <td><span class="status-badge status-<%= "PENDING".equals(status) || "CANCELLED".equals(status) ? "inactive" : "active" %>"><%= status %></span></td>
            <td class="row-actions">
                <% if ("PENDING".equals(status)) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/OrderListServlet">
                    <input type="hidden" name="id" value="<%= o.getOrderId() %>">
                    <input type="hidden" name="newStatus" value="CONFIRMED">
                    <button type="submit" class="btn-small">Xác nhận</button>
                </form>
                <% } else if ("CONFIRMED".equals(status)) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/OrderListServlet">
                    <input type="hidden" name="id" value="<%= o.getOrderId() %>">
                    <input type="hidden" name="newStatus" value="SHIPPING">
                    <button type="submit" class="btn-small">Bắt đầu giao</button>
                </form>
                <% } else if ("SHIPPING".equals(status)) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/OrderListServlet">
                    <input type="hidden" name="id" value="<%= o.getOrderId() %>">
                    <input type="hidden" name="newStatus" value="COMPLETED">
                    <button type="submit" class="btn-small">Hoàn tất</button>
                </form>
                <% } %>

                <% if (isAdmin && ("PENDING".equals(status) || "CONFIRMED".equals(status))) { %>
                <form method="post" action="${pageContext.request.contextPath}/employee/OrderListServlet"
                      onsubmit="return confirm('Hủy đơn #<%= o.getOrderId() %>? Tồn kho sẽ được hoàn lại.');">
                    <input type="hidden" name="id" value="<%= o.getOrderId() %>">
                    <input type="hidden" name="newStatus" value="CANCELLED">
                    <button type="submit" class="btn-small danger">Hủy đơn</button>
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