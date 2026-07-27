package Services;

import Models.OrderDetail;
import Models.Orders;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

// LƯU Ý: PAYMENT.Status đang dùng giá trị giả định 'PENDING' khi tạo đơn (chưa xác nhận thanh toán).
// Cần thống nhất lại quy ước chính xác khi làm module thanh toán/đơn hàng cho Admin.
public class OrderServices {

    // Đặt hàng từ giỏ hàng hiện tại của khách. Trả về OrderID vừa tạo.
    // Toàn bộ chạy trong 1 transaction: nếu bất kỳ bước nào lỗi (vd hết hàng), rollback toàn bộ.
    public int placeOrder(int customerId, String shippingAddress, String paymentMethod, Integer couponId) throws Exception {
        try (Connection con = UserServices.getConnection()) {
            con.setAutoCommit(false);
            try {
                int cartId = getCartId(con, customerId);
                if (cartId == -1) {
                    throw new Exception("Không tìm thấy giỏ hàng của khách hàng");
                }

                List<CartLine> lines = getCartLines(con, cartId);
                if (lines.isEmpty()) {
                    throw new Exception("Giỏ hàng đang trống");
                }

                for (CartLine line : lines) {
                    if (line.quantity > line.stockAvailable) {
                        throw new Exception("Sản phẩm ID " + line.productId + " không đủ hàng tồn kho");
                    }
                }

                BigDecimal total = BigDecimal.ZERO;
                for (CartLine line : lines) {
                    total = total.add(line.unitPrice.multiply(BigDecimal.valueOf(line.quantity)));
                }

                // Áp mã giảm giá nếu hợp lệ (đang hoạt động và còn trong thời hạn); nếu không hợp lệ thì bỏ qua, không áp dụng.
                Integer appliedCouponId = null;
                if (couponId != null) {
                    BigDecimal discountPercent = getValidCouponDiscount(con, couponId);
                    if (discountPercent != null) {
                        total = total.subtract(total.multiply(discountPercent).divide(BigDecimal.valueOf(100)));
                        appliedCouponId = couponId;
                    }
                }

                int orderId = insertOrder(con, customerId, appliedCouponId, shippingAddress, total);

                try (PreparedStatement insDetail = con.prepareStatement(
                        "INSERT INTO ORDER_DETAIL(OrderID, ProductID, Quantity, UnitPrice) VALUES (?, ?, ?, ?)");
                     PreparedStatement updStock = con.prepareStatement(
                             "UPDATE PRODUCT SET Quantity = Quantity - ? WHERE ProductID = ?")) {
                    for (CartLine line : lines) {
                        insDetail.setInt(1, orderId);
                        insDetail.setInt(2, line.productId);
                        insDetail.setInt(3, line.quantity);
                        insDetail.setBigDecimal(4, line.unitPrice);
                        insDetail.executeUpdate();

                        updStock.setInt(1, line.quantity);
                        updStock.setInt(2, line.productId);
                        updStock.executeUpdate();
                    }
                }

                try (PreparedStatement stm = con.prepareStatement(
                        "INSERT INTO PAYMENT(OrderID, PaymentMethod, PaymentDate, Amount, Status) VALUES (?, ?, GETDATE(), ?, 'PENDING')")) {
                    stm.setInt(1, orderId);
                    stm.setString(2, paymentMethod);
                    stm.setBigDecimal(3, total);
                    stm.executeUpdate();
                }

                try (PreparedStatement stm = con.prepareStatement("DELETE FROM CART_DETAIL WHERE CartID = ?")) {
                    stm.setInt(1, cartId);
                    stm.executeUpdate();
                }

                con.commit();
                return orderId;
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    private int getCartId(Connection con, int customerId) throws SQLException {
        try (PreparedStatement stm = con.prepareStatement("SELECT CartID FROM CART WHERE CustomerID = ?")) {
            stm.setInt(1, customerId);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return -1;
    }

    private List<CartLine> getCartLines(Connection con, int cartId) throws SQLException {
        List<CartLine> lines = new ArrayList<>();
        try (PreparedStatement stm = con.prepareStatement(
                "SELECT cd.ProductID, cd.Quantity, p.Price, p.Quantity " +
                        "FROM CART_DETAIL cd JOIN PRODUCT p ON cd.ProductID = p.ProductID WHERE cd.CartID = ?")) {
            stm.setInt(1, cartId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    CartLine line = new CartLine();
                    line.productId = rs.getInt(1);
                    line.quantity = rs.getInt(2);
                    line.unitPrice = rs.getBigDecimal(3);
                    line.stockAvailable = rs.getInt(4);
                    lines.add(line);
                }
            }
        }
        return lines;
    }

    private BigDecimal getValidCouponDiscount(Connection con, int couponId) throws SQLException {
        try (PreparedStatement stm = con.prepareStatement(
                "SELECT DiscountPercent FROM COUPON WHERE CouponID = ? AND Status = 'ACTIVE' " +
                        "AND GETDATE() BETWEEN StartDate AND EndDate")) {
            stm.setInt(1, couponId);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return rs.getBigDecimal(1);
            }
        }
        return null;
    }

    private int insertOrder(Connection con, int customerId, Integer couponId, String shippingAddress, BigDecimal total) throws SQLException {
        try (PreparedStatement stm = con.prepareStatement(
                "INSERT INTO ORDERS(CustomerID, CouponID, OrderDate, ShippingAddress, TotalAmount, OrderStatus) " +
                        "VALUES (?, ?, GETDATE(), ?, ?, 'PENDING')",
                Statement.RETURN_GENERATED_KEYS)) {
            stm.setInt(1, customerId);
            if (couponId != null) {
                stm.setInt(2, couponId);
            } else {
                stm.setNull(2, Types.INTEGER);
            }
            stm.setString(3, shippingAddress);
            stm.setBigDecimal(4, total);
            stm.executeUpdate();

            try (ResultSet rs = stm.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        throw new SQLException("Không lấy được OrderID vừa tạo");
    }

    // Đơn hàng của 1 khách hàng (dùng cho trang "Đơn hàng của tôi").
    public List<Orders> getOrdersByCustomer(int customerId) throws Exception {
        List<Orders> list = new ArrayList<>();
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "SELECT * FROM ORDERS WHERE CustomerID = ? ORDER BY OrderDate DESC")) {
            stm.setInt(1, customerId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapOrder(rs));
                }
            }
        }
        return list;
    }

