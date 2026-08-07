// ============================================================
// footer-faq.js — accordion cho khối "Cam kết 100% Hài Lòng"
// ghim ở includes/footer.jsp, hiển thị trên MỌI trang.
// Tách riêng khỏi faq.js (trang /faq.jsp) để không đụng nhau
// vì 2 trang có thể cùng xuất hiện (faq.jsp cũng include footer).
// ============================================================
document.addEventListener('DOMContentLoaded', function () {
  const items = document.querySelectorAll('.footer-faq-item');
  if (!items.length) return;

  function setMaxHeight(item) {
    const answer = item.querySelector('.footer-faq-answer');
    if (item.classList.contains('is-open')) {
      answer.style.maxHeight = answer.scrollHeight + 'px';
    } else {
      answer.style.maxHeight = '0px';
    }
  }

  items.forEach((item) => {
    setMaxHeight(item);
    const question = item.querySelector('.footer-faq-question');
    question.addEventListener('click', () => {
      const wasOpen = item.classList.contains('is-open');
      items.forEach((i) => {
        i.classList.remove('is-open');
        setMaxHeight(i);
      });
      if (!wasOpen) {
        item.classList.add('is-open');
        setMaxHeight(item);
      }
    });
  });
});
