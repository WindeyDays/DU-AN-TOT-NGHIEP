package Services;

import Models.Cart;
import Models.CartDetail;
import Models.CartItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    public List<Cart> getAllCart() throws Exception {
        String sql = "SELECT * FROM CART";
        List<Cart> carts = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                carts.add(new Cart(rs.getInt(1), rs.getInt(2)));
            }
        }
        return carts;
    }

    public Cart getCart(int cartID) throws Exception {
        String sql = "SELECT * FROM CART WHERE CartID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? new Cart(rs.getInt(1), rs.getInt(2)) : null;
            }
        }
    }

    public Cart getCartByCustomerID(int customerID) throws Exception {
        String sql = "SELECT * FROM CART WHERE CustomerID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, customerID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? new Cart(rs.getInt(1), rs.getInt(2)) : null;
            }
        }
    }

    public List<CartDetail> getAllCartDetails(int cartID) throws Exception {
        String sql = "SELECT * FROM CART_DETAIL WHERE CartID = ?";
        List<CartDetail> details = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    details.add(new CartDetail(rs.getInt(1), rs.getInt(2), rs.getInt(3)));
                }
            }
        }
        return details;
    }

    public CartDetail getCartDetail(int cartID, int productID) throws Exception {
        String sql = "SELECT * FROM CART_DETAIL WHERE CartID = ? AND ProductID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            stm.setInt(2, productID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? new CartDetail(rs.getInt(1), rs.getInt(2), rs.getInt(3)) : null;
            }
        }
    }

    public void createCart(int customerID) throws Exception {
        String sql = "INSERT INTO CART(CustomerID) VALUES (?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, customerID);
            stm.executeUpdate();
        }
    }

    public void addToCart(CartDetail cd) throws Exception {
        CartDetail existing = getCartDetail(cd.getCartID(), cd.getProductID());

        String sql = existing == null
                ? "INSERT INTO CART_DETAIL(CartID, ProductID, Quantity) VALUES (?, ?, ?)"
                : "UPDATE CART_DETAIL SET Quantity = Quantity + ? WHERE CartID = ? AND ProductID = ?";

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            if (existing == null) {
                stm.setInt(1, cd.getCartID());
                stm.setInt(2, cd.getProductID());
                stm.setInt(3, cd.getQuantity());
            } else {
                stm.setInt(1, cd.getQuantity());
                stm.setInt(2, cd.getCartID());
                stm.setInt(3, cd.getProductID());
            }
            stm.executeUpdate();
        }
    }

    public void updateQuantity(int cartID, int productID, String action) throws Exception {
        CartDetail cd = getCartDetail(cartID, productID);
        if (cd == null) return;

        if ("minus".equals(action) && cd.getQuantity() == 1) {
            removeProduct(cartID, productID);
            return;
        }

        String sql = "plus".equals(action)
                ? "UPDATE CART_DETAIL SET Quantity = Quantity + 1 WHERE CartID = ? AND ProductID = ?"
                : "minus".equals(action)
                ? "UPDATE CART_DETAIL SET Quantity = Quantity - 1 WHERE CartID = ? AND ProductID = ?"
                : null;
        if (sql == null) return;

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            stm.setInt(2, productID);
            stm.executeUpdate();
        }
    }

    public void removeProduct(int cartID, int productID) throws Exception {
        CartDetail cd = getCartDetail(cartID, productID);
        if (cd == null) return;

        // FIX: bản cũ dùng "SET x = ? AND y = ..." (sai cú pháp SQL) khi giảm số lượng,
        // và câu DELETE thiếu điều kiện CartID nên có thể xóa nhầm sản phẩm ở giỏ người khác.
        String sql = cd.getQuantity() > 1
                ? "UPDATE CART_DETAIL SET Quantity = Quantity - 1 WHERE CartID = ? AND ProductID = ?"
                : "DELETE FROM CART_DETAIL WHERE CartID = ? AND ProductID = ?";

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            stm.setInt(2, productID);
            stm.executeUpdate();
        }
    }

    public void clearCart(int cartID) throws Exception {
        String sql = "DELETE FROM CART_DETAIL WHERE CartID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            stm.executeUpdate();
        }
    }

    public int getTotalQuantity(int cartID) throws Exception {
        String sql = "SELECT ISNULL(SUM(Quantity), 0) FROM CART_DETAIL WHERE CartID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public List<CartItem> getCartItems(int cartID) throws Exception {
        String sql = """
                SELECT CD.CartID, P.ProductID, P.ProductName, P.Price,
                       CD.Quantity, P.Quantity AS Stock, P.ImageURL
                FROM CART_DETAIL CD
                INNER JOIN PRODUCT P ON CD.ProductID = P.ProductID
                WHERE CD.CartID = ?
                """;

        List<CartItem> items = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    CartItem item = new CartItem();
                    item.setCartID(rs.getInt("CartID"));
                    item.setProductID(rs.getInt("ProductID"));
                    item.setProductName(rs.getString("ProductName"));
                    item.setPrice(rs.getBigDecimal("Price"));
                    item.setQuantity(rs.getInt("Quantity"));
                    item.setStock(rs.getInt("Stock"));
                    item.setImageURL(rs.getString("ImageURL"));
                    items.add(item);
                }
            }
        }
        return items;
    }
}
