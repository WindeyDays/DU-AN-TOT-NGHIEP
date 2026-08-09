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

  // --- Bộ lọc đánh giá theo số sao + "Xem thêm đánh giá" (mặc định chỉ hiện 5) ---
  const reviewList = document.getElementById('pdReviewList');
  if (reviewList) {
    const allItems = Array.from(reviewList.querySelectorAll('.pd-review-item'));
    const filterBar = document.getElementById('pdReviewFilters');
    const moreBtn = document.getElementById('pdReviewMoreBtn');
    const emptyFilterMsg = document.getElementById('pdReviewEmptyFilter');
    const PAGE_SIZE = 5;
    let currentFilter = 0; // 0 = Tất cả
    let visibleCount = PAGE_SIZE;

    function renderReviews() {
      const matched = allItems.filter((el) =>
        currentFilter === 0 || parseInt(el.getAttribute('data-rating'), 10) === currentFilter);

      allItems.forEach((el) => { el.style.display = 'none'; });
      matched.slice(0, visibleCount).forEach((el) => { el.style.display = ''; });

      if (moreBtn) {
        moreBtn.style.display = matched.length > visibleCount ? 'inline-block' : 'none';
      }
      if (emptyFilterMsg) {
        emptyFilterMsg.style.display = matched.length === 0 ? 'block' : 'none';
      }
    }

    if (filterBar) {
      const filterBtns = filterBar.querySelectorAll('.pd-filter-btn');
      filterBtns.forEach((btn) => {
        btn.addEventListener('click', () => {
          filterBtns.forEach((b) => b.classList.remove('is-active'));
          btn.classList.add('is-active');
          currentFilter = parseInt(btn.getAttribute('data-filter'), 10);
          visibleCount = PAGE_SIZE; // đổi bộ lọc thì reset lại số lượng hiện
          renderReviews();
        });
      });
    }

    if (moreBtn) {
      moreBtn.addEventListener('click', () => {
        visibleCount += PAGE_SIZE;
        renderReviews();
      });
    }

    renderReviews();
  }
});
