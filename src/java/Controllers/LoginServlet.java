package Controllers;

import Models.Cart;
import Models.Users;
import Services.CartServices;
import Services.UserServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet(name = "LoginServlet", value = "/LoginServlet")
public class LoginServlet extends HttpServlet {
    UserServices uSV = new UserServices();

    // Hàm phụ tự động kiểm tra Cookie để khôi phục Session
    public static void checkAndRestoreSession(HttpServletRequest request, HttpServletResponse response) {
        HttpSession session = request.getSession();
        // Chỉ tự đăng nhập lại bằng cookie "remember me" nếu session CHƯA có "user".
        // "user" (khách hàng) và "staff" (nội bộ) là 2 attribute độc lập trong cùng
        // 1 session nên việc có "staff" hay không không ảnh hưởng tới việc này.
        if (session.getAttribute("user") == null) {
            Cookie[] cookies = request.getCookies();
            if (cookies != null) {
                String email = null;
                String pass = null;
                for (Cookie c : cookies) {
                    if ("c_email".equals(c.getName())) email = c.getValue();
                    if ("c_pass".equals(c.getName())) pass = c.getValue();
                }

                if (email != null && pass != null) {
                    try {
                        UserServices uSV = new UserServices();
                        Users u = uSV.login(email, pass);
                        if (u != null && "ACTIVE".equals(u.getStatus()) && u.getRoleID() == 3) {
                            session.setAttribute("user", u);
                            // Không xoá "staff" ở đây nữa: cho phép 1 trình duyệt vừa đăng nhập
                            // khách hàng vừa đang đăng nhập nội bộ (staff) cùng lúc, không văng nhau.

                            // --- ĐOẠN ĐƯỢC BỔ SUNG VÀO CHECKANDRESTORESESSION ---
                            // Khôi phục cartCount ngay cả khi tự động đăng nhập từ Cookie
                            try {
                                CartServices cSV = new CartServices();
                                Cart cart = cSV.getCartByCustomerID(u.getId());
                                if (cart != null) {
                                    int totalQuantity = cSV.getTotalQuantity(cart.getCartID());
                                    if (totalQuantity > 99) {
                                        session.setAttribute("cartCount", "99+");
                                    } else {
                                        session.setAttribute("cartCount", String.valueOf(totalQuantity));
                                    }
                                } else {
                                    session.setAttribute("cartCount", "0");
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                                session.setAttribute("cartCount", "0");
                            }
                            // ----------------------------------------------------
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Kiểm tra nếu đã có Cookie tự động khôi phục Session
        checkAndRestoreSession(request, response);

        // Nếu đã khôi phục thành công Session thì cho vào Home luôn
        if (request.getSession().getAttribute("user") != null) {
            response.sendRedirect("home");
            return;
        }

        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String remember = request.getParameter("remember"); // Ô checkbox "remember" từ login.jsp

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
                if (users.getRoleID() != 3) {
                    request.setAttribute("error", "Tài khoản này vui lòng đăng nhập qua hệ thống nội bộ");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                    return;
                }

                // 1. Tạo Session như bình thường
                HttpSession session = request.getSession();
                session.setAttribute("user", users);
                // Không xoá "staff": khách hàng và nội bộ dùng 2 attribute độc lập
                // trong cùng session, đăng nhập bên này không được văng bên kia.

                // Nạp cartCount khi đăng nhập trực tiếp
                try {
                    CartServices cSV = new CartServices();
                    Cart cart = cSV.getCartByCustomerID(users.getId());
                    if (cart != null) {
                        int totalQuantity = cSV.getTotalQuantity(cart.getCartID());
                        if (totalQuantity > 99) {
                            session.setAttribute("cartCount", "99+");
                        } else {
                            session.setAttribute("cartCount", String.valueOf(totalQuantity));
                        }
                    } else {
                        session.setAttribute("cartCount", "0");
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                    session.setAttribute("cartCount", "0");
                }

                // 2. Xử lý Ghi nhớ đăng nhập (Cookie)
                if ("on".equals(remember) || "true".equals(remember)) {
                    // Tạo Cookie lưu Email & Password (hạn dùng 7 ngày)
                    Cookie cEmail = new Cookie("c_email", email);
                    Cookie cPass = new Cookie("c_pass", password);
                    cEmail.setMaxAge(7 * 24 * 60 * 60); // 7 ngày
                    cPass.setMaxAge(7 * 24 * 60 * 60);

                    response.addCookie(cEmail);
                    response.addCookie(cPass);
                } else {
                    // Nếu không tích chọn -> Xóa Cookie ghi nhớ cũ
                    Cookie cEmail = new Cookie("c_email", "");
                    Cookie cPass = new Cookie("c_pass", "");
                    cEmail.setMaxAge(0);
                    cPass.setMaxAge(0);

                    response.addCookie(cEmail);
                    response.addCookie(cPass);
                }

                response.sendRedirect("home");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}