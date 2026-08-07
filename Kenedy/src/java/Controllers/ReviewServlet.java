package Controllers;

import Models.Review;
import Models.Users;
import Services.ReviewServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "ReviewServlet", value = "/ReviewServlet")
public class ReviewServlet extends HttpServlet {
    ReviewServices rSV = new ReviewServices();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        Users user = (Users) session.getAttribute("user");

        int productID = Integer.parseInt(request.getParameter("productID"));

        // Bắt buộc đăng nhập mới được đánh giá (giống điều kiện của giỏ hàng/thanh toán)
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // Mỗi khách chỉ đánh giá 1 lần / sản phẩm, tránh spam
            if (rSV.hasReviewed(productID, user.getId())) {
                response.sendRedirect(request.getContextPath() + "/product-detail.jsp?id=" + productID + "&reviewError=duplicate");
                return;
            }

            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");

            Review r = new Review();
            r.setProductID(productID);
            r.setCustomerID(user.getId());
            r.setRating(Math.max(1, Math.min(5, rating))); // Ép về đúng khoảng 1-5 phòng khi bị sửa tay trên form
            r.setComment(comment);
            rSV.add(r);

            response.sendRedirect(request.getContextPath() + "/product-detail.jsp?id=" + productID + "#tab-review");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/product-detail.jsp?id=" + productID + "&reviewError=1");
        }
    }
}
