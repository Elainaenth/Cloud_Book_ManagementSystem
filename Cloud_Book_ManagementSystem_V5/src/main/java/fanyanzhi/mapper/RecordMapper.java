package fanyanzhi.mapper;

import com.github.pagehelper.Page;
import fanyanzhi.domain.Book;
import fanyanzhi.domain.Record;
import org.apache.ibatis.annotations.Result;
import org.apache.ibatis.annotations.ResultMap;
import org.apache.ibatis.annotations.Results;
import org.apache.ibatis.annotations.Select;

public interface RecordMapper {

    public Integer addRecord(Record record);
    /**
     * 根据借阅人和书名查询借阅记录
     * @param record 查询的借阅记录
     * @return
     */
    @Select(" <script>\n" +
            "        select * from record\n" +
            "        <where>\n" +
            "            <if test=\"bookname != null and bookname.trim()!=''\">\n" +
            "                record_bookname like concat('%', #{bookname}, '%')\n" +
            "            </if>\n" +
            "            <if test=\"borrower != null and borrower.trim()!=''\">\n" +
            "                <if test=\"bookname != null and bookname.trim()!=''\">AND</if>\n" +
            "                record_borrower like concat('%', #{borrower}, '%')\n" +
            "            </if>\n" +
            "        </where>\n" +
            "        </script>")
    @Results(id = "recordMap",value = {
            @Result(id = true, column = "record_id", property = "id"),
            @Result(column = "record_bookname", property = "bookname"),
            @Result(column = "record_bookisbn", property = "bookisbn"),
            @Result(column = "record_borrower", property = "borrower"),
            @Result(column = "record_borrowtime", property = "borrowTime"),
            @Result(column = "record_remandtime", property = "remandTime")
    })
    public Page<Record> searchRecords(Record record);
}
