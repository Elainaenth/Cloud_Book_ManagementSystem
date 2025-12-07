package fanyanzhi.service.impl;

import fanyanzhi.dto.*;
import fanyanzhi.mapper.StatisticsMapper;
import fanyanzhi.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 统计服务实现类
 */
@Service
public class StatisticsServiceImpl implements StatisticsService {

    @Autowired
    private StatisticsMapper statisticsMapper;

    @Override
    public List<DailyBorrowStat> getDailyBorrowStats(String startDate, String endDate) {
        return statisticsMapper.getDailyBorrowStats(startDate, endDate);
    }

    @Override
    public List<BookStatusStat> getBookStatusStats() {
        List<BookStatusStat> stats = statisticsMapper.getBookStatusStats();
        // 计算总数和百分比
        int total = stats.stream().mapToInt(BookStatusStat::getBookCount).sum();
        if (total > 0) {
            for (BookStatusStat stat : stats) {
                stat.setPercentage(Math.round(stat.getBookCount() * 10000.0 / total) / 100.0);
            }
        }
        return stats;
    }

    @Override
    public List<TagBorrowStat> getTagBorrowStats() {
        return statisticsMapper.getTagBorrowStats();
    }

    @Override
    public List<UserBorrowStat> getUserBorrowStats() {
        return statisticsMapper.getUserBorrowStats();
    }

    @Override
    public UserBorrowStat getUserBorrowStatByName(String userName) {
        return statisticsMapper.getUserBorrowStatByName(userName);
    }

    @Override
    public List<PressBorrowStat> getPressBorrowStats() {
        List<PressBorrowStat> stats = statisticsMapper.getPressBorrowStats();
        // 计算借阅效率
        for (PressBorrowStat stat : stats) {
            if (stat.getBookCount() != null && stat.getBookCount() > 0) {
                stat.setBorrowRate(Math.round(stat.getBorrowCount() * 100.0 / stat.getBookCount()) / 100.0);
            }
        }
        return stats;
    }

    @Override
    public List<OverdueBookStat> getCurrentOverdueBooks() {
        return statisticsMapper.getCurrentOverdueBooks();
    }

    @Override
    public List<OverdueBookStat> getHistoryOverdueRecords() {
        return statisticsMapper.getHistoryOverdueRecords();
    }

    @Override
    public List<Map<String, Object>> getBorrowPeakHours() {
        return statisticsMapper.getBorrowPeakHours();
    }

    @Override
    public List<Map<String, Object>> getBorrowPeakWeekdays() {
        return statisticsMapper.getBorrowPeakWeekdays();
    }

    @Override
    public List<Map<String, Object>> getMonthlyBorrowStats(String year) {
        return statisticsMapper.getMonthlyBorrowStats(year);
    }

    @Override
    public Map<String, Object> getOverviewStats() {
        Map<String, Object> overview = new HashMap<>();
        overview.put("totalBooks", statisticsMapper.getTotalBooks());
        overview.put("totalBorrowCount", statisticsMapper.getTotalBorrowCount());
        overview.put("activeUserCount", statisticsMapper.getActiveUserCount());
        overview.put("currentBorrowedCount", statisticsMapper.getCurrentBorrowedCount());
        return overview;
    }
}
