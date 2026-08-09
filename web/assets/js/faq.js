// ============================================================
// faq.js — accordion mở/đóng câu trả lời
// ============================================================
document.addEventListener('DOMContentLoaded', function () {
  const items = document.querySelectorAll('.faq-item');

  function setMaxHeight(item) {
    const answer = item.querySelector('.faq-answer');
    if (item.classList.contains('is-open')) {
      answer.style.maxHeight = answer.scrollHeight + 'px';
    } else {
      answer.style.maxHeight = '0px';
    }
  }

  items.forEach((item) => {
    setMaxHeight(item);
    const question = item.querySelector('.faq-question');
    question.addEventListener('click', () => {
      const wasOpen = item.classList.contains('is-open');
      // Đóng tất cả (kiểu accordion chỉ mở 1 câu tại 1 thời điểm)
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
