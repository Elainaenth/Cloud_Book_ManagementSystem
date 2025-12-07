package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 逾期图书统计数据传输对象
 */
public class OverdueBookStat implements Serializable {
    private Integer bookId;           // 图书ID
    private String bookName;          // 图书名称
    private String bookIsbn;          // ISBN
    private String borrower;          // 借阅人
    private String borrowTime;        // 借阅时间
    private String expectedReturnTime;// 预计归还时间
    private String actualReturnTime;  // 实际归还时间（如果已归还）
    private Integer overdueDays;      // 逾期天数
    private String status;            // 状态：未归还/已逾期归还

    public OverdueBookStat() {}

    public Integer getBookId() {
        return bookId;
    }

    public void setBookId(Integer bookId) {
        this.bookId = bookId;
    }

    public String getBookName() {
        return bookName;
    }

    public void setBookName(String bookName) {
        this.bookName = bookName;
    }

    public String getBookIsbn() {
        return bookIsbn;
    }

    public void setBookIsbn(String bookIsbn) {
        this.bookIsbn = bookIsbn;
    }

    public String getBorrower() {
        return borrower;
    }

    public void setBorrower(String borrower) {
        this.borrower = borrower;
    }

    public String getBorrowTime() {
        return borrowTime;
    }

    public void setBorrowTime(String borrowTime) {
        this.borrowTime = borrowTime;
    }

    public String getExpectedReturnTime() {
        return expectedReturnTime;
    }

    public void setExpectedReturnTime(String expectedReturnTime) {
        this.expectedReturnTime = expectedReturnTime;
    }

    public String getActualReturnTime() {
        return actualReturnTime;
    }

    public void setActualReturnTime(String actualReturnTime) {
        this.actualReturnTime = actualReturnTime;
    }

    public Integer getOverdueDays() {
        return overdueDays;
    }

    public void setOverdueDays(Integer overdueDays) {
        this.overdueDays = overdueDays;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
