<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chi tiết đơn hàng</title>
    <link rel="stylesheet" href="assets/css/common.css">
    <link rel="stylesheet" href="assets/css/orders.css">
</head>
<body>
<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<main class="orders-container">
    <div class="order-detail-head">
        <h1>Đơn hàng #${order.orderId}</h1>
        <span class="order-status status-${order.statusClass}">${order.orderStatus}</span>
    </div>

    <div class="order-meta">
        <p>Địa chỉ giao hàng: <strong>${order.shippingAddress}</strong></p>
        <p>Ngày đặt: <strong>${order.orderDateDisplay}</strong></p>
    </div>

    <table class="order-detail-table">
        <thead>
        <tr>
            <th>Sản phẩm</th>
            <th>Số lượng</th>
            <th>Đơn giá</th>
            <th>Thành tiền</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach items="${items}" var="d">
            <tr>
                <td>${d.productName}</td>
                <td>${d.quantity}</td>
                <td><fmt:formatNumber value="${d.unitPrice}" type="number"/> VNĐ</td>
                <td><fmt:formatNumber value="${d.unitPrice * d.quantity}" type="number"/> VNĐ</td>
            </tr>
        </c:forEach>
        </tbody>
        <tfoot>
        <tr>
            <td colspan="3">Tổng cộng</td>
            <td>
                <fmt:formatNumber value="${order.totalAmount}" type="number"/> VNĐ
                <c:if test="${order.discounted}">
                    <br><span style="text-decoration: line-through; color: #888; font-size: 0.85em; font-weight: normal;">
                        <fmt:formatNumber value="${order.originalAmount}" type="number"/> VNĐ
                    </span>
                </c:if>
            </td>
        </tr>
        </tfoot>
    </table>

    <div class="order-detail-actions">
        <c:if test="${order.orderStatus == 'PENDING'}">
            <form method="post" action="OrderServlet" onsubmit="return confirm('Hủy đơn hàng này?');">
                <input type="hidden" name="action" value="cancel">
                <input type="hidden" name="id" value="${order.orderId}">
                <button type="submit" class="btn-cancel">Hủy đơn</button>
            </form>
        </c:if>

        <a class="back-link" href="OrderServlet">&larr; Quay lại danh sách đơn hàng</a>
    </div>
</main>

</body>
</html>
