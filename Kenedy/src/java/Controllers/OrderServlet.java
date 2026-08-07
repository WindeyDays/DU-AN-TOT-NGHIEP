package Controllers;

import Models.OrderDetail;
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
import java.util.List;

// Đặt hàng & xem đơn hàng - dành cho KHÁCH HÀNG (session "user").
// Khác với module nội bộ (session "staff") sẽ làm sau cho Admin/Nhân viên.
@WebServlet(name = "OrderServlet", value = "/OrderServlet")
public class OrderServlet extends HttpServlet {
    OrderServices oSV = new OrderServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Users customer = requireCustomer(request, response);
        if (customer == null) return;

        String action = request.getParameter("action");
        try {
            if ("detail".equals(action)) {
                int orderId = Integer.parseInt(request.getParameter("id"));
                Orders order = oSV.getOrderById(orderId);

                // Chỉ được xem đơn của chính mình, kể cả khi biết ID đơn của người khác.
                if (order == null || order.getCustomerId() != customer.getId()) {
                    response.sendRedirect(request.getContextPath() + "/OrderServlet");
                    return;
                }

                List<OrderDetail> items = oSV.getOrderDetails(orderId);
                request.setAttribute("order", order);
                request.setAttribute("items", items);
                request.getRequestDispatcher("order-detail.jsp").forward(request, response);
                return;
            }

            // Mặc định: danh sách đơn hàng của khách
            List<Orders> orders = oSV.getOrdersByCustomer(customer.getId());
            request.setAttribute("orders", orders);
            request.getRequestDispatcher("orders.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không thể tải dữ liệu đơn hàng, vui lòng thử lại");
            request.getRequestDispatcher("orders.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Users customer = requireCustomer(request, response);
        if (customer == null) return;

        String action = request.getParameter("action");
        try {
            if ("place".equals(action)) {
                String shippingAddress = request.getParameter("shippingAddress");
                String paymentMethod = request.getParameter("paymentMethod");
                String couponParam = request.getParameter("couponId");
                Integer couponId = (couponParam != null && !couponParam.isBlank())
                        ? Integer.parseInt(couponParam) : null;

                int orderId = oSV.placeOrder(customer.getId(), shippingAddress, paymentMethod, couponId);
                request.getSession().removeAttribute("appliedCoupon"); // đơn đã chốt giá xong, tránh hiển thị nhầm cho lần mua tiếp theo
                response.sendRedirect(request.getContextPath() + "/OrderServlet?action=detail&id=" + orderId);
                return;
            }

            if ("cancel".equals(action)) {
                int orderId = Integer.parseInt(request.getParameter("id"));
                boolean ok = oSV.cancelOwnOrder(orderId, customer.getId());
                if (!ok) {
                    request.getSession().setAttribute("orderError",
                            "Không thể hủy đơn này (đã được xử lý hoặc không thuộc về bạn)");
                }
                response.sendRedirect(request.getContextPath() + "/OrderServlet");
                return;
            }

            response.sendRedirect(request.getContextPath() + "/OrderServlet");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("orderError", "Thao tác thất bại: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/OrderServlet");
        }
    }

    private Users requireCustomer(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Users user = (session != null) ? (Users) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/LoginServlet");
            return null;
        }
        return user;
    }
}
