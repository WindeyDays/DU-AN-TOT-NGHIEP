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

// Trang chủ của Nhân viên sau khi đăng nhập (tương đương DashboardServlet của Admin,
// nhưng employee/dashboard.jsp chỉ hiển thị số liệu vận hành, không lộ doanh thu/tài khoản).
// Cho phép cả Admin (RoleID=1) vào xem chung 1 URL này nếu cần, không chỉ RoleID=2.
@WebServlet(name = "EmployeeDashboardServlet", value = "/employee/DashboardServlet")
public class EmployeeDashboardServlet extends HttpServlet {
    private final DashboardServices dSV = new DashboardServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        if (staff == null || (staff.getRoleID() != 1 && staff.getRoleID() != 2)) {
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

        request.getRequestDispatcher("/employee/dashboard.jsp").forward(request, response);
    }
}
