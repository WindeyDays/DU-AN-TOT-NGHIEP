package Models;

import java.math.BigDecimal;
import java.math.RoundingMode;

public class FlashSaleItem {
    private int itemID;
    private int flashSaleID;
    private int productID;
    private BigDecimal discountPercent;
    private int displayOrder;

    // Các trường JOIN thêm từ PRODUCT — chỉ để hiển thị, không map cột riêng nào trong FLASH_SALE_ITEM
    private String productName;
    private BigDecimal price; // giá gốc của sản phẩm
    private String imageURL;

    public FlashSaleItem() {
    }

    public int getItemID() {
        return itemID;
    }

    public void setItemID(int itemID) {
        this.itemID = itemID;
    }

    public int getFlashSaleID() {
        return flashSaleID;
    }

    public void setFlashSaleID(int flashSaleID) {
        this.flashSaleID = flashSaleID;
    }

    public int getProductID() {
        return productID;
    }

    public void setProductID(int productID) {
        this.productID = productID;
    }

    public BigDecimal getDiscountPercent() {
        return discountPercent;
    }

    public void setDiscountPercent(BigDecimal discountPercent) {
        this.discountPercent = discountPercent;
    }

    public int getDisplayOrder() {
        return displayOrder;
    }

    public void setDisplayOrder(int displayOrder) {
        this.displayOrder = displayOrder;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getImageURL() {
        return imageURL;
    }

    public void setImageURL(String imageURL) {
        this.imageURL = imageURL;
    }

    // Tự tính giá sau khi giảm = Giá gốc - (Giá gốc * %giảm / 100), làm tròn về đơn vị đồng.
    // Đây chính là phần "tự tính toán ra giá sau khi giảm" mà admin yêu cầu.
    public BigDecimal getDiscountedPrice() {
        if (price == null || discountPercent == null) return price;
        BigDecimal discountAmount = price.multiply(discountPercent).divide(BigDecimal.valueOf(100));
        return price.subtract(discountAmount).setScale(0, RoundingMode.HALF_UP);
    }
}
