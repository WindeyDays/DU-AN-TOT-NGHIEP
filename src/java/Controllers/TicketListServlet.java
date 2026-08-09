package Controllers;

import Models.SupportTicket;
import Models.Users;
import Services.SupportTicketServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

// Danh sách & xử lý ticket hỗ trợ - DÙNG CHUNG cho Admin (RoleID=1) và Nhân viên (RoleID=2),
// tương tự cách OrderListServlet đang tổ chức cho module Đơn hàng.
@WebServlet(name = "TicketListServlet", value = "/employee/TicketListServlet")
public class TicketListServlet extends HttpServlet {
    SupportTicketServices tSV = new SupportTicketServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Users staff = requireStaff(request, response);
        if (staff == null) return;

        String status = request.getParameter("status");
        try {
            List<SupportTicket> tickets = tSV.getAll(status);
            request.setAttribute("tickets", tickets);
            request.setAttribute("statusFilter", status);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không tải được danh sách ticket.");
        }
        request.getRequestDispatcher("/employee/tickets.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Users staff = requireStaff(request, response);
        if (staff == null) return;

        try {
            int ticketId = Integer.parseInt(request.getParameter("id"));
            String action = request.getParameter("action");

            if ("claim".equals(action)) {
                tSV.claimTicket(ticketId, staff.getId());
            } else if ("resolve".equals(action)) {
                tSV.markResolved(ticketId);
            } else if ("reply".equals(action)) {
                String replyContent = request.getParameter("reply");
                if (replyContent != null && !replyContent.isBlank()) {
                    tSV.replyTicket(ticketId, staff.getId(), replyContent.trim());
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect(request.getContextPath() + "/employee/TicketListServlet");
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
}
