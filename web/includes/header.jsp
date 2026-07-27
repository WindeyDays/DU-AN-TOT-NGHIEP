<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="user" value="${sessionScope.user}" />

<%-- ============================================================
     includes/header.jsp
     Thanh header trên cùng: logo, tìm kiếm, đăng nhập/đăng xuất, hotline, giỏ hàng.
============================================================ --%>
<header class="site-header">
    <div class="header-bar">

        <a href="${pageContext.request.contextPath}/home" class="brand">
            <img src="${pageContext.request.contextPath}/assets/img/logo.png" alt="Kennedy Store" class="brand-logo">
        </a>

        <form class="search-form" action="${pageContext.request.contextPath}/SearchServlet" method="get">
            <input type="text" name="keyword" placeholder="Tìm kiếm sản phẩm...">
            <button type="submit" aria-label="Tìm kiếm">
                <svg viewBox="0 0 24 24" fill="none" width="18" height="18"><circle cx="11" cy="11" r="7" stroke="currentColor" stroke-width="2"/><path d="M21 21l-4.3-4.3" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
            </button>
        </form>

        <div class="header-actions">

            <div class="header-action">
                <svg class="ico" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="8" r="3.5" stroke="currentColor" stroke-width="1.8"/><path d="M4.5 20c1.5-4 5-5.5 7.5-5.5s6 1.5 7.5 5.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
                <span class="label">
          <c:choose>
              <c:when test="${not empty user}">
                  <strong>${user.fullName}</strong>
                  <a href="${pageContext.request.contextPath}/LogoutServlet" class="auth-link">Đăng xuất</a>
              </c:when>
              <c:otherwise>
                  <a href="${pageContext.request.contextPath}/login.jsp" class="auth-link">Đăng nhập</a>
                  <a href="${pageContext.request.contextPath}/register.jsp" class="auth-link auth-link-strong">Đăng ký</a>
              </c:otherwise>
          </c:choose>
        </span>
            </div>

            <a href="tel:0936902554" class="header-action">
                <svg class="ico" viewBox="0 0 24 24" fill="none"><path d="M4 5c0-.6.4-1 1-1h2.4c.5 0 .9.3 1 .8l.8 3.2c.1.4 0 .8-.3 1.1L7.6 10.4a12 12 0 0 0 6 6l1.3-1.3c.3-.3.7-.4 1.1-.3l3.2.8c.5.1.8.5.8 1V19c0 .6-.4 1-1 1h-1C9.9 20 4 14.1 4 6.9V5Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
                <span class="label">Hotline hỗ trợ<span class="hot">093 6902 554</span></span>
            </a>

            <a href="${pageContext.request.contextPath}/CartServlet?action=view" class="header-action cart-badge">
        <span style="position:relative;display:inline-flex;">
          <svg class="ico" viewBox="0 0 24 24" fill="none"><path d="M3 4h2l2.2 11.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/><circle cx="10" cy="20" r="1.3" fill="currentColor"/><circle cx="17" cy="20" r="1.3" fill="currentColor"/></svg>
          <span class="count">${empty sessionScope.cartCount ? 0 : sessionScope.cartCount}</span>
        </span>
                <span class="label"><strong>Giỏ hàng</strong></span>
            </a>

        </div>
    </div>
</header>