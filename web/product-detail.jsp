<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.*, java.math.BigDecimal, Models.Product, Models.Review, Models.Users, Services.ProductServices, Services.ReviewServices, Services.FlashSaleServices" %>
<%
    int productID = 0;
    try {
        productID = Integer.parseInt(request.getParameter("id"));
    } catch (Exception ignore) {
    }

    Product product = null;
    List<Review> reviews = new ArrayList<>();
    double avgRating = 0;
    int reviewCount = 0;
    int soldCount = 0;
    List<Product> relatedProducts = new ArrayList<>();
    boolean alreadyReviewed = false;
    boolean pdHasPurchased = false;
    java.util.Map<Integer, Integer> ratingCounts = new java.util.HashMap<>();
    BigDecimal pdDiscountPercent = null;
    BigDecimal pdDiscountedPrice = null;

    Users pdUser = (Users) session.getAttribute("user");

    try {
        ProductServices pSVd = new ProductServices();
        ReviewServices rSVd = new ReviewServices();

        product = pSVd.getById(productID);

        if (product != null) {
            soldCount = pSVd.getSoldCount(productID);
            reviews = rSVd.getByProduct(productID);
            double[] stats = rSVd.getAverageAndCount(productID);
            avgRating = stats[0];
            reviewCount = (int) stats[1];
            ratingCounts = rSVd.getRatingCounts(productID);

            // Sản phẩm đang nằm trong đợt Flash Sale ACTIVE thì hiển thị giá đã giảm —
            // khớp với giá sẽ tính tiền thật lúc đặt hàng (Services.OrderServices).
            BigDecimal pdDiscount = new FlashSaleServices().getActiveDiscountMap().get(productID);
            if (pdDiscount != null) {
                pdDiscountPercent = pdDiscount;
                pdDiscountedPrice = FlashSaleServices.applyDiscount(product.getPrice(), pdDiscount);
            }

            if (pdUser != null) {
                alreadyReviewed = rSVd.hasReviewed(productID, pdUser.getId());
                pdHasPurchased = rSVd.hasPurchased(productID, pdUser.getId());
            }

            for (Product rp : pSVd.getFeaturedByCategory(product.getCategoryID(), 6)) {
                if (rp.getProductID() != productID) {
                    relatedProducts.add(rp);
                }
            }
            if (relatedProducts.size() > 5) {
                relatedProducts = relatedProducts.subList(0, 5);
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    boolean found = (product != null);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= found ? product.getProductName() : "Không tìm thấy sản phẩm" %> - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/product-detail.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<% if (!found) { %>

<main class="pd-page">
  <div class="shop-empty" style="padding:80px 20px;">
    <svg viewBox="0 0 24 24" fill="none" style="width:48px;height:48px;color:#c7c7d1;margin:0 auto 14px;"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
    <p>Không tìm thấy sản phẩm bạn đang tìm, có thể sản phẩm đã ngừng kinh doanh.</p>
    <a href="${pageContext.request.contextPath}/products.jsp" class="continue-btn" style="margin-top:14px;display:inline-flex;">Xem sản phẩm khác</a>
  </div>
</main>

<% } else { %>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home.jsp">Trang chủ</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <a href="${pageContext.request.contextPath}/products.jsp"><%= product.getCategoryName() != null ? product.getCategoryName() : "Sản phẩm" %></a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <span class="current"><%= product.getProductName() %></span>
</nav>

<main class="pd-page">

  <div class="pd-layout">

    <!-- ============================================================
         GALLERY ẢNH — hiện chỉ có 1 ảnh / sản phẩm (bảng PRODUCT chỉ có 1 cột ImageURL).
         TODO: nếu muốn nhiều ảnh / sản phẩm cần thêm bảng PRODUCT_IMAGE riêng.
    ============================================================ -->
    <div class="pd-thumbs" id="pdThumbs">
      <button class="pd-thumb is-active" type="button" data-index="0">
        <% if (product.getImageURL() != null && !product.getImageURL().isEmpty()) { %>
          <img src="${pageContext.request.contextPath}<%= product.getImageURL() %>" alt="" style="width:100%;height:100%;object-fit:cover;">
        <% } else { %>
          <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
        <% } %>
      </button>
    </div>

    <div class="pd-main-image" id="pdMainImage">
      <% if (product.getImageURL() != null && !product.getImageURL().isEmpty()) { %>
        <img src="${pageContext.request.contextPath}<%= product.getImageURL() %>" alt="<%= product.getProductName() %>" style="width:100%;height:100%;object-fit:cover;">
      <% } else { %>
        <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.3"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.3"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.3"/></svg>
      <% } %>
    </div>

    <!-- ============================================================
         THÔNG TIN SẢN PHẨM
    ============================================================ -->
    <div class="pd-info">
      <h1 class="pd-name"><%= product.getProductName() %></h1>

      <div class="pd-meta">
        <span class="pd-stars">
          <% for (int s = 1; s <= 5; s++) { %>
            <svg viewBox="0 0 24 24" fill="<%= s <= Math.round(avgRating) ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.2"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg>
          <% } %>
        </span>
        <%= String.format("%.1f", avgRating) %> (<%= reviewCount %> đánh giá)
        <span class="divider">|</span>
        Đã bán <%= soldCount %>
      </div>

      <div class="pd-price-row">
        <% if (pdDiscountedPrice != null) { %>
          <span class="pd-price-now" style="color:#d0021b;"><%= String.format("%,.0f", pdDiscountedPrice) %> &#8363;</span>
          <span style="text-decoration:line-through;color:#999;font-size:16px;margin-left:8px;"><%= String.format("%,.0f", product.getPrice()) %> &#8363;</span>
          <span style="background:#d0021b;color:#fff;font-size:12px;font-weight:700;padding:2px 8px;border-radius:4px;margin-left:8px;">-<%= pdDiscountPercent.stripTrailingZeros().toPlainString() %>%</span>
        <% } else { %>
          <span class="pd-price-now"><%= String.format("%,.0f", product.getPrice()) %> &#8363;</span>
        <% } %>
      </div>

      <div class="pd-qty-row">
        <p class="pd-block-label" style="margin:0;">Số lượng:</p>
        <div class="pd-qty-control">
          <button type="button" id="pdQtyMinus">&#8722;</button>
          <input type="text" id="pdQtyValue" value="1" readonly>
          <button type="button" id="pdQtyPlus" data-max="<%= product.getQuantity() %>">+</button>
        </div>
        <span class="pd-stock-note">
          <% if (product.getQuantity() > 0) { %>
            Còn <%= product.getQuantity() %> sản phẩm
          <% } else { %>
            Tạm hết hàng
          <% } %>
        </span>
      </div>

      <div class="pd-actions">
        <button type="button" class="pd-btn pd-btn-addcart" <%= product.getQuantity() <= 0 ? "disabled" : "" %>
                onclick="addToCart(<%= product.getProductID() %>, parseInt(document.getElementById('pdQtyValue').value, 10));">
          <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
          Thêm Vào Giỏ Hàng
        </button>
        <button type="button" class="pd-btn pd-btn-buynow" <%= product.getQuantity() <= 0 ? "disabled" : "" %>
                onclick="addToCart(<%= product.getProductID() %>, parseInt(document.getElementById('pdQtyValue').value, 10), 'checkout.jsp');">
          MUA NGAY
        </button>
      </div>

      <p class="pd-delivery-note">
        <svg viewBox="0 0 24 24" fill="none"><path d="M20 6 9 17l-5-5" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        Giao hàng tận nơi hoặc nhận tại cửa hàng
      </p>
    </div>
  </div>

  <!-- ============================================================
       TAB: MÔ TẢ SẢN PHẨM / ĐÁNH GIÁ
  ============================================================ -->
  <div class="pd-tabs">
    <div class="pd-tab-nav">
      <button type="button" class="pd-tab-btn is-active" data-tab="desc">Mô tả sản phẩm</button>
      <button type="button" class="pd-tab-btn" data-tab="review">Đánh giá (<%= reviewCount %>)</button>
    </div>

    <div class="pd-tab-panel is-active" id="tab-desc">
      <% if (product.getDescription() != null && !product.getDescription().isEmpty()) { %>
        <div class="pd-desc-wrap" id="pdDescWrap">
          <p class="pd-desc-content" id="pdDescContent" style="white-space: pre-line;"><%= product.getDescription() %></p>
        </div>
        <button type="button" class="pd-desc-toggle" id="pdDescToggle">Xem thêm</button>
      <% } else { %>
        <p style="color:#9d9da7;">Sản phẩm chưa có mô tả chi tiết.</p>
      <% } %>
    </div>

    <div class="pd-tab-panel" id="tab-review">

      <% if (reviewCount > 0) { %>
      <div class="pd-review-summary">
        <div class="pd-review-score">
          <p class="num"><%= String.format("%.1f", avgRating) %></p>
          <span class="pd-stars">
            <% for (int s = 1; s <= 5; s++) { %>
              <svg viewBox="0 0 24 24" fill="<%= s <= Math.round(avgRating) ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.2"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg>
            <% } %>
          </span>
          <p class="count"><%= reviewCount %> đánh giá</p>
        </div>
      </div>
      <% } %>

      <%
        String reviewError = request.getParameter("reviewError");
        if (reviewError != null) {
      %>
        <div class="pd-review-alert">
          <%
            if ("duplicate".equals(reviewError)) {
          %>Bạn đã đánh giá sản phẩm này rồi.
          <% } else if ("notpurchased".equals(reviewError)) { %>
            Bạn cần mua và nhận sản phẩm này (đơn hàng ở trạng thái "Hoàn tất") mới có thể đánh giá.
          <% } else if ("empty".equals(reviewError)) { %>
            Nội dung đánh giá không được để trống.
          <% } else { %>
            Gửi đánh giá thất bại, vui lòng thử lại.
          <% } %>
        </div>
      <% } %>

      <!-- ============================================================
           FORM VIẾT ĐÁNH GIÁ — chỉ hiện khi đã đăng nhập, đã mua (đơn COMPLETED)
           và chưa từng đánh giá sản phẩm này (chống đánh giá ảo / trùng lặp).
      ============================================================ -->
      <% if (pdUser == null) { %>
        <div class="pd-review-cta">
          <p>Bạn cần đăng nhập để đánh giá sản phẩm này.</p>
          <a href="${pageContext.request.contextPath}/login.jsp" class="pd-btn pd-btn-buynow" style="display:inline-flex;width:auto;padding:10px 22px;">Đăng nhập để đánh giá</a>
        </div>
      <% } else if (alreadyReviewed) { %>
        <div class="pd-review-cta">
          <p>Bạn đã đánh giá sản phẩm này rồi. Cảm ơn bạn đã chia sẻ trải nghiệm!</p>
        </div>
      <% } else if (!pdHasPurchased) { %>
        <div class="pd-review-cta">
          <p>Chỉ khách đã mua và nhận sản phẩm này (đơn hàng "Hoàn tất") mới có thể đánh giá, nhằm đảm bảo đánh giá thật.</p>
        </div>
      <% } else { %>
        <form class="pd-review-form" action="${pageContext.request.contextPath}/ReviewServlet" method="post">
          <input type="hidden" name="productID" value="<%= product.getProductID() %>">
          <input type="hidden" name="rating" id="ratingInput" value="5">
          <p class="pd-block-label">Chấm điểm của bạn:</p>
          <div class="pd-star-picker" id="starPicker">
            <button type="button" class="pd-star-btn is-active" data-value="1"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg></button>
            <button type="button" class="pd-star-btn is-active" data-value="2"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg></button>
            <button type="button" class="pd-star-btn is-active" data-value="3"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg></button>
            <button type="button" class="pd-star-btn is-active" data-value="4"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg></button>
            <button type="button" class="pd-star-btn is-active" data-value="5"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg></button>
          </div>
          <textarea name="comment" rows="3" placeholder="Chia sẻ cảm nhận của bạn về sản phẩm..." required></textarea>
          <button type="submit" class="pd-btn pd-btn-buynow" style="width:auto;padding:10px 26px;margin-top:10px;">Gửi đánh giá</button>
        </form>
      <% } %>

      <!-- ============================================================
           BỘ LỌC ĐÁNH GIÁ THEO SỐ SAO
      ============================================================ -->
      <% if (reviewCount > 0) { %>
      <div class="pd-review-filters" id="pdReviewFilters">
        <button type="button" class="pd-filter-btn is-active" data-filter="0">Tất cả (<%= reviewCount %>)</button>
        <% for (int s = 5; s >= 1; s--) {
             int c = ratingCounts.getOrDefault(s, 0);
             if (c == 0) continue;
        %>
        <button type="button" class="pd-filter-btn" data-filter="<%= s %>"><%= s %> sao (<%= c %>)</button>
        <% } %>
      </div>
      <% } %>

      <!-- ============================================================
           DANH SÁCH ĐÁNH GIÁ THẬT — mặc định chỉ hiện 5 đánh giá đầu,
           bấm "Xem thêm đánh giá" để hiện hết (xem product-detail.js).
      ============================================================ -->
      <% if (reviews.isEmpty()) { %>
        <p style="color:#9d9da7;font-size:13.5px;margin-top:18px;">Chưa có đánh giá nào cho sản phẩm này. Hãy là người đầu tiên đánh giá!</p>
      <% } %>
      <div id="pdReviewList">
      <% for (Review r : reviews) {
           String initial = (r.getCustomerName() != null && !r.getCustomerName().isEmpty())
                   ? r.getCustomerName().substring(0, 1).toUpperCase() : "?";
      %>
      <div class="pd-review-item" data-rating="<%= r.getRating() %>">
        <div class="pd-review-head">
          <div class="pd-review-avatar"><%= initial %></div>
          <div>
            <p class="pd-review-name"><%= r.getCustomerName() %></p>
            <p class="pd-review-date">
              <span class="pd-stars" style="display:inline-flex;">
                <% for (int s = 1; s <= 5; s++) { %>
                  <svg viewBox="0 0 24 24" width="12" height="12" fill="<%= s <= r.getRating() ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.4"><path d="M12 2l3 6.5 7 1-5 5 1.3 7L12 18l-6.3 3.5 1.3-7-5-5 7-1Z"/></svg>
                <% } %>
              </span>
              &middot; <%= r.getReviewDate() != null ? r.getReviewDate().toLocalDate() : "" %>
            </p>
          </div>
        </div>
        <p class="pd-review-text"><%= r.getComment() %></p>
      </div>
      <% } %>
      </div>
      <% if (reviewCount > 5) { %>
      <button type="button" class="pd-desc-toggle" id="pdReviewMoreBtn" style="margin-top:14px;">Xem thêm đánh giá</button>
      <p id="pdReviewEmptyFilter" style="display:none;color:#9d9da7;font-size:13.5px;margin-top:18px;">Không có đánh giá nào ở mức sao này.</p>
      <% } %>
    </div>
  </div>

  <!-- ============================================================
       SẢN PHẨM LIÊN QUAN — cùng danh mục, dữ liệu thật
  ============================================================ -->
  <% if (!relatedProducts.isEmpty()) { %>
  <div class="pd-related">
    <h2 class="pd-related-title">Sản phẩm liên quan</h2>
    <div class="product-grid">
      <% for (Product rp : relatedProducts) { %>
      <a href="${pageContext.request.contextPath}/product-detail.jsp?id=<%= rp.getProductID() %>" class="product-card">
        <div class="product-thumb">
          <% if (rp.getImageURL() != null && !rp.getImageURL().isEmpty()) { %>
            <img src="${pageContext.request.contextPath}<%= rp.getImageURL() %>" alt="" style="width:100%;height:100%;object-fit:cover;">
          <% } else { %>
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
          <% } %>
        </div>
        <div class="product-body">
          <p class="product-name"><%= rp.getProductName() %></p>
          <div class="product-price-row">
            <span class="price-now"><%= String.format("%,.0f", rp.getPrice()) %> &#8363;</span>
          </div>
          <button class="btn-add" type="button"
                  onclick="event.preventDefault(); event.stopPropagation(); addToCart(<%= rp.getProductID() %>);">
            <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
            Thêm vào giỏ
          </button>
        </div>
      </a>
      <% } %>
    </div>
  </div>
  <% } %>

<% } %>

</main>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/product-detail.js"></script>
<script>
(function () {
  var wrap = document.getElementById('pdDescWrap');
  var toggleBtn = document.getElementById('pdDescToggle');
  if (!wrap || !toggleBtn) return;

  // Nếu nội dung không dài hơn khung giới hạn thì ẩn luôn nút, khỏi cần bấm
  if (wrap.scrollHeight <= wrap.clientHeight + 2) {
    toggleBtn.style.display = 'none';
    return;
  }

  toggleBtn.addEventListener('click', function () {
    var expanded = wrap.classList.toggle('is-expanded');
    toggleBtn.textContent = expanded ? 'Thu gọn' : 'Xem thêm';
  });
})();
</script>
</body>
</html>
