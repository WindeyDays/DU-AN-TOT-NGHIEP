<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - Kennedy Store</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/cart.css">
    <style>
        .cart-table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        .cart-table th, .cart-table td { padding: 12px; border-bottom: 1px solid #eee; text-align: left; }
        .cart-table th { background-color: #f8f9fa; }
        .cart-actions { display: flex; gap: 5px; align-items: center; }
        .cart-summary { margin-top: 20px; text-align: right; }
        .btn-checkout { background: #d9534f; color: white; padding: 10px 20px; text-decoration: none; border-radius: 4px; display: inline-block; margin-top: 10px; }
    </style>
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<main class="cart-page" style="max-width: 1200px; margin: 0 auto; padding: 20px;">
    <div class="cart-page-header" style="display: flex; justify-content: space-between; align-items: center;">
        <h1 class="cart-page-title">Giỏ hàng của bạn</h1>
        <a href="${pageContext.request.contextPath}/OrderServlet" class="btn-my-orders">
            Đơn hàng của tôi
        </a>
    </div>

    <c:choose>
        <%-- TRẠNG THÁI GIỎ HÀNG TRỐNG --%>
        <c:when test="${empty cartItems}">
            <div class="cart-empty" style="text-align: center; padding: 40px;">
                <div class="empty-icon-wrap">
                    <img src="${pageContext.request.contextPath}/assets/img/empty-cart.png" alt="Giỏ hàng trống">
                </div>
                <h2>Giỏ hàng đang trống</h2>
                <p>Bạn chưa thêm sản phẩm nào vào giỏ hàng.</p>
                <a href="${pageContext.request.contextPath}/home" class="continue-btn">&lsaquo; Tiếp tục mua sắm</a>
            </div>
        </c:when>

        <%-- TRẠNG THÁI CÓ SẢN PHẨM --%>
        <c:otherwise>
            <table class="cart-table">
                <thead>
                <tr>
                    <th>Sản phẩm</th>
                    <th>Đơn giá</th>
                    <th>Số lượng</th>
                    <th>Thành tiền</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:set var="totalPrice" value="0" />
                <c:forEach items="${cartItems}" var="item">
                    <c:set var="itemTotal" value="${item.price * item.quantity}" />
                    <c:set var="totalPrice" value="${totalPrice + itemTotal}" />
                    <tr>
                        <td>
                            <strong>${item.productName}</strong>
                            <br><small>Mã SP: #${item.productID}</small>
                        </td>
                        <td><fmt:formatNumber value="${item.price}" type="currency" currencySymbol="đ"/></td>
                        <td>
                            <div class="cart-actions">
                                <form action="CartServlet" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="minus">
                                    <input type="hidden" name="productID" value="${item.productID}">
                                    <button type="submit">-</button>
                                </form>

                                <span style="padding: 0 8px;">${item.quantity}</span>

                                <form action="CartServlet" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="plus">
                                    <input type="hidden" name="productID" value="${item.productID}">
                                    <button type="submit">+</button>
                                </form>
                            </div>
                        </td>
                        <td><strong><fmt:formatNumber value="${itemTotal}" type="currency" currencySymbol="đ"/></strong></td>
                        <td>
                            <form action="CartServlet" method="post">
                                <input type="hidden" name="action" value="remove">
                                <input type="hidden" name="productID" value="${item.productID}">
                                <button type="submit" style="color: red; cursor: pointer;">Xóa</button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>

            <div class="cart-summary">
                <h3>Tổng tiền: <span style="color: #d9534f;"><fmt:formatNumber value="${totalPrice}" type="currency" currencySymbol="đ"/></span></h3>

                <form action="OrderServlet" method="post">
                    <input type="hidden" name="action" value="place">
                    <div style="margin: 10px 0;">
                        <input type="text" name="shippingAddress" placeholder="Nhập địa chỉ giao hàng" required style="padding: 8px; width: 300px;">
                        <select name="paymentMethod" style="padding: 8px;">
                            <option value="COD">Thanh toán khi nhận hàng (COD)</option>
                            <option value="BANK">Chuyển khoản ngân hàng</option>
                        </select>
                    </div>
                    <button type="submit" class="btn-checkout">Đặt hàng ngay</button>
                </form>
            </div>
        </c:otherwise>
    </c:choose>
</main>

<jsp:include page="includes/footer.jsp"/>

</body>
</html>