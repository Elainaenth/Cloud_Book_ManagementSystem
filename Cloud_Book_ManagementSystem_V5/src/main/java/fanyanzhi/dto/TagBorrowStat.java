package fanyanzhi.dto;

import java.io.Serializable;

/**
 * 标签类型借阅统计数据传输对象
 */
public class TagBorrowStat implements Serializable {
    private String tagType;       // 标签类型
    private String tagTypeName;   // 类型名称
    private Integer bookCount;    // 图书数量
    private Integer borrowCount;  // 借阅次数

    public TagBorrowStat() {}

    public TagBorrowStat(String tagType, String tagTypeName, Integer bookCount, Integer borrowCount) {
        this.tagType = tagType;
        this.tagTypeName = tagTypeName;
        this.bookCount = bookCount;
        this.borrowCount = borrowCount;
    }

    public String getTagType() {
        return tagType;
    }

    public void setTagType(String tagType) {
        this.tagType = tagType;
    }

    public String getTagTypeName() {
        return tagTypeName;
    }

    public void setTagTypeName(String tagTypeName) {
        this.tagTypeName = tagTypeName;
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
}
