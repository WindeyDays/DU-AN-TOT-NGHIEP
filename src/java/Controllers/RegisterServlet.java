package Controllers;

import Models.Users;
import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "RegisterServlet", value = "/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String fullname = request.getParameter("Fullname");
        String email = request.getParameter("email");
        String sdt = request.getParameter("sdt");
        String password = request.getParameter("password");
        String agree = request.getParameter("agree"); // Lấy giá trị checkbox

        try {
            if ("Đăng Ký".equals(action)) {
                // Kiểm tra nếu người dùng chưa tích chọn điều khoản
                if (!"on".equals(agree)) {
                    request.setAttribute("error", "Bạn phải đồng ý với Điều khoản dịch vụ để đăng ký!");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                    return;
                }

                // Kiểm tra độ dài mật khẩu tối thiểu (phòng trường hợp JS phía client bị bỏ qua)
                if (password == null || password.length() < 6) {
                    request.setAttribute("error", "Mật khẩu phải có ít nhất 6 ký tự.");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                    return;
                }

                Users u = new Users();
                u.setFullName(fullname);
                u.setEmail(email);
                u.setPhone(sdt);
                u.setPasswordHash(password);

                boolean success = uSV.register(u);

                if (success) {
                    response.sendRedirect("login.jsp");
                } else {
                    request.setAttribute("error", "Email đã tồn tại");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}