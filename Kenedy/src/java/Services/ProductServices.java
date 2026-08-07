package Services;

import Models.Product;

import java.sql.*;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class ProductServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private Product mapRow(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductID(rs.getInt("ProductID"));
        p.setProductName(rs.getString("ProductName"));
        p.setDescription(rs.getString("Description"));
        p.setPrice(rs.getBigDecimal("Price"));
        p.setQuantity(rs.getInt("Quantity"));
        p.setImageURL(rs.getString("ImageURL"));
        p.setStatus(rs.getString("Status"));
        p.setCategoryID(rs.getInt("CategoryID"));
        try {
            // Chỉ có khi câu SQL có JOIN CATEGORY (không phải truy vấn nào cũng có)
            p.setCategoryName(rs.getString("CategoryName"));
        } catch (SQLException ignore) {
        }
        return p;
    }

    // Dùng cho Admin: lấy toàn bộ sản phẩm (kể cả INACTIVE), kèm tên danh mục
    public List<Product> getAll() throws Exception {
        String sql = "SELECT p.*, c.CategoryName FROM PRODUCT p "
                + "LEFT JOIN CATEGORY c ON p.CategoryID = c.CategoryID "
                + "ORDER BY p.ProductID DESC";
        List<Product> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    // Dùng cho Client: chỉ lấy sản phẩm ACTIVE, có thể lọc theo danh mục + khoảng giá + từ khoá
    public List<Product> search(Integer categoryID, String keyword, BigDecimal minPrice, BigDecimal maxPrice,
                                 String sortBy, int offset, int limit) throws Exception {
        StringBuilder sql = new StringBuilder(
                "SELECT p.*, c.CategoryName FROM PRODUCT p "
                        + "LEFT JOIN CATEGORY c ON p.CategoryID = c.CategoryID "
                        + "WHERE p.Status = 'ACTIVE' ");
        List<Object> params = new ArrayList<>();

        if (categoryID != null) {
            sql.append("AND p.CategoryID = ? ");
            params.add(categoryID);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND p.ProductName LIKE ? ");
            params.add("%" + keyword.trim() + "%");
        }
        if (minPrice != null) {
            sql.append("AND p.Price >= ? ");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append("AND p.Price <= ? ");
            params.add(maxPrice);
        }

        if ("price_asc".equals(sortBy)) {
            sql.append("ORDER BY p.Price ASC ");
        } else if ("price_desc".equals(sortBy)) {
            sql.append("ORDER BY p.Price DESC ");
        } else {
            sql.append("ORDER BY p.ProductID DESC ");
        }

        sql.append("OFFSET ? ROWS FETCH NEXT ? ROWS ONLY");
        params.add(offset);
        params.add(limit);

        List<Product> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                stm.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    // Đếm tổng số sản phẩm khớp điều kiện lọc (dùng cho phân trang + "Hiển thị x-y trong N sản phẩm")
    public int countSearch(Integer categoryID, String keyword, BigDecimal minPrice, BigDecimal maxPrice) throws Exception {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM PRODUCT p WHERE p.Status = 'ACTIVE' ");
        List<Object> params = new ArrayList<>();

        if (categoryID != null) {
            sql.append("AND p.CategoryID = ? ");
            params.add(categoryID);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND p.ProductName LIKE ? ");
            params.add("%" + keyword.trim() + "%");
        }
        if (minPrice != null) {
            sql.append("AND p.Price >= ? ");
            params.add(minPrice);
        }
        if (maxPrice != null) {
            sql.append("AND p.Price <= ? ");
            params.add(maxPrice);
        }

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                stm.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // Đếm số sản phẩm ACTIVE theo từng CategoryID -> dùng cho số đếm động ở sidebar
    public int countByCategory(int categoryID) throws Exception {
        String sql = "SELECT COUNT(*) FROM PRODUCT WHERE Status = 'ACTIVE' AND CategoryID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, categoryID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // Lấy N sản phẩm mới nhất/nổi bật theo danh mục -> dùng cho các section ở home.jsp
    public List<Product> getFeaturedByCategory(int categoryID, int limit) throws Exception {
        String sql = "SELECT TOP (?) p.*, c.CategoryName FROM PRODUCT p "
                + "LEFT JOIN CATEGORY c ON p.CategoryID = c.CategoryID "
                + "WHERE p.Status = 'ACTIVE' AND p.CategoryID = ? "
                + "ORDER BY p.ProductID DESC";
        List<Product> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, limit);
            stm.setInt(2, categoryID);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Product getById(int productID) throws Exception {
        String sql = "SELECT p.*, c.CategoryName FROM PRODUCT p "
                + "LEFT JOIN CATEGORY c ON p.CategoryID = c.CategoryID "
                + "WHERE p.ProductID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    // Tổng số lượng đã bán của 1 sản phẩm, tính từ đơn đã hoàn tất (không tính đơn đã huỷ)
    public int getSoldCount(int productID) throws Exception {
        String sql = "SELECT ISNULL(SUM(od.Quantity), 0) FROM ORDER_DETAIL od "
                + "INNER JOIN ORDERS o ON od.OrderID = o.OrderID "
                + "WHERE od.ProductID = ? AND o.OrderStatus <> 'CANCELLED'";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public void add(Product p) throws Exception {
        String sql = "INSERT INTO PRODUCT(ProductName, Description, Price, Quantity, ImageURL, Status, CategoryID) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, p.getProductName());
            stm.setString(2, p.getDescription());
            stm.setBigDecimal(3, p.getPrice());
            stm.setInt(4, p.getQuantity());
            stm.setString(5, p.getImageURL());
            stm.setString(6, p.getStatus());
            stm.setInt(7, p.getCategoryID());
            stm.executeUpdate();
        }
    }

    public void update(Product p) throws Exception {
        String sql = "UPDATE PRODUCT SET ProductName=?, Description=?, Price=?, Quantity=?, "
                + "ImageURL=?, Status=?, CategoryID=? WHERE ProductID=?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, p.getProductName());
            stm.setString(2, p.getDescription());
            stm.setBigDecimal(3, p.getPrice());
            stm.setInt(4, p.getQuantity());
            stm.setString(5, p.getImageURL());
            stm.setString(6, p.getStatus());
            stm.setInt(7, p.getCategoryID());
            stm.setInt(8, p.getProductID());
            stm.executeUpdate();
        }
    }

    public void delete(int productID) throws Exception {
        // Xoá mềm (đổi Status = INACTIVE) thay vì DELETE thẳng, để không vỡ khoá ngoại
        // với CART_DETAIL / ORDER_DETAIL / PRODUCT_REVIEW đã tham chiếu sản phẩm này.
        String sql = "UPDATE PRODUCT SET Status = 'INACTIVE' WHERE ProductID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            stm.executeUpdate();
        }
    }
}
