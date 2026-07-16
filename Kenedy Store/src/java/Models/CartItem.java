package Models;

import java.math.BigDecimal;

public class CartItem {

    private int cartID;
    private int productID;
    private String productName;
    private BigDecimal price;
    private int quantity;
    private int stock;
    private String imageURL;

    public CartItem() {
    }

    public CartItem(int cartID, int productID, String productName,
                     BigDecimal price, int quantity, int stock, String imageURL) {
        this.cartID = cartID;
        this.productID = productID;
        this.productName = productName;
        this.price = price;
        this.quantity = quantity;
        this.stock = stock;
        this.imageURL = imageURL;
    }

    public int getCartID() {
        return cartID;
    }

    public void setCartID(int cartID) {
        this.cartID = cartID;
    }

    public int getProductID() {
        return productID;
    }

    public void setProductID(int productID) {
        this.productID = productID;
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

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public String getImageURL() {
        return imageURL;
    }

    public void setImageURL(String imageURL) {
        this.imageURL = imageURL;
    }

    // BigDecimal thay vì double: tránh sai số dấu phẩy động khi nhân tiền,
    // JSP dùng ${item.total} như bình thường, không cần tự tính.
    public BigDecimal getTotal() {
        return price.multiply(BigDecimal.valueOf(quantity));
    }
}
