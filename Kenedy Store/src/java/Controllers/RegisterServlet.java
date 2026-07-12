package Controllers;

import Models.Users;
import Services.UserServices;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;

import java.io.IOException;

@WebServlet(name = "RegisterServlet", value = "/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    UserServices uSV = new UserServices();
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String fullname = request.getParameter("Fullname");
        String email = request.getParameter("email");
        String sdt = request.getParameter("sdt");
        String password = request.getParameter("password");
        try {
            if ("Đăng Ký".equals(action)) {
                Users u = new Users();

                u.setFullName(fullname);
                u.setEmail(email);
                u.setPhone(sdt);
                u.setPasswordHash(password);

                boolean success = uSV.register(u);

                if (success) {
                    response.sendRedirect("login.jsp");
                    return;
                } else {
                    request.setAttribute("error", "Email đã tồn tại");
                    request.getRequestDispatcher("register.jsp").forward(request, response);
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}