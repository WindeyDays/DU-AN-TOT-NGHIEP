package Filters;

import Models.Users;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

// Chặn tầng ngoài cùng cho các thư mục quản trị và trang login nội bộ
@WebFilter(filterName = "StaffAuthFilter", urlPatterns = {
        "/staff/login.jsp",
        "/StaffLoginServlet",
        "/admin/*",
        "/employee/*"
})
public class StaffAuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;

        String path = request.getRequestURI();

        // 1. NẾU ĐÃ ĐĂNG NHẬP mà cố tình truy cập trang Login (/staff/login.jsp hoặc /StaffLoginServlet)
        if (staff != null && (path.endsWith("/staff/login.jsp") || path.endsWith("/StaffLoginServlet"))) {
            if (staff.getRoleID() == 1) {
                response.sendRedirect(request.getContextPath() + "/admin/DashboardServlet");
            } else {
                response.sendRedirect(request.getContextPath() + "/employee/DashboardServlet");
            }
            return;
        }

        // 2. NẾU CHƯA ĐĂNG NHẬP mà đòi vào /admin/* hoặc /employee/*
        if (staff == null && (path.contains("/admin/") || path.contains("/employee/"))) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return;
        }

        // 3. Nhân viên (RoleID = 2) không được vào khu vực /admin
        if (staff != null && path.contains("/admin/") && staff.getRoleID() != 1) {
            response.sendRedirect(request.getContextPath() + "/employee/DashboardServlet");
            return;
        }

        // 4. Kiểm tra quyền truy cập /employee
        if (staff != null && path.contains("/employee/") && staff.getRoleID() != 1 && staff.getRoleID() != 2) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return;
        }

        chain.doFilter(req, res);
    }
}