    public Orders getOrderById(int orderId) throws Exception {
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement("SELECT * FROM ORDERS WHERE OrderID = ?")) {
            stm.setInt(1, orderId);
            try (ResultSet rs = stm.executeQuery()) {
                if (rs.next()) return mapOrder(rs);
            }
        }
        return null;
    }

    public List<OrderDetail> getOrderDetails(int orderId) throws Exception {
        List<OrderDetail> list = new ArrayList<>();
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(
                     "SELECT od.OrderID, od.ProductID, p.ProductName, od.Quantity, od.UnitPrice " +
                             "FROM ORDER_DETAIL od JOIN PRODUCT p ON od.ProductID = p.ProductID WHERE od.OrderID = ?")) {
            stm.setInt(1, orderId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    OrderDetail d = new OrderDetail();
                    d.setOrderId(rs.getInt("OrderID"));
                    d.setProductId(rs.getInt("ProductID"));
                    d.setProductName(rs.getString("ProductName"));
                    d.setQuantity(rs.getInt("Quantity"));
                    d.setUnitPrice(rs.getBigDecimal("UnitPrice"));
                    list.add(d);
                }
            }
        }
        return list;
    }

    // Khách tự hủy đơn của chính mình, chỉ khi đơn còn PENDING. Hoàn lại tồn kho khi hủy.
    // Trả về false nếu không tìm thấy đơn, đơn không thuộc về customerId này, hoặc đơn không còn ở trạng thái PENDING.
    public boolean cancelOwnOrder(int orderId, int customerId) throws Exception {
        try (Connection con = UserServices.getConnection()) {
            con.setAutoCommit(false);
            try {
                String status = null;
                int ownerId = -1;
                try (PreparedStatement stm = con.prepareStatement(
                        "SELECT OrderStatus, CustomerID FROM ORDERS WHERE OrderID = ?")) {
                    stm.setInt(1, orderId);
                    try (ResultSet rs = stm.executeQuery()) {
                        if (rs.next()) {
                            status = rs.getString(1);
                            ownerId = rs.getInt(2);
                        }
                    }
                }

                if (ownerId != customerId || !"PENDING".equals(status)) {
                    con.rollback();
                    return false;
                }

                // Hoàn lại tồn kho cho từng sản phẩm trong đơn (cú pháp UPDATE...FROM đặc thù SQL Server).
                try (PreparedStatement stm = con.prepareStatement(
                        "UPDATE p SET p.Quantity = p.Quantity + od.Quantity " +
                                "FROM PRODUCT p JOIN ORDER_DETAIL od ON p.ProductID = od.ProductID " +
                                "WHERE od.OrderID = ?")) {
                    stm.setInt(1, orderId);
                    stm.executeUpdate();
                }

                try (PreparedStatement stm = con.prepareStatement(
                        "UPDATE ORDERS SET OrderStatus = 'CANCELLED' WHERE OrderID = ?")) {
                    stm.setInt(1, orderId);
                    stm.executeUpdate();
                }

                con.commit();
                return true;
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    // Danh sách đơn hàng cho Admin/Nhân viên - xem TẤT CẢ đơn, kèm tên khách hàng.
    // statusFilter = null hoặc rỗng -> lấy tất cả trạng thái.
    public List<Orders> getAllOrders(String statusFilter) throws Exception {
        List<Orders> list = new ArrayList<>();
        String sql = "SELECT o.*, a.FullName AS CustomerName FROM ORDERS o " +
                "JOIN ACCOUNT a ON o.CustomerID = a.AccountID";
        boolean hasFilter = statusFilter != null && !statusFilter.isBlank();
        if (hasFilter) {
            sql += " WHERE o.OrderStatus = ?";
        }
        sql += " ORDER BY o.OrderDate DESC";

        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            if (hasFilter) {
                stm.setString(1, statusFilter);
            }
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    Orders o = mapOrder(rs);
                    o.setCustomerName(rs.getString("CustomerName"));
                    list.add(o);
                }
            }
        }
        return list;
    }

    // Cập nhật trạng thái đơn hàng - dùng cho Admin/Nhân viên.
    // Quy tắc luồng trạng thái GIẢ ĐỊNH: PENDING -> CONFIRMED -> SHIPPING -> COMPLETED, hoặc CANCELLED.
    // - Nhân viên (RoleID=2): đổi được CONFIRMED/SHIPPING/COMPLETED, KHÔNG được CANCELLED.
    // - Admin (RoleID=1): đổi được mọi trạng thái, kể cả CANCELLED — nhưng chỉ hủy được khi đơn
    //   còn ở PENDING/CONFIRMED (chưa giao), và tồn kho sẽ được hoàn lại.
    // - Đơn đã COMPLETED hoặc đã CANCELLED thì khóa, không đổi được nữa.
    // Trả về false nếu không đủ quyền, đơn không tồn tại, hoặc chuyển trạng thái không hợp lệ.
    public boolean updateOrderStatus(int orderId, String newStatus, int actingRoleID) throws Exception {
        boolean isAdmin = actingRoleID == 1;
        boolean isEmployee = actingRoleID == 2;
        if (!isAdmin && !isEmployee) {
            return false;
        }
        if (!isAdmin && "CANCELLED".equals(newStatus)) {
            return false; // Nhân viên không được hủy đơn
        }

        try (Connection con = UserServices.getConnection()) {
            con.setAutoCommit(false);
            try {
                String currentStatus = null;
                try (PreparedStatement stm = con.prepareStatement("SELECT OrderStatus FROM ORDERS WHERE OrderID = ?")) {
                    stm.setInt(1, orderId);
                    try (ResultSet rs = stm.executeQuery()) {
                        if (rs.next()) currentStatus = rs.getString(1);
                    }
                }

                if (currentStatus == null || "COMPLETED".equals(currentStatus) || "CANCELLED".equals(currentStatus)) {
                    con.rollback();
                    return false;
                }

                if ("CANCELLED".equals(newStatus)) {
                    if (!"PENDING".equals(currentStatus) && !"CONFIRMED".equals(currentStatus)) {
                        con.rollback();
                        return false; // đã giao rồi thì không hủy được nữa
                    }
                    try (PreparedStatement stm = con.prepareStatement(
                            "UPDATE p SET p.Quantity = p.Quantity + od.Quantity " +
                                    "FROM PRODUCT p JOIN ORDER_DETAIL od ON p.ProductID = od.ProductID WHERE od.OrderID = ?")) {
                        stm.setInt(1, orderId);
                        stm.executeUpdate();
                    }
                }

                try (PreparedStatement stm = con.prepareStatement("UPDATE ORDERS SET OrderStatus = ? WHERE OrderID = ?")) {
                    stm.setString(1, newStatus);
                    stm.setInt(2, orderId);
                    stm.executeUpdate();
                }

                // Đơn hoàn tất -> coi như đã thu tiền (kể cả COD), đánh dấu thanh toán PAID.
                if ("COMPLETED".equals(newStatus)) {
                    try (PreparedStatement stm = con.prepareStatement("UPDATE PAYMENT SET Status = 'PAID' WHERE OrderID = ?")) {
                        stm.setInt(1, orderId);
                        stm.executeUpdate();
                    }
                }

                con.commit();
                return true;
            } catch (Exception e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    private Orders mapOrder(ResultSet rs) throws SQLException {
        Orders o = new Orders();
        o.setOrderId(rs.getInt("OrderID"));
        o.setCustomerId(rs.getInt("CustomerID"));
        int couponId = rs.getInt("CouponID");
        o.setCouponId(rs.wasNull() ? null : couponId);
        Timestamp ts = rs.getTimestamp("OrderDate");
        o.setOrderDate(ts != null ? ts.toLocalDateTime() : null);
        o.setShippingAddress(rs.getString("ShippingAddress"));
        o.setTotalAmount(rs.getBigDecimal("TotalAmount"));
        o.setOrderStatus(rs.getString("OrderStatus"));
        return o;
    }

    // Dòng hàng trong giỏ, dùng nội bộ lúc đặt hàng (không phải Models.OrderDetail vì cần thêm tồn kho hiện có để kiểm tra).
    private static class CartLine {
        int productId;
        int quantity;
        BigDecimal unitPrice;
        int stockAvailable;
    }
}
