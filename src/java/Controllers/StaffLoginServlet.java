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

// Administrative Portal: cổng đăng nhập nội bộ, tách biệt hoàn toàn với LoginServlet của khách hàng.
// Chỉ chấp nhận RoleID = 1 (Admin) hoặc RoleID = 2 (Nhân viên)[cite: 5].
@WebServlet(name = "StaffLoginServlet", value = "/StaffLoginServlet")
public class StaffLoginServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        // BỔ SUNG MỚI: Nếu đã có session "staff" còn hiệu lực -> Tự động chuyển hướng theo Role
        if (staff != null && "ACTIVE".equals(staff.getStatus())) {
            redirectByRole(staff, request, response);
            return;
        }

        // Chưa đăng nhập -> Hiển thị form login nội bộ
        request.getRequestDispatcher("staff/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            if ("Đăng Nhập".equals(action)) {
                Users staff = uSV.loginStaff(email, password);

                if (staff == null) {
                    request.setAttribute("error", "Sai email/mật khẩu hoặc tài khoản không có quyền truy cập cổng nội bộ");
                    request.getRequestDispatcher("staff/login.jsp").forward(request, response);
                    return;
                }

                if (!"ACTIVE".equals(staff.getStatus())) {
                    request.setAttribute("error", "Tài khoản đã bị khóa hoặc ngưng hoạt động");
                    request.getRequestDispatcher("staff/login.jsp").forward(request, response);
                    return;
                }

                // Dùng key session riêng "staff" (khác với "user" của khách hàng)
                HttpSession session = request.getSession();
                session.setAttribute("staff", staff);
                // Không xoá "user": khách hàng và nội bộ dùng 2 attribute độc lập
                // trong cùng session, đăng nhập bên này không được văng bên kia.
                session.setMaxInactiveInterval(30 * 60);

                // Chuyển hướng dựa trên Role
                redirectByRole(staff, request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Đã có lỗi xảy ra, vui lòng thử lại");
            request.getRequestDispatcher("staff/login.jsp").forward(request, response);
        }
    }

    // Hàm phụ điều hướng theo RoleID
    private void redirectByRole(Users staff, HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (staff.getRoleID() == 1) {
            response.sendRedirect(request.getContextPath() + "/admin/DashboardServlet");
        } else {
            response.sendRedirect(request.getContextPath() + "/employee/DashboardServlet");
        }
    }
}