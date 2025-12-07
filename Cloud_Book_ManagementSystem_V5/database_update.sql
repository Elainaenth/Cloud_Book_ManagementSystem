create table book
(
    book_id          int auto_increment comment '图书编号'
        primary key,
    book_name        varchar(32)            null comment '图书名称',
    book_isbn        varchar(32)            null comment '图书标准ISBN编号',
    book_press       varchar(32)            null comment '图书出版社',
    book_author      varchar(32)            null comment '图书作者',
    book_pagination  int                    null comment '图书页数',
    book_price       double(10, 0)          null comment '图书价格',
    book_uploadtime  varchar(32)            null comment '图书上架时间',
    book_status      varchar(1) default '0' null comment '图书状态（0：可借阅，1:已借阅，2：归还中，3：已下架）',
    book_borrower    varchar(32)            null comment '图书借阅人',
    book_borrowtime  varchar(32)            null comment '图书借阅时间',
    book_returntime  varchar(32)            null comment '图书预计归还时间',
    book_image       varchar(255)           null comment '图书封面图片路径',
    book_description text                   null comment '图书内容简介'
)
    charset = utf8mb3
    row_format = DYNAMIC;

create table record
(
    record_id         int auto_increment comment '借阅记录id'
        primary key,
    record_bookname   varchar(32) null comment '借阅的图书名称',
    record_bookisbn   varchar(32) null comment '借阅的图书的ISBN编号',
    record_borrower   varchar(32) null comment '图书借阅人',
    record_borrowtime varchar(32) null comment '图书借阅时间',
    record_remandtime varchar(32) null comment '图书归还时间'
)
    charset = utf8mb3
    row_format = DYNAMIC;

create table t_stat_book_status
(
    stat_id     int auto_increment comment '统计ID'
        primary key,
    book_status varchar(1)                         not null comment '图书状态（0：可借阅，1:已借阅，2：归还中，3：已下架）',
    status_name varchar(10)                        not null comment '状态名称',
    book_count  int      default 0                 not null comment '该状态图书数量',
    update_time datetime default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '更新时间',
    constraint uk_book_status
        unique (book_status)
)
    comment '图书状态分布统计表' charset = utf8mb3
                                 row_format = DYNAMIC;

create table t_stat_daily_borrow
(
    stat_id      int auto_increment comment '统计ID'
        primary key,
    stat_date    varchar(10)                        not null comment '统计日期（格式：YYYY-MM-DD）',
    borrow_count int      default 0                 not null comment '当日借阅次数',
    create_time  datetime default CURRENT_TIMESTAMP null comment '统计生成时间',
    constraint uk_stat_date
        unique (stat_date)
)
    comment '每日图书借阅量统计表' charset = utf8mb3
                                   row_format = DYNAMIC;

create table t_stat_tag_book_borrow
(
    stat_id       int auto_increment comment '统计ID'
        primary key,
    tag_type      varchar(20)                        not null comment '标签类型（学科类型/文献类型）',
    tag_type_name varchar(30)                        not null comment '类型名称（如：计算机、期刊）',
    book_count    int      default 0                 not null comment '该类型下图书数量',
    borrow_count  int      default 0                 not null comment '该类型下图书累计借阅量',
    update_time   datetime default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '更新时间',
    constraint uk_tag_type
        unique (tag_type, tag_type_name)
)
    comment '标签类型图书借阅统计表' charset = utf8mb3
                                     row_format = DYNAMIC;

create table tag
(
    tag_id         int auto_increment comment '标签ID'
        primary key,
    tag_name       varchar(50)                        not null comment '标签名称',
    tag_type       varchar(20)                        not null comment '标签类型(学科类型/文献类型)',
    tag_createtime datetime default CURRENT_TIMESTAMP null comment '创建时间'
)
    comment '图书标签表';

create table book_tag
(
    book_tag_id int auto_increment comment '关联ID'
        primary key,
    book_id     int not null comment '图书编号',
    tag_id      int not null comment '标签ID',
    constraint uk_book_tag
        unique (book_id, tag_id),
    constraint book_tag_ibfk_1
        foreign key (book_id) references book (book_id),
    constraint book_tag_ibfk_2
        foreign key (tag_id) references tag (tag_id)
)
    comment '图书标签关联表';

create index tag_id
    on book_tag (tag_id);

create table user
(
    user_id            int auto_increment comment '用户id'
        primary key,
    user_name          varchar(32)  null comment '用户名称',
    user_password      varchar(32)  null comment '用户密码',
    user_email         varchar(32)  null comment '用户邮箱（用户账号）',
    user_role          varchar(32)  null comment '用户角色',
    user_status        varchar(1)   null comment '用户状态（0:正常,1:禁用）',
    user_hiredate      varchar(32)  null comment '用户入职时间',
    user_departuredate varchar(32)  null comment '用户离职时间',
    user_avatar        varchar(255) null comment '用户头像图片路径'
)
    charset = utf8mb3
    row_format = DYNAMIC;

create table t_stat_user_borrow
(
    stat_id         int auto_increment comment '统计ID'
        primary key,
    user_id         int                                     not null comment '用户ID',
    user_name       varchar(32)                             not null comment '用户名称',
    borrow_total    int           default 0                 not null comment '累计借阅次数',
    borrow_avg_days decimal(5, 1) default 0.0               null comment '平均借阅时长（天）',
    overdue_count   int           default 0                 null comment '超期归还次数',
    update_time     datetime      default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '更新时间',
    constraint uk_user_id
        unique (user_id),
    constraint fk_user_borrow_user_id
        foreign key (user_id) references user (user_id)
)
    comment '用户借阅频次统计表' charset = utf8mb3
                                 row_format = DYNAMIC;

