package Services;

import Models.SupportTicket;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Quy ước trạng thái Status (giống ghi chú trong DashboardServices):
 *   OPEN        - khách vừa gửi, chưa ai xử lý
 *   IN_PROGRESS - nhân viên/admin đã nhận xử lý (đã gán EmployeeID)
 *   RESOLVED    - đã xử lý xong (đã có nội dung phản hồi ở cột Reply)
 *
 * Admin/Staff phản hồi qua replyTicket(): tự động gán EmployeeID (nếu ticket
 * chưa có ai nhận), lưu nội dung vào cột Reply + RepliedDate, và chuyển
 * Status sang RESOLVED. Khách hàng xem lại nội dung này ở trang support.jsp.
 */
public class SupportTicketServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private SupportTicket mapRow(ResultSet rs) throws SQLException {
        SupportTicket t = new SupportTicket();
        t.setTicketID(rs.getInt("TicketID"));
        t.setCustomerID(rs.getInt("CustomerID"));
        int empId = rs.getInt("EmployeeID");
        t.setEmployeeID(rs.wasNull() ? null : empId);
        t.setTitle(rs.getString("Title"));
        t.setContent(rs.getString("Content"));
        t.setStatus(rs.getString("Status"));
        Timestamp ts = rs.getTimestamp("CreatedDate");
        if (ts != null) t.setCreatedDate(ts.toLocalDateTime());
        t.setReply(rs.getString("Reply"));
        Timestamp replyTs = rs.getTimestamp("RepliedDate");
        if (replyTs != null) t.setRepliedDate(replyTs.toLocalDateTime());
        try {
            t.setCustomerName(rs.getString("CustomerName"));
        } catch (SQLException ignore) {
        }
        try {
            t.setEmployeeName(rs.getString("EmployeeName"));
        } catch (SQLException ignore) {
        }
        return t;
    }

    // Danh sách ticket của 1 khách hàng (Client tự xem lại yêu cầu đã gửi)
    public List<SupportTicket> getByCustomer(int customerId) throws Exception {
        String sql = "SELECT * FROM SUPPORT_TICKET WHERE CustomerID = ? ORDER BY CreatedDate DESC";
        List<SupportTicket> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, customerId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    // Toàn bộ ticket cho Admin/Staff, kèm tên khách + tên nhân viên đang xử lý (nếu có)
    public List<SupportTicket> getAll(String statusFilter) throws Exception {
        String sql = "SELECT t.*, c.FullName AS CustomerName, e.FullName AS EmployeeName "
                + "FROM SUPPORT_TICKET t "
                + "JOIN ACCOUNT c ON t.CustomerID = c.AccountID "
                + "LEFT JOIN ACCOUNT e ON t.EmployeeID = e.AccountID ";
        boolean hasFilter = statusFilter != null && !statusFilter.isBlank();
        if (hasFilter) {
            sql += "WHERE t.Status = ? ";
        }
        sql += "ORDER BY t.CreatedDate DESC";

        List<SupportTicket> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            if (hasFilter) {
                stm.setString(1, statusFilter);
            }
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public void add(SupportTicket t) throws Exception {
        String sql = "INSERT INTO SUPPORT_TICKET(CustomerID, Title, Content, Status, CreatedDate) "
                + "VALUES (?, ?, ?, 'OPEN', GETDATE())";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, t.getCustomerID());
            stm.setString(2, t.getTitle());
            stm.setString(3, t.getContent());
            stm.executeUpdate();
        }
    }

    // Nhân viên/Admin nhận xử lý ticket -> gán EmployeeID + chuyển IN_PROGRESS
    public void claimTicket(int ticketId, int employeeId) throws Exception {
        String sql = "UPDATE SUPPORT_TICKET SET EmployeeID = ?, Status = 'IN_PROGRESS' WHERE TicketID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, employeeId);
            stm.setInt(2, ticketId);
            stm.executeUpdate();
        }
    }

    public void markResolved(int ticketId) throws Exception {
        String sql = "UPDATE SUPPORT_TICKET SET Status = 'RESOLVED' WHERE TicketID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, ticketId);
            stm.executeUpdate();
        }
    }

    // Nhân viên/Admin gửi nội dung phản hồi cho khách -> gán EmployeeID (nếu chưa có),
    // lưu Reply + RepliedDate, chuyển trạng thái RESOLVED luôn (không cần bấm claim trước).
    public void replyTicket(int ticketId, int employeeId, String replyContent) throws Exception {
        String sql = "UPDATE SUPPORT_TICKET SET EmployeeID = ?, Reply = ?, RepliedDate = GETDATE(), "
                + "Status = 'RESOLVED' WHERE TicketID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, employeeId);
            stm.setString(2, replyContent);
            stm.setInt(3, ticketId);
            stm.executeUpdate();
        }
    }
}
