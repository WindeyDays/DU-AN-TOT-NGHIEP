<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- ============================================================
     includes/navbar.jsp
     Thanh menu chính + mega menu xổ xuống khi hover (Đã bỏ nút Danh Mục thừa).
============================================================ --%>
<style>
    /* CSS tinh chỉnh để dàn đều và cân bằng thanh Navbar */
    .site-nav {
        background-color: #ffffff;
        border-bottom: 1px solid #eee;
        box-shadow: 0 2px 4px rgba(0,0,0,0.03);
    }
    .nav-bar {
        max-width: 1200px;
        margin: 0 auto;
        display: flex;
        justify-content: center; /* Căn giữa toàn bộ thanh menu */
        align-items: center;
    }
    .nav-menu {
        display: flex;
        list-style: none;
        margin: 0;
        padding: 0;
        width: 100%;
        justify-content: space-between; /* Dàn đều 4 danh mục trên toàn thanh menu */
    }
    .nav-item {
        flex: 1;
        text-align: center;
    }
    .nav-link {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 6px;
        padding: 14px 16px;
        font-weight: 600;
        color: #333;
        text-decoration: none;
        transition: color 0.2s ease;
        width: 100%;
        box-sizing: border-box;
    }
    .nav-link:hover {
        color: #d9534f;
    }
    .nav-link svg {
        width: 16px;
        height: 16px;
    }
</style>

<nav class="site-nav">
    <div class="nav-bar">

        <ul class="nav-menu">

            <%-- 1. DỤNG CỤ HỌC TẬP --%>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap" class="nav-link">
                    Dụng cụ học tập
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Bút &amp; viết</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=but-bi-but-muc">Bút bi, bút mực</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=but-chi-but-mau">Bút chì, bút màu</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=but-da-quang">Bút dạ quang, highlight</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Vở &amp; giấy</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=vo-ke-ngang">Vở kẻ ngang, ô ly</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=so-tay">Sổ tay, sổ ghi chép</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=giay-note">Giấy note, giấy in</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Dụng cụ tính toán</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=may-tinh-cam-tay">Máy tính cầm tay</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=thuoc-compa">Thước, compa, êke</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Cặp &amp; balo</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=cap-sach">Cặp sách học sinh</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=dung-cu-hoc-tap&sub=hop-but">Hộp bút, hộp đựng</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <%-- 2. MỸ THUẬT --%>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat" class="nav-link">
                    Mỹ thuật
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Vẽ &amp; tô màu</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=mau-nuoc-mau-sap">Màu nước, màu sáp</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=but-chi-mau">Bút chì màu, chì than</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=co-ve">Cọ vẽ các loại</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Giấy mỹ thuật</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=giay-ve-canvas">Giấy vẽ, giấy canvas</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=sketchbook">Sổ phác thảo (sketchbook)</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Thủ công</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=dat-nan-giay-mau">Đất nặn, giấy màu</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=keo-keo-bang-dinh">Kéo, keo, băng dính</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Giá vẽ &amp; khung</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=gia-ve-mini">Giá vẽ mini</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=my-thuat&sub=khung-tranh">Khung tranh</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <%-- 3. TÀI LIỆU HỌC TẬP --%>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap" class="nav-link">
                    Tài liệu học tập
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Ngoại ngữ</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=bo-tai-lieu-ielts">Bộ tài liệu IELTS</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=bo-de-luyen-tu-a-z">Bộ đề luyện từ A-Z cho học sinh cấp 3</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=tu-dien">Bộ từ điển Cambridge/Oxford</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Nâng cao</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=bo-de-luyen-nang-cao">Bộ đề luyện nâng cao dành cho học sinh giỏi</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=ngu-phap-tieng-anh">Trọn bộ ngữ pháp tiếng Anh đầy đủ nhất</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=tai-lieu-ngoai-ngu-khac">Tài liệu ngoại ngữ (Nhật/Pháp/Trung/Hàn...)</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Tin học</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=cong-nghe-thong-tin">Rèn luyện Công nghệ thông tin</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=photoshop-canva">Học Photoshop/Canva bài bản từ A-Z</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=office-learning">Office Learning - Trọn bộ tin học văn phòng</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Chương trình học</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=chuong-trinh-12-nam">Trọn bộ chương trình 12 năm học</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=tai-lieu-hoc-tap&sub=sach-cho-be">Sách cho bé từ 2 - 5 tuổi</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <%-- 4. THIẾT BỊ CHUYÊN DỤNG --%>
            <li class="nav-item">
                <a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung" class="nav-link">
                    Thiết bị chuyên dụng
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Giảng dạy</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=bang-trang-bang-tu">Bảng trắng, bảng từ</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=but-trinh-chieu">Bút trình chiếu</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Văn phòng</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=may-in-scan">Máy in, máy scan mini</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=may-huy-giay">Máy hủy giấy</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Phòng thí nghiệm</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=dung-cu-thuc-hanh">Dụng cụ thực hành</a></li>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=thiet-bi-do-luong">Thiết bị đo lường</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Khác</p>
                            <ul>
                                <li><a href="${pageContext.request.contextPath}/products.jsp?category=thiet-bi-chuyen-dung&sub=khac">Thiết bị chuyên dụng khác</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

        </ul>
    </div>
</nav>