package Controllers;

import Models.FlashSale;
import Models.FlashSaleItem;
import Models.Product;
import Services.FlashSaleServices;
import Services.ProductServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

// Quản lý khối "Flash Sale" ở trang chủ — chỉ Admin (RoleID=1) truy cập được,
// đã bị chặn tự động bởi Filters.StaffAuthFilter (áp dụng cho toàn bộ /admin/*).
@WebServlet(name = "FlashSaleServlet", value = "/admin/FlashSaleServlet")
public class FlashSaleServlet extends HttpServlet {

    private final FlashSaleServices fsSV = new FlashSaleServices();
    private final ProductServices pSV = new ProductServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            FlashSale active = fsSV.getActiveOrCreateDefault();
            List<FlashSaleItem> items = fsSV.getItemsWithProduct(active.getFlashSaleID());

            String keyword = request.getParameter("keyword");
            List<Product> searchResults = null;
            if (keyword != null && !keyword.isBlank()) {
                searchResults = pSV.search(null, keyword, null, null, null, 0, 20);
            }

            request.setAttribute("flashSale", active);
            request.setAttribute("items", items);
            request.setAttribute("keyword", keyword);
            request.setAttribute("searchResults", searchResults);
            request.getRequestDispatcher("/admin/flash-sale.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Có lỗi xảy ra khi tải trang Flash Sale.");
            request.getRequestDispatcher("/admin/flash-sale.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String contextPath = request.getContextPath();

        try {
            switch (action == null ? "" : action) {
                case "saveTitle": {
                    int flashSaleId = Integer.parseInt(request.getParameter("flashSaleId"));
                    String title = request.getParameter("title");
                    if (title != null && !title.isBlank()) {
                        fsSV.updateTitle(flashSaleId, title.trim());
                    }
                    response.sendRedirect(contextPath + "/admin/FlashSaleServlet");
                    return;
                }
                case "addItem": {
                    int flashSaleId = Integer.parseInt(request.getParameter("flashSaleId"));
                    int productId = Integer.parseInt(request.getParameter("productId"));
                    BigDecimal discount = parseDiscount(request.getParameter("discountPercent"));
                    String keyword = request.getParameter("keyword");
                    if (discount != null) {
                        fsSV.addOrUpdateItem(flashSaleId, productId, discount);
                    }
                    String redirectUrl = contextPath + "/admin/FlashSaleServlet";
                    if (keyword != null && !keyword.isBlank()) {
                        redirectUrl += "?keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8");
                    }
                    response.sendRedirect(redirectUrl);
                    return;
                }
                case "updateDiscount": {
                    int itemId = Integer.parseInt(request.getParameter("itemId"));
                    BigDecimal discount = parseDiscount(request.getParameter("discountPercent"));
                    if (discount != null) {
                        fsSV.updateDiscount(itemId, discount);
                    }
                    response.sendRedirect(contextPath + "/admin/FlashSaleServlet");
                    return;
                }
                case "removeItem": {
                    int itemId = Integer.parseInt(request.getParameter("itemId"));
                    fsSV.removeItem(itemId);
                    response.sendRedirect(contextPath + "/admin/FlashSaleServlet");
                    return;
                }
                default: {
                    response.sendRedirect(contextPath + "/admin/FlashSaleServlet");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(contextPath + "/admin/FlashSaleServlet?error=1");
        }
    }

    // % giảm phải nằm trong (0, 90] — khớp CHECK CONSTRAINT ở bảng FLASH_SALE_ITEM.
    // Trả về null nếu không hợp lệ để phía gọi bỏ qua thao tác thay vì để lỗi SQL bắn ra.
    private BigDecimal parseDiscount(String raw) {
        if (raw == null || raw.isBlank()) return null;
        try {
            BigDecimal value = new BigDecimal(raw.trim());
            if (value.compareTo(BigDecimal.ZERO) <= 0 || value.compareTo(new BigDecimal("90")) > 0) {
                return null;
            }
            return value;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
