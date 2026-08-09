<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>C&#226;u h&#7887;i th&#432;&#7901;ng g&#7863;p - Kennedy Store</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/common.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/faq.css">
</head>
<body>

<%@ include file="includes/header.jsp" %>
<%@ include file="includes/navbar.jsp" %>

<nav class="breadcrumb" aria-label="breadcrumb">
  <a href="${pageContext.request.contextPath}/home">Trang ch&#7911;</a>
  <svg viewBox="0 0 24 24" fill="none"><path d="M9 6l6 6-6 6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <span class="current">C&#226;u h&#7887;i th&#432;&#7901;ng g&#7863;p</span>
</nav>

<main class="faq-page">

  <div class="faq-head">
    <img src="${pageContext.request.contextPath}/assets/img/mascot.png" alt="" class="mascot">
    <h1 class="faq-title">C&#226;u h&#7887;i th&#432;&#7901;ng g&#7863;p</h1>
  </div>

  <div class="faq-list" id="faqList">

    <div class="faq-item is-open">
      <button class="faq-question" type="button">
        <span class="faq-number">1</span>
        <span class="faq-question-text">C&#225;ch &#273;&#259;ng k&#237; t&#224;i kho&#7843;n tr&#234;n Kennedy Store?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          B&#7841;n b&#7845;m v&#224;o m&#7909;c "&#272;&#259;ng k&#253;" &#7903; g&#243;c tr&#234;n b&#234;n ph&#7843;i trang ch&#7911;, &#273;i&#7873;n &#273;&#7847;y &#273;&#7911; h&#7885; t&#234;n, email, s&#7889; &#273;i&#7879;n tho&#7841;i v&#224; m&#7853;t kh&#7849;u,
          sau &#273;&#243; b&#7845;m "&#272;&#259;ng k&#253;" l&#224; ho&#224;n t&#7845;t. B&#7841;n c&#243; th&#7875; &#273;&#259;ng nh&#7853;p ngay sau khi &#273;&#259;ng k&#253; th&#224;nh c&#244;ng.
        </div>
      </div>
    </div>

    <div class="faq-item">
      <button class="faq-question" type="button">
        <span class="faq-number">2</span>
        <span class="faq-question-text">&#272;&#417;n h&#224;ng nh&#7853;n &#273;&#432;&#7907;c b&#7883; thi&#7871;u s&#7843;n ph&#7849;m so v&#7899;i &#273;&#417;n h&#224;ng &#273;&#227; &#273;&#7863;t, c&#7847;n l&#224;m g&#236;?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          B&#7841;n vui l&#242;ng ch&#7909;p &#7843;nh ki&#7879;n h&#224;ng v&#224; s&#7843;n ph&#7849;m nh&#7853;n &#273;&#432;&#7907;c, sau &#273;&#243; li&#234;n h&#7879; hotline 093 6902 554 ho&#7863;c g&#7917;i y&#234;u c&#7847;u
          h&#7895; tr&#7907; trong m&#7909;c "&#272;&#417;n h&#224;ng c&#7911;a t&#244;i" &#273;&#7875; &#273;&#432;&#7907;c ki&#7875;m tra v&#224; b&#7893; sung s&#7843;n ph&#7849;m c&#242;n thi&#7871;u trong th&#7901;i gian s&#7899;m nh&#7845;t.
        </div>
      </div>
    </div>

    <div class="faq-item">
      <button class="faq-question" type="button">
        <span class="faq-number">3</span>
        <span class="faq-question-text">S&#7843;n ph&#7849;m nh&#7853;n &#273;&#432;&#7907;c kh&#244;ng &#273;&#250;ng v&#7899;i s&#7843;n ph&#7849;m &#273;&#227; &#273;&#7863;t?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          Kennedy Store h&#7895; tr&#7907; &#273;&#7893;i tr&#7843; mi&#7877;n ph&#237; trong 7 ng&#224;y n&#7871;u s&#7843;n ph&#7849;m giao sai v&#7899;i &#273;&#417;n &#273;&#7863;t h&#224;ng.
          B&#7841;n li&#234;n h&#7879; hotline ho&#7863;c email support@kennedystore.vn k&#232;m &#7843;nh s&#7843;n ph&#7849;m &#273;&#7875; &#273;&#432;&#7907;c x&#7917; l&#253; nhanh nh&#7845;t.
        </div>
      </div>
    </div>

    <div class="faq-item">
      <button class="faq-question" type="button">
        <span class="faq-number">4</span>
        <span class="faq-question-text">V&#236; sao t&#244;i kh&#244;ng nh&#7853;n &#273;&#432;&#7907;c email th&#244;ng b&#225;o/ k&#237;ch ho&#7841;t t&#224;i kho&#7843;n Kennedy Store?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          Email c&#243; th&#7875; b&#7883; l&#7885;c v&#224;o m&#7909;c Spam/Qu&#7843;ng c&#225;o, b&#7841;n vui l&#242;ng ki&#7875;m tra l&#7841;i c&#225;c m&#7909;c n&#224;y.
          N&#7871;u v&#7851;n kh&#244;ng th&#7845;y, h&#227;y li&#234;n h&#7879; hotline &#273;&#7875; &#273;&#432;&#7907;c h&#7895; tr&#7907; g&#7917;i l&#7841;i email k&#237;ch ho&#7841;t.
        </div>
      </div>
    </div>

    <div class="faq-item">
      <button class="faq-question" type="button">
        <span class="faq-number">5</span>
        <span class="faq-question-text">L&#224;m th&#7871; n&#224;o &#273;&#7875; thay &#273;&#7893;i th&#244;ng tin t&#224;i kho&#7843;n tr&#234;n Kennedy Store?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          Sau khi &#273;&#259;ng nh&#7853;p, b&#7841;n v&#224;o m&#7909;c "T&#224;i kho&#7843;n c&#7911;a t&#244;i" &#7903; g&#243;c tr&#234;n b&#234;n ph&#7843;i, ch&#7885;n "Ch&#7881;nh s&#7917;a th&#244;ng tin"
          &#273;&#7875; c&#7853;p nh&#7853;t h&#7885; t&#234;n, s&#7889; &#273;i&#7879;n tho&#7841;i, &#273;&#7883;a ch&#7881; nh&#7853;n h&#224;ng.
        </div>
      </div>
    </div>

    <div class="faq-item">
      <button class="faq-question" type="button">
        <span class="faq-number">6</span>
        <span class="faq-question-text">L&#224;m th&#7871; n&#224;o &#273;&#7875; l&#7845;y l&#7841;i m&#7853;t kh&#7849;u cho t&#224;i kho&#7843;n tr&#234;n Kennedy Store?</span>
        <svg class="faq-chevron" viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
      </button>
      <div class="faq-answer">
        <div class="faq-answer-inner">
          T&#7841;i trang &#273;&#259;ng nh&#7853;p, b&#7841;n b&#7845;m v&#224;o "Qu&#234;n m&#7853;t kh&#7849;u?", nh&#7853;p email &#273;&#227; &#273;&#259;ng k&#253;, h&#7879; th&#7889;ng s&#7869; g&#7917;i link &#273;&#7863;t l&#7841;i
          m&#7853;t kh&#7849;u m&#7899;i v&#7873; email c&#7911;a b&#7841;n.
        </div>
      </div>
    </div>

  </div>

  <div class="faq-contact-cta">
    <p><strong>V&#7851;n ch&#432;a t&#236;m &#273;&#432;&#7907;c c&#226;u tr&#7843; l&#7901;i?</strong>&#272;&#7897;i ng&#361; h&#7895; tr&#7907; c&#7911;a ch&#250;ng t&#244;i lu&#244;n s&#7861;n s&#224;ng gi&#250;p b&#7841;n.</p>
    <a href="tel:0936902554">Li&#234;n h&#7879; hotline</a>
  </div>

</main>

<%@ include file="includes/footer.jsp" %>

<script src="${pageContext.request.contextPath}/assets/js/main.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/faq.js"></script>
</body>
</html>
