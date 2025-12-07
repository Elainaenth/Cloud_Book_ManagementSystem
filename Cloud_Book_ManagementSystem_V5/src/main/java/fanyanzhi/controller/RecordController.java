package fanyanzhi.controller;

import fanyanzhi.domain.Record;
import fanyanzhi.domain.User;
import fanyanzhi.entity.PageResult;
import fanyanzhi.service.RecordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;


@Controller
@RequestMapping("/record")
public class RecordController {

    @Autowired
    private RecordService recordService;
    @RequestMapping("/searchRecords")
    public ModelAndView searchRecords(Record record,
                                      Integer pageNum,
                                      Integer pageSize,
                                      HttpServletRequest request){

        //当前用户
        User user =  (User)request.
                getSession().getAttribute("USER_SESSION");
        //默认值
        if(pageNum==null){
            pageNum=1;
        }
        if(pageSize==null){
            pageSize=9;
        }
        ModelAndView modelAndView = new ModelAndView();

        //调用业务层查询图书借阅记录
        PageResult pageResult = recordService.searchRecords(record, user, pageNum, pageSize);

        //页面
        modelAndView.setViewName("record");

        //数据和搜索框回显
        modelAndView.addObject("search", record);
        //分页数据信息
        modelAndView.addObject("pageResult", pageResult);
        //当前页码数
        modelAndView.addObject("pageNum", pageNum);
        //分页请求再次请求的地址
        modelAndView.addObject("gourl", request.getRequestURI());

        return modelAndView;
    }
}
