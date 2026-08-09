package Controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet(name = "LogoutServlet", value = "/LogoutServlet")
public class LogoutServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            // Chỉ xoá phiên khách hàng, giữ nguyên phiên "staff" (nếu trình duyệt
            // này đang đồng thời đăng nhập cả nội bộ) — không invalidate() cả session.
            session.removeAttribute("user");
            session.removeAttribute("cartCount");
        }

        // 2. Xóa Cookie ghi nhớ đăng nhập
        Cookie cEmail = new Cookie("c_email", "");
        Cookie cPass = new Cookie("c_pass", "");
        cEmail.setMaxAge(0);
        cPass.setMaxAge(0);
        response.addCookie(cEmail);
        response.addCookie(cPass);

        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    }
}