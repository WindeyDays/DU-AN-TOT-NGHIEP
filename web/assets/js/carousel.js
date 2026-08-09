// carousel.js — banner trang chủ (home.jsp)
(function () {
    const slides = document.querySelectorAll('.banner-slide');
    const dotsContainer = document.getElementById('bannerDots');
    if (!slides.length || !dotsContainer) return;

    let current = 0;
    let autoTimer = null;

    slides.forEach((_, i) => {
        const dot = document.createElement('span');
        dot.className = 'banner-dot' + (i === 0 ? ' active' : '');
        dot.addEventListener('click', () => {
            showSlide(i);
            restartAutoplay();
        });
        dotsContainer.appendChild(dot);
    });

    function showSlide(index) {
        slides[current].classList.remove('active');
        dotsContainer.children[current].classList.remove('active');
        current = (index + slides.length) % slides.length;
        slides[current].classList.add('active');
        dotsContainer.children[current].classList.add('active');
    }

    function restartAutoplay() {
        clearInterval(autoTimer);
        autoTimer = setInterval(() => showSlide(current + 1), 6000);
    }

    const prevBtn = document.querySelector('.banner-prev');
    const nextBtn = document.querySelector('.banner-next');
    if (prevBtn) prevBtn.addEventListener('click', () => { showSlide(current - 1); restartAutoplay(); });
    if (nextBtn) nextBtn.addEventListener('click', () => { showSlide(current + 1); restartAutoplay(); });

    restartAutoplay();
})();
