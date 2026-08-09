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
import java.util.List;

// Danh sách tài khoản - chỉ Admin xem được (StaffAuthFilter đã chặn /admin/* ở tầng ngoài,
// đây là lớp kiểm tra thứ hai cho chắc chắn).
@WebServlet(name = "AccountListServlet", value = "/admin/AccountListServlet")
public class AccountListServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        if (staff == null || staff.getRoleID() != 1) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return;
        }

        // Cho phép các servlet khác (vd AccountDeleteServlet) redirect về đây kèm thông báo lỗi qua query string,
        // vì sendRedirect() không giữ được request attribute.
        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            request.setAttribute("error", errorParam);
        }

        try {
            List<Users> accounts = uSV.getAll();
            request.setAttribute("accounts", accounts);
            request.setAttribute("adminCount", uSV.countAdmins());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải danh sách tài khoản. Vui lòng thử lại.");
        }
        request.getRequestDispatcher("/admin/accounts.jsp").forward(request, response);
    }
}
