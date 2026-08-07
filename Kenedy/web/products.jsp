<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.*, java.math.BigDecimal, Models.Product, Services.ProductServices, Services.FlashSaleServices" %>
<%
    // Map ProductID -> % giảm của đợt Flash Sale đang ACTIVE (nếu có), dùng để hiển thị
    // giá đã giảm ngay tại danh sách sản phẩm, khớp với chi tiết sản phẩm/giỏ hàng.
    Map<Integer, BigDecimal> plDiscountMap = new HashMap<>();
    try {
        plDiscountMap = new FlashSaleServices().getActiveDiscountMap();
    } catch (Exception ignore) {
    }
%>
<%
    // ============================================================
    // Ánh xạ slug (dùng trên URL) <-> CategoryID thật trong DB.
    // TODO: thay bằng CategoryServices khi có chức năng Quản lý danh mục (mục 14).
    // ============================================================
    LinkedHashMap<String, Integer> categorySlugToId = new LinkedHashMap<>();
    categorySlugToId.put("dung-cu-hoc-tap", 1);
    categorySlugToId.put("my-thuat", 2);
    categorySlugToId.put("tai-lieu-hoc-tap", 3);
    categorySlugToId.put("thiet-bi-chuyen-dung", 4);

    LinkedHashMap<Integer, String> categoryIdToName = new LinkedHashMap<>();
    categoryIdToName.put(1, "Dụng cụ học tập");
    categoryIdToName.put(2, "Mỹ thuật");
    categoryIdToName.put(3, "Tài liệu học tập");
    categoryIdToName.put(4, "Thiết bị chuyên dụng");

    String categorySlug = request.getParameter("category");
    String subSlug = request.getParameter("sub");
    String keyword = request.getParameter("keyword");
    String sortBy = request.getParameter("sort");
    String minPriceParam = request.getParameter("minPrice");
    String maxPriceParam = request.getParameter("maxPrice");
    String pageParam = request.getParameter("page");

    Integer categoryID = (categorySlug != null) ? categorySlugToId.get(categorySlug) : null;
    BigDecimal minPrice = (minPriceParam != null && !minPriceParam.isBlank()) ? new BigDecimal(minPriceParam) : null;
    BigDecimal maxPrice = (maxPriceParam != null && !maxPriceParam.isBlank()) ? new BigDecimal(maxPriceParam) : null;

    int currentPage = 1;
    try {
        if (pageParam != null) currentPage = Math.max(1, Integer.parseInt(pageParam));
    } catch (NumberFormatException ignore) {
    }
    int pageSize = 12;
    int offset = (currentPage - 1) * pageSize;

    // Tiêu đề trang: ưu tiên từ khoá tìm kiếm > danh mục con > danh mục lớn > mặc định
    String pageTitle;
    if (keyword != null && !keyword.isBlank()) {
        pageTitle = "Kết quả tìm kiếm cho \"" + keyword + "\"";
    } else if (categorySlug != null && categoryID != null) {
        pageTitle = categoryIdToName.get(categoryID);
    } else {
        pageTitle = "Tất cả sản phẩm";
    }

    List<Product> products = new ArrayList<>();
    int totalProducts = 0;
    int totalPages = 1;
    try {
        ProductServices pSVc = new ProductServices();
        products = pSVc.search(categoryID, keyword, minPrice, maxPrice, sortBy, offset, pageSize);
        totalProducts = pSVc.countSearch(categoryID, keyword, minPrice, maxPrice);
        totalPages = Math.max(1, (int) Math.ceil(totalProducts / (double) pageSize));
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><%= pageTitle %> - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/products.css">
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home.jsp">Trang chủ</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <% if (categoryID != null) { %>
    <a href="${pageContext.request.contextPath}/products.jsp?category=<%= categorySlug %>"><%= categoryIdToName.get(categoryID) %></a>
    <% if (subSlug != null) { %>
      <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      <span class="current"><%= subSlug.replace("-", " ") %></span>
    <% } else { %>
      <span class="current"></span>
    <% } %>
  <% } else { %>
    <span class="current"><%= pageTitle %></span>
  <% } %>
