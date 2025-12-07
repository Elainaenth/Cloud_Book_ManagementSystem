package fanyanzhi.mapper;

import fanyanzhi.domain.BookTag;
import org.apache.ibatis.annotations.*;

import java.util.List;

public interface BookTagMapper {
    // 添加图书标签关联
    @Insert("INSERT INTO book_tag(book_id, tag_id) VALUES (#{bookId}, #{tagId})")
    Integer addBookTag(@Param("bookId") String bookId, @Param("tagId") Integer tagId);
    
    // 根据图书ID查询标签ID列表
    @Select("SELECT tag_id FROM book_tag WHERE book_id = #{bookId}")
    List<Integer> findTagIdsByBookId(String bookId);
    
    // 根据标签ID查询图书ID列表
    @Select("SELECT book_id FROM book_tag WHERE tag_id = #{tagId}")
    List<String> findBookIdsByTagId(Integer tagId);
    
    // 删除图书的所有标签关联
    @Delete("DELETE FROM book_tag WHERE book_id = #{bookId}")
    Integer deleteByBookId(String bookId);
    
    // 删除指定的图书标签关联
    @Delete("DELETE FROM book_tag WHERE book_id = #{bookId} AND tag_id = #{tagId}")
    Integer deleteByBookIdAndTagId(@Param("bookId") String bookId, @Param("tagId") Integer tagId);
    
    // 批量添加图书标签关联
    @Insert("<script>" +
            "INSERT INTO book_tag(book_id, tag_id) VALUES " +
            "<foreach collection=\"bookTags\" item=\"item\" separator=\",\">" +
            "(#{item.bookId}, #{item.tagId})" +
            "</foreach>" +
            "</script>")
    Integer batchAddBookTag(@Param("bookTags") List<BookTag> bookTags);
}