package fanyanzhi.controller;

import fanyanzhi.domain.User;
import fanyanzhi.dto.*;
import fanyanzhi.entity.Result;
import fanyanzhi.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * 数据分析统计控制器
 */
@Controller
@RequestMapping("/statistics")
public class StatisticsController {

    @Autowired
    private StatisticsService statisticsService;

    /**
     * 进入数据分析页面
     */
    @RequestMapping("/index")
    public ModelAndView index(HttpSession session) {
        ModelAndView modelAndView = new ModelAndView();
        User user = (User) session.getAttribute("USER_SESSION");

        modelAndView.setViewName("statistics");
        modelAndView.addObject("userRole", user != null ? user.getRole() : "USER");
        modelAndView.addObject("userName", user != null ? user.getUsername() : "");

        return modelAndView;
    }

    /**
     * 获取概览统计数据
     */
    @RequestMapping("/overview")
    @ResponseBody
    public Result getOverview() {
        try {
            Map<String, Object> overview = statisticsService.getOverviewStats();
            return new Result(true, "获取成功", overview);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取概览数据失败: " + e.getMessage());
        }
    }

    /**
     * 获取每日借阅统计
     */
    @RequestMapping("/dailyBorrow")
    @ResponseBody
    public Result getDailyBorrowStats(
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {
        try {
            // 默认查询最近30天
            if (startDate == null || startDate.isEmpty()) {
                Calendar cal = Calendar.getInstance();
                cal.add(Calendar.DAY_OF_MONTH, -30);
                startDate = new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime());
            }
            if (endDate == null || endDate.isEmpty()) {
                endDate = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
            }

            List<DailyBorrowStat> stats = statisticsService.getDailyBorrowStats(startDate, endDate);
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取每日借阅统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取图书状态分布
     */
    @RequestMapping("/bookStatus")
    @ResponseBody
    public Result getBookStatusStats() {
        try {
            List<BookStatusStat> stats = statisticsService.getBookStatusStats();
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取图书状态分布失败: " + e.getMessage());
        }
    }

    /**
     * 获取标签类型借阅统计
     */
    @RequestMapping("/tagBorrow")
    @ResponseBody
    public Result getTagBorrowStats() {
        try {
            List<TagBorrowStat> stats = statisticsService.getTagBorrowStats();
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取标签借阅统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取用户借阅频次统计（管理员查看所有，普通用户只能查看自己）
     */
    @RequestMapping("/userBorrow")
    @ResponseBody
    public Result getUserBorrowStats(HttpSession session) {
        try {
            User user = (User) session.getAttribute("USER_SESSION");
            if (user == null) {
                return new Result(false, "请先登录");
            }

            if ("ADMIN".equals(user.getRole())) {
                // 管理员可以查看所有用户的借阅统计
                List<UserBorrowStat> stats = statisticsService.getUserBorrowStats();
                return new Result(true, "获取成功", stats);
            } else {
                // 普通用户只能查看自己的借阅统计
                UserBorrowStat stat = statisticsService.getUserBorrowStatByName(user.getUsername());
                List<UserBorrowStat> stats = new ArrayList<>();
                if (stat != null) {
                    stats.add(stat);
                }
                return new Result(true, "获取成功", stats);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取用户借阅统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取出版社借阅统计（仅管理员）
     */
    @RequestMapping("/pressBorrow")
    @ResponseBody
    public Result getPressBorrowStats(HttpSession session) {
        try {
            User user = (User) session.getAttribute("USER_SESSION");
            if (user == null || !"ADMIN".equals(user.getRole())) {
                return new Result(false, "无权限访问此数据");
            }

            List<PressBorrowStat> stats = statisticsService.getPressBorrowStats();
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取出版社借阅统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取逾期图书统计（仅管理员）
     */
    @RequestMapping("/overdueBooks")
    @ResponseBody
    public Result getOverdueBooks(
            @RequestParam(required = false, defaultValue = "current") String type,
            HttpSession session) {
        try {
            User user = (User) session.getAttribute("USER_SESSION");
            if (user == null || !"ADMIN".equals(user.getRole())) {
                return new Result(false, "无权限访问此数据");
            }

            List<OverdueBookStat> stats;
            if ("history".equals(type)) {
                stats = statisticsService.getHistoryOverdueRecords();
            } else {
                stats = statisticsService.getCurrentOverdueBooks();
            }
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取逾期图书统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取借阅高峰期统计（仅管理员）
     */
    @RequestMapping("/borrowPeak")
    @ResponseBody
    public Result getBorrowPeakStats(
            @RequestParam(required = false, defaultValue = "weekday") String type,
            HttpSession session) {
        try {
            User user = (User) session.getAttribute("USER_SESSION");
            if (user == null || !"ADMIN".equals(user.getRole())) {
                return new Result(false, "无权限访问此数据");
            }

            List<Map<String, Object>> stats;
            if ("hour".equals(type)) {
                stats = statisticsService.getBorrowPeakHours();
            } else {
                stats = statisticsService.getBorrowPeakWeekdays();
            }
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取借阅高峰统计失败: " + e.getMessage());
        }
    }

    /**
     * 获取月度借阅统计（仅管理员）
     */
    @RequestMapping("/monthlyBorrow")
    @ResponseBody
    public Result getMonthlyBorrowStats(
            @RequestParam(required = false) String year,
            HttpSession session) {
        try {
            User user = (User) session.getAttribute("USER_SESSION");
            if (user == null || !"ADMIN".equals(user.getRole())) {
                return new Result(false, "无权限访问此数据");
            }

            if (year == null || year.isEmpty()) {
                year = String.valueOf(Calendar.getInstance().get(Calendar.YEAR));
            }

            List<Map<String, Object>> stats = statisticsService.getMonthlyBorrowStats(year);
            return new Result(true, "获取成功", stats);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取月度借阅统计失败: " + e.getMessage());
        }
    }

    /**
     * 导出CSV数据
     */
    @RequestMapping("/exportCsv")
    public void exportCsv(
            @RequestParam String type,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            HttpSession session,
            HttpServletResponse response) throws IOException {

        User user = (User) session.getAttribute("USER_SESSION");
        if (user == null) {
            response.sendError(403, "请先登录");
            return;
        }

        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment;filename=statistics_" + type + ".csv");

        // 添加BOM以支持Excel正确识别UTF-8
        PrintWriter writer = response.getWriter();
        writer.write('\ufeff');

        try {
            switch (type) {
                case "dailyBorrow":
                    exportDailyBorrowCsv(writer, startDate, endDate);
                    break;
                case "bookStatus":
                    exportBookStatusCsv(writer);
                    break;
                case "tagBorrow":
                    exportTagBorrowCsv(writer);
                    break;
                case "userBorrow":
                    exportUserBorrowCsv(writer, user);
                    break;
                case "pressBorrow":
                    if (!"ADMIN".equals(user.getRole())) {
                        writer.println("无权限导出此数据");
                        return;
                    }
                    exportPressBorrowCsv(writer);
                    break;
                case "overdueBooks":
                    if (!"ADMIN".equals(user.getRole())) {
                        writer.println("无权限导出此数据");
                        return;
                    }
                    exportOverdueBooksCsv(writer);
                    break;
                default:
                    writer.println("未知的导出类型");
            }
        } catch (Exception e) {
            e.printStackTrace();
            writer.println("导出失败: " + e.getMessage());
        }

        writer.flush();
    }

    private void exportDailyBorrowCsv(PrintWriter writer, String startDate, String endDate) {
        writer.println("日期,借阅次数");
        List<DailyBorrowStat> stats = statisticsService.getDailyBorrowStats(startDate, endDate);
        for (DailyBorrowStat stat : stats) {
            writer.println(stat.getStatDate() + "," + stat.getBorrowCount());
        }
    }

    private void exportBookStatusCsv(PrintWriter writer) {
        writer.println("状态码,状态名称,图书数量,占比(%)");
        List<BookStatusStat> stats = statisticsService.getBookStatusStats();
        for (BookStatusStat stat : stats) {
            writer.println(stat.getBookStatus() + "," + stat.getStatusName() + "," +
                          stat.getBookCount() + "," + stat.getPercentage());
        }
    }

    private void exportTagBorrowCsv(PrintWriter writer) {
        writer.println("标签类型,标签名称,图书数量,借阅次数");
        List<TagBorrowStat> stats = statisticsService.getTagBorrowStats();
        for (TagBorrowStat stat : stats) {
            writer.println(stat.getTagType() + "," + stat.getTagTypeName() + "," +
                          stat.getBookCount() + "," + stat.getBorrowCount());
        }
    }

    private void exportUserBorrowCsv(PrintWriter writer, User user) {
        writer.println("用户ID,用户名,累计借阅次数,平均借阅时长(天),逾期次数,当前借阅数");
        List<UserBorrowStat> stats;
        if ("ADMIN".equals(user.getRole())) {
            stats = statisticsService.getUserBorrowStats();
        } else {
            UserBorrowStat stat = statisticsService.getUserBorrowStatByName(user.getUsername());
            stats = stat != null ? Arrays.asList(stat) : new ArrayList<>();
        }
        for (UserBorrowStat stat : stats) {
            writer.println(stat.getUserId() + "," + stat.getUserName() + "," +
                          stat.getBorrowTotal() + "," + stat.getBorrowAvgDays() + "," +
                          stat.getOverdueCount() + "," + stat.getCurrentBorrowed());
        }
    }

    private void exportPressBorrowCsv(PrintWriter writer) {
        writer.println("出版社,图书数量,借阅次数,借阅效率");
        List<PressBorrowStat> stats = statisticsService.getPressBorrowStats();
        for (PressBorrowStat stat : stats) {
            writer.println(stat.getPressName() + "," + stat.getBookCount() + "," +
                          stat.getBorrowCount() + "," + stat.getBorrowRate());
        }
    }

    private void exportOverdueBooksCsv(PrintWriter writer) {
        writer.println("图书ID,图书名称,ISBN,借阅人,借阅时间,预计归还时间,逾期天数,状态");
        List<OverdueBookStat> stats = statisticsService.getCurrentOverdueBooks();
        for (OverdueBookStat stat : stats) {
            writer.println(stat.getBookId() + "," + stat.getBookName() + "," +
                          stat.getBookIsbn() + "," + stat.getBorrower() + "," +
                          stat.getBorrowTime() + "," + stat.getExpectedReturnTime() + "," +
                          stat.getOverdueDays() + "," + stat.getStatus());
        }
    }
}
