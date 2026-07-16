package Services;

import Models.Users;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserServices {

    private final CartServices cartServices = new CartServices();

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private Users mapRow(ResultSet rs) throws SQLException {
        Users u = new Users();
        u.setId(rs.getInt("AccountID"));
        u.setFullName(rs.getString("FullName"));
        u.setEmail(rs.getString("Email"));
        u.setPasswordHash(rs.getString("PasswordHash"));
        u.setPhone(rs.getString("Phone"));
        u.setAddress(rs.getString("Address"));
        Date dob = rs.getDate("DateOfBirth");
        u.setDateOfBirth(dob != null ? dob.toLocalDate() : null);
        u.setStatus(rs.getString("Status"));
        u.setRoleID(rs.getInt("RoleID"));
        return u;
    }

    public List<Users> getAll() throws Exception {
        String sql = "SELECT * FROM ACCOUNT";
        List<Users> users = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                users.add(mapRow(rs));
            }
        }
        return users;
    }

    public Users getOne(String id) throws Exception {
        String sql = "SELECT * FROM ACCOUNT WHERE AccountID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, id);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void add(Users u) throws Exception {
        String sql = "INSERT INTO ACCOUNT(FullName, Email, PasswordHash, Phone, Address, DateOfBirth, Status, RoleID) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPasswordHash());
            stm.setString(4, u.getPhone());
            stm.setString(5, u.getAddress());
            stm.setDate(6, Date.valueOf(u.getDateOfBirth()));
            stm.setString(7, u.getStatus());
            stm.setInt(8, u.getRoleID());
            stm.executeUpdate();
        }
    }

    public void update(Users u) throws Exception {
        String sql = "UPDATE ACCOUNT SET FullName = ?, Email = ?, PasswordHash = ?, Phone = ?, "
                + "Address = ?, DateOfBirth = ?, Status = ?, RoleID = ? WHERE AccountID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPasswordHash());
            stm.setString(4, u.getPhone());
            stm.setString(5, u.getAddress());
            stm.setDate(6, Date.valueOf(u.getDateOfBirth()));
            stm.setString(7, u.getStatus());
            stm.setInt(8, u.getRoleID());
            stm.setInt(9, u.getId());
            stm.executeUpdate();
        }
    }

    public void delete(int id) throws Exception {
        String sql = "DELETE FROM ACCOUNT WHERE AccountID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, id);
            stm.executeUpdate();
        }
    }

    public boolean checkEmail(String email) throws Exception {
        String sql = "SELECT 1 FROM ACCOUNT WHERE Email = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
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

        String sql = "INSERT INTO ACCOUNT(FullName, Email, Phone, PasswordHash, RoleID) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stm.setString(1, u.getFullName());
            stm.setString(2, u.getEmail());
            stm.setString(3, u.getPhone());
            stm.setString(4, u.getPasswordHash());
            stm.setInt(5, 3);
            stm.executeUpdate();

            try (ResultSet rs = stm.getGeneratedKeys()) {
                if (rs.next()) {
                    cartServices.createCart(rs.getInt(1));
                }
            }
        }
        return true;
    }

    // Lưu ý: đang so khớp password dạng plaintext với PasswordHash.
    // Nên băm (BCrypt/Argon2) trước khi lưu và so sánh, thay vì lưu/so trực tiếp.
    public Users login(String email, String password) throws Exception {
        String sql = "SELECT * FROM ACCOUNT WHERE Email = ? AND PasswordHash = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, email);
            stm.setString(2, password);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void createCart(int customerID) throws Exception {
        cartServices.createCart(customerID);
    }
}
