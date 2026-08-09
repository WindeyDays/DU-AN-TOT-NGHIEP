package Controllers;

import Models.DashboardStats;
import Models.Users;
import Services.DashboardServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

// Trang chủ thật sự của Admin sau khi đăng nhập (thay cho việc tạm redirect vào AccountListServlet).
@WebServlet(name = "DashboardServlet", value = "/admin/DashboardServlet")
public class DashboardServlet extends HttpServlet {
    DashboardServices dSV = new DashboardServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        if (staff == null || staff.getRoleID() != 1) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return;
        }

        try {
            DashboardStats stats = dSV.getStats();
            request.setAttribute("stats", stats);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải số liệu tổng quan");
        }

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }
}
