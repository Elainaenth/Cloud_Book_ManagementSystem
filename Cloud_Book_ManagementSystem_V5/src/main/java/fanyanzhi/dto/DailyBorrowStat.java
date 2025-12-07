package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 每日借阅统计数据传输对象
 */
public class DailyBorrowStat implements Serializable {
    private String statDate;      // 统计日期 (YYYY-MM-DD)
    private Integer borrowCount;  // 借阅次数
    private String dayOfWeek;     // 星期几

    public DailyBorrowStat() {}

    public DailyBorrowStat(String statDate, Integer borrowCount) {
        this.statDate = statDate;
        this.borrowCount = borrowCount;
    }

    public String getStatDate() {
        return statDate;
    }

    public void setStatDate(String statDate) {
        this.statDate = statDate;
    }

    public Integer getBorrowCount() {
        return borrowCount;
    }

    public void setBorrowCount(Integer borrowCount) {
        this.borrowCount = borrowCount;
    }

    public String getDayOfWeek() {
        return dayOfWeek;
    }

    public void setDayOfWeek(String dayOfWeek) {
        this.dayOfWeek = dayOfWeek;
    }
}
