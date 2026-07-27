package Controllers;

import Models.Cart;
import Models.CartDetail;
import Models.Users;
import Services.CartServices;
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
        // FIX: doGet trước đây để trống nên khi sendRedirect("CartServlet?action=view")
        // (luôn tạo ra request GET) sẽ rơi vào đây và trả về trang trắng.
        // Chỉ cho phép xem giỏ hàng qua GET, các action thay đổi dữ liệu vẫn phải qua POST.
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
        System.out.println("Action = " + action);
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
                response.getWriter().println("Cart not found");
                return;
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

                    response.sendRedirect("CartServlet?action=view");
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

                    updateCartCount(session, cart.getCartID());

                    // FIX: trước đây redirect thẳng "cart.jsp" (bỏ qua servlet) nên
                    // không đồng nhất với các case khác và mất attribute cartItems.
                    response.sendRedirect("CartServlet?action=view");
                    break;

                case "view":
                    // Cập nhật lại số lượng giỏ hàng vào Session khi xem giỏ
                    updateCartCount(session, cart.getCartID());

                    request.setAttribute("cartItems", cSV.getCartItems(cart.getCartID()));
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