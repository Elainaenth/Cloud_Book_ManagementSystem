package fanyanzhi.service;

import fanyanzhi.domain.Record;
import fanyanzhi.domain.User;
import fanyanzhi.entity.PageResult;

public interface RecordService {

    public boolean addRecord(Record record);

    /**
     * 分页查询借阅记录
     * @param record 查询条件
     * @param user 当前用户
     * @param pageNum 当前页码
     * @param pageSize 每页显示数量
     * @return 分页结果
     */
    public PageResult searchRecords(Record record, User user,Integer pageNum,Integer pageSize);
}
