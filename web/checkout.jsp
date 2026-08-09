<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.util.List, java.math.BigDecimal, Models.CartItem, Models.Users, Models.Cart, Services.CartServices, Models.Coupon, Services.CouponServices" %>
<!--
GHI CHÚ:
Trang này gọi trực tiếp Services.CartServices/CouponServices để lấy giỏ hàng + tra cứu mã
giảm giá (đơn giản hoá, không qua servlet trung gian). Khi đặt hàng thật, form POST tới
OrderServlet?action=place (đã có sẵn, tự đọc lại giỏ hàng + coupon từ DB, tính tổng, trừ kho,
tạo ORDERS + ORDER_DETAIL + PAYMENT).
-->
<%
  Users checkoutUser = (Users) session.getAttribute("user");
  if (checkoutUser == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
  }

  CartServices cSVc = new CartServices();
  Cart checkoutCart = cSVc.getCartByCustomerID(checkoutUser.getId());
  List<CartItem> checkoutItems = (checkoutCart != null) ? cSVc.getCartItems(checkoutCart.getCartID()) : null;
  boolean checkoutEmpty = (checkoutItems == null || checkoutItems.isEmpty());

  BigDecimal grandTotal = BigDecimal.ZERO;
  if (!checkoutEmpty) {
    for (CartItem it : checkoutItems) {
      grandTotal = grandTotal.add(it.getTotal());
    }
  }

  // Mã giảm giá: đọc từ query string (?couponCode=...), tra cứu bằng đúng điều kiện
  String couponCodeParam = request.getParameter("couponCode");
  Coupon appliedCoupon = null;
  String couponError = null;
  BigDecimal discountAmount = BigDecimal.ZERO;
  BigDecimal finalTotal = grandTotal;

  if (couponCodeParam != null && !couponCodeParam.isBlank()) {
    try {
      CouponServices couponSVc = new CouponServices();
      appliedCoupon = couponSVc.getValidByCode(couponCodeParam.trim());
      if (appliedCoupon == null) {
        couponError = "Mã giảm giá không hợp lệ hoặc đã hết hạn.";
      } else {
        String limitError = couponSVc.checkUsageLimit(appliedCoupon, checkoutUser.getId());
        if (limitError != null) {
          couponError = limitError;
          appliedCoupon = null;
        } else {
          discountAmount = grandTotal.multiply(appliedCoupon.getDiscountPercent()).divide(BigDecimal.valueOf(100));
          finalTotal = grandTotal.subtract(discountAmount);
        }
      }
    } catch (Exception e) {
      e.printStackTrace();
    }
  }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Thanh toán - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/checkout.css">
  <style>
    .btn-remove-coupon-link {
      background: none;
      border: none;
      color: #d9534f;
      text-decoration: underline;
      cursor: pointer;
      font-size: 0.85em;
      margin-left: 8px;
      padding: 0;
    }
    .btn-remove-coupon-link:hover {
      color: #c9302c;
    }
  </style>
</head>
<body>

<jsp:include page="includes/header.jsp"/>
<jsp:include page="includes/navbar.jsp"/>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home.jsp">Trang chủ</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <a href="${pageContext.request.contextPath}/CartServlet?action=view">Giỏ hàng</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <span class="current">Thanh toán</span>
</nav>

