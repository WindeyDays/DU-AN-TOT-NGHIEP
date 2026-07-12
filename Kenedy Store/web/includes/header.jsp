<%@ page contentType="text/html;charset=UTF-8" language="java" %>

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

                <a href="login.jsp">Đăng nhập</a>

                <br>

                <a href="register.jsp">Đăng ký</a>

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

            <img src="assets/img/cart.png">

            <a href="cart.jsp">

                Giỏ hàng

            </a>

        </div>

    </div>

</header>