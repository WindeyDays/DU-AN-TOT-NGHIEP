<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Poster" %>
<%@ page import="java.util.List" %>
<!--
  Trang quản lý Poster/Banner trang chủ cho Admin.
  Dữ liệu do Controllers.PosterListServlet nạp sẵn (request attribute "posters").
-->
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Poster/Banner - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">

    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <div class="toolbar">
        <a class="btn-primary" href="${pageContext.request.contextPath}/admin/poster-form.jsp">+ Thêm poster</a>
    </div>

    <table class="data-table">
        <thead>
        <tr>
            <th>ID</th>
            <th>Ảnh</th>
            <th>Tiêu đề</th>
            <th>Ngày bắt đầu</th>
            <th>Ngày kết thúc</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Poster> posters = (List<Poster>) request.getAttribute("posters");

            if (posters == null || posters.isEmpty()) {
        %>
        <tr>
            <td colspan="7" class="empty-row">Chưa có poster nào. Trang chủ sẽ hiện khung trống chờ admin thêm banner.</td>
        </tr>
        <%
            } else {
                for (Poster p : posters) {
                    String statusClass = "ACTIVE".equals(p.getStatus()) ? "status-active" : "status-inactive";
        %>
        <tr>
            <td>#<%= p.getPosterID() %></td>
            <td>
                <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                    <img class="thumb-cell" src="<%= p.getImageURL() %>" alt="">
                <% } else { %>
                    <span class="thumb-cell-empty">—</span>
                <% } %>
            </td>
            <td><%= p.getTitle() != null ? p.getTitle() : "" %></td>
            <td><%= p.getStartDate() != null ? p.getStartDate().toLocalDate() : "Không giới hạn" %></td>
            <td><%= p.getEndDate() != null ? p.getEndDate().toLocalDate() : "Không giới hạn" %></td>
            <td><span class="status-badge <%= statusClass %>"><%= p.getStatus() %></span></td>
            <td class="actions">
                <a href="${pageContext.request.contextPath}/admin/poster-form.jsp?id=<%= p.getPosterID() %>">Sửa</a>
                <a href="${pageContext.request.contextPath}/admin/PosterDeleteServlet?id=<%= p.getPosterID() %>"
                   class="link-danger"
                   onclick="return confirm('Xóa poster #<%= p.getPosterID() %>?');">Xóa</a>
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
