<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Review" %>
<%@ page import="Services.ReviewServices" %>
<%@ page import="java.util.List" %>
<!--
  Trang duyệt/xoá đánh giá sản phẩm cho Admin. Gọi trực tiếp ReviewServices
  (không qua servlet trung gian, tương tự cách checkout.jsp/profile.jsp tự gọi Service).
-->
<%
    List<Review> reviews = null;
    String loadError = null;
    try {
        reviews = new ReviewServices().getAllForModeration();
    } catch (Exception e) {
        e.printStackTrace();
        loadError = "Không tải được danh sách đánh giá.";
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Duyệt đánh giá sản phẩm - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (loadError != null) { %>
        <div class="alert-error"><%= loadError %></div>
    <% } %>
    <% if ("1".equals(request.getParameter("deleted"))) { %>
        <div class="alert-success">Đã xoá đánh giá.</div>
    <% } %>

    <table class="data-table">
        <thead>
        <tr>
            <th>Sản phẩm</th>
            <th>Khách hàng</th>
            <th>Sao</th>
            <th>Nội dung</th>
            <th>Ngày</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            if (reviews == null || reviews.isEmpty()) {
        %>
        <tr>
            <td colspan="6" class="empty-row">Chưa có đánh giá nào.</td>
        </tr>
        <%
            } else {
                for (Review r : reviews) {
        %>
        <tr>
            <td><%= r.getProductName() %></td>
            <td><%= r.getCustomerName() %></td>
            <td>
                <% for (int s = 1; s <= 5; s++) { %><%= s <= r.getRating() ? "&#9733;" : "&#9734;" %><% } %>
            </td>
            <td style="max-width:320px;"><%= r.getComment() %></td>
            <td><%= r.getReviewDate() != null ? r.getReviewDate().toLocalDate() : "" %></td>
            <td class="actions">
                <a href="${pageContext.request.contextPath}/admin/ReviewDeleteServlet?id=<%= r.getReviewID() %>"
                   class="link-danger"
                   onclick="return confirm('Xoá đánh giá này? Không thể hoàn tác.');">Xóa</a>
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
