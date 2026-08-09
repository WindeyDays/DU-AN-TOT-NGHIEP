package Models;

public class FlashSale {
    private int flashSaleID;
    private String title;
    private String status;

    public FlashSale() {
    }

    public int getFlashSaleID() {
        return flashSaleID;
    }

    public void setFlashSaleID(int flashSaleID) {
        this.flashSaleID = flashSaleID;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
