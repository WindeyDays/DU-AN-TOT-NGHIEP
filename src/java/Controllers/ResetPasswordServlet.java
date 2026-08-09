package Controllers;

import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

// Bước 2 của "Quên mật khẩu": kiểm tra token hợp lệ (đúng + chưa hết hạn 30 phút) rồi cho đặt mật khẩu mới.
@WebServlet(name = "ResetPasswordServlet", value = "/ResetPasswordServlet")
public class ResetPasswordServlet extends HttpServlet {
    private final UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String token = request.getParameter("token");
        try {
            int accountId = (token != null) ? uSV.validateResetToken(token) : -1;
            if (accountId == -1) {
                request.setAttribute("invalidToken", true);
            } else {
                request.setAttribute("token", token);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("invalidToken", true);
        }
        request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String token = request.getParameter("token");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        try {
            int accountId = (token != null) ? uSV.validateResetToken(token) : -1;
            if (accountId == -1) {
                request.setAttribute("invalidToken", true);
                request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
                return;
            }

            if (newPassword == null || newPassword.isBlank() || newPassword.length() < 6) {
                request.setAttribute("token", token);
                request.setAttribute("error", "Mật khẩu mới phải có ít nhất 6 ký tự");
                request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("token", token);
                request.setAttribute("error", "Mật khẩu xác nhận không khớp");
                request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
                return;
            }

            uSV.resetPassword(accountId, newPassword);
            response.sendRedirect(request.getContextPath() + "/login.jsp?resetSuccess=1");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("token", token);
            request.setAttribute("error", "Đã có lỗi xảy ra, vui lòng thử lại");
            request.getRequestDispatcher("/reset-password.jsp").forward(request, response);
        }
    }
}
