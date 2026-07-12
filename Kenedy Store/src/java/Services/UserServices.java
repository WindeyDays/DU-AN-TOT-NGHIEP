package Services;
import Models.Users;

import java.util.*;
import java.sql.*;

public class UserServices {
    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    public List<Users> getAll()throws Exception{
        List<Users> users = new ArrayList<>();
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT");
        ResultSet rs = stm.executeQuery();
        while (rs.next()) {
            users.add(new Users(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getDate(7).toLocalDate(), rs.getString(8), rs.getInt(9)));
        }
        return users;
    }

    public Users getOne(String id)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT where AccountID = ?");
        stm.setString(1, id);
        ResultSet rs = stm.executeQuery();
        if (rs.next()) {
            return new Users(rs.getInt(1), rs.getString(2), rs.getString(3), rs.getString(4), rs.getString(5), rs.getString(6), rs.getDate(7).toLocalDate(), rs.getString(8), rs.getInt(9));
        }
        return null;
    }

    public void add(Users u)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("INSERT INTO ACCOUNT VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
        stm.setString(1, u.getFullName());
        stm.setString(2, u.getEmail());
        stm.setString(3, u.getPasswordHash());
        stm.setString(4, u.getPhone());
        stm.setString(5, u.getAddress());
        stm.setDate(6, java.sql.Date.valueOf(u.getDateOfBirth()));
        stm.setString(7, u.getStatus());
        stm.setInt(8, u.getRoleID());
        stm.executeUpdate();
    }

    public void update(Users u)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("UPDATE ACCOUNT SET FullName = ?, Email = ?, PasswordHash = ?, Phone = ?, Address = ?, DateOfBirth = ?, Status = ?, RoleID = ? WHERE AccountID = ?");
        stm.setString(1, u.getFullName());
        stm.setString(2, u.getEmail());
        stm.setString(3, u.getPasswordHash());
        stm.setString(4, u.getPhone());
        stm.setString(5, u.getAddress());
        stm.setDate(6, java.sql.Date.valueOf(u.getDateOfBirth()));
        stm.setString(7, u.getStatus());
        stm.setInt(8, u.getRoleID());
        stm.setInt(9, u.getId());
        stm.executeUpdate();
    }

    public void delete(int id)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("DELETE FROM ACCOUNT WHERE AccountID = ?");
        stm.setInt(1, id);
        stm.executeUpdate();
    }

    public boolean checkEmail(String email)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ?");
        stm.setString(1, email);
        ResultSet rs = stm.executeQuery();
        return rs.next();
    }

    public boolean register(Users u)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("INSERT INTO ACCOUNT(FullName, Email, Phone, PasswordHash, RoleID) VALUES (?, ?, ?, ?, ?)");
        stm.setString(1, u.getFullName());
        stm.setString(2, u.getEmail());
        stm.setString(3, u.getPhone());
        stm.setString(4, u.getPasswordHash());
        stm.setInt(5, 3);
        if (checkEmail(u.getEmail())) {
            return false;
        }
        stm.executeUpdate();
        return true;
    }

    public Users login(String email, String password)throws Exception{
        Connection con = getConnection();
        PreparedStatement stm = con.prepareStatement("SELECT * FROM ACCOUNT WHERE Email = ? AND PasswordHash = ?");
        stm.setString(1, email);
        stm.setString(2, password);
        ResultSet rs = stm.executeQuery();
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
        return null;
    }
}
