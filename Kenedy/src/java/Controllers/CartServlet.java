package Controllers;

import Models.Cart;
import Models.CartDetail;
import Models.Coupon;
import Models.Users;
import Services.CartServices;
import Services.CouponServices;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "CartServlet", value = "/CartServlet")
public class CartServlet extends HttpServlet {
    CartServices cSV = new CartServices();
    CouponServices couponSV = new CouponServices();

    private void updateCartCount(HttpSession session, int cartID) throws Exception {
        int totalQuantity = cSV.getTotalQuantity(cartID);
        if (totalQuantity > 99) {
            session.setAttribute("cartCount", "99+");
        } else {
            session.setAttribute("cartCount", String.valueOf(totalQuantity));
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null || "view".equals(action)) {
            doPost(request, response);
        } else {
            response.sendRedirect("CartServlet?action=view");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if (session == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Users user = (Users) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            Cart cart = cSV.getCartByCustomerID(user.getId());

            if (cart == null) {
                cSV.createCart(user.getId());
                cart = cSV.getCartByCustomerID(user.getId());
            }

            switch (action) {
                case "add":
                    int productID = Integer.parseInt(request.getParameter("productID"));
                    String q = request.getParameter("quantity");
                    int quantity = (q == null || q.isBlank()) ? 1 : Integer.parseInt(q);

                    CartDetail add = new CartDetail();
                    add.setCartID(cart.getCartID());
                    add.setProductID(productID);
                    add.setQuantity(quantity);

                    cSV.addToCart(add);
                    updateCartCount(session, cart.getCartID());

                    String next = request.getParameter("next");
                    if (next != null && !next.isBlank()) {
                        response.sendRedirect(next);
                    } else {
                        response.sendRedirect("CartServlet?action=view");
                    }
                    break;

                case "plus":
                    productID = Integer.parseInt(request.getParameter("productID"));
                    cSV.updateQuantity(cart.getCartID(), productID, "plus");
                    updateCartCount(session, cart.getCartID());
                    response.sendRedirect("CartServlet?action=view");
                    break;

                case "minus":
                    productID = Integer.parseInt(request.getParameter("productID"));
                    cSV.updateQuantity(cart.getCartID(), productID, "minus");
                    updateCartCount(session, cart.getCartID());
                    response.sendRedirect("CartServlet?action=view");
                    break;

                case "remove":
                    productID = Integer.parseInt(request.getParameter("productID"));
                    cSV.removeProduct(cart.getCartID(), productID);
                    updateCartCount(session, cart.getCartID());
                    response.sendRedirect("CartServlet?action=view");
                    break;

                case "clear":
                    cSV.clearCart(cart.getCartID());
                    session.removeAttribute("appliedCoupon"); // Xóa coupon nếu làm trống giỏ
                    updateCartCount(session, cart.getCartID());
                    response.sendRedirect("CartServlet?action=view");
                    break;

                // XỬ LÝ MỚI: ÁP DỤNG COUPON
                case "applyCoupon":
                    String couponCode = request.getParameter("couponCode");
                    if (couponCode != null && !couponCode.trim().isEmpty()) {
                        Coupon coupon = couponSV.getValidByCode(couponCode.trim());
                        if (coupon != null) {
                            String limitErr = couponSV.checkUsageLimit(coupon, user.getId());
                            if (limitErr == null) {
                                session.setAttribute("appliedCoupon", coupon);
                                session.setAttribute("couponSuccess", "Áp dụng mã giảm giá thành công!");
                            } else {
                                session.setAttribute("couponError", limitErr);
                            }
                        } else {
                            session.setAttribute("couponError", "Mã giảm giá không hợp lệ hoặc đã hết hạn!");
                        }
                    }
                    response.sendRedirect("CartServlet?action=view");
                    break;

                // XỬ LÝ MỚI: BỎ ÁP DỤNG COUPON (TÍCH BỎ)
                case "removeCoupon":
                    session.removeAttribute("appliedCoupon");
                    session.setAttribute("couponSuccess", "Đã hủy áp dụng mã giảm giá.");
                    response.sendRedirect("CartServlet?action=view");
                    break;

                case "view":
                    updateCartCount(session, cart.getCartID());
                    request.setAttribute("cartItems", cSV.getCartItems(cart.getCartID()));

                    // Lấy các thông báo coupon từ session sang request rồi xóa session temp
                    if (session.getAttribute("couponError") != null) {
                        request.setAttribute("couponError", session.getAttribute("couponError"));
                        session.removeAttribute("couponError");
                    }
                    if (session.getAttribute("couponSuccess") != null) {
                        request.setAttribute("couponSuccess", session.getAttribute("couponSuccess"));
                        session.removeAttribute("couponSuccess");
                    }

                    request.getRequestDispatcher("cart.jsp").forward(request, response);
                    break;

                default:
                    response.sendRedirect("CartServlet?action=view");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}