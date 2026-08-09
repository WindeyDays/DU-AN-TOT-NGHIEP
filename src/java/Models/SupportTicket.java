package Models;

import java.time.LocalDateTime;

public class SupportTicket {
    int ticketID;
    int customerID;
    Integer employeeID; // nullable - chưa có nhân viên nào nhận xử lý
    String title;
    String content;
    String status;
    LocalDateTime createdDate;

    // Nội dung nhân viên/admin phản hồi lại cho khách + thời điểm phản hồi (nullable - chưa ai trả lời)
    String reply;
    LocalDateTime repliedDate;

    // Không map trực tiếp cột SUPPORT_TICKET, lấy qua JOIN với ACCOUNT để hiển thị cho Admin/Staff
    String customerName;
    String employeeName;

    public SupportTicket() {
    }

    public int getTicketID() {
        return ticketID;
    }

    public void setTicketID(int ticketID) {
        this.ticketID = ticketID;
    }

    public int getCustomerID() {
        return customerID;
    }

    public void setCustomerID(int customerID) {
        this.customerID = customerID;
    }

    public Integer getEmployeeID() {
        return employeeID;
    }

    public void setEmployeeID(Integer employeeID) {
        this.employeeID = employeeID;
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

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCreatedDate() {
        return createdDate;
    }

    public void setCreatedDate(LocalDateTime createdDate) {
        this.createdDate = createdDate;
    }

    public String getReply() {
        return reply;
    }

    public void setReply(String reply) {
        this.reply = reply;
    }

    public LocalDateTime getRepliedDate() {
        return repliedDate;
    }

    public void setRepliedDate(LocalDateTime repliedDate) {
        this.repliedDate = repliedDate;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getEmployeeName() {
        return employeeName;
    }

    public void setEmployeeName(String employeeName) {
        this.employeeName = employeeName;
    }
}
