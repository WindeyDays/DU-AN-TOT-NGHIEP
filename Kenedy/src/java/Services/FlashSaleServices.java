package Services;

import Models.FlashSale;
import Models.FlashSaleItem;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class FlashSaleServices {

    // Lấy đợt Flash Sale đang ACTIVE (chỉ 1 bản ghi hiển thị trang chủ tại 1 thời điểm).
    // Nếu bảng đang trống (chưa từng chạy migration seed / bị xoá hết), tự tạo 1 bản ghi
    // mặc định để trang Admin luôn có sẵn chỗ để chỉnh, không cần thao tác SQL tay.
    public FlashSale getActiveOrCreateDefault() throws Exception {
        String sql = "SELECT TOP 1 FlashSaleID, Title, Status FROM FLASH_SALE WHERE Status = 'ACTIVE' ORDER BY FlashSaleID ASC";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql);
             ResultSet rs = stm.executeQuery()) {
            if (rs.next()) {
                FlashSale fs = new FlashSale();
                fs.setFlashSaleID(rs.getInt("FlashSaleID"));
                fs.setTitle(rs.getString("Title"));
                fs.setStatus(rs.getString("Status"));
                return fs;
            }
        }

        // Chưa có bản ghi nào ACTIVE -> tạo mặc định
        String insertSql = "INSERT INTO FLASH_SALE (Title, Status) VALUES (?, 'ACTIVE')";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(insertSql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
            stm.setString(1, "Khuyến mãi đang diễn ra!");
            stm.executeUpdate();
            try (ResultSet keys = stm.getGeneratedKeys()) {
                FlashSale fs = new FlashSale();
                if (keys.next()) fs.setFlashSaleID(keys.getInt(1));
                fs.setTitle("Khuyến mãi đang diễn ra!");
                fs.setStatus("ACTIVE");
                return fs;
            }
        }
    }

    // Map ProductID -> % giảm, CHỈ chứa sản phẩm đang nằm trong đợt Flash Sale ACTIVE.
    // Dùng chung ở mọi nơi hiển thị/tính giá (chi tiết sản phẩm, danh sách, giỏ hàng, đặt hàng)
    // để đảm bảo giảm giá được áp dụng nhất quán, không chỉ riêng khối carousel trang chủ.
    public java.util.Map<Integer, BigDecimal> getActiveDiscountMap() throws Exception {
        java.util.Map<Integer, BigDecimal> map = new java.util.HashMap<>();
        FlashSale active = getActiveOrCreateDefault();
        String sql = "SELECT ProductID, DiscountPercent FROM FLASH_SALE_ITEM WHERE FlashSaleID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, active.getFlashSaleID());
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getInt("ProductID"), rs.getBigDecimal("DiscountPercent"));
                }
            }
        }
        return map;
    }

    // Tiện ích tính giá sau giảm dùng chung — công thức khớp với FlashSaleItem.getDiscountedPrice().
    public static BigDecimal applyDiscount(BigDecimal price, BigDecimal discountPercent) {
        if (price == null || discountPercent == null) return price;
        BigDecimal discountAmount = price.multiply(discountPercent).divide(BigDecimal.valueOf(100));
        return price.subtract(discountAmount).setScale(0, java.math.RoundingMode.HALF_UP);
    }

    public void updateTitle(int flashSaleId, String title) throws Exception {
        String sql = "UPDATE FLASH_SALE SET Title = ? WHERE FlashSaleID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setString(1, title);
            stm.setInt(2, flashSaleId);
            stm.executeUpdate();
        }
    }

    // Danh sách sản phẩm trong đợt Flash Sale, JOIN sẵn thông tin PRODUCT để hiển thị + tính giá sau giảm
    public List<FlashSaleItem> getItemsWithProduct(int flashSaleId) throws Exception {
        String sql = "SELECT fi.ItemID, fi.FlashSaleID, fi.ProductID, fi.DiscountPercent, fi.DisplayOrder, "
                + "p.ProductName, p.Price, p.ImageURL "
                + "FROM FLASH_SALE_ITEM fi JOIN PRODUCT p ON fi.ProductID = p.ProductID "
                + "WHERE fi.FlashSaleID = ? ORDER BY fi.DisplayOrder ASC, fi.ItemID ASC";
        List<FlashSaleItem> list = new ArrayList<>();
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, flashSaleId);
            try (ResultSet rs = stm.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    // Danh sách rút gọn cho trang chủ — chỉ lấy khi đang có đợt ACTIVE, giới hạn số lượng hiển thị
    public List<FlashSaleItem> getActiveItemsForHome(int limit) throws Exception {
        FlashSale active = getActiveOrCreateDefault();
        List<FlashSaleItem> all = getItemsWithProduct(active.getFlashSaleID());
        if (all.size() <= limit) return all;
        return all.subList(0, limit);
    }

    // Thêm sản phẩm vào Flash Sale kèm % giảm; nếu sản phẩm đã có sẵn trong đợt này thì
    // cập nhật lại % giảm mới thay vì báo lỗi trùng khoá (UQ_FSITEM_SALE_PRODUCT).
    public void addOrUpdateItem(int flashSaleId, int productId, BigDecimal discountPercent) throws Exception {
        String checkSql = "SELECT ItemID FROM FLASH_SALE_ITEM WHERE FlashSaleID = ? AND ProductID = ?";
        try (Connection con = UserServices.getConnection()) {
            Integer existingItemId = null;
            try (PreparedStatement stm = con.prepareStatement(checkSql)) {
                stm.setInt(1, flashSaleId);
                stm.setInt(2, productId);
                try (ResultSet rs = stm.executeQuery()) {
                    if (rs.next()) existingItemId = rs.getInt(1);
                }
            }

            if (existingItemId != null) {
                try (PreparedStatement stm = con.prepareStatement(
                        "UPDATE FLASH_SALE_ITEM SET DiscountPercent = ? WHERE ItemID = ?")) {
                    stm.setBigDecimal(1, discountPercent);
                    stm.setInt(2, existingItemId);
                    stm.executeUpdate();
                }
                return;
            }

            int nextOrder = 0;
            try (PreparedStatement stm = con.prepareStatement(
                    "SELECT ISNULL(MAX(DisplayOrder), -1) + 1 FROM FLASH_SALE_ITEM WHERE FlashSaleID = ?")) {
                stm.setInt(1, flashSaleId);
                try (ResultSet rs = stm.executeQuery()) {
                    if (rs.next()) nextOrder = rs.getInt(1);
                }
            }

            try (PreparedStatement stm = con.prepareStatement(
                    "INSERT INTO FLASH_SALE_ITEM (FlashSaleID, ProductID, DiscountPercent, DisplayOrder) VALUES (?, ?, ?, ?)")) {
                stm.setInt(1, flashSaleId);
                stm.setInt(2, productId);
                stm.setBigDecimal(3, discountPercent);
                stm.setInt(4, nextOrder);
                stm.executeUpdate();
            }
        }
    }

    public void updateDiscount(int itemId, BigDecimal discountPercent) throws Exception {
        String sql = "UPDATE FLASH_SALE_ITEM SET DiscountPercent = ? WHERE ItemID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setBigDecimal(1, discountPercent);
            stm.setInt(2, itemId);
            stm.executeUpdate();
        }
    }

    public void removeItem(int itemId) throws Exception {
        String sql = "DELETE FROM FLASH_SALE_ITEM WHERE ItemID = ?";
        try (Connection con = UserServices.getConnection();
             PreparedStatement stm = con.prepareStatement(sql)) {
            stm.setInt(1, itemId);
            stm.executeUpdate();
        }
    }

    private FlashSaleItem mapRow(ResultSet rs) throws Exception {
        FlashSaleItem item = new FlashSaleItem();
        item.setItemID(rs.getInt("ItemID"));
        item.setFlashSaleID(rs.getInt("FlashSaleID"));
        item.setProductID(rs.getInt("ProductID"));
        item.setDiscountPercent(rs.getBigDecimal("DiscountPercent"));
        item.setDisplayOrder(rs.getInt("DisplayOrder"));
        item.setProductName(rs.getString("ProductName"));
        item.setPrice(rs.getBigDecimal("Price"));
        item.setImageURL(rs.getString("ImageURL"));
        return item;
    }
}
