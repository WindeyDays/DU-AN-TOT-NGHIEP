<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java"
         import="Models.Product, Services.ProductServices, Models.Poster, Services.PosterServices, Models.FlashSaleItem, Services.FlashSaleServices" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kennedy Store - Đồ dùng học tập, mỹ thuật &amp; tài liệu học tập</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/home.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<%
    // ============================================================
    // Poster/Banner trang chủ — lấy từ PROMOTION_POSTER, chỉ những poster
    // đang ACTIVE và trong khoảng ngày hiệu lực (PosterServices.getActivePosters()).
    // Số lượng slide co giãn theo dữ liệu thật, không cố định 4 slide nữa.
    // ============================================================
    java.util.List<Poster> homePosters = new java.util.ArrayList<>();
    try {
        homePosters = new PosterServices().getActivePosters();
    } catch (Exception e) {
        e.printStackTrace();
    }

    // ============================================================
    // Flash Sale — tiêu đề + sản phẩm giảm giá do Admin quản lý ở
    // admin/flash-sale.jsp (Services.FlashSaleServices). Giá sau giảm
    // được tự tính trong Models.FlashSaleItem.getDiscountedPrice().
    // ============================================================
    String homeFlashSaleTitle = "";
    java.util.List<FlashSaleItem> homeFlashSaleItems = new java.util.ArrayList<>();
    try {
        homeFlashSaleTitle = new FlashSaleServices().getActiveOrCreateDefault().getTitle();
        homeFlashSaleItems = new FlashSaleServices().getActiveItemsForHome(5);
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!-- ============================================================
     BANNER — mỗi .banner-slide tương ứng 1 bản ghi PROMOTION_POSTER đang ACTIVE.
     Admin thêm/xoá/thay ảnh ở admin/posters.jsp, trang chủ tự cập nhật theo.
============================================================ -->
<section class="banner">
    <div class="banner-frame">

    <span class="banner-edit-tag">
      <svg viewBox="0 0 24 24" fill="none"><path d="M4 20l4-1 11-11-3-3L5 16l-1 4Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
      Banner có thể tùy chỉnh
    </span>

        <% if (homePosters.isEmpty()) { %>
        <div class="banner-slide is-active">
            <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <p class="ph-title">Chưa có banner nào</p>
            <p class="ph-sub">Admin vào mục Poster/Banner để thêm banner khuyến mãi cho trang chủ.</p>
        </div>
        <% } %>

        <% for (int i = 0; i < homePosters.size(); i++) {
             Poster ps = homePosters.get(i);
        %>
        <div class="banner-slide<%= i == 0 ? " is-active" : "" %>">
            <% if (ps.getImageURL() != null && !ps.getImageURL().isEmpty()) { %>
                <img src="${pageContext.request.contextPath}<%= ps.getImageURL() %>" alt="<%= ps.getTitle() != null ? ps.getTitle() : "" %>"
                     style="width:100%;height:100%;object-fit:cover;position:absolute;inset:0;">
            <% } else { %>
                <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
                <p class="ph-title"><%= ps.getTitle() != null && !ps.getTitle().isEmpty() ? ps.getTitle() : "Banner khuyến mãi" %></p>
            <% } %>
        </div>
        <% } %>

        <button class="banner-nav prev" type="button" aria-label="Ảnh trước">
            <svg viewBox="0 0 24 24" fill="none"><path d="M15 6l-6 6 6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </button>
        <button class="banner-nav next" type="button" aria-label="Ảnh tiếp theo">
            <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </button>

        <div class="banner-dots"></div>
    </div>

    <!-- Dải thumbnail chọn poster — bấm để đổi banner chính đang hiển thị.
         Số lượng thumbnail co giãn đúng theo số poster ACTIVE thật. -->
    <% if (homePosters.size() > 1) { %>
    <div class="poster-strip" style="grid-template-columns:repeat(<%= homePosters.size() %>, 1fr);">
        <% for (int i = 0; i < homePosters.size(); i++) {
             Poster ps = homePosters.get(i);
        %>
        <button class="poster-thumb<%= i == 0 ? " is-active" : "" %>" type="button" aria-label="Chọn banner <%= i + 1 %>">
            <% if (ps.getImageURL() != null && !ps.getImageURL().isEmpty()) { %>
                <img src="${pageContext.request.contextPath}<%= ps.getImageURL() %>" alt="" style="width:100%;height:100%;object-fit:cover;">
            <% } else { %>
                <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <% } %>
            <span class="thumb-label"><%= ps.getTitle() != null && !ps.getTitle().isEmpty() ? ps.getTitle() : ("Banner " + (i + 1)) %></span>
        </button>
        <% } %>
    </div>
    <% } %>
</section>

<!-- ============================================================
     KHUYẾN MÃI NỔI BẬT — đặt ngay đầu trang, dưới dàn poster.
     Tiêu đề + sản phẩm + % giảm do Admin quản lý ở admin/flash-sale.jsp,
     giá sau giảm tự tính (Models.FlashSaleItem.getDiscountedPrice()).
     Không hiện cả khối nếu Admin chưa chọn sản phẩm nào vào Flash Sale.
============================================================ -->
<% if (!homeFlashSaleItems.isEmpty()) { %>
<section class="promo-band">
    <div class="promo-band-inner">
        <p class="promo-title">
            <%= homeFlashSaleTitle %> &#9889;
            <svg viewBox="0 0 24 24" fill="none"><path d="M13 2 4 14h6l-1 8 10-13h-6l1-7Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
        </p>
        <div class="product-grid">
            <% for (FlashSaleItem fi : homeFlashSaleItems) { %>
            <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= fi.getProductID() %>" class="product-card">
                <div class="product-thumb">
                    <% if (fi.getImageURL() != null && !fi.getImageURL().isEmpty()) { %>
                        <img src="${pageContext.request.contextPath}<%= fi.getImageURL() %>" alt="<%= fi.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
                    <% } else { %>
                        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <% } %>
                    <span class="badge-sale">-<%= fi.getDiscountPercent().stripTrailingZeros().toPlainString() %>%</span>
                </div>
                <div class="product-body">
                    <p class="product-name"><%= fi.getProductName() %></p>
                    <div class="product-price-row">
                        <span class="price-now"><%= String.format("%,.0f", fi.getDiscountedPrice()) %> đ</span>
                        <span class="price-old"><%= String.format("%,.0f", fi.getPrice()) %> đ</span>
                    </div>
                    <button class="btn-add" type="button"
                            onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= fi.getProductID() %>);">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </a>
            <% } %>
        </div>
    </div>
</section>
<% } %>

