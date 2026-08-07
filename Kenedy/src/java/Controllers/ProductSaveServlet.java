package Controllers;

import Models.Product;
import Services.ProductServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/**
 * Xử lý cả THÊM và SỬA sản phẩm (dùng chung 1 servlet, phân biệt bằng có/không có productID).
 * Ảnh được upload thật (không chỉ dán link) và lưu vào thư mục NGOÀI project
 * (xem UploadPathHelper.ROOT_UPLOAD_DIR) để không bị mất khi build/deploy lại.
 * Ảnh được phát lại cho trình duyệt thông qua ImageServlet (url pattern /uploads/*).
 */
@WebServlet(name = "ProductSaveServlet", value = "/admin/ProductSaveServlet")
@MultipartConfig(
        maxFileSize = 5 * 1024 * 1024,      // 5MB / ảnh
        maxRequestSize = 10 * 1024 * 1024   // 10MB / request
)
public class ProductSaveServlet extends HttpServlet {
    ProductServices pSV = new ProductServices();
    private static final String SUB_FOLDER = "products";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String productIDStr = request.getParameter("productID");
        boolean isEdit = (productIDStr != null && !productIDStr.isBlank());

        try {
            Product p = new Product();
            if (isEdit) {
                p.setProductID(Integer.parseInt(productIDStr));
            }
            p.setProductName(request.getParameter("productName"));
            p.setDescription(request.getParameter("description"));
            p.setPrice(new BigDecimal(request.getParameter("price")));
            p.setQuantity(Integer.parseInt(request.getParameter("quantity")));
            p.setStatus(request.getParameter("status"));
            p.setCategoryID(Integer.parseInt(request.getParameter("categoryID")));

            // --- Xử lý ảnh upload ---
            String savedImageUrl = handleImageUpload(request);
            if (savedImageUrl != null) {
                // Có ảnh mới -> dùng ảnh mới
                p.setImageURL(savedImageUrl);
            } else {
                // Không chọn ảnh mới (khi sửa) -> giữ nguyên ảnh cũ, truyền qua field ẩn existingImageURL
                String existing = request.getParameter("existingImageURL");
                p.setImageURL(existing);
            }

            if (isEdit) {
                pSV.update(p);
            } else {
                pSV.add(p);
            }

            response.sendRedirect(request.getContextPath() + "/admin/ProductListServlet");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Lưu sản phẩm thất bại: " + e.getMessage());
            request.getRequestDispatcher("/admin/product-form.jsp").forward(request, response);
        }
    }

    /**
     * Đọc file ảnh từ input "imageFile" (nếu người dùng có chọn), lưu vào thư mục
     * NGOÀI project (UploadPathHelper.ROOT_UPLOAD_DIR/products/) với tên file ngẫu
     * nhiên (UUID) để tránh trùng tên. Trả về URL công khai (VD: /uploads/products/xxxx.jpg)
     * hoặc null nếu người dùng không chọn ảnh mới.
     */
    private String handleImageUpload(HttpServletRequest request) throws IOException, ServletException {
        Part filePart = request.getPart("imageFile");
        if (filePart == null || filePart.getSize() == 0) {
            return null;
        }

        String originalName = filePart.getSubmittedFileName();
        String extension = "";
        if (originalName != null && originalName.contains(".")) {
            extension = originalName.substring(originalName.lastIndexOf('.'));
        }
        String newFileName = UUID.randomUUID().toString() + extension;

        File uploadDir = UploadPathHelper.getSubDir(SUB_FOLDER);
        File targetFile = new File(uploadDir, newFileName);
        try (InputStream input = filePart.getInputStream()) {
            Files.copy(input, targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        return UploadPathHelper.buildPublicUrl(SUB_FOLDER, newFileName);
    }
}
