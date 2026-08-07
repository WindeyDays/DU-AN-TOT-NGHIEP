package Services;

import Models.Poster;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PosterServices {

    public static Connection getConnection() throws Exception {
        String connectionString = "jdbc:sqlserver://localhost:1433;encrypt=true;"
                + "databaseName=KENEDY_STORE;user=sa;password=123;trustServerCertificate=true";
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(connectionString);
    }

    private Poster mapRow(ResultSet rs) throws SQLException {
        Poster p = new Poster();
        p.setPosterID(rs.getInt("PosterID"));
        p.setTitle(rs.getString("Title"));
        p.setImageURL(rs.getString("ImageURL"));
        Timestamp start = rs.getTimestamp("StartDate");
        if (start != null) p.setStartDate(start.toLocalDateTime());
        Timestamp end = rs.getTimestamp("EndDate");
        if (end != null) p.setEndDate(end.toLocalDateTime());
        p.setStatus(rs.getString("Status"));
        return p;
    }

    // Dùng cho Admin: toàn bộ poster, mới nhất trước
    public List<Poster> getAll() throws Exception {
        String sql = "SELECT * FROM PROMOTION_POSTER ORDER BY PosterID DESC";
        List<Poster> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    // Dùng cho trang chủ (Client): chỉ lấy poster đang ACTIVE và trong khoảng ngày hiệu lực.
    // Nếu StartDate/EndDate để trống (NULL) thì coi như không giới hạn ngày, luôn hiển thị khi ACTIVE.
    public List<Poster> getActivePosters() throws Exception {
        String sql = "SELECT * FROM PROMOTION_POSTER "
                + "WHERE Status = 'ACTIVE' "
                + "AND (StartDate IS NULL OR StartDate <= GETDATE()) "
                + "AND (EndDate IS NULL OR EndDate >= GETDATE()) "
                + "ORDER BY PosterID DESC";
        List<Poster> list = new ArrayList<>();
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Poster getById(int posterID) throws Exception {
        String sql = "SELECT * FROM PROMOTION_POSTER WHERE PosterID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, posterID);
            try (ResultSet rs = stm.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public void add(Poster p) throws Exception {
        String sql = "INSERT INTO PROMOTION_POSTER(Title, ImageURL, StartDate, EndDate, Status) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, p.getTitle());
            stm.setString(2, p.getImageURL());
            stm.setTimestamp(3, p.getStartDate() != null ? Timestamp.valueOf(p.getStartDate()) : null);
            stm.setTimestamp(4, p.getEndDate() != null ? Timestamp.valueOf(p.getEndDate()) : null);
            stm.setString(5, p.getStatus());
            stm.executeUpdate();
        }
    }

    public void update(Poster p) throws Exception {
        String sql = "UPDATE PROMOTION_POSTER SET Title=?, ImageURL=?, StartDate=?, EndDate=?, Status=? "
                + "WHERE PosterID=?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, p.getTitle());
            stm.setString(2, p.getImageURL());
            stm.setTimestamp(3, p.getStartDate() != null ? Timestamp.valueOf(p.getStartDate()) : null);
            stm.setTimestamp(4, p.getEndDate() != null ? Timestamp.valueOf(p.getEndDate()) : null);
            stm.setString(5, p.getStatus());
            stm.setInt(6, p.getPosterID());
            stm.executeUpdate();
        }
    }

    public void delete(int posterID) throws Exception {
        String sql = "DELETE FROM PROMOTION_POSTER WHERE PosterID = ?";
        try (Connection con = getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, posterID);
            stm.executeUpdate();
        }
    }
}
