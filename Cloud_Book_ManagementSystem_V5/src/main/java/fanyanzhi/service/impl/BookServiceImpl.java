package fanyanzhi.service.impl;
import com.github.pagehelper.Page;
import com.github.pagehelper.PageHelper;
import fanyanzhi.mapper.BookMapper;
import fanyanzhi.mapper.BookTagMapper;
import fanyanzhi.mapper.RecordMapper;
import fanyanzhi.mapper.TagMapper;
import fanyanzhi.service.BookService;
import fanyanzhi.entity.PageResult;
import fanyanzhi.service.RecordService;
import fanyanzhi.service.StatisticsService;
import fanyanzhi.dto.TagBorrowStat;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import fanyanzhi.domain.Book;
import fanyanzhi.domain.Record;
import fanyanzhi.domain.Tag;
import fanyanzhi.domain.User;

@Service
@Transactional
public class BookServiceImpl implements BookService {
    @Autowired
    private BookMapper bookMapper;
    @Autowired
    private RecordService recordService;
    @Autowired
    private TagMapper tagMapper;
    @Autowired
    private BookTagMapper bookTagMapper;
    @Autowired
    private StatisticsService statisticsService;

    @Override
    public PageResult selectNewBooks(Integer pageNum, Integer pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        Page<Book> page = bookMapper.selectNewBooks();
        return new PageResult(page.getTotal(), page.getResult());
    }

    public Book findById(String id) {
        Book book = bookMapper.findById(id);
        if (book != null) {
            List<Integer> tagIds = bookTagMapper.findTagIdsByBookId(id);
            book.setTags(tagIds);
        }
        return book;
    }

    @Override
    public Integer borrowBook(Book book) {
        Book b = this.findById(book.getId().toString());
        DateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
        book.setBorrowTime(dateFormat.format(new Date()));
        book.setStatus("1");
        book.setPrice(b.getPrice());
        book.setUploadTime(b.getUploadTime());
        return bookMapper.editBook(book);
    }

    @Override
    public PageResult search(Book book, int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        Page<Book> page = bookMapper.searchBooks(book);
        return new PageResult(page.getTotal(), page.getResult());
    }

    @Override
    public Integer addBook(Book book) {
        DateFormat dataFormat = new SimpleDateFormat("yyyy-MM-dd");
        book.setUploadTime(dataFormat.format(new Date()));
        return bookMapper.addBook(book);
    }

    @Override
    public Integer editBook(Book book) {
        return bookMapper.editBook(book);
    }

    @Override
    public PageResult selectBorrowed(Book book, User user, int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        book.setBorrower(user.getUsername());
        Page<Book> page = null;
        if (user.getRole().equals("ADMIN")){
            page = bookMapper.selectBorrowed(book);
        }else{
            page = bookMapper.selectMyBorrowed(book);
        }
        return new PageResult(page.getTotal(), page.getResult());
    }

    @Override
    public Boolean returnBook(String id, User user) {
        Book book = bookMapper.findById(id);
        boolean equals = book.getBorrower().equals(user.getUsername());
        Integer num = 0;
        if (equals){
            book.setStatus("2");
            num = bookMapper.editBook(book);
        }
        return num>0;
    }

    @Override
    public boolean returnConfirm(String id) {
        Book book = bookMapper.findById(id);
        if(!book.getStatus().equals("2")){
            return false;
        }

        String borrowerName = book.getBorrower();
        String borrowTime = book.getBorrowTime();
        String bookName = book.getName();
        String bookIsbn = book.getIsbn();

        if(!book.getStatus().equals("3")){
            book.setStatus("0");
        }
        book.setBorrower("");
        book.setBorrowTime("");
        book.setReturnTime("");

        Integer num = bookMapper.editBook(book);
        if(num>0){
            Record record = new Record();
            record.setBookname(bookName);
            record.setBookisbn(bookIsbn);
            record.setBorrower(borrowerName);
            record.setBorrowTime(borrowTime);
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
            record.setRemandTime(dateFormat.format(new Date()));
            recordService.addRecord(record);
        }

        return num>0;
    }

    @Override
    public List<Tag> getAllTags() {
        return tagMapper.findAll();
    }

    @Override
    public PageResult searchByTag(Integer tagId, int pageNum, int pageSize) {
        PageHelper.startPage(pageNum, pageSize);
        Page<Book> page = bookMapper.searchByTag(tagId);
        return new PageResult(page.getTotal(), page.getResult());
    }

    @Override
    public Integer addBookTag(String bookId, Integer tagId) {
        List<Integer> existingTagIds = bookTagMapper.findTagIdsByBookId(bookId);
        if (!existingTagIds.contains(tagId)) {
            return bookTagMapper.addBookTag(bookId, tagId);
        }
        return 0;
    }

    @Override
    public Integer removeBookTag(String bookId, Integer tagId) {
        if (tagId == null) {
            return bookTagMapper.deleteByBookId(bookId);
        }
        return bookTagMapper.deleteByBookIdAndTagId(bookId, tagId);
    }

    @Override
    public List<Integer> getBookTags(String bookId) {
        return bookTagMapper.findTagIdsByBookId(bookId);
    }

    @Override
    public Long countAllBooks() {
        Long total = bookMapper.countAllBooks();
        return total == null ? 0L : total;
    }

    @Override
    public Long countBooksByStatus(String status) {
        Long total = bookMapper.countByStatus(status);
        return total == null ? 0L : total;
    }
    
    @Override
    public List<TagBorrowStat> getHotTags(Integer limit) {
        // 获取所有标签借阅统计
        List<TagBorrowStat> allStats = statisticsService.getTagBorrowStats();
        
        // 如果没有指定limit或limit大于实际数量，返回所有统计
        if (limit == null || limit >= allStats.size()) {
            return allStats;
        }
        
        // 否则返回前limit个标签
        return allStats.subList(0, limit);
    }
}