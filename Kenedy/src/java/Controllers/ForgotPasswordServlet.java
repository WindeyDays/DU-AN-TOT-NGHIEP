package Controllers;

import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

// Bước 1 của "Quên mật khẩu": khách nhập email -> tạo token -> hiển thị link đặt lại.
// LƯU Ý: project chưa cấu hình gửi email (không có SMTP/thư viện mail nào trong
// WEB-INF/lib), nên link được HIỂN THỊ TRỰC TIẾP trên màn hình thay vì gửi qua email
// thật. Nếu sau này có SMTP, chỉ cần thay đoạn setAttribute("resetLink", ...) hiển thị
// bằng đoạn gửi email chứa link đó, phần còn lại (tạo/kiểm tra token) không cần đổi.
@WebServlet(name = "ForgotPasswordServlet", value = "/ForgotPasswordServlet")
public class ForgotPasswordServlet extends HttpServlet {
    private final UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String email = request.getParameter("email");

        try {
            String token = (email != null && !email.isBlank()) ? uSV.createResetToken(email.trim()) : null;

            if (token != null) {
                String resetLink = request.getScheme() + "://" + request.getServerName()
                        + (request.getServerPort() != 80 && request.getServerPort() != 443 ? ":" + request.getServerPort() : "")
                        + request.getContextPath() + "/ResetPasswordServlet?token=" + token;
                request.setAttribute("resetLink", resetLink);
            }

            // Luôn hiện cùng 1 thông báo dù email có tồn tại hay không, tránh lộ thông tin
            // email nào đã đăng ký trong hệ thống (chỉ khác là resetLink có được set hay không).
            request.setAttribute("submitted", true);
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Đã có lỗi xảy ra, vui lòng thử lại");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
        }
    }
}
