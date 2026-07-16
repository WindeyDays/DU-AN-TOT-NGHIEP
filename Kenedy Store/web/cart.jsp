<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt"%>

<!DOCTYPE html>
<html lang="vi">

<head>

    <meta charset="UTF-8">

    <title>Giỏ hàng</title>

    <link rel="stylesheet" href="assets/css/common.css">

    <link rel="stylesheet" href="assets/css/cart.css">

</head>

<body>

<jsp:include page="includes/header.jsp"/>

<main class="cart-container">

    <h1>Giỏ hàng của bạn</h1>

    <c:choose>

        <c:when test="${empty cartItems}">

            <div class="empty-cart">

                <img src="assets/img/empty-cart.png" alt="Empty Cart">

                <h2>Giỏ hàng trống</h2>

                <p>Bạn chưa thêm sản phẩm nào.</p>

                <a href="home.jsp" class="continue-btn">

                    Tiếp tục mua sắm

                </a>

            </div>

        </c:when>

        <c:otherwise>

            <table class="cart-table">

                <thead>

                <tr>

                    <th>Sản phẩm</th>

                    <th>Đơn giá</th>

                    <th>Số lượng</th>

                    <th>Thành tiền</th>

                    <th></th>

                </tr>

                </thead>

                <tbody>

                <c:forEach items="${cartItems}" var="item">

                    <tr>

                        <td>

                            <div class="product">

                                <img class="product-image"
                                     src="${item.imageURL}"
                                     alt="${item.productName}">

                                <div class="product-info">

                                    <h4>${item.productName}</h4>

                                    <p>

                                        Còn lại:
                                            ${item.stock}

                                        sản phẩm

                                    </p>

                                </div>

                            </div>

                        </td>

                        <td>

                            <fmt:formatNumber
                                    value="${item.price}"
                                    type="number"/>

                            VNĐ

                        </td>

                        <td>

                            <div class="quantity-box">

                                <form action="CartServlet" method="post">

                                    <input type="hidden"
                                           name="action"
                                           value="minus">

                                    <input type="hidden"
                                           name="productID"
                                           value="${item.productID}">

                                    <button>-</button>

                                </form>

                                <span>

                                        ${item.quantity}

                                </span>

                                <form action="CartServlet" method="post">

                                    <input type="hidden"
                                           name="action"
                                           value="plus">

                                    <input type="hidden"
                                           name="productID"
                                           value="${item.productID}">

                                    <button>+</button>

                                </form>

                            </div>

                        </td>

                        <td>

                            <fmt:formatNumber
                                    value="${item.total}"
                                    type="number"/>

                            VNĐ

                        </td>

                        <td>

                            <form action="CartServlet" method="post">

                                <input type="hidden"
                                       name="action"
                                       value="remove">

                                <input type="hidden"
                                       name="productID"
                                       value="${item.productID}">

                                <button class="remove-btn">

                                    Xóa

                                </button>

                            </form>

                        </td>

                    </tr>

                </c:forEach>

                </tbody>

            </table>

            <div class="cart-footer">

                <form action="CartServlet" method="post">

                    <input type="hidden"
                           name="action"
                           value="clear">

                    <button class="clear-btn">

                        Xóa toàn bộ

                    </button>

                </form>

                <a href="checkout.jsp" class="checkout-btn">

                    Thanh toán

                </a>

            </div>

        </c:otherwise>

    </c:choose>

</main>

</body>

</html>