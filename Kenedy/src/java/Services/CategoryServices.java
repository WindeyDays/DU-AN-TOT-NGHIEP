package Services;

import Models.Category;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CategoryServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    public List<Category> getAll() throws Exception {
        String sql = "SELECT * FROM CATEGORY ORDER BY CategoryName";
        List<Category> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                list.add(new Category(rs.getInt("CategoryID"), rs.getString("CategoryName")));
            }
        }
        return list;
    }

    public Category getById(int categoryID) throws Exception {
        String sql = "SELECT * FROM CATEGORY WHERE CategoryID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, categoryID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? new Category(rs.getInt("CategoryID"), rs.getString("CategoryName")) : null;
            }
        }
    }

    // Đếm số sản phẩm ACTIVE đang thuộc danh mục này -> dùng để cảnh báo trước khi xoá
    public int countProductsInCategory(int categoryID) throws Exception {
        String sql = "SELECT COUNT(*) FROM PRODUCT WHERE CategoryID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, categoryID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public void add(String categoryName) throws Exception {
        String sql = "INSERT INTO CATEGORY(CategoryName) VALUES (?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, categoryName);
            stm.executeUpdate();
        }
    }

    public void update(int categoryID, String categoryName) throws Exception {
        String sql = "UPDATE CATEGORY SET CategoryName = ? WHERE CategoryID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, categoryName);
            stm.setInt(2, categoryID);
            stm.executeUpdate();
        }
    }

    // Chỉ cho xoá nếu KHÔNG còn sản phẩm nào thuộc danh mục này (tránh vỡ khoá ngoại PRODUCT.CategoryID)
    public boolean delete(int categoryID) throws Exception {
        if (countProductsInCategory(categoryID) > 0) {
            return false;
        }
        String sql = "DELETE FROM CATEGORY WHERE CategoryID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, categoryID);
            stm.executeUpdate();
        }
        return true;
    }
}
