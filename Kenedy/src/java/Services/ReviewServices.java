package Services;

import Models.Review;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private Review mapRow(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setReviewID(rs.getInt("ReviewID"));
        r.setProductID(rs.getInt("ProductID"));
        r.setCustomerID(rs.getInt("CustomerID"));
        r.setRating(rs.getInt("Rating"));
        r.setComment(rs.getString("Comment"));
        Timestamp ts = rs.getTimestamp("ReviewDate");
        if (ts != null) {
            r.setReviewDate(ts.toLocalDateTime());
        }
        try {
            r.setCustomerName(rs.getString("FullName"));
        } catch (SQLException ignore) {
        }
        return r;
    }

    // Danh sách đánh giá của 1 sản phẩm, mới nhất trước, kèm tên người đánh giá
    public List<Review> getByProduct(int productID) throws Exception {
        String sql = "SELECT r.*, a.FullName FROM PRODUCT_REVIEW r "
                + "INNER JOIN ACCOUNT a ON r.CustomerID = a.AccountID "
                + "WHERE r.ProductID = ? ORDER BY r.ReviewDate DESC";
        List<Review> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    // Điểm trung bình + tổng số đánh giá của 1 sản phẩm -> hiển thị "4.9 (128 đánh giá)"
    public double[] getAverageAndCount(int productID) throws Exception {
        String sql = "SELECT AVG(CAST(Rating AS FLOAT)) AS avgRating, COUNT(*) AS total "
                + "FROM PRODUCT_REVIEW WHERE ProductID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next() && rs.getInt("total") > 0) {
                    return new double[]{rs.getDouble("avgRating"), rs.getInt("total")};
                }
                return new double[]{0, 0};
            }
        }
    }

    // Kiểm tra khách đã từng đánh giá sản phẩm này chưa (tránh đánh giá trùng)
    public boolean hasReviewed(int productID, int customerID) throws Exception {
        String sql = "SELECT 1 FROM PRODUCT_REVIEW WHERE ProductID = ? AND CustomerID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, productID);
            stm.setInt(2, customerID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next();
            }
        }
    }

    public void add(Review r) throws Exception {
        String sql = "INSERT INTO PRODUCT_REVIEW(ProductID, CustomerID, Rating, Comment, ReviewDate) "
                + "VALUES (?, ?, ?, ?, GETDATE())";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, r.getProductID());
            stm.setInt(2, r.getCustomerID());
            stm.setInt(3, r.getRating());
            stm.setString(4, r.getComment());
            stm.executeUpdate();
        }
    }

    // Dùng cho Admin: liệt kê toàn bộ đánh giá (kèm tên sản phẩm) để duyệt/xoá
    public List<Review> getAllForModeration() throws Exception {
        String sql = "SELECT r.*, a.FullName, p.ProductName FROM PRODUCT_REVIEW r "
                + "INNER JOIN ACCOUNT a ON r.CustomerID = a.AccountID "
                + "INNER JOIN PRODUCT p ON r.ProductID = p.ProductID "
                + "ORDER BY r.ReviewDate DESC";
        List<Review> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                Review r = mapRow(rs);
                r.setProductName(rs.getString("ProductName"));
                list.add(r);
            }
        }
        return list;
    }

    public void delete(int reviewID) throws Exception {
        String sql = "DELETE FROM PRODUCT_REVIEW WHERE ReviewID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, reviewID);
            stm.executeUpdate();
        }
    }
}
