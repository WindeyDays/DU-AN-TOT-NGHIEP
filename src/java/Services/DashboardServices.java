package Services;

import Models.DashboardStats;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

// Gom số liệu tổng quan cho Dashboard Admin.
//
// LƯU Ý QUAN TRỌNG: một số câu truy vấn dưới đây dùng GIÁ TRỊ GIẢ ĐỊNH cho OrderStatus /
// SUPPORT_TICKET.Status vì module Đơn hàng và Ticket hỗ trợ chưa được xây (chưa có quy ước
// chính thức). Khi làm 2 module đó, cần quay lại chỉnh đúng chuỗi trạng thái thực tế:
//   - ORDERS.OrderStatus: đang giả định có 'PENDING', 'SHIPPING', 'CANCELLED'
//   - SUPPORT_TICKET.Status: đang giả định có 'OPEN'
//   - Ngưỡng "sắp hết hàng": PRODUCT.Quantity <= 5 (có thể chỉnh số này)
public class DashboardServices {

    public DashboardStats getStats() throws Exception {
        DashboardStats stats = new DashboardStats();

        try (Connection con = UserServices.getConnection()) {
            stats.setRevenueToday(queryDecimal(con,
                    "SELECT COALESCE(SUM(TotalAmount), 0) FROM ORDERS " +
                            "WHERE CAST(OrderDate AS DATE) = CAST(GETDATE() AS DATE) AND OrderStatus <> 'CANCELLED'"));

            stats.setRevenueThisMonth(queryDecimal(con,
                    "SELECT COALESCE(SUM(TotalAmount), 0) FROM ORDERS " +
                            "WHERE YEAR(OrderDate) = YEAR(GETDATE()) AND MONTH(OrderDate) = MONTH(GETDATE()) " +
                            "AND OrderStatus <> 'CANCELLED'"));

            stats.setPendingOrders(queryInt(con,
                    "SELECT COUNT(*) FROM ORDERS WHERE OrderStatus = 'PENDING'"));

            stats.setShippingOrders(queryInt(con,
                    "SELECT COUNT(*) FROM ORDERS WHERE OrderStatus = 'SHIPPING'"));

            stats.setLowStockProducts(queryInt(con,
                    "SELECT COUNT(*) FROM PRODUCT WHERE Quantity <= 5"));

            stats.setOpenTickets(queryInt(con,
                    "SELECT COUNT(*) FROM SUPPORT_TICKET WHERE Status = 'OPEN'"));

            stats.setTotalAccounts(queryInt(con,
                    "SELECT COUNT(*) FROM ACCOUNT"));

            stats.setTotalCustomers(queryInt(con,
                    "SELECT COUNT(*) FROM ACCOUNT WHERE RoleID = 3"));

            stats.setTotalEmployees(queryInt(con,
                    "SELECT COUNT(*) FROM ACCOUNT WHERE RoleID = 2"));
        }

        return stats;
    }

    private BigDecimal queryDecimal(Connection con, String sql) throws Exception {
        try (PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            if (rs.next()) {
                BigDecimal value = rs.getBigDecimal(1);
                return value != null ? value : BigDecimal.ZERO;
            }
        }
        return BigDecimal.ZERO;
    }

    private int queryInt(Connection con, String sql) throws Exception {
        try (PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }
}
