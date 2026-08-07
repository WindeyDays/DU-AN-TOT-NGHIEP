// ============================================================
// checkout.js — highlight phương thức thanh toán đang chọn
// ============================================================
document.addEventListener('DOMContentLoaded', function () {
  const options = document.querySelectorAll('.pay-option');
  options.forEach((opt) => {
    opt.addEventListener('click', () => {
      options.forEach((o) => o.classList.remove('is-selected'));
      opt.classList.add('is-selected');
    });
  });
});

// Reload trang checkout kèm ?couponCode=... để server tra cứu + hiển thị lại tổng tiền đã giảm
function applyCoupon() {
  const input = document.getElementById('couponCodeInput');
  const code = input.value.trim();
  if (!code) return;
  window.location.href = 'checkout.jsp?couponCode=' + encodeURIComponent(code);
}