<main class="checkout-page">
  <h1 class="checkout-title">Thanh toán</h1>

  <% if (checkoutEmpty) { %>

  <div class="checkout-card">
    <div class="checkout-empty">
      <p>Giỏ hàng của bạn đang trống, không có gì để thanh toán.</p>
      <a href="${pageContext.request.contextPath}/home.jsp" class="continue-btn" style="margin-top:14px;display:inline-flex;">Tiếp tục mua sắm</a>
    </div>
  </div>

  <% } else { %>

  <form action="${pageContext.request.contextPath}/OrderServlet" method="post">
    <input type="hidden" name="action" value="place">

    <div class="checkout-layout">

      <!-- ============================================================
           CỘT TRÁI: Thông tin giao hàng + phương thức thanh toán
      ============================================================ -->
      <div>
        <div class="checkout-card">
          <p class="checkout-card-title">
            <svg viewBox="0 0 24 24" fill="none"><path d="M12 21s7-6.3 7-11.5A7 7 0 0 0 5 9.5C5 14.7 12 21 12 21Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/><circle cx="12" cy="9.5" r="2.3" stroke="currentColor" stroke-width="1.6"/></svg>
            Địa chỉ nhận hàng
          </p>
          <div class="field">
            <label for="shippingAddress">Địa chỉ giao hàng <span class="req">*</span></label>
            <input type="text" id="shippingAddress" name="shippingAddress"
                   value="<%= checkoutUser.getAddress() != null ? checkoutUser.getAddress() : "" %>"
                   placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành" required>
          </div>
        </div>

        <div class="checkout-card">
          <p class="checkout-card-title">
            <svg viewBox="0 0 24 24" fill="none"><rect x="2" y="5" width="20" height="14" rx="2" stroke="currentColor" stroke-width="1.6"/><path d="M2 10h20" stroke="currentColor" stroke-width="1.6"/></svg>
            Phương thức thanh toán
          </p>
          <div class="pay-options" id="payOptions">
            <label class="pay-option is-selected">
              <input type="radio" name="paymentMethod" value="COD" checked>
              <svg viewBox="0 0 24 24" fill="none"><path d="M3 7h18M3 7v10a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V7M3 7l2-3h14l2 3" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
              <span class="pay-option-text">
                <strong>Thanh toán khi nhận hàng (COD)</strong>
                <span>Trả tiền mặt cho nhân viên giao hàng</span>
              </span>
            </label>
            <label class="pay-option">
              <input type="radio" name="paymentMethod" value="BANK_TRANSFER">
              <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="10" width="18" height="9" rx="1" stroke="currentColor" stroke-width="1.6"/><path d="M4 10 12 4l8 6M2 19h20" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
              <span class="pay-option-text">
                <strong>Chuyển khoản ngân hàng</strong>
                <span>Thông tin chuyển khoản hiển thị sau khi đặt hàng</span>
              </span>
            </label>
          </div>
        </div>
      </div>

      <!-- ============================================================
           CỘT PHẢI: Tóm tắt đơn hàng
      ============================================================ -->
      <div class="checkout-card">
        <p class="checkout-card-title">
          <svg viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
          Đơn hàng của bạn
        </p>

        <% for (CartItem it : checkoutItems) { %>
        <div class="summary-line">
          <div class="summary-thumb">
            <% if (it.getImageURL() != null && !it.getImageURL().isEmpty()) { %>
            <img src="<%= it.getImageURL() %>" alt="" style="width:100%;height:100%;object-fit:cover;border-radius:6px;">
            <% } else { %>
            <svg viewBox="0 0 24 24" fill="none"><rect x="3" y="3" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.5"/><circle cx="8.5" cy="8.5" r="1.5" stroke="currentColor" stroke-width="1.5"/><path d="M21 15l-5-5-11 11" stroke="currentColor" stroke-width="1.5"/></svg>
            <% } %>
          </div>
          <div class="summary-info">
            <p class="summary-name"><%= it.getProductName() %></p>
            <p class="summary-qty">Số lượng: <%= it.getQuantity() %></p>
          </div>
          <span class="summary-price"><%= String.format("%,.0f", it.getTotal()) %> ₫</span>
        </div>
        <% } %>

        <!-- ============================================================
             MÃ GIẢM GIÁ (ĐÃ BỔ SUNG KHẢ NĂNG ĐỔI / BỎ MÃ)
        ============================================================ -->
        <div class="coupon-box">
          <div class="coupon-form">
            <input type="text" id="couponCodeInput"
                   placeholder="<%= appliedCoupon != null ? "Nhập mã khác..." : "Nhập mã giảm giá" %>"
                   value="" style="text-transform:uppercase;">
            <button type="button" onclick="applyCoupon();">
              <%= appliedCoupon != null ? "Đổi mã" : "Áp dụng" %>
            </button>
          </div>

          <% if (couponError != null) { %>
          <p class="coupon-msg coupon-msg-error"><%= couponError %></p>
          <% } else if (appliedCoupon != null) { %>
          <p class="coupon-msg coupon-msg-success" style="display: flex; align-items: center; justify-content: space-between;">
            <span>Đã áp dụng mã "<strong><%= appliedCoupon.getCouponCode() %></strong>" (-<%= appliedCoupon.getDiscountPercent() %>%)</span>
            <button type="button" class="btn-remove-coupon-link" onclick="removeCoupon();">✕ Bỏ áp dụng</button>
          </p>
          <% } %>
        </div>

        <div class="summary-totals">
          <div class="summary-row">
            <span>Tạm tính</span>
            <span><%= String.format("%,.0f", grandTotal) %> ₫</span>
          </div>
          <% if (appliedCoupon != null) { %>
          <div class="summary-row" style="color:var(--ok);">
            <span>Giảm giá (<%= appliedCoupon.getCouponCode() %>)</span>
            <span>&#8722; <%= String.format("%,.0f", discountAmount) %> ₫</span>
          </div>
          <% } %>
          <div class="summary-row">
            <span>Phí vận chuyển</span>
            <span>Miễn phí</span>
          </div>
          <div class="summary-row grand">
            <span>Tổng cộng</span>
            <strong><%= String.format("%,.0f", finalTotal) %> ₫</strong>
          </div>
        </div>

        <% if (appliedCoupon != null) { %>
        <input type="hidden" name="couponId" value="<%= appliedCoupon.getCouponID() %>">
        <% } %>
        <button type="submit" class="checkout-submit">Đặt hàng</button>
      </div>

    </div>
  </form>

  <% } %>

</main>

<jsp:include page="includes/footer.jsp"/>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/checkout.js"></script>

<script>
  // Hàm áp dụng hoặc đổi mã mới
  function applyCoupon() {
    var code = document.getElementById('couponCodeInput').value.trim();
    if (!code) {
      alert('Vui lòng nhập mã giảm giá!');
      return;
    }
    var currentUrl = new URL(window.location.href);
    currentUrl.searchParams.set('couponCode', code);
    window.location.href = currentUrl.toString();
  }

  // Hàm bỏ áp dụng mã hiện tại
  function removeCoupon() {
    var currentUrl = new URL(window.location.href);
    currentUrl.searchParams.delete('couponCode');
    window.location.href = currentUrl.toString();
  }
</script>

</body>
</html>