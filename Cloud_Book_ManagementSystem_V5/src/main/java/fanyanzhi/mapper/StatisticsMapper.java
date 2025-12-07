package fanyanzhi.mapper;

import fanyanzhi.dto.*;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 统计数据访问接口
 */
public interface StatisticsMapper {

    /**
     * 获取每日借阅统计（指定日期范围）
     */
    List<DailyBorrowStat> getDailyBorrowStats(@Param("startDate") String startDate,
                                               @Param("endDate") String endDate);

    /**
     * 获取图书状态分布统计
     */
    @Select("SELECT book_status as bookStatus, " +
            "CASE book_status " +
            "  WHEN '0' THEN '可借阅' " +
            "  WHEN '1' THEN '已借阅' " +
            "  WHEN '2' THEN '归还中' " +
            "  WHEN '3' THEN '已下架' " +
            "END as statusName, " +
            "COUNT(*) as bookCount " +
            "FROM book GROUP BY book_status")
    @Results({
            @Result(column = "bookStatus", property = "bookStatus"),
            @Result(column = "statusName", property = "statusName"),
            @Result(column = "bookCount", property = "bookCount")
    })
    List<BookStatusStat> getBookStatusStats();

    /**
     * 获取标签类型借阅统计
     */
    List<TagBorrowStat> getTagBorrowStats();

    /**
     * 获取用户借阅频次统计
     */
    List<UserBorrowStat> getUserBorrowStats();

    /**
     * 获取指定用户的借阅统计
     */
    UserBorrowStat getUserBorrowStatByName(@Param("userName") String userName);

    /**
     * 获取出版社借阅统计
     */
    List<PressBorrowStat> getPressBorrowStats();

    /**
     * 获取逾期图书统计（当前未归还且已逾期的）
     */
    List<OverdueBookStat> getCurrentOverdueBooks();

    /**
     * 获取历史逾期归还记录
     */
    List<OverdueBookStat> getHistoryOverdueRecords();

    /**
     * 获取借阅高峰期统计（按小时）
     */
    @Select("SELECT SUBSTRING(record_borrowtime, 12, 2) as hourStr, COUNT(*) as count " +
            "FROM record " +
            "WHERE record_borrowtime IS NOT NULL AND LENGTH(record_borrowtime) >= 13 " +
            "GROUP BY SUBSTRING(record_borrowtime, 12, 2) " +
            "ORDER BY hourStr")
    List<java.util.Map<String, Object>> getBorrowPeakHours();

    /**
     * 获取借阅高峰期统计（按星期）
     */
    List<java.util.Map<String, Object>> getBorrowPeakWeekdays();

    /**
     * 获取月度借阅统计
     */
    List<java.util.Map<String, Object>> getMonthlyBorrowStats(@Param("year") String year);

    /**
     * 获取图书总数
     */
    @Select("SELECT COUNT(*) FROM book WHERE book_status != '3'")
    Long getTotalBooks();

    /**
     * 获取总借阅次数
     */
    @Select("SELECT COUNT(*) FROM record")
    Long getTotalBorrowCount();

    /**
     * 获取活跃用户数（有借阅记录的用户）
     */
    @Select("SELECT COUNT(DISTINCT record_borrower) FROM record")
    Long getActiveUserCount();

    /**
     * 获取当前借阅中的图书数
     */
    @Select("SELECT COUNT(*) FROM book WHERE book_status = '1'")
    Long getCurrentBorrowedCount();
}
