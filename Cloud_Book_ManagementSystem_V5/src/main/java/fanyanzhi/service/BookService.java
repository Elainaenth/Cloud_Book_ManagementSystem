

package fanyanzhi.service;

import fanyanzhi.domain.Book;
import fanyanzhi.domain.Tag;
import fanyanzhi.domain.User;
import fanyanzhi.entity.PageResult;

import java.util.List;

public interface BookService {
    PageResult selectNewBooks(Integer var1, Integer var2);

    Book findById(String var1);

    Integer borrowBook(Book var1);

    PageResult search(Book book,int pageNum,int pageSize);

    Integer addBook(Book book);

    Integer editBook(Book book);

    PageResult selectBorrowed(Book book,User user,int pageNum,int pageSize);

    Boolean returnBook(String id,User user);

    boolean returnConfirm(String id);
    
    // 标签相关方法
    List<Tag> getAllTags();
    
    PageResult searchByTag(Integer tagId, int pageNum, int pageSize);
    
    Integer addBookTag(String bookId, Integer tagId);
    
    Integer removeBookTag(String bookId, Integer tagId);
    
    List<Integer> getBookTags(String bookId);

    // 图书统计：总数 & 按状态统计
    Long countAllBooks();

    Long countBooksByStatus(String status);
    
    // 获取热门标签（按借阅次数排序）
    List<fanyanzhi.dto.TagBorrowStat> getHotTags(Integer limit);
}
