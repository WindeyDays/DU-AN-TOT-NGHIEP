// ============================================================
// product-detail.js — gallery, số lượng (giới hạn tồn kho),
// chọn sao đánh giá, chuyển tab
// ============================================================
document.addEventListener('DOMContentLoaded', function () {

  // --- Gallery: click thumbnail đổi ảnh lớn (hiện chỉ 1 ảnh/sản phẩm) ---
  const thumbs = document.querySelectorAll('.pd-thumb');
  thumbs.forEach((thumb) => {
    thumb.addEventListener('click', () => {
      thumbs.forEach((t) => t.classList.remove('is-active'));
      thumb.classList.add('is-active');
    });
  });

  // --- Số lượng +/-, giới hạn theo tồn kho thật (data-max trên nút +) ---
  const qtyInput = document.getElementById('pdQtyValue');
  const qtyMinus = document.getElementById('pdQtyMinus');
  const qtyPlus = document.getElementById('pdQtyPlus');
  if (qtyInput && qtyMinus && qtyPlus) {
    const maxStock = parseInt(qtyPlus.getAttribute('data-max'), 10) || 999;
    qtyMinus.addEventListener('click', () => {
      const current = parseInt(qtyInput.value, 10) || 1;
      qtyInput.value = Math.max(1, current - 1);
    });
    qtyPlus.addEventListener('click', () => {
      const current = parseInt(qtyInput.value, 10) || 1;
      qtyInput.value = Math.min(maxStock, current + 1);
    });
  }

  // --- Chuyển tab: Mô tả / Đánh giá ---
  const tabBtns = document.querySelectorAll('.pd-tab-btn');
  const tabPanels = document.querySelectorAll('.pd-tab-panel');
  tabBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      const target = btn.getAttribute('data-tab');
      tabBtns.forEach((b) => b.classList.remove('is-active'));
      tabPanels.forEach((p) => p.classList.remove('is-active'));
      btn.classList.add('is-active');
      document.getElementById('tab-' + target).classList.add('is-active');
    });
  });

  // --- Chọn sao đánh giá (form viết đánh giá) ---
  const starPicker = document.getElementById('starPicker');
  const ratingInput = document.getElementById('ratingInput');
  if (starPicker && ratingInput) {
    const starBtns = starPicker.querySelectorAll('.pd-star-btn');
    starBtns.forEach((btn) => {
      btn.addEventListener('click', () => {
        const value = parseInt(btn.getAttribute('data-value'), 10);
        ratingInput.value = value;
        starBtns.forEach((b) => {
          b.classList.toggle('is-active', parseInt(b.getAttribute('data-value'), 10) <= value);
        });
      });
    });
  }
});
