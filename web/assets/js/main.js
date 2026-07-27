// ============================================================
// main.js — carousel cho banner trang chủ
// Banner hiện dùng placeholder; sau này thay bằng ảnh từ bảng
// PROMOTION_POSTER (ImageURL) do admin quản lý.
// ============================================================
document.addEventListener('DOMContentLoaded', function () {
  const frame = document.querySelector('.banner-frame');
  if (!frame) return;

  const slides = Array.from(frame.querySelectorAll('.banner-slide'));
  const dotsWrap = frame.querySelector('.banner-dots');
  const prevBtn = frame.querySelector('.banner-nav.prev');
  const nextBtn = frame.querySelector('.banner-nav.next');
  let current = 0;
  let timer = null;

  function render() {
    slides.forEach((s, i) => s.classList.toggle('is-active', i === current));
    if (dotsWrap) {
      Array.from(dotsWrap.children).forEach((d, i) =>
        d.classList.toggle('is-active', i === current)
      );
    }
    const thumbEls = document.querySelectorAll('.poster-thumb');
    thumbEls.forEach((t, i) => t.classList.toggle('is-active', i === current));
  }

  function goTo(index) {
    current = (index + slides.length) % slides.length;
    render();
  }

  function next() { goTo(current + 1); }
  function prev() { goTo(current - 1); }

  function startAutoplay() {
    timer = setInterval(next, 5000);
  }
  function stopAutoplay() {
    clearInterval(timer);
  }

  if (dotsWrap) {
    slides.forEach((_, i) => {
      const dot = document.createElement('button');
      dot.type = 'button';
      dot.setAttribute('aria-label', 'Slide ' + (i + 1));
      dot.addEventListener('click', () => { goTo(i); stopAutoplay(); startAutoplay(); });
      dotsWrap.appendChild(dot);
    });
  }

  if (nextBtn) nextBtn.addEventListener('click', () => { next(); stopAutoplay(); startAutoplay(); });
  if (prevBtn) prevBtn.addEventListener('click', () => { prev(); stopAutoplay(); startAutoplay(); });

  frame.addEventListener('mouseenter', stopAutoplay);
  frame.addEventListener('mouseleave', startAutoplay);

  render();
  startAutoplay();

  // Dải thumbnail chọn poster — click để đổi banner chính đang hiển thị
  const thumbs = Array.from(document.querySelectorAll('.poster-thumb'));
  if (thumbs.length) {
    thumbs.forEach((thumb, i) => {
      thumb.addEventListener('click', () => {
        if (i < slides.length) {
          goTo(i);
          stopAutoplay();
          startAutoplay();
        }
      });
    });
  }
});
