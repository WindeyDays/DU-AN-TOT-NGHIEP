<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<c:set var="user" value="${sessionScope.user}" />

<header class="header">

    <div class="logo">
        <a href="home.jsp">
            <img src="assets/img/logo.png" alt="Kenedy Store">
        </a>
    </div>

    <div class="search-box">

        <form action="SearchServlet" method="get">

            <input
                    type="text"
                    name="keyword"
                    placeholder="Tìm kiếm sản phẩm..."
            >

            <button type="submit">

                🔍

            </button>

        </form>

    </div>

    <div class="header-right">

        <div class="header-item">

            <img src="assets/img/account.png">

            <div>

                <c:choose>

                    <c:when test="${not empty user}">

                        <strong>${user.fullName}</strong>

                        <br>

                        <a href="LogoutServlet">Đăng xuất</a>

                    </c:when>

                    <c:otherwise>

                        <a href="login.jsp">Đăng nhập</a>

                        <br>

                        <a href="register.jsp">Đăng ký</a>

                    </c:otherwise>

                </c:choose>

            </div>

        </div>

        <div class="header-item">

            <img src="assets/img/phone.png">

            <div>

                <strong>Hotline hỗ trợ</strong>

                <br>

                093 6902 554

            </div>

        </div>

        <div class="header-item">

            <a href="CartServlet?action=view" class="cart-link">

                <div class="cart-icon">

                    <img src="assets/img/cart.png" alt="Cart">

                    <span class="cart-count">
                        ${empty sessionScope.cartCount ? '0' : sessionScope.cartCount}
                    </span>

                </div>

            </a>

        </div>

    </div>

</header>