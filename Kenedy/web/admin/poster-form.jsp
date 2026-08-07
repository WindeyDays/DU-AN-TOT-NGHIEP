<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Poster" %>
<%@ page import="Services.PosterServices" %>
<!--
  Form dùng chung cho cả THÊM và SỬA poster/banner trang chủ.
  Ảnh upload thật, lưu vào assets/img/posters/ trên server (PosterSaveServlet xử lý).
-->
<%
    String idParam = request.getParameter("id");
    Poster poster = null;
    if (idParam != null && !idParam.isBlank()) {
        try {
            poster = new PosterServices().getById(Integer.parseInt(idParam));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    boolean isEdit = (poster != null);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm / Sửa Poster - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/PosterSaveServlet" enctype="multipart/form-data">

        <% if (isEdit) { %>
        <input type="hidden" name="posterID" value="<%= poster.getPosterID() %>">
        <input type="hidden" name="existingImageURL" value="<%= poster.getImageURL() != null ? poster.getImageURL() : "" %>">
        <% } %>

        <div class="form-row">
            <label for="title">Tiêu đề (không bắt buộc, chỉ để admin dễ quản lý)</label>
            <input type="text" id="title" name="title"
                   value="<%= isEdit && poster.getTitle() != null ? poster.getTitle() : "" %>">
        </div>

        <div class="form-row">
            <label for="imageFile">Ảnh banner</label>
            <% if (isEdit && poster.getImageURL() != null && !poster.getImageURL().isEmpty()) { %>
                <img src="${pageContext.request.contextPath}<%= poster.getImageURL() %>"
                     alt="" style="width:180px;height:68px;object-fit:cover;border-radius:4px;border:1px solid #dde1e8;display:block;margin-bottom:8px;">
                <p style="font-size:12px;color:#7a8095;margin:0 0 8px;">Ảnh hiện tại. Chọn file mới bên dưới nếu muốn thay.</p>
            <% } %>
            <input type="file" id="imageFile" name="imageFile" accept="image/*" <%= isEdit ? "" : "required" %>>
        </div>

        <div class="form-row">
            <label for="startDate">Ngày bắt đầu hiển thị (để trống = hiển thị ngay)</label>
            <input type="date" id="startDate" name="startDate"
                   value="<%= isEdit && poster.getStartDate() != null ? poster.getStartDate().toLocalDate() : "" %>">
        </div>

        <div class="form-row">
            <label for="endDate">Ngày kết thúc hiển thị (để trống = không giới hạn)</label>
            <input type="date" id="endDate" name="endDate"
                   value="<%= isEdit && poster.getEndDate() != null ? poster.getEndDate().toLocalDate() : "" %>">
        </div>

        <div class="form-row">
            <label for="status">Trạng thái</label>
            <select id="status" name="status">
                <option value="ACTIVE" <%= (!isEdit || "ACTIVE".equals(poster.getStatus())) ? "selected" : "" %>>ACTIVE (đang hiển thị ở trang chủ)</option>
                <option value="INACTIVE" <%= (isEdit && "INACTIVE".equals(poster.getStatus())) ? "selected" : "" %>>INACTIVE (ẩn)</option>
            </select>
        </div>

        <div class="form-actions">
            <button type="submit" class="btn-primary"><%= isEdit ? "Lưu thay đổi" : "Tạo poster" %></button>
            <a href="${pageContext.request.contextPath}/admin/PosterListServlet">Hủy</a>
        </div>
    </form>
</main>
</body>
</html>
