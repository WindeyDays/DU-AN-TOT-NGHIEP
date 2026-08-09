package Controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

// Logout riêng cho cổng nội bộ (dùng chung cho cả Admin và Nhân viên,
// vì cả hai đều đăng nhập qua cùng StaffLoginServlet và cùng session key "staff").
@WebServlet(name = "StaffLogoutServlet", value = "/StaffLogoutServlet")
public class StaffLogoutServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            // Chỉ xoá phiên nội bộ (staff), giữ nguyên phiên "user" (nếu trình duyệt
            // này đang đồng thời đăng nhập khách hàng) — không invalidate() cả session.
            session.removeAttribute("staff");
        }
        response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
