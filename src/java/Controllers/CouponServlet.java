package Controllers;

import Models.Coupon;
import Services.CouponServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet(name = "CouponServlet", value = "/admin/CouponServlet")
public class CouponServlet extends HttpServlet {
    CouponServices coSV = new CouponServices();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            try {
                coSV.delete(Integer.parseInt(request.getParameter("id")));
            } catch (Exception e) {
                e.printStackTrace();
            }
            response.sendRedirect(request.getContextPath() + "/admin/CouponServlet");
            return;
        }

        try {
            List<Coupon> coupons = coSV.getAll();
            request.setAttribute("coupons", coupons);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Không tải được danh sách mã giảm giá.");
        }
        request.getRequestDispatcher("/admin/coupons.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        try {
            String idParam = request.getParameter("couponID");

            Coupon c = new Coupon();
            if (idParam != null && !idParam.isBlank()) {
                c.setCouponID(Integer.parseInt(idParam));
            }
            c.setCouponCode(request.getParameter("couponCode").trim().toUpperCase());
            c.setDiscountPercent(new java.math.BigDecimal(request.getParameter("discountPercent")));
            c.setStatus(request.getParameter("status"));

            String maxPerCustomerStr = request.getParameter("maxUsesPerCustomer");
            c.setMaxUsesPerCustomer((maxPerCustomerStr != null && !maxPerCustomerStr.isBlank())
                    ? Integer.parseInt(maxPerCustomerStr.trim()) : null);

            String maxTotalStr = request.getParameter("maxTotalUses");
            c.setMaxTotalUses((maxTotalStr != null && !maxTotalStr.isBlank())
                    ? Integer.parseInt(maxTotalStr.trim()) : null);

            String startStr = request.getParameter("startDate");
            String endStr = request.getParameter("endDate");
            c.setStartDate((startStr != null && !startStr.isBlank()) ? LocalDate.parse(startStr).atStartOfDay() : null);
            c.setEndDate((endStr != null && !endStr.isBlank()) ? LocalDate.parse(endStr).atTime(23, 59, 59) : null);

            if (idParam != null && !idParam.isBlank()) {
                coSV.update(c);
            } else {
                coSV.add(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect(request.getContextPath() + "/admin/CouponServlet");
    }
}
