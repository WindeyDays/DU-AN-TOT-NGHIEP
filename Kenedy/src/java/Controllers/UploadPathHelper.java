package Controllers;

import java.io.File;

/**
 * Nơi duy nhất khai báo thư mục lưu ảnh upload (nằm NGOÀI project) — dùng chung
 * cho ProductSaveServlet, CategoryServlet, PosterSaveServlet, ProfileServlet
 * và ImageServlet. Muốn đổi ổ đĩa/đường dẫn lưu ảnh thì chỉ cần sửa 1 chỗ này.
 *
 * Mỗi loại ảnh nằm trong 1 thư mục con riêng dưới ROOT_UPLOAD_DIR:
 *   ROOT_UPLOAD_DIR/products/
 *   ROOT_UPLOAD_DIR/categories/
 *   ROOT_UPLOAD_DIR/posters/
 *   ROOT_UPLOAD_DIR/avatars/
 */
public class UploadPathHelper {

    // TODO: đổi đường dẫn này cho khớp máy bạn (Windows). Nếu chạy Linux/Mac thì
    // đổi thành kiểu "/home/tenban/kennedy-uploads" hoặc "/var/kennedy-uploads".
    public static final String ROOT_UPLOAD_DIR = "C:/kennedy-uploads";

    /**
     * Trả về File trỏ tới thư mục con (products/categories/posters/avatars),
     * tự tạo thư mục nếu chưa tồn tại.
     */
    public static File getSubDir(String subFolderName) {
        File dir = new File(ROOT_UPLOAD_DIR, subFolderName);
        if (!dir.exists()) {
            dir.mkdirs();
        }
        return dir;
    }

    /**
     * Ghép thành URL context-relative để lưu vào cột ImageURL trong DB,
     * VD: buildPublicUrl("products", "abc.jpg") -> "/uploads/products/abc.jpg"
     */
    public static String buildPublicUrl(String subFolderName, String fileName) {
        return "/uploads/" + subFolderName + "/" + fileName;
    }
}
