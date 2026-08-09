<%@ page contentType="text/html;charset=UTF-8" language="java" pageEncoding="UTF-8" %>
<%@ page import="Models.FlashSale, Models.FlashSaleItem, Models.Product, java.util.List" %>
<!--
  Trang quản lý khối "Flash Sale" ở trang chủ (VD: "Mùa tựu trường - Deal siêu sướng!").
  Dữ liệu do Controllers.FlashSaleServlet nạp sẵn qua request attributes:
  flashSale, items, keyword, searchResults.
-->
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Flash Sale - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/admin.css">
    <style>
        .fs-section{background:#fff;border:1px solid #e0e2e8;border-radius:6px;padding:16px 18px;margin-bottom:20px;}
        .fs-section h2{margin:0 0 14px;font-size:15px;color:#1f2430;}
        .fs-title-form{display:flex;gap:10px;align-items:center;}
        .fs-title-form input[type="text"]{flex:1;padding:9px 10px;border:1px solid #ccd0d9;border-radius:4px;font-size:14px;}
        .fs-search-form{display:flex;gap:10px;margin-bottom:14px;}
        .fs-search-form input[type="text"]{flex:1;padding:9px 10px;border:1px solid #ccd0d9;border-radius:4px;font-size:14px;}
        .fs-discount-input{width:70px;padding:6px 8px;border:1px solid #ccd0d9;border-radius:4px;font-size:13px;text-align:right;}
        .fs-inline-form{display:flex;gap:6px;align-items:center;}
        .fs-price-old{color:#9c9ca8;text-decoration:line-through;font-size:12.5px;margin-left:6px;}
        .fs-price-new{color:#d3242c;font-weight:700;}
    </style>
</head>
<body>
<%@ include file="_nav.jsp" %>

<main class="content">

    <% if (request.getAttribute("error") != null || request.getParameter("error") != null) { %>
        <div class="alert-error">Có lỗi xảy ra, vui lòng thử lại.</div>
    <% } %>

    <%
        FlashSale flashSale = (FlashSale) request.getAttribute("flashSale");
        List<FlashSaleItem> items = (List<FlashSaleItem>) request.getAttribute("items");
        List<Product> searchResults = (List<Product>) request.getAttribute("searchResults");
        String keyword = (String) request.getAttribute("keyword");
    %>

    <!-- 1. Tiêu đề khối khuyến mãi — đổi tuỳ dịp (Tết, Tựu trường, Black Friday...) -->
    <div class="fs-section">
        <h2>Tiêu đề khối khuyến mãi (hiển thị to ở đầu khối, trang chủ)</h2>
        <form class="fs-title-form" method="post" action="${pageContext.request.contextPath}/admin/FlashSaleServlet">
            <input type="hidden" name="action" value="saveTitle">
            <input type="hidden" name="flashSaleId" value="<%= flashSale.getFlashSaleID() %>">
            <input type="text" name="title" value="<%= flashSale.getTitle() != null ? flashSale.getTitle() : "" %>"
                   maxlength="200" placeholder="VD: Mùa tựu trường - Deal siêu sướng!" required>
            <button type="submit" class="btn-primary">Lưu tiêu đề</button>
        </form>
    </div>

    <!-- 2. Tìm sản phẩm có sẵn để thêm vào Flash Sale -->
    <div class="fs-section">
        <h2>Thêm sản phẩm vào Flash Sale</h2>
        <form class="fs-search-form" method="get" action="${pageContext.request.contextPath}/admin/FlashSaleServlet">
            <input type="text" name="keyword" value="<%= keyword != null ? keyword : "" %>" placeholder="Tìm sản phẩm theo tên...">
            <button type="submit" class="btn-primary">Tìm</button>
        </form>

        <% if (keyword != null && !keyword.isBlank()) { %>
            <table class="data-table">
                <thead>
                <tr>
                    <th>Ảnh</th>
                    <th>Tên sản phẩm</th>
                    <th>Giá gốc</th>
                    <th>Thêm vào Flash Sale</th>
                </tr>
                </thead>
                <tbody>
                <% if (searchResults == null || searchResults.isEmpty()) { %>
                <tr><td colspan="4" class="empty-row">Không tìm thấy sản phẩm nào khớp "<%= keyword %>".</td></tr>
                <% } else {
                    for (Product p : searchResults) { %>
                <tr>
                    <td>
                        <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                            <img class="thumb-cell" src="${pageContext.request.contextPath}<%= p.getImageURL() %>" alt="">
                        <% } else { %>
                            <span class="thumb-cell-empty">—</span>
                        <% } %>
                    </td>
                    <td><%= p.getProductName() %></td>
                    <td><%= String.format("%,.0f", p.getPrice()) %> đ</td>
                    <td>
                        <form class="fs-inline-form" method="post" action="${pageContext.request.contextPath}/admin/FlashSaleServlet">
                            <input type="hidden" name="action" value="addItem">
                            <input type="hidden" name="flashSaleId" value="<%= flashSale.getFlashSaleID() %>">
                            <input type="hidden" name="productId" value="<%= p.getProductID() %>">
                            <input type="hidden" name="keyword" value="<%= keyword %>">
                            <input type="number" class="fs-discount-input" name="discountPercent" min="1" max="90" step="1" placeholder="VD: 20" required>
                            <span>%</span>
                            <button type="submit" class="btn-small">+ Thêm</button>
                        </form>
                    </td>
                </tr>
                <% } } %>
                </tbody>
            </table>
        <% } %>
    </div>

    <!-- 3. Danh sách sản phẩm đang trong Flash Sale — % giảm nhập vào, giá sau giảm tự tính -->
    <div class="fs-section">
        <h2>Sản phẩm đang trong Flash Sale (<%= items.size() %>)</h2>
        <table class="data-table">
            <thead>
            <tr>
                <th>Ảnh</th>
                <th>Tên sản phẩm</th>
                <th>Giá gốc</th>
                <th>% giảm</th>
                <th>Giá sau giảm</th>
                <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <% if (items.isEmpty()) { %>
            <tr><td colspan="6" class="empty-row">Chưa có sản phẩm nào. Tìm và thêm sản phẩm ở mục phía trên.</td></tr>
            <% } else {
                for (FlashSaleItem it : items) { %>
            <tr>
                <td>
                    <% if (it.getImageURL() != null && !it.getImageURL().isEmpty()) { %>
                        <img class="thumb-cell" src="${pageContext.request.contextPath}<%= it.getImageURL() %>" alt="">
                    <% } else { %>
                        <span class="thumb-cell-empty">—</span>
                    <% } %>
                </td>
                <td><%= it.getProductName() %></td>
                <td><%= String.format("%,.0f", it.getPrice()) %> đ</td>
                <td>
                    <form class="fs-inline-form" method="post" action="${pageContext.request.contextPath}/admin/FlashSaleServlet">
                        <input type="hidden" name="action" value="updateDiscount">
                        <input type="hidden" name="itemId" value="<%= it.getItemID() %>">
                        <input type="number" class="fs-discount-input" name="discountPercent"
                               value="<%= it.getDiscountPercent().stripTrailingZeros().toPlainString() %>"
                               min="1" max="90" step="1">
                        <button type="submit" class="btn-small">Cập nhật</button>
                    </form>
                </td>
                <td>
                    <span class="fs-price-new"><%= String.format("%,.0f", it.getDiscountedPrice()) %> đ</span>
                    <span class="fs-price-old"><%= String.format("%,.0f", it.getPrice()) %> đ</span>
                </td>
                <td class="row-actions">
                    <form method="post" action="${pageContext.request.contextPath}/admin/FlashSaleServlet"
                          onsubmit="return confirm('Bỏ sản phẩm này khỏi Flash Sale?');">
                        <input type="hidden" name="action" value="removeItem">
                        <input type="hidden" name="itemId" value="<%= it.getItemID() %>">
                        <button type="submit" class="btn-small danger">Bỏ khỏi Flash Sale</button>
                    </form>
                </td>
            </tr>
            <% } } %>
            </tbody>
        </table>
    </div>

</main>
</body>
</html>
