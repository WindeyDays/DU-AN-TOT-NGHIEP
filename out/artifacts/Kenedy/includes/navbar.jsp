<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- ============================================================
     includes/navbar.jsp
     Thanh menu danh mục + mega menu xổ xuống khi hover.
     TODO: Nội dung danh mục hiện là placeholder.
     Khi có bảng danh mục cha-con thật (sau khi chốt schema), thay từng khối
     <li class="nav-item"> bên dưới bằng <c:forEach> lặp qua danh mục cha,
     và bên trong mega-menu lặp qua danh mục con tương ứng từ bảng CATEGORY.
============================================================ --%>
<nav class="site-nav">
    <div class="nav-bar">

        <button class="nav-catalog-btn" type="button">
            <svg viewBox="0 0 24 24" fill="none"><path d="M4 6h16M4 12h16M4 18h10" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
            DANH MỤC SẢN PHẨM
        </button>

        <ul class="nav-menu">

            <li class="nav-item">
                <a href="#" class="nav-link">Dụng cụ học tập
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Bút &amp; viết</p>
                            <ul>
                                <li><a href="#">Bút bi, bút mực</a></li>
                                <li><a href="#">Bút chì, bút màu</a></li>
                                <li><a href="#">Bút dạ quang, highlight</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Vở &amp; giấy</p>
                            <ul>
                                <li><a href="#">Vở kẻ ngang, ô ly</a></li>
                                <li><a href="#">Sổ tay, sổ ghi chép</a></li>
                                <li><a href="#">Giấy note, giấy in</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Dụng cụ tính toán</p>
                            <ul>
                                <li><a href="#">Máy tính cầm tay</a></li>
                                <li><a href="#">Thước, compa, êke</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Cặp &amp; balo</p>
                            <ul>
                                <li><a href="#">Cặp sách học sinh</a></li>
                                <li><a href="#">Hộp bút, hộp đựng</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <li class="nav-item">
                <a href="#" class="nav-link">Mỹ thuật
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Vẽ &amp; tô màu</p>
                            <ul>
                                <li><a href="#">Màu nước, màu sáp</a></li>
                                <li><a href="#">Bút chì màu, chì than</a></li>
                                <li><a href="#">Cọ vẽ các loại</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Giấy mỹ thuật</p>
                            <ul>
                                <li><a href="#">Giấy vẽ, giấy canvas</a></li>
                                <li><a href="#">Sổ phác thảo (sketchbook)</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Thủ công</p>
                            <ul>
                                <li><a href="#">Đất nặn, giấy màu</a></li>
                                <li><a href="#">Kéo, keo, băng dính</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Giá vẽ &amp; khung</p>
                            <ul>
                                <li><a href="#">Giá vẽ mini</a></li>
                                <li><a href="#">Khung tranh</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <li class="nav-item">
                <a href="#" class="nav-link">Tài liệu học tập
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Ngoại ngữ</p>
                            <ul>
                                <li><a href="#">Bộ tài liệu IELTS</a></li>
                                <li><a href="#">Bộ đề luyện từ A-Z cho học sinh cấp 3</a></li>
                                <li><a href="#">Bộ từ điển Cambridge/Oxford</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Nâng cao</p>
                            <ul>
                                <li><a href="#">Bộ đề luyện nâng cao dành cho học sinh giỏi</a></li>
                                <li><a href="#">Trọn bộ ngữ pháp tiếng Anh đầy đủ nhất</a></li>
                                <li><a href="#">Tài liệu ngoại ngữ (Nhật/Pháp/Trung/Hàn...)</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Tin học</p>
                            <ul>
                                <li><a href="#">Rèn luyện Công nghệ thông tin</a></li>
                                <li><a href="#">Học Photoshop/Canva bài bản từ A-Z</a></li>
                                <li><a href="#">Office Learning - Trọn bộ tin học văn phòng</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Chương trình học</p>
                            <ul>
                                <li><a href="#">Trọn bộ chương trình 12 năm học</a></li>
                                <li><a href="#">Sách cho bé từ 2 - 5 tuổi</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

            <li class="nav-item">
                <a href="#" class="nav-link">Thiết bị chuyên dụng
                    <svg viewBox="0 0 24 24" fill="none"><path d="M6 9l6 6 6-6" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </a>
                <div class="mega">
                    <div class="mega-grid">
                        <div class="mega-col">
                            <p class="mega-col-title">Giảng dạy</p>
                            <ul>
                                <li><a href="#">Bảng trắng, bảng từ</a></li>
                                <li><a href="#">Bút trình chiếu</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Văn phòng</p>
                            <ul>
                                <li><a href="#">Máy in, máy scan mini</a></li>
                                <li><a href="#">Máy hủy giấy</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Phòng thí nghiệm</p>
                            <ul>
                                <li><a href="#">Dụng cụ thực hành</a></li>
                                <li><a href="#">Thiết bị đo lường</a></li>
                            </ul>
                        </div>
                        <div class="mega-col">
                            <p class="mega-col-title">Khác</p>
                            <ul>
                                <li><a href="#">Thiết bị chuyên dụng khác</a></li>
                            </ul>
                        </div>
                    </div>
                </div>
            </li>

        </ul>
    </div>
</nav>