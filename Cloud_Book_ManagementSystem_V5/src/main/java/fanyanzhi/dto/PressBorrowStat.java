package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 出版社借阅统计数据传输对象
 */
public class PressBorrowStat implements Serializable {
    private String pressName;     // 出版社名称
    private Integer bookCount;    // 图书数量
    private Integer borrowCount;  // 借阅次数
    private Double borrowRate;    // 借阅效率（借阅次数/图书数量）

    public PressBorrowStat() {}

    public PressBorrowStat(String pressName, Integer bookCount, Integer borrowCount) {
        this.pressName = pressName;
        this.bookCount = bookCount;
        this.borrowCount = borrowCount;
        if (bookCount != null && bookCount > 0) {
            this.borrowRate = (double) borrowCount / bookCount;
        }
    }

    public String getPressName() {
        return pressName;
    }

    public void setPressName(String pressName) {
        this.pressName = pressName;
    }

    public Integer getBookCount() {
        return bookCount;
    }

    public void setBookCount(Integer bookCount) {
        this.bookCount = bookCount;
    }

    public Integer getBorrowCount() {
        return borrowCount;
    }

    public void setBorrowCount(Integer borrowCount) {
        this.borrowCount = borrowCount;
    }

    public Double getBorrowRate() {
        return borrowRate;
    }

    public void setBorrowRate(Double borrowRate) {
        this.borrowRate = borrowRate;
    }
}
