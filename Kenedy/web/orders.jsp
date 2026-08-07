<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đơn hàng của tôi - Kennedy Store</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/orders.css">
    <style>
        .order-table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        .order-table th, .order-table td { padding: 12px; border-bottom: 1px solid #eee; text-align: left; }
        .order-table th { background-color: #f8f9fa; }
        .badge { padding: 4px 8px; border-radius: 4px; font-size: 12px; font-weight: bold; }
        .badge-PENDING { background: #fff3cd; color: #856404; }
        .badge-COMPLETED { background: #d4edda; color: #155724; }
        .badge-CANCELLED { background: #f8d7da; color: #721c24; }
    </style>
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<main class="orders-page" style="max-width: 1200px; margin: 0 auto; padding: 20px;">
    <div class="orders-page-header" style="display: flex; justify-content: space-between; align-items: center;">
        <h1 class="orders-page-title">Đơn hàng của tôi</h1>
        <a href="${pageContext.request.contextPath}/CartServlet?action=view" class="btn-back-cart">
            Xem giỏ hàng
        </a>
    </div>

    <c:choose>
        <%-- TRẠNG THÁI ĐƠN HÀNG TRỐNG (sửa thành ${empty orders}) --%>
        <c:when test="${empty orders}">
            <div class="orders-empty" style="text-align: center; padding: 40px;">
                <div class="empty-icon-wrap">
                    <img src="${pageContext.request.contextPath}/assets/img/empty-order.png" alt="Chưa có đơn hàng">
                </div>
                <h2>Bạn chưa có đơn hàng nào</h2>
                <a href="${pageContext.request.contextPath}/home" class="continue-btn">&lsaquo; Tiếp tục mua sắm</a>
            </div>
        </c:when>

        <%-- TRẠNG THÁI CÓ ĐƠN HÀNG --%>
        <c:otherwise>
            <table class="order-table">
                <thead>
                <tr>
                    <th>Mã đơn</th>
                    <th>Ngày đặt</th>
                    <th>Địa chỉ giao hàng</th>
                    <th>Tổng tiền</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${orders}" var="o">
                    <tr>
                        <td><strong>#${o.orderId}</strong></td>
                        <td>${o.orderDate}</td>
                        <td>${o.shippingAddress}</td>
                        <td>
                            <strong><fmt:formatNumber value="${o.totalAmount}" type="currency" currencySymbol="đ"/></strong>
                            <c:if test="${o.discounted}">
                                <br><span style="text-decoration: line-through; color: #888; font-size: 0.85em; font-weight: normal;">
                                    <fmt:formatNumber value="${o.originalAmount}" type="currency" currencySymbol="đ"/>
                                </span>
                            </c:if>
                        </td>
                        <td>
                            <span class="badge badge-${o.orderStatus}">${o.orderStatus}</span>
                        </td>
                        <td>
                            <a href="OrderServlet?action=detail&id=${o.orderId}">Chi tiết</a>
                            <c:if test="${o.orderStatus == 'PENDING'}">
                                |
                                <form action="OrderServlet" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="cancel">
                                    <input type="hidden" name="id" value="${o.orderId}">
                                    <button type="submit" onclick="return confirm('Bạn có chắc muốn hủy đơn này?')" style="color:red; background:none; border:none; cursor:pointer; padding:0;">Hủy đơn</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</main>

<jsp:include page="includes/footer.jsp"/>

</body>
</html>