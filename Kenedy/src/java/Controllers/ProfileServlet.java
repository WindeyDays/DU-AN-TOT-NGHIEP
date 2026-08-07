package Controllers;

import Models.Users;
import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.util.UUID;

/**
 * Xử lý trang profile.jsp:
 *  - action mặc định (không có "action" param): cập nhật họ tên/SĐT/địa chỉ/ngày sinh + avatar (nếu có chọn ảnh mới)
 *  - action=changePassword: đổi mật khẩu, yêu cầu đúng mật khẩu hiện tại
 *
 * LƯU Ý: cần đã chạy ALTER TABLE ACCOUNT ADD AvatarURL VARCHAR(500) NULL; trên DB
 * trước khi dùng upload avatar, nếu không sẽ báo lỗi khi lưu ảnh đại diện.
 */
@WebServlet(name = "ProfileServlet", value = "/ProfileServlet")
@MultipartConfig(
        maxFileSize = 3 * 1024 * 1024,
        maxRequestSize = 5 * 1024 * 1024
)
public class ProfileServlet extends HttpServlet {
    UserServices uSV = new UserServices();
    private static final String SUB_FOLDER = "avatars";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Users user = (Users) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("changePassword".equals(action)) {
                handleChangePassword(request, response, user);
            } else {
                handleUpdateInfo(request, response, user, session);
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/profile.jsp?error=1");
        }
    }

    private void handleUpdateInfo(HttpServletRequest request, HttpServletResponse response,
                                   Users user, HttpSession session) throws Exception, IOException, ServletException {
        user.setFullName(request.getParameter("fullName"));
        user.setPhone(request.getParameter("phone"));
        user.setAddress(request.getParameter("address"));

        String dobStr = request.getParameter("dateOfBirth");
        user.setDateOfBirth((dobStr != null && !dobStr.isBlank()) ? LocalDate.parse(dobStr) : null);

        uSV.updateBasicInfo(user);

        // Avatar: chỉ xử lý nếu người dùng có chọn file mới
        String newAvatarUrl = handleAvatarUpload(request);
        if (newAvatarUrl != null) {
            uSV.updateAvatar(user.getId(), newAvatarUrl);
            user.setAvatarURL(newAvatarUrl);
        }

        // Cập nhật lại session để header/sidebar hiện đúng thông tin mới ngay, không cần đăng nhập lại
        session.setAttribute("user", user);

        response.sendRedirect(request.getContextPath() + "/profile.jsp?updated=1");
    }

    private void handleChangePassword(HttpServletRequest request, HttpServletResponse response, Users user)
            throws Exception, IOException {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmNewPassword = request.getParameter("confirmNewPassword");

        if (newPassword == null || !newPassword.equals(confirmNewPassword)) {
            response.sendRedirect(request.getContextPath() + "/profile.jsp?pwError=mismatch");
            return;
        }

        boolean success = uSV.changePassword(user.getId(), currentPassword, newPassword);
        if (!success) {
            response.sendRedirect(request.getContextPath() + "/profile.jsp?pwError=wrong");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/profile.jsp?pwUpdated=1");
    }

    private String handleAvatarUpload(HttpServletRequest request) throws IOException, ServletException {
        Part filePart = request.getPart("avatarFile");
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
