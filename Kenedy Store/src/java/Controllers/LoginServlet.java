package Controllers;

import Models.Users;
import Services.UserServices;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;

import java.io.IOException;

@WebServlet(name = "LoginServlet", value = "/LoginServlet")
public class LoginServlet extends HttpServlet {
    UserServices uSV = new UserServices();
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        try {
            if ("Đăng Nhập".equals(action)) {
                Users users = uSV.login(email, password);
                if (users == null) {
                    request.setAttribute("error", "Sai mật khẩu hoặc email");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                    return;
                }
                if (!"ACTIVE".equals(users.getStatus())) {
                    request.setAttribute("error", "Tài khoản không khả dụng");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                    return;
                }
                HttpSession session = request.getSession();
                session.setAttribute("user", users);
                session.setMaxInactiveInterval(30 * 60);
                if (users.getRoleID() == 1) {
                    response.sendRedirect("admin.jsp");
                } else if (users.getRoleID() == 2) {
                    response.sendRedirect("staff.jsp");
                } else {
                    response.sendRedirect("home.jsp");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}