</nav>

<main class="shop-page">

  <div class="shop-head">
    <h1 class="shop-title"><%= pageTitle %></h1>
    <p class="shop-subtitle">Đầy đủ sản phẩm chính hãng, giá tốt nhất dành cho bạn.</p>
  </div>

  <div class="shop-layout">

    <!-- ============================================================
         SIDEBAR - danh mục (số đếm thật) + lọc giá + khuyến mãi
    ============================================================ -->
    <aside class="shop-sidebar">

      <div class="sidebar-block">
        <p class="sidebar-block-title">Danh mục</p>
        <ul class="category-list">
          <li class="<%= (categorySlug == null) ? "is-active" : "" %>">
            <a href="${pageContext.request.contextPath}/products.jsp">
              <svg viewBox="0 0 24 24" fill="none"><rect x="4" y="7" width="16" height="13" rx="2" stroke="currentColor" stroke-width="1.6"/><path d="M9 7V5a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2" stroke="currentColor" stroke-width="1.6"/></svg>
              Tất cả sản phẩm
              <span class="count"><%= totalProducts %></span>
            </a>
          </li>
          <%
              for (Map.Entry<String, Integer> entry : categorySlugToId.entrySet()) {
                  String slug = entry.getKey();
                  int cid = entry.getValue();
                  int catCount = 0;
                  try { catCount = new ProductServices().countByCategory(cid); } catch (Exception e) { e.printStackTrace(); }
                  boolean active = slug.equals(categorySlug);
          %>
          <li class="<%= active ? "is-active" : "" %>">
            <a href="${pageContext.request.contextPath}/products.jsp?category=<%= slug %>">
              <svg viewBox="0 0 24 24" fill="none"><path d="M4 20l1-4L17 4l3 3L8 19l-4 1Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
              <%= categoryIdToName.get(cid) %>
              <span class="count"><%= catCount %></span>
            </a>
          </li>
          <% } %>
        </ul>
      </div>

      <form method="get" action="${pageContext.request.contextPath}/products.jsp" id="filterForm">
        <% if (categorySlug != null) { %><input type="hidden" name="category" value="<%= categorySlug %>"><% } %>
        <% if (subSlug != null) { %><input type="hidden" name="sub" value="<%= subSlug %>"><% } %>
        <% if (keyword != null) { %><input type="hidden" name="keyword" value="<%= keyword %>"><% } %>

        <div class="sidebar-block">
          <p class="sidebar-block-title">Lọc theo giá</p>
          <div class="price-range">
            <div class="price-range-track">
              <div class="price-range-fill" id="priceFill"></div>
              <input type="range" id="priceMin" name="minPrice" min="0" max="1000000" step="10000"
                     value="<%= minPrice != null ? minPrice.intValue() : 0 %>">
              <input type="range" id="priceMax" name="maxPrice" min="0" max="1000000" step="10000"
                     value="<%= maxPrice != null ? maxPrice.intValue() : 1000000 %>">
            </div>
            <div class="price-range-values">
              <span class="box" id="priceMinLabel">0 &#8363;</span>
              <span class="box" id="priceMaxLabel">1.000.000 &#8363;</span>
            </div>
          </div>
          <button type="submit" class="sidebar-apply-btn">Áp dụng</button>
        </div>
      </form>

      <a href="${pageContext.request.contextPath}/products.jsp" class="sidebar-reset">
        <svg viewBox="0 0 24 24" fill="none"><path d="M3 12a9 9 0 1 1 3 6.7" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M3 21v-5h5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
        Xoá tất cả bộ lọc
      </a>

    </aside>

    <!-- ============================================================
         NỘI DUNG CHÍNH - toolbar + grid sản phẩm thật + phân trang
    ============================================================ -->
    <section>

      <div class="shop-toolbar">
        <p class="shop-result-count">
          <% if (totalProducts == 0) { %>
            Không có sản phẩm nào
          <% } else { %>
            Hiển thị <strong><%= offset + 1 %>&#8211;<%= Math.min(offset + pageSize, totalProducts) %></strong> trong <strong><%= totalProducts %></strong> sản phẩm
          <% } %>
        </p>
        <form method="get" action="${pageContext.request.contextPath}/products.jsp" class="shop-sort" id="sortForm">
          <% if (categorySlug != null) { %><input type="hidden" name="category" value="<%= categorySlug %>"><% } %>
          <% if (subSlug != null) { %><input type="hidden" name="sub" value="<%= subSlug %>"><% } %>
          <% if (keyword != null) { %><input type="hidden" name="keyword" value="<%= keyword %>"><% } %>
          Sắp xếp:
          <select name="sort" onchange="document.getElementById('sortForm').submit();">
            <option value="" <%= (sortBy == null || sortBy.isBlank()) ? "selected" : "" %>>Mới nhất</option>
            <option value="price_asc" <%= "price_asc".equals(sortBy) ? "selected" : "" %>>Giá: Thấp đến cao</option>
            <option value="price_desc" <%= "price_desc".equals(sortBy) ? "selected" : "" %>>Giá: Cao đến thấp</option>
          </select>
        </form>
      </div>

      <div class="shop-grid">
        <% if (products.isEmpty()) { %>
        <div class="shop-empty">
          <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
          <p>Chưa có sản phẩm nào khớp với bộ lọc hiện tại.</p>
        </div>
        <% } %>

        <% for (Product p : products) { %>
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
              <% BigDecimal plDiscount = plDiscountMap.get(p.getProductID()); %>
              <% if (plDiscount != null) { %>
                <span class="price-now" style="color:#d0021b;"><%= String.format("%,.0f", FlashSaleServices.applyDiscount(p.getPrice(), plDiscount)) %> &#8363;</span>
                <span style="text-decoration:line-through;color:#999;font-size:12px;margin-left:6px;"><%= String.format("%,.0f", p.getPrice()) %> &#8363;</span>
                <span style="background:#d0021b;color:#fff;font-size:11px;font-weight:700;padding:1px 6px;border-radius:4px;margin-left:6px;">-<%= plDiscount.stripTrailingZeros().toPlainString() %>%</span>
              <% } else { %>
                <span class="price-now"><%= String.format("%,.0f", p.getPrice()) %> &#8363;</span>
              <% } %>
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

      <!-- ============================================================
           PHÂN TRANG (dựa trên totalPages thật)
      ============================================================ -->
      <% if (totalPages > 1) {
           String baseQuery = "category=" + (categorySlug != null ? categorySlug : "")
                   + "&sub=" + (subSlug != null ? subSlug : "")
                   + "&keyword=" + (keyword != null ? keyword : "")
                   + "&sort=" + (sortBy != null ? sortBy : "");
      %>
      <nav class="pagination" aria-label="pagination">
        <a href="?<%= baseQuery %>&page=<%= Math.max(1, currentPage - 1) %>" aria-label="Trang trước">
          <svg viewBox="0 0 24 24" fill="none"><path d="M15 6l-6 6 6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </a>
        <% for (int i = 1; i <= totalPages; i++) { %>
          <% if (i == currentPage) { %>
            <span class="is-current"><%= i %></span>
          <% } else { %>
            <a href="?<%= baseQuery %>&page=<%= i %>"><%= i %></a>
          <% } %>
        <% } %>
        <a href="?<%= baseQuery %>&page=<%= Math.min(totalPages, currentPage + 1) %>" aria-label="Trang sau">
          <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
        </a>
      </nav>
      <% } %>

    </section>
  </div>
</main>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/products.js"></script>
</body>
</html>
