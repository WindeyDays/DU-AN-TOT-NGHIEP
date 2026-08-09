package Services;

import Models.Cart;
import Models.CartDetail;
import Models.CartItem;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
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
        List<Cart> c = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM CART");
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                c.add(new Cart(rs.getInt(1), rs.getInt(2)));
            }
        }
        return c;
    }

    public Cart getCart(int cartID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM CART WHERE CartID = ?")) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    return new Cart(rs.getInt(1), rs.getInt(2));
                }
            }
        }
        return null;
    }

    public Cart getCartByCustomerID(int customerID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM CART WHERE CustomerID = ?")) {
            stm.setInt(1, customerID);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    return new Cart(rs.getInt(1), rs.getInt(2));
                }
            }
        }
        return null;
    }

    public List<CartDetail> getAllCartDetails(int cartID) throws Exception {
        List<CartDetail> cd = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM CART_DETAIL WHERE CartID = ?")) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    cd.add(new CartDetail(rs.getInt(1), rs.getInt(2), rs.getInt(3)));
                }
            }
        }
        return cd;
    }

    public CartDetail getCartDetail(int cartID, int productID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM CART_DETAIL WHERE CartID = ? AND ProductID = ?")) {
            stm.setInt(1, cartID);
            stm.setInt(2, productID);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    return new CartDetail(rs.getInt(1), rs.getInt(2), rs.getInt(3));
                }
            }
        }
        return null;
    }

    public void createCart(int customerID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("INSERT INTO CART(CustomerID) VALUES (?)")) {
            stm.setInt(1, customerID);
            stm.executeUpdate();
        }
    }

    public void addToCart(CartDetail cD) throws Exception {
        CartDetail existing = getCartDetail(cD.getCartID(), cD.getProductID());

        try (Connection con = getConnection()) {
            if (existing == null) {
                try (PreparedStatement stm = con.prepareStatement(
                        "INSERT INTO CART_DETAIL(CartID, ProductID, Quantity) VALUES (?, ?, ?)")) {
                    stm.setInt(1, cD.getCartID());
                    stm.setInt(2, cD.getProductID());
                    stm.setInt(3, cD.getQuantity());
                    stm.executeUpdate();
                }
            } else {
                try (PreparedStatement stm = con.prepareStatement(
                        "UPDATE CART_DETAIL SET Quantity = Quantity + ? WHERE CartID = ? AND ProductID = ?")) {
                    stm.setInt(1, cD.getQuantity());
                    stm.setInt(2, cD.getCartID());
                    stm.setInt(3, cD.getProductID());
                    stm.executeUpdate();
                }
            }
        }
    }

    public void updateQuantity(int cartID, int productID, String action) throws Exception {
        CartDetail cd = getCartDetail(cartID, productID);
        if (cd == null) {
            return;
        }

        if ("plus".equals(action)) {
            try (Connection con = getConnection();
                 PreparedStatement stm = con.prepareStatement(
                         "UPDATE CART_DETAIL SET Quantity = Quantity + 1 WHERE CartID = ? AND ProductID = ?")) {
                stm.setInt(1, cartID);
                stm.setInt(2, productID);
                stm.executeUpdate();
            }
        } else if ("minus".equals(action)) {
            if (cd.getQuantity() == 1) {
                removeProduct(cartID, productID);
            } else {
                try (Connection con = getConnection();
                     PreparedStatement stm = con.prepareStatement(
                             "UPDATE CART_DETAIL SET Quantity = Quantity - 1 WHERE CartID = ? AND ProductID = ?")) {
                    stm.setInt(1, cartID);
                    stm.setInt(2, productID);
                    stm.executeUpdate();
                }
            }
        }
    }

    public void removeProduct(int cartID, int productID) throws Exception {
        CartDetail cd = getCartDetail(cartID, productID);
        if (cd == null) {
            return;
        }

        // FIX: bản gốc dùng "SET ProductID = ? AND Quantity = Quantity - 1" (sai cú pháp SQL,
        // SET phải ngăn cách bằng dấu phẩy chứ không phải AND), và câu DELETE thiếu điều kiện
        // CartID nên có thể xóa nhầm sản phẩm ở giỏ hàng của khách khác cùng ProductID/Quantity.
        try (Connection con = getConnection()) {
            if (cd.getQuantity() > 1) {
                try (PreparedStatement stm = con.prepareStatement(
                        "UPDATE CART_DETAIL SET Quantity = Quantity - 1 WHERE CartID = ? AND ProductID = ?")) {
                    stm.setInt(1, cartID);
                    stm.setInt(2, productID);
                    stm.executeUpdate();
                }
            } else {
                try (PreparedStatement stm = con.prepareStatement(
                        "DELETE FROM CART_DETAIL WHERE CartID = ? AND ProductID = ?")) {
                    stm.setInt(1, cartID);
                    stm.setInt(2, productID);
                    stm.executeUpdate();
                }
            }
        }
    }

    public void clearCart(int cartID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("DELETE FROM CART_DETAIL WHERE CartID = ?")) {
            stm.setInt(1, cartID);
            stm.executeUpdate();
        }
    }

    public int getTotalQuantity(int cartID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "SELECT ISNULL(SUM(Quantity), 0) FROM CART_DETAIL WHERE CartID = ?")) {
            stm.setInt(1, cartID);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public List<CartItem> getCartItems(int cartID) throws Exception {
        List<CartItem> items = new ArrayList<>();

        String sql = "SELECT " +
                "CD.CartID, " +
                "P.ProductID, " +
                "P.ProductName, " +
                "P.Price, " +
                "CD.Quantity, " +
                "P.Quantity AS Stock, " +
                "P.ImageURL " +
                "FROM CART_DETAIL CD " +
                "INNER JOIN PRODUCT P " +
                "ON CD.ProductID = P.ProductID " +
                "WHERE CD.CartID = ?";

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, cartID);
            java.util.Map<Integer, BigDecimal> discountMap = new FlashSaleServices().getActiveDiscountMap();
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    CartItem item = new CartItem();
                    item.setCartID(rs.getInt("CartID"));
                    item.setProductID(rs.getInt("ProductID"));
                    item.setProductName(rs.getString("ProductName"));
                    BigDecimal rawPrice = BigDecimal.valueOf(rs.getDouble("Price"));
                    BigDecimal discountPercent = discountMap.get(rs.getInt("ProductID"));
                    item.setPrice(discountPercent != null ? FlashSaleServices.applyDiscount(rawPrice, discountPercent) : rawPrice);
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