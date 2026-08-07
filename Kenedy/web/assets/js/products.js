// ============================================================
// products.js — xử lý thanh lọc giá 2 đầu (dual-range slider)
// ============================================================
document.addEventListener('DOMContentLoaded', function () {
  const minInput = document.getElementById('priceMin');
  const maxInput = document.getElementById('priceMax');
  const fill = document.getElementById('priceFill');
  const minLabel = document.getElementById('priceMinLabel');
  const maxLabel = document.getElementById('priceMaxLabel');
  if (!minInput || !maxInput) return;

  function formatVND(value) {
    return Number(value).toLocaleString('vi-VN') + ' \u20AB';
  }

  function update() {
    let min = parseInt(minInput.value, 10);
    let max = parseInt(maxInput.value, 10);

    // Không cho 2 đầu vượt qua nhau
    if (min > max - 10000) {
      min = max - 10000;
      minInput.value = min;
    }

    const range = parseInt(minInput.max, 10) - parseInt(minInput.min, 10);
    const minPercent = ((min - minInput.min) / range) * 100;
    const maxPercent = ((max - minInput.min) / range) * 100;

    fill.style.left = minPercent + '%';
    fill.style.right = (100 - maxPercent) + '%';

    minLabel.textContent = formatVND(min);
    maxLabel.textContent = formatVND(max);
  }

  minInput.addEventListener('input', update);
  maxInput.addEventListener('input', update);
  update();
});
