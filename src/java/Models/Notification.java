package Models;

import java.time.LocalDateTime;

public class Notification {
    private int notificationID;
    private String title;
    private String content;
    private LocalDateTime createdDate;
    private int recipientID;
    private boolean isRead;
    private Integer relatedOrderID; // có thể null nếu thông báo không gắn với đơn hàng nào
    private String type;            // NEW_ORDER, ORDER_STATUS, ORDER_CANCELLED_BY_CUSTOMER, PAYMENT

    public Notification() {
    }

    public Notification(int notificationID, String title, String content, LocalDateTime createdDate,
                         int recipientID, boolean isRead, Integer relatedOrderID, String type) {
        this.notificationID = notificationID;
        this.title = title;
        this.content = content;
        this.createdDate = createdDate;
        this.recipientID = recipientID;
        this.isRead = isRead;
        this.relatedOrderID = relatedOrderID;
        this.type = type;
    }

    public int getNotificationID() {
        return notificationID;
    }

    public void setNotificationID(int notificationID) {
        this.notificationID = notificationID;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public LocalDateTime getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(LocalDateTime createdDate) {
        this.createdDate = createdDate;
    }

    public int getRecipientID() {
        return recipientID;
    }

    public void setRecipientID(int recipientID) {
        this.recipientID = recipientID;
    }

    public boolean isRead() {
        return isRead;
    }

    public void setRead(boolean read) {
        isRead = read;
    }

    public Integer getRelatedOrderID() {
        return relatedOrderID;
    }

    public void setRelatedOrderID(Integer relatedOrderID) {
        this.relatedOrderID = relatedOrderID;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }
}