<!-- ============================================================
     CÁC SECTION SẢN PHẨM THEO DANH MỤC
     TODO: Thay bằng c:forEach qua danh sách sản phẩm theo CategoryID khi có ProductServices.
     Mỗi thẻ .product-card tương ứng 1 bản ghi PRODUCT.
============================================================ -->
<%
    // ============================================================
    // Lấy sản phẩm nổi bật theo từng danh mục để hiển thị ở trang chủ.
    // Category 1 = Dụng cụ học tập, Category 2 = Mỹ thuật (khớp admin/product-form.jsp)
    // ============================================================
    java.util.List<Product> homeStudyProducts = new java.util.ArrayList<>();
    java.util.List<Product> homeArtProducts = new java.util.ArrayList<>();
    java.util.List<Product> homeDocsProducts = new java.util.ArrayList<>();
    java.util.List<Product> homeDeviceProducts = new java.util.ArrayList<>();
    try {
        ProductServices homePSV = new ProductServices();
        homeStudyProducts = homePSV.getFeaturedByCategory(1, 5);
        homeArtProducts = homePSV.getFeaturedByCategory(2, 5);
        // Category 3 = Tài liệu học tập (khớp thứ tự trong navbar/CATEGORY)
        homeDocsProducts = homePSV.getFeaturedByCategory(3, 5);
        // Category 4 = Thiết bị chuyên dụng
        homeDeviceProducts = homePSV.getFeaturedByCategory(4, 5);
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!-- ============================================================
     CÁC SECTION SẢN PHẨM THEO DANH MỤC — dữ liệu thật từ PRODUCT
============================================================ -->
<section class="product-section">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">ĐỒ DÙNG HỌC TẬP</h2>
            <a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <% if (homeStudyProducts.isEmpty()) { %>
            <p style="color:#9d9da7;font-size:13.5px;">Chưa có sản phẩm nào trong danh mục này.</p>
            <% } %>
            <% for (Product p : homeStudyProducts) { %>
            <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= p.getProductID() %>" class="product-card">
                <div class="product-thumb">
                    <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                        <img src="${pageContext.request.contextPath}<%= p.getImageURL() %>" alt="<%= p.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
                    <% } else { %>
                        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <% } %>
                </div>
                <div class="product-body">
                    <p class="product-name"><%= p.getProductName() %></p>
                    <div class="product-price-row">
                        <span class="price-now"><%= String.format("%,.0f", p.getPrice()) %> đ</span>
                    </div>
                    <button class="btn-add" type="button"
                            onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= p.getProductID() %>);">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </a>
            <% } %>
        </div>
    </div>
