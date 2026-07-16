package Controllers;

import Models.Cart;
import Models.CartDetail;
import Models.Users;
import Services.CartServices;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;

import java.io.IOException;

@WebServlet(name = "CartServlet", value = "/CartServlet")
public class CartServlet extends HttpServlet {

    private final CartServices cSV = new CartServices();

    // FIX: doGet giờ dùng chung logic với doPost (vì sendRedirect luôn tạo ra GET request)
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    private void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        Users user = (Users) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "view";

        try {
            Cart cart = cSV.getCartByCustomerID(user.getId());
            if (cart == null) {
                response.getWriter().println("Cart not found");
                return;
            }

            int productID = parseIntOrDefault(request.getParameter("productID"), 0);

            switch (action) {
                case "add" -> {
                    int quantity = parseIntOrDefault(request.getParameter("quantity"), 1);
                    CartDetail item = new CartDetail();
                    item.setCartID(cart.getCartID());
                    item.setProductID(productID);
                    item.setQuantity(quantity);
                    cSV.addToCart(item);
                    redirectToView(session, cart.getCartID(), response);
                }
                case "plus" -> {
                    cSV.updateQuantity(cart.getCartID(), productID, "plus");
                    redirectToView(session, cart.getCartID(), response);
                }
                case "minus" -> {
                    cSV.updateQuantity(cart.getCartID(), productID, "minus");
                    redirectToView(session, cart.getCartID(), response);
                }
                case "remove" -> {
                    cSV.removeProduct(cart.getCartID(), productID);
                    redirectToView(session, cart.getCartID(), response);
                }
                case "clear" -> {
                    cSV.clearCart(cart.getCartID());
                    // FIX: đi qua CartServlet?action=view thay vì cart.jsp thẳng,
                    // để đồng bộ với các case khác và không mất attribute cartItems.
                    redirectToView(session, cart.getCartID(), response);
                }
                case "view" -> {
                    // Dùng getCartItems() (JOIN với PRODUCT) chứ không phải getAllCartDetails(),
                    // vì cart.jsp cần productName/price/imageURL/stock/total mà CartDetail không có.
                    request.setAttribute("cartItems", cSV.getCartItems(cart.getCartID()));
                    request.getRequestDispatcher("cart.jsp").forward(request, response);
                }
                default -> response.sendRedirect("CartServlet?action=view");
            }
        } catch (Exception e) {
            e.printStackTrace();
            // Tránh trả về trang trắng khi có lỗi ngoài ý muốn
            response.sendRedirect("error.jsp");
        }
    }

    private void redirectToView(HttpSession session, int cartID, HttpServletResponse response)
            throws Exception, IOException {
        updateCartCount(session, cartID);
        response.sendRedirect("CartServlet?action=view");
    }

    private void updateCartCount(HttpSession session, int cartID) throws Exception {
        int totalQuantity = cSV.getTotalQuantity(cartID);
        session.setAttribute("cartCount", totalQuantity > 99 ? "99+" : String.valueOf(totalQuantity));
    }

    private int parseIntOrDefault(String value, int defaultValue) {
        if (value == null || value.isBlank()) return defaultValue;
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}
