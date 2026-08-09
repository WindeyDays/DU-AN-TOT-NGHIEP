<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Models.Coupon" %>
<%@ page import="Services.CouponServices" %>
<%@ page import="java.util.List" %>
<!--
  Trang quản lý mã giảm giá cho Admin. Form thêm/sửa nằm ngay trên cùng trang.
-->
<%
    String editIdParam = request.getParameter("edit");
    Coupon editingCoupon = null;
    if (editIdParam != null && !editIdParam.isBlank()) {
        try {
            editingCoupon = new CouponServices().getById(Integer.parseInt(editIdParam));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    boolean isEdit = (editingCoupon != null);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Mã giảm giá - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">
    <% if (request.getAttribute("error") != null) { %>
        <div class="alert-error">${error}</div>
    <% } %>

    <form class="edit-form" method="post" action="${pageContext.request.contextPath}/admin/CouponServlet" style="max-width:460px;">
        <% if (isEdit) { %>
        <input type="hidden" name="couponID" value="<%= editingCoupon.getCouponID() %>">
        <% } %>

        <div class="form-row">
            <label for="couponCode">Mã giảm giá (khách sẽ nhập mã này ở checkout)</label>
            <input type="text" id="couponCode" name="couponCode" style="text-transform:uppercase;"
                   value="<%= isEdit ? editingCoupon.getCouponCode() : "" %>" placeholder="VD: TUUTRUONG10" required>
        </div>

        <div class="form-row">
            <label for="discountPercent">Phần trăm giảm (%)</label>
            <input type="number" id="discountPercent" name="discountPercent" min="1" max="100" step="1"
                   value="<%= isEdit ? editingCoupon.getDiscountPercent() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="startDate">Ngày bắt đầu hiệu lực</label>
            <input type="date" id="startDate" name="startDate"
                   value="<%= isEdit && editingCoupon.getStartDate() != null ? editingCoupon.getStartDate().toLocalDate() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="endDate">Ngày kết thúc hiệu lực</label>
            <input type="date" id="endDate" name="endDate"
                   value="<%= isEdit && editingCoupon.getEndDate() != null ? editingCoupon.getEndDate().toLocalDate() : "" %>" required>
        </div>

        <div class="form-row">
            <label for="maxUsesPerCustomer">Giới hạn số lần dùng / mỗi khách hàng (để trống = không giới hạn)</label>
            <input type="number" id="maxUsesPerCustomer" name="maxUsesPerCustomer" min="1" step="1"
                   value="<%= (isEdit && editingCoupon.getMaxUsesPerCustomer() != null) ? editingCoupon.getMaxUsesPerCustomer() : "" %>"
                   placeholder="VD: 1 = mỗi khách chỉ dùng được 1 lần">
        </div>

        <div class="form-row">
            <label for="maxTotalUses">Giới hạn tổng số lượt dùng của mã (để trống = không giới hạn)</label>
            <input type="number" id="maxTotalUses" name="maxTotalUses" min="1" step="1"
                   value="<%= (isEdit && editingCoupon.getMaxTotalUses() != null) ? editingCoupon.getMaxTotalUses() : "" %>"
                   placeholder="VD: 50 = chỉ áp dụng cho 50 đơn đầu tiên (flash sale)">
        </div>

        <div class="form-row">
            <label for="status">Trạng thái</label>
            <select id="status" name="status">
                <option value="ACTIVE" <%= (!isEdit || "ACTIVE".equals(editingCoupon.getStatus())) ? "selected" : "" %>>ACTIVE</option>
                <option value="INACTIVE" <%= (isEdit && "INACTIVE".equals(editingCoupon.getStatus())) ? "selected" : "" %>>INACTIVE</option>
            </select>
        </div>

        <div class="form-actions">
            <button type="submit" class="btn-primary"><%= isEdit ? "Lưu thay đổi" : "Tạo mã" %></button>
            <% if (isEdit) { %>
            <a href="${pageContext.request.contextPath}/admin/CouponServlet">Hủy</a>
            <% } %>
        </div>
    </form>

    <table class="data-table" style="margin-top:22px;">
        <thead>
        <tr>
            <th>Mã</th>
            <th>Giảm</th>
            <th>Hiệu lực</th>
            <th>Giới hạn</th>
            <th>Trạng thái</th>
            <th>Hành động</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<Coupon> coupons = (List<Coupon>) request.getAttribute("coupons");
            if (coupons == null) {
                try { coupons = new CouponServices().getAll(); } catch (Exception e) { e.printStackTrace(); }
            }
            if (coupons == null || coupons.isEmpty()) {
        %>
        <tr>
            <td colspan="6" class="empty-row">Chưa có mã giảm giá nào.</td>
        </tr>
        <%
            } else {
                CouponServices couponUsageSV = new CouponServices();
                for (Coupon c : coupons) {
                    String statusClass = "ACTIVE".equals(c.getStatus()) ? "status-active" : "status-inactive";
                    int totalUsed = 0;
                    try { totalUsed = couponUsageSV.countTotalUses(c.getCouponID()); } catch (Exception e) { e.printStackTrace(); }
        %>
        <tr>
            <td><strong><%= c.getCouponCode() %></strong></td>
            <td><%= c.getDiscountPercent() %>%</td>
            <td><%= c.getStartDate() != null ? c.getStartDate().toLocalDate() : "?" %> &#8594; <%= c.getEndDate() != null ? c.getEndDate().toLocalDate() : "?" %></td>
            <td>
                <%= totalUsed %><%= c.getMaxTotalUses() != null ? " / " + c.getMaxTotalUses() + " lượt" : " lượt (không giới hạn tổng)" %>
                <% if (c.getMaxUsesPerCustomer() != null) { %>
                    <br><small>Tối đa <%= c.getMaxUsesPerCustomer() %> lượt/khách</small>
                <% } %>
            </td>
            <td><span class="status-badge <%= statusClass %>"><%= c.getStatus() %></span></td>
            <td class="actions">
                <a href="${pageContext.request.contextPath}/admin/coupons.jsp?edit=<%= c.getCouponID() %>">Sửa</a>
                <a href="${pageContext.request.contextPath}/admin/CouponServlet?action=delete&id=<%= c.getCouponID() %>"
                   class="link-danger"
                   onclick="return confirm('Xoá mã <%= c.getCouponCode() %>?');">Xóa</a>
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
