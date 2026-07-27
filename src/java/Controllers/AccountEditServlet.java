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
import java.time.LocalDate;

// Sửa tài khoản - chỉ Admin.
// Quy tắc bắt buộc:
// 1. Admin không được tự sửa chính tài khoản đang đăng nhập (bao gồm RoleID và Status).
// 2. Nếu tài khoản mục tiêu là Admin và là Admin DUY NHẤT còn lại trong hệ thống -> khóa hoàn toàn, không cho sửa.
// 3. Ngoài 2 trường hợp trên, Admin được sửa mọi tài khoản khác, kể cả đổi RoleID thành 1 (Admin) cho tài khoản đó.
@WebServlet(name = "AccountEditServlet", value = "/admin/AccountEditServlet")
public class AccountEditServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Users staff = requireAdmin(request, response);
        if (staff == null) return;

        Users target = loadEditableTarget(request, response, staff, request.getParameter("id"));
        if (target == null) return; // đã tự redirect kèm lỗi bên trong

        request.setAttribute("target", target);
        request.getRequestDispatcher("/admin/account-edit.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Users staff = requireAdmin(request, response);
        if (staff == null) return;

        String idParam = request.getParameter("id");
        Users target = loadEditableTarget(request, response, staff, idParam);
        if (target == null) return;

        try {
            target.setFullName(request.getParameter("fullName"));
            target.setEmail(request.getParameter("email"));
            target.setPhone(request.getParameter("phone"));
            target.setAddress(request.getParameter("address"));

            String dobParam = request.getParameter("dateOfBirth");
            target.setDateOfBirth(dobParam != null && !dobParam.isBlank() ? LocalDate.parse(dobParam) : null);

            // Status và RoleID chỉ tới được đây khi loadEditableTarget() đã xác nhận
            // đây KHÔNG phải tự sửa mình và KHÔNG phải Admin cuối cùng.
            target.setStatus(request.getParameter("status"));
            target.setRoleID(Integer.parseInt(request.getParameter("roleID")));

            uSV.update(target);
            response.sendRedirect(request.getContextPath() + "/admin/AccountListServlet");
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("target", target);
            request.setAttribute("error", "Cập nhật thất bại, vui lòng kiểm tra lại dữ liệu");
            request.getRequestDispatcher("/admin/account-edit.jsp").forward(request, response);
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

    // Trả về tài khoản mục tiêu nếu được phép sửa.
    // Nếu id không hợp lệ, không tồn tại, là chính mình, hoặc là Admin cuối cùng -> tự redirect kèm lỗi và trả về null.
    private Users loadEditableTarget(HttpServletRequest request, HttpServletResponse response, Users staff, String idParam) throws IOException {
        int id;
        try {
            id = Integer.parseInt(idParam);
        } catch (Exception e) {
            redirectWithError(request, response, "ID tài khoản không hợp lệ");
            return null;
        }

        if (id == staff.getId()) {
            redirectWithError(request, response, "Không thể tự chỉnh sửa tài khoản đang đăng nhập");
            return null;
        }

        try {
            Users target = uSV.getOne(String.valueOf(id));
            if (target == null) {
                redirectWithError(request, response, "Không tìm thấy tài khoản");
                return null;
            }

            if (target.getRoleID() == 1 && uSV.countAdmins() <= 1) {
                redirectWithError(request, response, "Đây là Quản trị viên duy nhất còn lại, không thể chỉnh sửa");
                return null;
            }

            return target;
        } catch (Exception e) {
            e.printStackTrace();
            redirectWithError(request, response, "Đã có lỗi xảy ra, vui lòng thử lại");
            return null;
        }
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response, String message) throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + "/admin/AccountListServlet?error=" + encoded);
    }
}
