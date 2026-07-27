package Controllers;

import Models.Users;
import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

// Xóa tài khoản - chỉ Admin. Xóa "hoàn toàn" bao gồm mọi dữ liệu liên quan
// (giỏ hàng, đơn hàng, thanh toán, đánh giá, ticket hỗ trợ do chính tài khoản tạo, chấm công...)
// thông qua UserServices.deleteCascade().
@WebServlet(name = "AccountDeleteServlet", value = "/admin/AccountDeleteServlet")
public class AccountDeleteServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        if (staff == null || staff.getRoleID() != 1) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return;
        }

        String idParam = request.getParameter("id");
        int id;
        try {
            id = Integer.parseInt(idParam);
        } catch (NumberFormatException e) {
            redirectWithError(request, response, "ID tài khoản không hợp lệ");
            return;
        }

        // Chặn Admin tự xóa chính tài khoản đang đăng nhập -> tránh tự khóa mình khỏi hệ thống
        if (id == staff.getId()) {
            redirectWithError(request, response, "Không thể tự xóa tài khoản đang đăng nhập");
            return;
        }

        try {
            uSV.deleteCascade(id);
        } catch (Exception e) {
            e.printStackTrace();
            redirectWithError(request, response, "Xóa tài khoản thất bại, vui lòng thử lại");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/admin/AccountListServlet");
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response, String message) throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + "/admin/AccountListServlet?error=" + encoded);
    }
}