</section>

<section class="product-section alt">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">ĐỒ DÙNG MỸ THUẬT</h2>
            <a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <% if (homeArtProducts.isEmpty()) { %>
            <p style="color:#9d9da7;font-size:13.5px;">Chưa có sản phẩm nào trong danh mục này.</p>
            <% } %>
            <% for (Product p : homeArtProducts) { %>
            <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= p.getProductID() %>" class="product-card">
                <div class="product-thumb">
                    <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                        <img src="${pageContext.request.contextPath}<%= p.getImageURL() %>" alt="<%= p.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
                    <% } else { %>
                        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <% } %>
                </div>
                <div class="product-body">
                    <p class="product-name"><%= p.getProductName() %></p>
                    <div class="product-price-row">
                        <span class="price-now"><%= String.format("%,.0f", p.getPrice()) %> đ</span>
                    </div>
                    <button class="btn-add" type="button"
                            onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= p.getProductID() %>);">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </a>
            <% } %>
        </div>
    </div>
</section>

<section class="product-section">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">TÀI LIỆU HỌC TẬP</h2>
            <a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <% if (homeDocsProducts.isEmpty()) { %>
            <p style="color:#9d9da7;font-size:13.5px;">Chưa có sản phẩm nào trong danh mục này.</p>
            <% } %>
            <% for (Product p : homeDocsProducts) { %>
            <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= p.getProductID() %>" class="product-card">
                <div class="product-thumb">
                    <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                        <img src="${pageContext.request.contextPath}<%= p.getImageURL() %>" alt="<%= p.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
                    <% } else { %>
                        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <% } %>
                </div>
                <div class="product-body">
                    <p class="product-name"><%= p.getProductName() %></p>
                    <div class="product-price-row">
                        <span class="price-now"><%= String.format("%,.0f", p.getPrice()) %> đ</span>
                    </div>
                    <button class="btn-add" type="button"
                            onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= p.getProductID() %>);">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </a>
            <% } %>
        </div>
    </div>
</section>

<section class="product-section alt">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">THIẾT BỊ CHUYÊN DỤNG</h2>
            <a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <% if (homeDeviceProducts.isEmpty()) { %>
            <p style="color:#9d9da7;font-size:13.5px;">Chưa có sản phẩm nào trong danh mục này.</p>
            <% } %>
            <% for (Product p : homeDeviceProducts) { %>
            <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= p.getProductID() %>" class="product-card">
                <div class="product-thumb">
                    <% if (p.getImageURL() != null && !p.getImageURL().isEmpty()) { %>
                        <img src="${pageContext.request.contextPath}<%= p.getImageURL() %>" alt="<%= p.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
                    <% } else { %>
                        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <% } %>
                </div>
                <div class="product-body">
                    <p class="product-name"><%= p.getProductName() %></p>
                    <div class="product-price-row">
                        <span class="price-now"><%= String.format("%,.0f", p.getPrice()) %> đ</span>
                    </div>
                    <button class="btn-add" type="button"
                            onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= p.getProductID() %>);">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </a>
            <% } %>
        </div>
    </div>
</section>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/carousel.js"></script>
</body>
</html>