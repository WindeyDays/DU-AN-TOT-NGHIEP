<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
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

<!-- ============================================================
     BANNER — khu vực admin có thể chủ động thay ảnh/nội dung.
     Mỗi .banner-slide tương ứng 1 bản ghi PROMOTION_POSTER.
     TODO: Đang HARDCODE 4 slide tĩnh. Khi làm PromotionPosterServices,
     thay bằng c:forEach items="${posters}" var="p" lấy từ PROMOTION_POSTER
     (WHERE Status='ACTIVE' AND GETDATE() BETWEEN StartDate AND EndDate).
============================================================ -->
<section class="banner">
    <div class="banner-frame">

    <span class="banner-edit-tag">
      <svg viewBox="0 0 24 24" fill="none"><path d="M4 20l4-1 11-11-3-3L5 16l-1 4Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
      Banner có thể tùy chỉnh
    </span>

        <div class="banner-slide is-active">
            <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <p class="ph-title">Banner khuyến mãi #1</p>
            <p class="ph-sub">Vị trí này hiển thị ảnh từ PROMOTION_POSTER — admin thêm/xoá/thay ảnh không cần sửa giao diện.</p>
        </div>

        <div class="banner-slide">
            <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <p class="ph-title">Banner khuyến mãi #2</p>
            <p class="ph-sub">Slide thứ hai — minh hoạ carousel có thể chứa nhiều banner luôn phiên.</p>
        </div>

        <div class="banner-slide">
            <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <p class="ph-title">Banner khuyến mãi #3</p>
            <p class="ph-sub">Slide thứ ba — tự động chuyển mỗi 5 giây, có thể bấm mũi tên hoặc chấm tròn để điều hướng.</p>
        </div>

        <div class="banner-slide">
            <svg class="ph-icon" viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <p class="ph-title">Banner khuyến mãi #4</p>
            <p class="ph-sub">Slide thứ tư — khớp đủ 4 ảnh với dải thumbnail bên dưới.</p>
        </div>

        <button class="banner-nav prev" type="button" aria-label="Ảnh trước">
            <svg viewBox="0 0 24 24" fill="none"><path d="M15 6l-6 6 6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </button>
        <button class="banner-nav next" type="button" aria-label="Ảnh tiếp theo">
            <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </button>

        <div class="banner-dots"></div>
    </div>

    <!-- Dải thumbnail chọn poster — bấm để đổi banner chính đang hiển thị.
         Mỗi thumbnail tương ứng 1 bản ghi PROMOTION_POSTER, ảnh đang chọn có viền tím. -->
    <div class="poster-strip">
        <button class="poster-thumb is-active" type="button" aria-label="Chọn banner 1">
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <span class="thumb-label">Banner 1</span>
        </button>
        <button class="poster-thumb" type="button" aria-label="Chọn banner 2">
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <span class="thumb-label">Banner 2</span>
        </button>
        <button class="poster-thumb" type="button" aria-label="Chọn banner 3">
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <span class="thumb-label">Banner 3</span>
        </button>
        <button class="poster-thumb" type="button" aria-label="Chọn banner 4">
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="5" width="18" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><circle cx="9" cy="10" r="1.6" stroke="currentColor" stroke-width="1.6"/><path d="M21 16l-5.5-5.5L4 19" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
            <span class="thumb-label">Banner 4</span>
        </button>
    </div>
</section>

<!-- ============================================================
     KHUYẾN MÃI NỔI BẬT — đặt ngay đầu trang, dưới dàn poster
     Flash sale: TODO - CHƯA có dữ liệu thật (PRODUCT chưa có cột giá gốc/giảm giá,
     xem câu hỏi schema đang chờ bạn chốt). Placeholder tĩnh giống ảnh mẫu.
============================================================ -->
<section class="promo-band">
    <div class="promo-band-inner">
        <p class="promo-title">
            Mùa tựu trường - Deal siêu sướng! &#9889;
            <svg viewBox="0 0 24 24" fill="none"><path d="M13 2 4 14h6l-1 8 10-13h-6l1-7Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
        </p>
        <div class="product-grid">
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- ============================================================
     CÁC SECTION SẢN PHẨM THEO DANH MỤC
     TODO: Thay bằng c:forEach qua danh sách sản phẩm theo CategoryID khi có ProductServices.
     Mỗi thẻ .product-card tương ứng 1 bản ghi PRODUCT.
============================================================ -->
<section class="product-section">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">ĐỒ DÙNG HỌC TẬP</h2>
            <a href="#" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
        </div>
    </div>
</section>

<section class="product-section alt">
    <div class="product-section-inner">
        <div class="section-head">
            <h2 class="section-title">ĐỒ DÙNG MỸ THUẬT</h2>
            <a href="#" class="section-link">Xem tất cả &gt;
                <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            </a>
        </div>
        <div class="product-grid">
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
            <div class="product-card">
                <div class="product-thumb">
                    <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
                    <span class="badge-sale">-XX%</span>
                </div>
                <div class="product-body">
                    <p class="product-name">//Tên sản phẩm//</p>
                    <div class="product-price-row">
                        <span class="price-now">XXX.XXX đ</span>
                        <span class="price-old">XXX.XXX đ</span>
                    </div>
                    <button class="btn-add" type="button">
                        <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
                        Thêm vào giỏ
                    </button>
                </div>
            </div>
        </div>
    </div>
</section>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/carousel.js"></script>
</body>
</html>