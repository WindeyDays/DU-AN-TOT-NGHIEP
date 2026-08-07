package Models;

import java.time.LocalDateTime;

public class Review {
    int reviewID;
    int productID;
    int customerID;
    int rating;
    String comment;
    LocalDateTime reviewDate;

    // Không map trực tiếp cột PRODUCT_REVIEW, lấy từ JOIN với ACCOUNT để hiển thị tên người đánh giá
    String customerName;

    // Không map trực tiếp cột PRODUCT_REVIEW, lấy từ JOIN với PRODUCT để hiển thị ở trang duyệt đánh giá (Admin)
    String productName;

    public Review() {
    }

    public int getReviewID() {
        return reviewID;
    }

    public void setReviewID(int reviewID) {
        this.reviewID = reviewID;
    }

    public int getProductID() {
        return productID;
    }

    public void setProductID(int productID) {
        this.productID = productID;
    }

    public int getCustomerID() {
        return customerID;
    }

    public void setCustomerID(int customerID) {
        this.customerID = customerID;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) {
        this.comment = comment;
    }

    public LocalDateTime getReviewDate() {
        return reviewDate;
    }

    public void setReviewDate(LocalDateTime reviewDate) {
        this.reviewDate = reviewDate;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }
}
