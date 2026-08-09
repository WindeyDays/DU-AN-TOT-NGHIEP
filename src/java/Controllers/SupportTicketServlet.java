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

@WebServlet(name = "SupportTicketServlet", value = "/SupportTicketServlet")
public class SupportTicketServlet extends HttpServlet {
    SupportTicketServices tSV = new SupportTicketServices();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Users user = (Users) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            SupportTicket t = new SupportTicket();
            t.setCustomerID(user.getId());
            t.setTitle(request.getParameter("title"));
            t.setContent(request.getParameter("content"));
            tSV.add(t);

            response.sendRedirect(request.getContextPath() + "/support.jsp?sent=1");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/support.jsp?error=1");
        }
    }
}
