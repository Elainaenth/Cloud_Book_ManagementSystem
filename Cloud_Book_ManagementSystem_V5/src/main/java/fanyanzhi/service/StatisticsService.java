package fanyanzhi.service;

import fanyanzhi.dto.*;

import java.util.List;
import java.util.Map;

/**
 * 统计服务接口
 */
public interface StatisticsService {

    /**
     * 获取每日借阅统计
     */
    List<DailyBorrowStat> getDailyBorrowStats(String startDate, String endDate);

    /**
     * 获取图书状态分布统计
     */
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
    UserBorrowStat getUserBorrowStatByName(String userName);

    /**
     * 获取出版社借阅统计
     */
    List<PressBorrowStat> getPressBorrowStats();

    /**
     * 获取当前逾期图书列表
     */
    List<OverdueBookStat> getCurrentOverdueBooks();

    /**
     * 获取历史逾期归还记录
     */
    List<OverdueBookStat> getHistoryOverdueRecords();

    /**
     * 获取借阅高峰时段统计
     */
    List<Map<String, Object>> getBorrowPeakHours();

    /**
     * 获取借阅高峰星期统计
     */
    List<Map<String, Object>> getBorrowPeakWeekdays();

    /**
     * 获取月度借阅统计
     */
    List<Map<String, Object>> getMonthlyBorrowStats(String year);

    /**
     * 获取概览统计数据
     */
    Map<String, Object> getOverviewStats();
}
