package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 图书状态分布统计数据传输对象
 */
public class BookStatusStat implements Serializable {
    private String bookStatus;    // 图书状态码
    private String statusName;    // 状态名称
    private Integer bookCount;    // 该状态图书数量
    private Double percentage;    // 占比百分比

    public BookStatusStat() {}

    public BookStatusStat(String bookStatus, String statusName, Integer bookCount) {
        this.bookStatus = bookStatus;
        this.statusName = statusName;
        this.bookCount = bookCount;
    }

    public String getBookStatus() {
        return bookStatus;
    }

    public void setBookStatus(String bookStatus) {
        this.bookStatus = bookStatus;
    }

    public String getStatusName() {
        return statusName;
    }

    public void setStatusName(String statusName) {
        this.statusName = statusName;
    }

    public Integer getBookCount() {
        return bookCount;
    }

    public void setBookCount(Integer bookCount) {
        this.bookCount = bookCount;
    }

    public Double getPercentage() {
        return percentage;
    }

    public void setPercentage(Double percentage) {
        this.percentage = percentage;
    }
}
