package Controllers;

import Models.Orders;
import Models.Users;
import Services.OrderServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

// Danh sách & xử lý đơn hàng - DÙNG CHUNG cho Admin (RoleID=1) và Nhân viên (RoleID=2).
// Đặt ở /employee/* vì StaffAuthFilter đã cho phép cả 2 vai trò vào khu vực này
// (chỉ chặn Nhân viên khỏi /admin/*, không chặn chiều ngược lại).
// Quyền hạn cụ thể (Nhân viên không được hủy đơn) được OrderServices.updateOrderStatus() kiểm tra.
@WebServlet(name = "OrderListServlet", value = "/employee/OrderListServlet")
public class OrderListServlet extends HttpServlet {
    OrderServices oSV = new OrderServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Users staff = requireStaff(request, response);
        if (staff == null) return;

        String status = request.getParameter("status");
        try {
            List<Orders> orders = oSV.getAllOrders(status);
            request.setAttribute("orders", orders);
            request.setAttribute("statusFilter", status);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải danh sách đơn hàng");
        }

        String errorParam = request.getParameter("error");
        if (errorParam != null) {
            request.setAttribute("error", errorParam);
        }

        request.getRequestDispatcher("/employee/orders.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Users staff = requireStaff(request, response);
        if (staff == null) return;

        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            String action = request.getParameter("action");

            if ("confirmPayment".equals(action)) {
                boolean ok = oSV.confirmBankTransferPayment(orderId);
                if (!ok) {
                    redirectWithError(request, response, "Không thể xác nhận thanh toán (đơn không phải chuyển khoản hoặc đã xác nhận rồi)");
                    return;
                }
                response.sendRedirect(request.getContextPath() + "/employee/OrderListServlet");
                return;
            }

            String newStatus = request.getParameter("newStatus");

            boolean ok = oSV.updateOrderStatus(orderId, newStatus, staff.getRoleID());
            if (!ok) {
                redirectWithError(request, response, "Không thể cập nhật trạng thái đơn hàng (không đủ quyền hoặc trạng thái không hợp lệ)");
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
            redirectWithError(request, response, "Đã có lỗi xảy ra, vui lòng thử lại");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/employee/OrderListServlet");
    }

    private Users requireStaff(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Users staff = (session != null) ? (Users) session.getAttribute("staff") : null;
        if (staff == null || (staff.getRoleID() != 1 && staff.getRoleID() != 2)) {
            response.sendRedirect(request.getContextPath() + "/staff/login.jsp");
            return null;
        }
        return staff;
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response, String message) throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + "/employee/OrderListServlet?error=" + encoded);
    }
}
