<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Users" %>
<%@ page import="java.util.List" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh sách tài khoản - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <div class="toolbar">
        <a class="btn-primary" href="${pageContext.request.contextPath}/admin/AccountAddServlet">+ Thêm tài khoản</a>
    </div>

    <table class="data-table">
        <thead>
        <tr>
            <th>ID</th>
            <th>Họ tên</th>
            <th>Email</th>
            <th>SĐT</th>
            <th>Địa chỉ</th>
            <th>Ngày sinh</th>
            <th>Vai trò</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Users> accounts = (List<Users>) request.getAttribute("accounts");
            Users currentStaff = (Users) session.getAttribute("staff");
            Integer adminCountAttr = (Integer) request.getAttribute("adminCount");
            int adminCount = adminCountAttr != null ? adminCountAttr : 0;

            if (accounts == null || accounts.isEmpty()) {
        %>
        <tr>
            <td colspan="9" class="empty-row">Chưa có tài khoản nào.</td>
        </tr>
        <%
            } else {
                for (Users u : accounts) {
                    String roleLabel;
                    switch (u.getRoleID()) {
                        case 1: roleLabel = "Quản trị"; break;
                        case 2: roleLabel = "Nhân viên"; break;
                        default: roleLabel = "Khách hàng"; break;
                    }
                    String statusClass = "ACTIVE".equals(u.getStatus()) ? "status-active" : "status-inactive";

                    // Không cho sửa: (1) tự chính mình, hoặc (2) là Admin duy nhất còn lại trong hệ thống.
                    boolean isSelf = currentStaff != null && u.getId() == currentStaff.getId();
                    boolean isLastAdmin = u.getRoleID() == 1 && adminCount <= 1;
                    boolean editLocked = isSelf || isLastAdmin;
        %>
        <tr>
            <td><%= u.getId() %></td>
            <td><%= u.getFullName() != null ? u.getFullName() : "" %></td>
            <td><%= u.getEmail() != null ? u.getEmail() : "" %></td>
            <td><%= u.getPhone() != null ? u.getPhone() : "" %></td>
            <td><%= u.getAddress() != null ? u.getAddress() : "" %></td>
            <td><%= u.getDateOfBirth() != null ? u.getDateOfBirth().toString() : "—" %></td>
            <td><%= roleLabel %></td>
            <td><span class="status-badge <%= statusClass %>"><%= u.getStatus() %></span></td>
            <td class="actions">
                <% if (editLocked) { %>
                    <span class="locked-note"><%= isSelf ? "Tài khoản của bạn" : "Admin duy nhất" %></span>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/admin/AccountEditServlet?id=<%= u.getId() %>">Sửa</a>
                <% } %>
                <a href="${pageContext.request.contextPath}/admin/AccountDeleteServlet?id=<%= u.getId() %>"
                   class="link-danger"
                   onclick="return confirm('Xóa tài khoản #<%= u.getId() %>?');">Xóa</a>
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
