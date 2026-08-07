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
import java.time.LocalDate;

// Thêm tài khoản - chỉ Admin. Có thể tạo tài khoản với bất kỳ RoleID nào (1 Admin / 2 Nhân viên / 3 Khách hàng),
// khác với RegisterServlet (chỉ tạo khách hàng RoleID = 3, dành cho công khai).
@WebServlet(name = "StaffAddServlet", value = "/admin/AccountAddServlet")
public class StaffAddServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (requireAdmin(request, response) == null) return;
        request.getRequestDispatcher("/admin/account-add.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (requireAdmin(request, response) == null) return;

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String dobParam = request.getParameter("dateOfBirth");
        String status = request.getParameter("status");
        String roleIDParam = request.getParameter("roleID");

        if (isBlank(fullName) || isBlank(email) || isBlank(password) || isBlank(roleIDParam)) {
            forwardWithError(request, response, "Vui lòng nhập đầy đủ Họ tên, Email, Mật khẩu và Vai trò");
            return;
        }

        try {
            if (uSV.checkEmail(email)) {
                forwardWithError(request, response, "Email đã tồn tại");
                return;
            }

            Users u = new Users();
            u.setFullName(fullName);
            u.setEmail(email);
            u.setPasswordHash(password);
            u.setPhone(phone);
            u.setAddress(address);
            u.setDateOfBirth(!isBlank(dobParam) ? LocalDate.parse(dobParam) : null);
            u.setStatus(!isBlank(status) ? status : "ACTIVE");
            u.setRoleID(Integer.parseInt(roleIDParam));

            uSV.add(u);
            response.sendRedirect(request.getContextPath() + "/admin/AccountListServlet");
        } catch (Exception e) {
            e.printStackTrace();
            forwardWithError(request, response, "Thêm tài khoản thất bại, vui lòng kiểm tra lại dữ liệu");
        }
    }

    private Users requireAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;
        if (staff == null || staff.getRoleID() != 1) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return null;
        }
        return staff;
    }

    private boolean isBlank(String s) {
        return s == null || s.isBlank();
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response, String message)
            throws ServletException, IOException {
        request.setAttribute("error", message);
        request.getRequestDispatcher("/admin/account-add.jsp").forward(request, response);
    }
}
