package Models;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class Orders {
    private int orderId;
    private int customerId;
    private Integer couponId; // nullable
    private LocalDateTime orderDate;
    private String shippingAddress;
    private BigDecimal totalAmount;
    private BigDecimal originalAmount; // Không phải cột của ORDERS, tính từ SUM(ORDER_DETAIL) để hiện giá gốc gạch ngang khi có coupon
    private String orderStatus;
    private String customerName; // chỉ để hiển thị cho Admin/Nhân viên, lấy qua JOIN với ACCOUNT, không phải cột của ORDERS

    // Không phải cột của ORDERS, lấy qua JOIN với PAYMENT (1 đơn có 1 dòng thanh toán tương ứng)
    private String paymentMethod;
    private String paymentStatus;

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getPaymentStatus() {
        return paymentStatus;
    }

    public void setPaymentStatus(String paymentStatus) {
        this.paymentStatus = paymentStatus;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getCustomerId() {
        return customerId;
    }

    public void setCustomerId(int customerId) {
        this.customerId = customerId;
    }

    public Integer getCouponId() {
        return couponId;
    }

    public void setCouponId(Integer couponId) {
        this.couponId = couponId;
    }

    public LocalDateTime getOrderDate() {
        return orderDate;
    }

    public void setOrderDate(LocalDateTime orderDate) {
        this.orderDate = orderDate;
    }

    public String getShippingAddress() {
        return shippingAddress;
    }

    public void setShippingAddress(String shippingAddress) {
        this.shippingAddress = shippingAddress;
    }

    public BigDecimal getTotalAmount() {
        return totalAmount;
    }

    public void setTotalAmount(BigDecimal totalAmount) {
        this.totalAmount = totalAmount;
    }

    public BigDecimal getOriginalAmount() {
        return originalAmount;
    }

    public void setOriginalAmount(BigDecimal originalAmount) {
        this.originalAmount = originalAmount;
    }

    /**
     * true nếu đơn có dùng coupon VÀ giá gốc (trước giảm) khác giá cuối cùng đã lưu -
     * dùng để quyết định có hiện giá gốc gạch ngang bên cạnh giá cuối hay không.
     */
    public boolean isDiscounted() {
        return couponId != null && originalAmount != null
                && originalAmount.compareTo(totalAmount) > 0;
    }

    public String getOrderStatus() {
        return orderStatus;
    }

    public void setOrderStatus(String orderStatus) {
        this.orderStatus = orderStatus;
    }

    /**
     * Trả về hậu tố class CSS tương ứng với trạng thái đơn hàng, dùng để tô màu
     * badge trạng thái trên trang chi tiết đơn hàng (order-detail.jsp), VD:
     * OrderStatus = "PENDING" -> class="order-status status-pending"
     */
    public String getStatusClass() {
        if (orderStatus == null) return "unknown";
        switch (orderStatus) {
            case "PENDING": return "pending";
            case "CONFIRMED": return "confirmed";
            case "SHIPPING": return "shipping";
            case "COMPLETED": return "completed";
            case "CANCELLED": return "cancelled";
            default: return "unknown";
        }
    }

    /**
     * Định dạng lại ngày đặt hàng cho dễ đọc (dd/MM/yyyy HH:mm) thay vì hiển thị
     * thẳng LocalDateTime.toString() (kiểu "2026-08-03T09:15:30").
     */
    public String getOrderDateDisplay() {
        if (orderDate == null) return "";
        return orderDate.format(java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }
}
