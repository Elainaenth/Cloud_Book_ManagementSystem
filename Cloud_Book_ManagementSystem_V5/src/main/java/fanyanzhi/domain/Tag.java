package fanyanzhi.domain;

import java.io.Serializable;

public class Tag implements Serializable {
    private Integer id;        //标签ID
    private String name;       //标签名称
    private String type;       //标签类型（学科类型/文献类型）
    private String createTime; //创建时间

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }
}