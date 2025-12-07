package fanyanzhi.domain;

import java.io.Serializable;

public class BookTag implements Serializable {
    private Integer id;        //主键ID
    private Integer bookId;    //图书ID
    private Integer tagId;     //标签ID

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getBookId() {
        return bookId;
    }

    public void setBookId(Integer bookId) {
        this.bookId = bookId;
    }

    public Integer getTagId() {
        return tagId;
    }

    public void setTagId(Integer tagId) {
        this.tagId = tagId;
    }
}