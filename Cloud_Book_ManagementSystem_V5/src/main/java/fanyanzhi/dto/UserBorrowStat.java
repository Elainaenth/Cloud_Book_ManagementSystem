package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 用户借阅频次统计数据传输对象
 */
public class UserBorrowStat implements Serializable {
    private Integer userId;           // 用户ID
    private String userName;          // 用户名
    private Integer borrowTotal;      // 累计借阅次数
    private Double borrowAvgDays;     // 平均借阅时长（天）
    private Integer overdueCount;     // 超期归还次数
    private Integer currentBorrowed;  // 当前借阅数量

    public UserBorrowStat() {}

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public Integer getBorrowTotal() {
        return borrowTotal;
    }

    public void setBorrowTotal(Integer borrowTotal) {
        this.borrowTotal = borrowTotal;
    }

    public Double getBorrowAvgDays() {
        return borrowAvgDays;
    }

    public void setBorrowAvgDays(Double borrowAvgDays) {
        this.borrowAvgDays = borrowAvgDays;
    }

    public Integer getOverdueCount() {
        return overdueCount;
    }

    public void setOverdueCount(Integer overdueCount) {
        this.overdueCount = overdueCount;
    }

    public Integer getCurrentBorrowed() {
        return currentBorrowed;
    }

    public void setCurrentBorrowed(Integer currentBorrowed) {
        this.currentBorrowed = currentBorrowed;
    }
}
