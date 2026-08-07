package Services;

import Models.Notification;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class NotificationServices {

    // ---------------------------------------------------------------
    // TẠO THÔNG BÁO
    // ---------------------------------------------------------------

    // Tạo 1 thông báo cho đúng 1 tài khoản
    private void createForAccount(int recipientId, String title, String content, Integer relatedOrderId, String type) throws Exception {
        String sql = "INSERT INTO NOTIFICATION (Title, Content, CreatedDate, RecipientID, IsRead, RelatedOrderID, Type) " +
                "VALUES (?, ?, GETDATE(), ?, 0, ?, ?)";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, title);
            stm.setString(2, content);
            stm.setInt(3, recipientId);
            if (relatedOrderId != null) {
                stm.setInt(4, relatedOrderId);
            } else {
                stm.setNull(4, java.sql.Types.INTEGER);
            }
            stm.setString(5, type);
            stm.executeUpdate();
        }
    }

    // Tạo thông báo cho TOÀN BỘ Admin (RoleID=1) + Nhân viên (RoleID=2) đang ACTIVE
    private void createForStaff(String title, String content, Integer relatedOrderId, String type) throws Exception {
        String selectStaff = "SELECT AccountID FROM ACCOUNT WHERE RoleID IN (1, 2) AND Status = 'ACTIVE'";
        String insertSql = "INSERT INTO NOTIFICATION (Title, Content, CreatedDate, RecipientID, IsRead, RelatedOrderID, Type) " +
                "VALUES (?, ?, GETDATE(), ?, 0, ?, ?)";
        try (Connection con = UserServices.getConnection();
             PreparedStatement selectStm = con.prepareStatement(selectStaff);
             ResultSet rs = selectStm.executeQuery();
             PreparedStatement insertStm = con.prepareStatement(insertSql)) {

            while (rs.next()) {
                int staffId = rs.getInt("AccountID");
                insertStm.setString(1, title);
                insertStm.setString(2, content);
                insertStm.setInt(3, staffId);
                if (relatedOrderId != null) {
                    insertStm.setInt(4, relatedOrderId);
                } else {
                    insertStm.setNull(4, java.sql.Types.INTEGER);
                }
                insertStm.setString(5, type);
                insertStm.addBatch();
            }
            insertStm.executeBatch();
        }
    }

    // --- Các sự kiện cụ thể, gọi trực tiếp từ OrderServices ---

    // Khách vừa đặt đơn hàng mới -> báo Admin + Nhân viên
    public void notifyNewOrder(int orderId, int customerId) throws Exception {
        String customerName = getAccountName(customerId);
        String title = "Đơn hàng mới #" + orderId;
        String content = "Khách hàng " + customerName + " vừa đặt đơn hàng #" + orderId + ", đang chờ xác nhận.";
        createForStaff(title, content, orderId, "NEW_ORDER");
    }

    // Admin/Nhân viên đổi trạng thái đơn -> báo khách hàng
    public void notifyOrderStatusChanged(int orderId, int customerId, String newStatus) throws Exception {
        String title;
        String content;
        switch (newStatus) {
            case "CONFIRMED":
                title = "Đơn hàng #" + orderId + " đã được xác nhận";
                content = "Đơn hàng #" + orderId + " của bạn đã được xác nhận và đang được chuẩn bị.";
                break;
            case "SHIPPING":
                title = "Đơn hàng #" + orderId + " đang được giao";
                content = "Đơn hàng #" + orderId + " của bạn đang trên đường giao tới bạn.";
                break;
            case "COMPLETED":
                title = "Đơn hàng #" + orderId + " đã hoàn tất";
                content = "Đơn hàng #" + orderId + " đã giao thành công. Cảm ơn bạn đã mua sắm tại Kennedy Store!";
                break;
            case "CANCELLED":
                title = "Đơn hàng #" + orderId + " đã bị hủy";
                content = "Đơn hàng #" + orderId + " của bạn đã bị hủy. Liên hệ hotline nếu bạn cần hỗ trợ thêm.";
                break;
            default:
                title = "Đơn hàng #" + orderId + " vừa được cập nhật";
                content = "Trạng thái đơn hàng #" + orderId + " vừa được cập nhật thành " + newStatus + ".";
        }
        createForAccount(customerId, title, content, orderId, "ORDER_STATUS");
    }

    // Khách tự hủy đơn -> báo Admin + Nhân viên
    public void notifyOrderCancelledByCustomer(int orderId, int customerId) throws Exception {
        String customerName = getAccountName(customerId);
        String title = "Khách hủy đơn #" + orderId;
        String content = "Khách hàng " + customerName + " vừa tự hủy đơn hàng #" + orderId + ".";
        createForStaff(title, content, orderId, "ORDER_CANCELLED_BY_CUSTOMER");
    }

    // Xác nhận đã nhận thanh toán chuyển khoản -> báo khách hàng
    public void notifyPaymentConfirmed(int orderId, int customerId) throws Exception {
        String title = "Đơn hàng #" + orderId + " đã xác nhận thanh toán";
        String content = "Kennedy Store đã xác nhận nhận được thanh toán chuyển khoản cho đơn hàng #" + orderId + ".";
        createForAccount(customerId, title, content, orderId, "PAYMENT");
    }

    private String getAccountName(int accountId) throws Exception {
        String sql = "SELECT FullName FROM ACCOUNT WHERE AccountID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, accountId);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return rs.getString("FullName");
            }
        }
        return "Khách hàng";
    }

    // ---------------------------------------------------------------
    // ĐỌC / ĐẾM / ĐÁNH DẤU ĐÃ ĐỌC — dùng cho NotificationServlet
    // ---------------------------------------------------------------

    public List<Notification> getRecentByAccount(int accountId, int limit) throws Exception {
        List<Notification> list = new ArrayList<>();
        String sql = "SELECT TOP (?) NotificationID, Title, Content, CreatedDate, RecipientID, IsRead, RelatedOrderID, Type " +
                "FROM NOTIFICATION WHERE RecipientID = ? ORDER BY CreatedDate DESC";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, limit);
            stm.setInt(2, accountId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countUnread(int accountId) throws Exception {
        String sql = "SELECT COUNT(*) FROM NOTIFICATION WHERE RecipientID = ? AND IsRead = 0";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, accountId);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    // Chỉ đánh dấu đã đọc nếu thông báo đúng là của tài khoản đang gọi (chống sửa thông báo người khác)
    public boolean markRead(int notificationId, int accountId) throws Exception {
        String sql = "UPDATE NOTIFICATION SET IsRead = 1 WHERE NotificationID = ? AND RecipientID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, notificationId);
            stm.setInt(2, accountId);
            return stm.executeUpdate() > 0;
        }
    }

    public void markAllRead(int accountId) throws Exception {
        String sql = "UPDATE NOTIFICATION SET IsRead = 1 WHERE RecipientID = ? AND IsRead = 0";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, accountId);
            stm.executeUpdate();
        }
    }

    private Notification mapRow(ResultSet rs) throws Exception {
        Notification n = new Notification();
        n.setNotificationID(rs.getInt("NotificationID"));
        n.setTitle(rs.getString("Title"));
        n.setContent(rs.getString("Content"));
        Timestamp ts = rs.getTimestamp("CreatedDate");
        n.setCreatedDate(ts != null ? ts.toLocalDateTime() : null);
        n.setRecipientID(rs.getInt("RecipientID"));
        n.setRead(rs.getBoolean("IsRead"));
        int relatedOrderId = rs.getInt("RelatedOrderID");
        n.setRelatedOrderID(rs.wasNull() ? null : relatedOrderId);
        n.setType(rs.getString("Type"));
        return n;
    }
}
