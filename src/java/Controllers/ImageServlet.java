package Controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;

/**
 * Servlet dùng để "phát" (serve) lại các file ảnh đang được lưu ở một thư mục
 * NẰM NGOÀI project (không nằm trong web app), để tránh bị Tomcat/NetBeans xoá
 * mất mỗi khi build/deploy lại.
 *
 * Cách hoạt động: khi trình duyệt gọi tới URL dạng
 *   /uploads/products/xxxx.jpg
 *   /uploads/categories/xxxx.jpg
 *   /uploads/posters/xxxx.jpg
 *   /uploads/avatars/xxxx.jpg
 * servlet này sẽ đọc đúng file tương ứng trong ROOT_UPLOAD_DIR + phần path đó,
 * rồi ghi ngược lại nội dung file (bytes) vào response, trình duyệt sẽ hiển thị
 * y hệt như đang load 1 file ảnh tĩnh bình thường.
 *
 * QUAN TRỌNG: đổi ROOT_UPLOAD_DIR bên dưới cho khớp với máy bạn đang chạy.
 * Thư mục này KHÔNG nằm trong project, bạn cần tự tạo nó trên ổ đĩa 1 lần
 * (hoặc để code tự tạo, xem UploadPathHelper).
 */
@WebServlet(name = "ImageServlet", value = "/uploads/*")
public class ImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String pathInfo = request.getPathInfo(); // VD: "/products/xxxx.jpg"
        if (pathInfo == null || pathInfo.isBlank() || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Chống truy cập ra ngoài thư mục gốc (path traversal) kiểu "../../..."
        if (pathInfo.contains("..")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        File file = new File(UploadPathHelper.ROOT_UPLOAD_DIR, pathInfo);
        if (!file.exists() || !file.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String mimeType = Files.probeContentType(file.toPath());
        response.setContentType(mimeType != null ? mimeType : "application/octet-stream");
        response.setContentLengthLong(file.length());

        try (FileInputStream in = new FileInputStream(file);
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}
