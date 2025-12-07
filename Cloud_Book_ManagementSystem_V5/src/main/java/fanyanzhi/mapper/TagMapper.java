package fanyanzhi.mapper;

import com.github.pagehelper.Page;
import fanyanzhi.domain.Tag;
import org.apache.ibatis.annotations.*;

import java.util.List;

public interface TagMapper {
    // 添加标签
    Integer addTag(Tag tag);
    
    // 根据ID查询标签
    @Select("SELECT * FROM tag WHERE tag_id = #{id}")
    @Results(id = "tagMap", value = {
            @Result(id = true, column = "tag_id", property = "id"),
            @Result(column = "tag_name", property = "name"),
            @Result(column = "tag_type", property = "type"),
            @Result(column = "tag_createtime", property = "createTime")
    })
    Tag findById(Integer id);
    
    // 查询所有标签
    @Select("SELECT * FROM tag ORDER BY tag_type, tag_name")
    @ResultMap("tagMap")
    List<Tag> findAll();
    
    // 根据类型查询标签
    @Select("SELECT * FROM tag WHERE tag_type = #{type} ORDER BY tag_name")
    @ResultMap("tagMap")
    List<Tag> findByType(String type);
    
    // 搜索标签
    @Select("<script>" +
            "SELECT * FROM tag " +
            "<where>" +
            "<if test=\"name != null and name.trim()!=''\">" +
            "AND tag_name LIKE CONCAT('%', #{name}, '%')" +
            "</if>" +
            "<if test=\"type != null and type.trim()!=''\">" +
            "AND tag_type = #{type}" +
            "</if>" +
            "</where>" +
            "ORDER BY tag_type, tag_name" +
            "</script>")
    @ResultMap("tagMap")
    Page<Tag> searchTags(Tag tag);
    
    // 修改标签
    Integer updateTag(Tag tag);
    
    // 删除标签
    @Delete("DELETE FROM tag WHERE tag_id = #{id}")
    Integer deleteTag(Integer id);
}