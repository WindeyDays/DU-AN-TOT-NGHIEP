package Services;

import Models.Users;
import Utils.PasswordUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserServices {
    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    public List<Users> getAll() throws Exception {
        List<Users> users = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT");
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                users.add(new Users(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getDate(7) != null ? rs.getDate(7).toLocalDate() : null, rs.getString(8), rs.getInt(9)));
            }
        }
        return users;
    }

    public Users getOne(String id) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT where AccountID = ?")) {
            stm.setString(1, id);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    return new Users(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getDate(7) != null ? rs.getDate(7).toLocalDate() : null, rs.getString(8), rs.getInt(9));
                }
            }
        }
        return null;
    }

    public void add(Users u) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "INSERT INTO ACCOUNT (FullName, Email, PasswordHash, Phone, Address, DateOfBirth, Status, RoleID) "
                             + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)")) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, PasswordUtil.hash(u.getPasswordHash()));
            stm.setString(4, u.getPhone());
            stm.setString(5, u.getAddress());
            if (u.getDateOfBirth() != null) {
                stm.setDate(6, java.sql.Date.valueOf(u.getDateOfBirth()));
            } else {
                stm.setNull(6, Types.DATE);
            }

            stm.setString(7, u.getStatus());
            stm.setInt(8, u.getRoleID());
            stm.executeUpdate();
        }
    }

    public void update(Users u) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("UPDATE ACCOUNT SET FullName = ?, Email = ?, PasswordHash = ?, Phone = ?, Address = ?, DateOfBirth = ?, Status = ?, RoleID = ? WHERE AccountID = ?")) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPasswordHash());
            stm.setString(4, u.getPhone());
            stm.setString(5, u.getAddress());
            if (u.getDateOfBirth() != null) {
                stm.setDate(6, java.sql.Date.valueOf(u.getDateOfBirth()));
            } else {
                stm.setNull(6, Types.DATE);
            }
            stm.setString(7, u.getStatus());
            stm.setInt(8, u.getRoleID());
            stm.setInt(9, u.getId());
            stm.executeUpdate();
        }
    }

    public void deleteCascade(int accountId) throws Exception {
        try (Connection con = getConnection()) {
            con.setAutoCommit(false);
            try {
                // Giỏ hàng
                try (PreparedStatement stm = con.prepareStatement(
                        "DELETE FROM CART_DETAIL WHERE CartID IN (SELECT CartID FROM CART WHERE CustomerID = ?)")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM CART WHERE CustomerID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                // Đơn hàng
                try (PreparedStatement stm = con.prepareStatement(
                        "DELETE FROM PAYMENT WHERE OrderID IN (SELECT OrderID FROM ORDERS WHERE CustomerID = ?)")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }
                try (PreparedStatement stm = con.prepareStatement(
                        "DELETE FROM ORDER_DETAIL WHERE OrderID IN (SELECT OrderID FROM ORDERS WHERE CustomerID = ?)")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM ORDERS WHERE CustomerID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                // Đánh giá
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM PRODUCT_REVIEW WHERE CustomerID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM SHOP_REVIEW WHERE CustomerID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                // Ticket hỗ trợ: xóa ticket do chính tài khoản này (khách hàng) tạo ra
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM SUPPORT_TICKET WHERE CustomerID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }
                // Gỡ gán khỏi các ticket (của khách khác) mà tài khoản này (nhân viên) đang xử lý
                try (PreparedStatement stm = con.prepareStatement("UPDATE SUPPORT_TICKET SET EmployeeID = NULL WHERE EmployeeID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                // Chấm công (nếu tài khoản là nhân viên)
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM ATTENDANCE WHERE EmployeeID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                // Cuối cùng: xóa tài khoản
                try (PreparedStatement stm = con.prepareStatement("DELETE FROM ACCOUNT WHERE AccountID = ?")) {
                    stm.setInt(1, accountId);
                    stm.executeUpdate();
                }

                con.commit();
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    public boolean checkEmail(String email) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ?")) {
            stm.setString(1, email);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean register(Users u) throws Exception {
        if (checkEmail(u.getEmail())) {
            return false;
        }

        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "INSERT INTO ACCOUNT(FullName, Email, Phone, PasswordHash, RoleID) VALUES (?, ?, ?, ?, ?)",
                     Statement.RETURN_GENERATED_KEYS)) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPhone());
            stm.setString(4, PasswordUtil.hash(u.getPasswordHash()));
            stm.setInt(5, 3);
            stm.executeUpdate();

            try (ResultSet rs = stm.getGeneratedKeys()) {
                if (rs.next()) {
                    int customerID = rs.getInt(1);
                    createCart(customerID);
                }
            }
        }
        return true;
    }

    // ============================================================
    // QUÊN MẬT KHẨU
    // Vì project chưa có cấu hình gửi email (SMTP), link đặt lại được hiển thị
    // trực tiếp trên màn hình sau khi submit thay vì gửi qua email thật.
    // Token hết hạn sau 30 phút để tránh bị lợi dụng nếu lộ URL.
    // ============================================================

    // Tạo token đặt lại mật khẩu cho tài khoản có email này. Trả về token nếu email tồn tại,
    // trả về null nếu không tìm thấy tài khoản (để controller tự quyết định thông báo gì).
    public String createResetToken(String email) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement check = con.prepareStatement("SELECT AccountID FROM ACCOUNT WHERE Email = ?")) {
            check.setString(1, email);
            try (ResultSet rs = check.executeQuery()) {
                if (!rs.next()) return null;
            }
        }

        String token = java.util.UUID.randomUUID().toString().replace("-", "");
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "UPDATE ACCOUNT SET ResetToken = ?, ResetTokenExpiry = DATEADD(MINUTE, 30, GETDATE()) WHERE Email = ?")) {
            stm.setString(1, token);
            stm.setString(2, email);
            stm.executeUpdate();
        }
        return token;
    }

    // Kiểm tra token còn hợp lệ (tồn tại và chưa hết hạn). Trả về AccountID nếu hợp lệ, -1 nếu không.
    public int validateResetToken(String token) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "SELECT AccountID FROM ACCOUNT WHERE ResetToken = ? AND ResetTokenExpiry > GETDATE()")) {
            stm.setString(1, token);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return -1;
    }

    // Đặt mật khẩu mới (đã băm) cho tài khoản, đồng thời xoá token để không dùng lại được lần 2.
    public void resetPassword(int accountId, String newPlainPassword) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "UPDATE ACCOUNT SET PasswordHash = ?, ResetToken = NULL, ResetTokenExpiry = NULL WHERE AccountID = ?")) {
            stm.setString(1, PasswordUtil.hash(newPlainPassword));
            stm.setInt(2, accountId);
            stm.executeUpdate();
        }
    }

    public Users login(String email, String password) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ?")) {
            stm.setString(1, email);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("PasswordHash");
                    if (!PasswordUtil.verify(password, storedHash)) {
                        return null;
                    }

                    Users u = new Users();
                    u.setId(rs.getInt("AccountID"));
                    u.setFullName(rs.getString("FullName"));
                    u.setEmail(rs.getString("Email"));
                    u.setPhone(rs.getString("Phone"));
                    u.setAddress(rs.getString("Address"));
                    u.setDateOfBirth(rs.getDate("DateOfBirth") != null
                            ? rs.getDate("DateOfBirth").toLocalDate()
                            : null);
                    u.setStatus(rs.getString("Status"));
                    u.setRoleID(rs.getInt("RoleID"));
                    try {
                        // Bọc try-catch: nếu DB chưa chạy ALTER TABLE ADD AvatarURL thì
                        // đăng nhập vẫn hoạt động bình thường, chỉ là chưa có avatar thật.
                        u.setAvatarURL(rs.getString("AvatarURL"));
                    } catch (Exception ignore) {
                    }

                    // Mật khẩu cũ (plain text) xác thực đúng -> tự nâng cấp sang định dạng đã băm
                    if (PasswordUtil.isLegacyPlainText(storedHash)) {
                        upgradePasswordHash(u.getId(), password);
                    }

                    return u;
                }
            }
        }
        return null;
    }

    // Nâng cấp mật khẩu plain text cũ sang định dạng đã băm ngay sau khi xác thực thành công.
    // Không đổi giá trị người dùng đã nhập, chỉ đổi cách LƯU trong DB.
    private void upgradePasswordHash(int accountId, String plainPassword) {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("UPDATE ACCOUNT SET PasswordHash = ? WHERE AccountID = ?")) {
            stm.setString(1, PasswordUtil.hash(plainPassword));
            stm.setInt(2, accountId);
            stm.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace(); // Không chặn đăng nhập nếu nâng cấp thất bại, chỉ log lại
        }
    }

    public void createCart(int customerID) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "INSERT INTO CART(CustomerID) VALUES (?)"
             )) {
            stm.setInt(1, customerID);
            stm.executeUpdate();
        }
    }

    public void updateBasicInfo(Users u) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("UPDATE ACCOUNT SET FullName = ?, Email = ?, Phone = ?, Address = ?, DateOfBirth = ? WHERE AccountID = ?")) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPhone());
            stm.setString(4, u.getAddress());
            if (u.getDateOfBirth() != null) {
                stm.setDate(5, java.sql.Date.valueOf(u.getDateOfBirth()));
            } else {
                stm.setNull(5, Types.DATE);
            }
            stm.setInt(6, u.getId());
            stm.executeUpdate();
        }
    }

    public Users loginStaff(String email, String password) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ?")) {
            stm.setString(1, email);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    String storedHash = rs.getString("PasswordHash");
                    if (!PasswordUtil.verify(password, storedHash)) {
                        return null;
                    }

                    int accountId = rs.getInt("AccountID");
                    Users u = getOne(String.valueOf(accountId));
                    if (u == null || (u.getRoleID() != 1 && u.getRoleID() != 2)) {
                        return null;
                    }

                    if (PasswordUtil.isLegacyPlainText(storedHash)) {
                        upgradePasswordHash(accountId, password);
                    }

                    return u;
                }
            }
        }
        return null;
    }

    public int countAdmins() throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT COUNT(*) FROM ACCOUNT WHERE RoleID = 1");
             ResultSet rs = stm.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    // Cập nhật ảnh đại diện. Yêu cầu đã chạy: ALTER TABLE ACCOUNT ADD AvatarURL VARCHAR(500) NULL;
    public void updateAvatar(int accountId, String avatarURL) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("UPDATE ACCOUNT SET AvatarURL = ? WHERE AccountID = ?")) {
            stm.setString(1, avatarURL);
            stm.setInt(2, accountId);
            stm.executeUpdate();
        }
    }

    // Đổi mật khẩu: kiểm tra đúng mật khẩu hiện tại trước khi cho đổi.
    // Trả về false nếu mật khẩu hiện tại nhập sai.
    public boolean changePassword(int accountId, String currentPassword, String newPassword) throws Exception {
        try (Connection con = getConnection()) {
            try (PreparedStatement check = con.prepareStatement(
                    "SELECT 1 FROM ACCOUNT WHERE AccountID = ? AND PasswordHash = ?")) {
                check.setInt(1, accountId);
                check.setString(2, currentPassword);
                try (ResultSet rs = check.executeQuery()) {
                    if (!rs.next()) {
                        return false;
                    }
                }
            }
            try (PreparedStatement update = con.prepareStatement(
                    "UPDATE ACCOUNT SET PasswordHash = ? WHERE AccountID = ?")) {
                update.setString(1, newPassword);
                update.setInt(2, accountId);
                update.executeUpdate();
            }
            return true;
        }
    }

}