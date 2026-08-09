package Services;

import Models.Coupon;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CouponServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private Coupon mapRow(ResultSet rs) throws SQLException {
        Coupon c = new Coupon();
        c.setCouponID(rs.getInt("CouponID"));
        c.setCouponCode(rs.getString("CouponCode"));
        c.setDiscountPercent(rs.getBigDecimal("DiscountPercent"));
        Timestamp start = rs.getTimestamp("StartDate");
        if (start != null) c.setStartDate(start.toLocalDateTime());
        Timestamp end = rs.getTimestamp("EndDate");
        if (end != null) c.setEndDate(end.toLocalDateTime());
        c.setStatus(rs.getString("Status"));
        int maxPerCustomer = rs.getInt("MaxUsesPerCustomer");
        c.setMaxUsesPerCustomer(rs.wasNull() ? null : maxPerCustomer);
        int maxTotal = rs.getInt("MaxTotalUses");
        c.setMaxTotalUses(rs.wasNull() ? null : maxTotal);
        return c;
    }

    // Tổng số lượt mã đã được dùng (đơn không tính CANCELLED, vì đơn huỷ coi như trả lại lượt).
    public int countTotalUses(int couponId) throws Exception {
        String sql = "SELECT COUNT(*) FROM ORDERS WHERE CouponID = ? AND OrderStatus <> 'CANCELLED'";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, couponId);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // Số lượt 1 khách hàng cụ thể đã dùng mã này (đơn không tính CANCELLED).
    public int countUsesByCustomer(int couponId, int customerId) throws Exception {
        String sql = "SELECT COUNT(*) FROM ORDERS WHERE CouponID = ? AND CustomerID = ? AND OrderStatus <> 'CANCELLED'";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, couponId);
            stm.setInt(2, customerId);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    // Kiểm tra mã còn dùng được cho khách hàng này không (dựa trên MaxTotalUses/MaxUsesPerCustomer).
    // Trả về null nếu còn dùng được, hoặc thông báo lỗi nếu đã hết lượt.
    public String checkUsageLimit(Coupon c, int customerId) throws Exception {
        if (c.getMaxTotalUses() != null && countTotalUses(c.getCouponID()) >= c.getMaxTotalUses()) {
            return "Mã giảm giá đã hết lượt sử dụng.";
        }
        if (c.getMaxUsesPerCustomer() != null
                && countUsesByCustomer(c.getCouponID(), customerId) >= c.getMaxUsesPerCustomer()) {
            return "Bạn đã dùng hết lượt cho phép với mã này.";
        }
        return null;
    }

    public List<Coupon> getAll() throws Exception {
        String sql = "SELECT * FROM COUPON ORDER BY CouponID DESC";
        List<Coupon> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Coupon getById(int couponID) throws Exception {
        String sql = "SELECT * FROM COUPON WHERE CouponID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, couponID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    // Tra cứu theo mã code (không phân biệt hoa/thường) -> dùng ở checkout.jsp khi khách nhập mã.
    // CHỈ trả về coupon nếu đang ACTIVE và trong khoảng ngày hiệu lực (khớp đúng điều kiện
    // OrderServices.getValidCouponDiscount() đang dùng, để tránh hiển thị giảm giá ở checkout
    // nhưng lúc đặt hàng lại không được áp dụng do lệch điều kiện).
    public Coupon getValidByCode(String code) throws Exception {
        String sql = "SELECT * FROM COUPON WHERE UPPER(CouponCode) = UPPER(?) AND Status = 'ACTIVE' "
                + "AND GETDATE() BETWEEN StartDate AND EndDate";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, code);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void add(Coupon c) throws Exception {
        String sql = "INSERT INTO COUPON(CouponCode, DiscountPercent, StartDate, EndDate, Status, MaxUsesPerCustomer, MaxTotalUses) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, c.getCouponCode());
            stm.setBigDecimal(2, c.getDiscountPercent());
            stm.setTimestamp(3, c.getStartDate() != null ? Timestamp.valueOf(c.getStartDate()) : null);
            stm.setTimestamp(4, c.getEndDate() != null ? Timestamp.valueOf(c.getEndDate()) : null);
            stm.setString(5, c.getStatus());
            if (c.getMaxUsesPerCustomer() != null) stm.setInt(6, c.getMaxUsesPerCustomer());
            else stm.setNull(6, Types.INTEGER);
            if (c.getMaxTotalUses() != null) stm.setInt(7, c.getMaxTotalUses());
            else stm.setNull(7, Types.INTEGER);
            stm.executeUpdate();
        }
    }

    public void update(Coupon c) throws Exception {
        String sql = "UPDATE COUPON SET CouponCode=?, DiscountPercent=?, StartDate=?, EndDate=?, Status=?, "
                + "MaxUsesPerCustomer=?, MaxTotalUses=? WHERE CouponID=?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, c.getCouponCode());
            stm.setBigDecimal(2, c.getDiscountPercent());
            stm.setTimestamp(3, c.getStartDate() != null ? Timestamp.valueOf(c.getStartDate()) : null);
            stm.setTimestamp(4, c.getEndDate() != null ? Timestamp.valueOf(c.getEndDate()) : null);
            stm.setString(5, c.getStatus());
            if (c.getMaxUsesPerCustomer() != null) stm.setInt(6, c.getMaxUsesPerCustomer());
            else stm.setNull(6, Types.INTEGER);
            if (c.getMaxTotalUses() != null) stm.setInt(7, c.getMaxTotalUses());
            else stm.setNull(7, Types.INTEGER);
            stm.setInt(8, c.getCouponID());
            stm.executeUpdate();
        }
    }

    public void delete(int couponID) throws Exception {
        String sql = "DELETE FROM COUPON WHERE CouponID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, couponID);
            stm.executeUpdate();
        }
    }
}
