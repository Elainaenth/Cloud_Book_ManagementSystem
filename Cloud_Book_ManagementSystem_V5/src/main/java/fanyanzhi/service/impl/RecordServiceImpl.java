package fanyanzhi.service.impl;

import com.github.pagehelper.Page;
import com.github.pagehelper.PageHelper;
import fanyanzhi.domain.Record;
import fanyanzhi.domain.User;
import fanyanzhi.entity.PageResult;
import fanyanzhi.service.RecordService;
import fanyanzhi.mapper.RecordMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class RecordServiceImpl implements RecordService {
    @Autowired
    private RecordMapper recordMapper;
    @Override
    public boolean addRecord(Record record) {
        return recordMapper.addRecord(record) > 0;
    }

    @Override
    public PageResult searchRecords(Record record, User user, Integer pageNum, Integer pageSize) {
       //开启分页
      PageHelper.startPage(pageNum,pageSize);

      //如果不是管理员，借阅人得设置为当前用户
      if(!user.getRole().equals("ADMIN")){
        record.setBorrower(user.getUsername());
      }
        Page<Record> records = recordMapper.searchRecords(record);
      return new PageResult(records.getTotal(),records.getResult());
    }
}
