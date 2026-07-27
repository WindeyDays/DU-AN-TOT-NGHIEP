package Services;

import Models.Users;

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
             PreparedStatement stm = con.prepareStatement("INSERT INTO ACCOUNT VALUES (?, ?, ?, ?, ?, ?, ?, ?)")) {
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
            stm.setString(4, u.getPasswordHash());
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

    public Users login(String email, String password) throws Exception {
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ? AND PasswordHash = ?")) {
            stm.setString(1, email);
            stm.setString(2, password);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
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
                    return u;
                }
            }
        }
        return null;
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
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ? AND PasswordHash = ?")) {
            stm.setString(1, email);
            stm.setString(2, password);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) {
                    Users u = getOne(String.valueOf(rs.getInt("AccountID")));
                    if (u == null || (u.getRoleID() != 1 && u.getRoleID() != 2)) {
                        return null;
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

}