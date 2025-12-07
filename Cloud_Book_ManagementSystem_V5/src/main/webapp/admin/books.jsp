<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <meta charset="utf-8">
    <title>图书管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/pagination.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="${pageContext.request.contextPath}/js/pagination.js"></script>
    <script src="${pageContext.request.contextPath}/js/my.js"></script>
</head>

<body class="hold-transition skin-red sidebar-mini">
<div class="box">
    <div class="box-header with-border">
        <h3 class="box-title">图书借阅</h3>
    </div>

    <div class="box-body" style="border-bottom: 1px solid #f4f4f4; margin-bottom: 15px;">
        <c:if test="${USER_SESSION.role =='ADMIN'}">
            <div class="form-group" style="margin-bottom: 15px;">
                <button type="button" class="btn btn-primary" title="新建" data-toggle="modal"
                        data-target="#addOrEditModal" onclick="resetFrom()">
                    <i class="fa fa-plus"></i> 新增图书
                </button>
            </div>
        </c:if>

        <div class="search-container" style="background: #f5f5f5; padding: 15px; border-radius: 4px; border: 1px solid #ddd;">
            <form action="${pageContext.request.contextPath}/book/search" method="post" style="margin-bottom: 10px;">
                <div class="form-group form-inline">
                    <label style="margin-right: 5px;">图书名称：</label>
                    <input name="name" value="${search.name}" class="form-control" style="margin-right: 15px; width: 150px;">

                    <label style="margin-right: 5px;">图书作者：</label>
                    <input name="author" value="${search.author}" class="form-control" style="margin-right: 15px; width: 150px;">

                    <label style="margin-right: 5px;">出版社：</label>
                    <input name="press" value="${search.press}" class="form-control" style="margin-right: 15px; width: 150px;">

                    <input class="btn btn-default" type="submit" value="查询">
                </div>
            </form>

            <form action="${pageContext.request.contextPath}/book/searchByTag" method="post">
                <div class="form-group form-inline">
                    <label style="margin-right: 5px;">标签：</label>
                    <select name="tagId" id="tagSelect" class="form-control" style="width: auto; margin-right: 10px;">
                        <option value="">全部标签</option>
                        <c:forEach items="${allTags}" var="tag">
                            <option value="${tag.id}" <c:if test="${selectedTagId eq tag.id}">selected</c:if>>${tag.name}</option>
                        </c:forEach>
                    </select>
                    <input class="btn btn-default" type="submit" value="按标签查询">
                </div>
            </form>
        </div>
    </div>
    <div class="box-body">
        <div class="table-box">
            <style>
                /* 9宫格布局 - 外部容器 */
                .book-grid {
                    display: flex;
                    flex-wrap: wrap;
                    margin: 0 -10px; /* 调整间距 */
                }

                .book-grid-item {
                    padding: 0 10px;
                    margin-bottom: 20px;
                    box-sizing: border-box;
                }

                /* 卡片主体：改为水平布局 (row) */
                .book-card {
                    display: flex;
                    flex-direction: row; /* 关键：左右排列 */
                    height: 100%;
                    min-height: 180px; /* 稍微降低最小高度 */
                    padding: 15px;
                    border-radius: 4px;
                    background-color: #ffffff;
                    box-shadow: 0 1px 3px rgba(0,0,0,0.05);
                    border: 1px solid #e6e6e6;
                    transition: all .2s ease;
                }

                .book-card:hover {
                    box-shadow: 0 5px 15px rgba(0,0,0,0.1);
                    transform: translateY(-2px);
                }

                /* 左侧：封面区域 */
                .book-card-cover {
                    flex: 0 0 90px; /* 固定宽度 */
                    margin-right: 15px;
                    text-align: center;
                }

                .book-card-cover img {
                    width: 100%;
                    height: 120px;
                    object-fit: cover;
                    border-radius: 3px;
                    box-shadow: 0 2px 5px rgba(0,0,0,0.1);
                }

                /* 右侧：内容区域 */
                .book-card-body {
                    flex: 1;
                    display: flex;
                    flex-direction: column;
                    overflow: hidden; /* 防止内容溢出 */
                }

                /* 顶部标题栏：Flex布局实现标题和状态标签的两端对齐 */
                .book-card-header {
                    display: flex;
                    justify-content: space-between;
                    align-items: flex-start;
                    margin-bottom: 8px;
                }

                .book-card-title {
                    font-size: 16px;
                    font-weight: bold;
                    color: #333;
                    margin: 0;
                    line-height: 1.2;
                }

                .book-card-title a {
                    color: #333;
                    text-decoration: none;
                }

                /* 右上角的状态标签 */
                .status-badge {
                    font-size: 12px;
                    padding: 2px 6px;
                    border-radius: 2px;
                    color: #fff;
                    white-space: nowrap;
                    background-color: #00c0ef; /* 默认蓝色 */
                }

                /* 简介文本 */
                .book-card-desc {
                    font-size: 12px;
                    color: #666;
                    margin-bottom: 8px;
                    line-height: 1.4;
                    /* 限制显示2行 */
                    display: -webkit-box;
                    -webkit-line-clamp: 2;
                    -webkit-box-orient: vertical;
                    overflow: hidden;
                }

                /* 元数据行 (借阅人、时间等) */
                .book-meta-info {
                    font-size: 12px;
                    color: #888;
                    line-height: 1.6;
                }

                /* 底部按钮区域 */
                .book-card-footer {
                    margin-top: auto; /* 推到底部 */
                    padding-top: 10px;
                    text-align: left; /* 按钮左对齐 */
                }

                /* 按钮样式微调 */
                .btn-xs-custom {
                    padding: 2px 8px;
                    font-size: 12px;
                    border-radius: 3px;
                    margin-right: 5px;
                }
            </style>
            <div class="row book-grid">
                <c:forEach items="${pageResult.rows}" var="book">
                    <div class="col-md-4 col-sm-6 col-xs-12 book-grid-item">
                        <div class="book-card">
                            <div class="book-card-cover">
                                <a href="${pageContext.request.contextPath}/book/detail?id=${book.id}">
                                    <c:choose>
                                        <c:when test="${not empty book.image}">
                                            <img src="${pageContext.request.contextPath}/img/${book.image}"
                                                 onerror="this.src='${pageContext.request.contextPath}/img/book-cover.jpg'; this.onerror=null;"
                                                 alt="${book.name}">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}/img/book-cover.jpg" alt="${book.name}">
                                        </c:otherwise>
                                    </c:choose>
                                </a>
                            </div>

                            <div class="book-card-body">
                                <div class="book-card-header">
                                    <div class="book-card-title">
                                        <a href="${pageContext.request.contextPath}/book/detail?id=${book.id}">
                                                ${book.name}
                                        </a>
                                    </div>
                                    <c:choose>
                                        <c:when test="${book.status == 0}">
                                            <span class="status-badge" style="background-color: #00a65a;">可借阅</span>
                                        </c:when>
                                        <c:when test="${book.status == 1}">
                                            <span class="status-badge" style="background-color: #f39c12;">借阅中</span>
                                        </c:when>
                                        <c:when test="${book.status == 2}">
                                            <span class="status-badge" style="background-color: #00c0ef;">归还中</span>
                                        </c:when>
                                        <c:when test="${book.status == 3}">
                                            <span class="status-badge" style="background-color: #d2d6de;">已下架</span>
                                        </c:when>
                                    </c:choose>
                                </div>

                                <div class="book-card-desc">
                                    <c:choose>
                                        <c:when test="${not empty book.description}">
                                            ${book.description}
                                        </c:when>
                                        <c:otherwise>暂无简介。</c:otherwise>
                                    </c:choose>
                                </div>

                                <div class="book-meta-info">
                                    <c:if test="${not empty book.borrower}">
                                        <div>借阅人：${book.borrower}</div>
                                    </c:if>
                                    <c:if test="${not empty book.borrowTime}">
                                        <div>借阅时间：${book.borrowTime}</div>
                                    </c:if>
                                    <c:if test="${not empty book.returnTime}">
                                        <div>应归还时间：${book.returnTime}</div>
                                    </c:if>
                                        <%-- 如果没有借阅信息，显示作者和出版社 --%>
                                    <c:if test="${book.status == 0 || book.status == 3}">
                                        <div>作者：${book.author}</div>
                                        <div>出版社：${book.press}</div>
                                    </c:if>
                                </div>

                                <div class="book-card-footer">
                                    <c:choose>
                                        <c:when test="${book.status == 0}">
                                            <button type="button" class="btn btn-success btn-xs-custom"
                                                    data-toggle="modal" data-target="#borrowModal"
                                                    onclick="findBookById(${book.id},'borrow')">
                                                借阅
                                            </button>
                                            <c:if test="${USER_SESSION.role =='ADMIN'}">
                                                <button type="button" class="btn btn-danger btn-xs-custom"
                                                        onclick="offlineBook(${book.id})">
                                                    下架
                                                </button>
                                            </c:if>
                                        </c:when>
                                        <c:when test="${book.status == 1}">
                                            <button class="btn btn-default btn-xs-custom">借阅中</button>
                                            <%-- 假设用户在借阅中状态时可以点击归还 --%>
                                            <button class="btn btn-warning btn-xs-custom" onclick="returnBook(${book.id})">归还</button>
                                        </c:when>
                                        <c:when test="${book.status == 2}">
                                            <button class="btn btn-default btn-xs-custom">归还中</button>
                                            <%-- 归还确认通常是管理员操作，需要调用对应的 JS 函数 --%>
                                            <button class="btn btn-success btn-xs-custom"
                                                    onclick="returnConfirm(${book.id})">归还确认</button>
                                        </c:when>
                                        <c:when test="${book.status == 3}">
                                            <button class="btn btn-default btn-xs-custom">已下架</button>
                                            <c:if test="${USER_SESSION.role =='ADMIN'}">
                                                <button type="button" class="btn btn-primary btn-xs-custom"
                                                        onclick="onlineBook(${book.id})">
                                                    上架
                                                </button>
                                            </c:if>
                                        </c:when>
                                    </c:choose>

<c:if test="${USER_SESSION.role =='ADMIN'}">
                                        <button type="button" class="btn btn-link btn-xs" style="padding:0; float:right;"
                                                data-toggle="modal" data-target="#addOrEditModal"
                                                onclick="findBookById(${book.id},'edit')">
                                            <i class="fa fa-pencil"></i> 编辑
                                        </button>
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
            <%--分页插件--%>
            <div id="pagination" class="pagination"></div>
        </div>
    </div>
    <%--引入存放模态窗口的页面--%>
    <jsp:include page="/admin/book_modal.jsp"></jsp:include>

    <div class="modal fade" id="addOrEditModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel"
         aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h3 id="myModalLabel">图书信息</h3>
                </div>
                <div class="modal-body">
                    <form id="addOrEditBook" enctype="multipart/form-data">
                        <span><input type="hidden" id="ebid" name="id"></span>
                        <table id="addOrEditTab" class="table table-bordered table-striped" width="100%">
                            <%-- 添加图书图片上传和预览功能 --%>
                            <tr>
                                <td>图书封面</td>
                                <td colspan="3">
                                    <img id="bookImagePreview" src="${pageContext.request.contextPath}/img/book-cover.jpg"
                                         style="width: 120px; height: 160px; margin-bottom: 10px" alt="图书封面">
                                    <input type="file" name="image" id="bookImage" accept="image/*">
                                </td>
                            </tr>

                            <%-- 原有图书基本信息字段保持不变 --%>
                            <tr>
                                <td>图书名称</td>
                                <td><input class="form-control" placeholder="图书名称" name="name" id="ebname"></td>
                                <td>标准ISBN</td>
                                <td><input class="form-control" placeholder="标准ISBN" name="isbn" id="ebisbn"></td>
                            </tr>
                            <tr>
                                <td>出版社</td>
                                <td><input class="form-control" placeholder="出版社" name="press" id="ebpress"></td>
                                <td>作者</td>
                                <td><input class="form-control" placeholder="作者" name="author" id="ebauthor"></td>
                            </tr>
                            <tr>
                                <td>书籍页数</td>
                                <td><input class="form-control" placeholder="书籍页数" name="pagination" id="ebpagination"></td>
                                <td>书籍价格</td>
                                <td><input class="form-control" placeholder="书籍价格" name="price" id="ebprice"></td>
                            </tr>

                            <%-- 添加图书简介字段 --%>
                            <tr>
                                <td>图书简介</td>
                                <td colspan="3">
                                    <textarea class="form-control" placeholder="请输入图书简介" name="description" id="ebdescription" rows="4"></textarea>
                                </td>
                            </tr>

                            <%-- 添加图书标签选择功能 --%>
                            <tr>
                                <td>图书标签</td>
                                <td colspan="3">
                                    <div id="bookTagsContainer" style="max-height: 100px; overflow-y: auto;">
                                    </div>
                                </td>
                            </tr>

                            <tr>
                                <td>上架状态</td>
                                <td>
                                    <select class="form-control" id="ebstatus" name="status">
                                        <option value="0">上架</option>
                                        <option value="3">下架</option>
                                    </select>
                                </td>
                            </tr>
                        </table>
                    </form>
                </div>
                <div class="modal-footer">
                    <button class="btn btn-success" data-dismiss="modal" aria-hidden="true" id="aoe" disabled onclick="addOrEdit()">保存
                    </button>
                    <button class="btn btn-default" data-dismiss="modal" aria-hidden="true">关闭</button>
                </div>
            </div>
        </div>
    </div>

</body>
<script>
    /*设置每页显示9本书，实现3*3排列*/
    pageargs.pagesize = 9;
    /*分页插件展示的总页数*/
    pageargs.total = Math.ceil(${pageResult.total}/pageargs.pagesize);
    /*分页插件当前的页码*/
    pageargs.cur = ${pageNum}
        /*分页插件页码变化时将跳转到的服务器端的路径*/
        pageargs.gourl = "${gourl}"
    /*保存搜索框中的搜索条件，页码变化时携带之前的搜索条件*/
    bookVO.name = "${search.name}"
    bookVO.author = "${search.author}"
    bookVO.press = "${search.press}"

    // 如果是标签查询，添加标签ID到查询参数中
    <c:if test="${not empty selectedTagId}">
    pageargs.gourl = "${pageContext.request.contextPath}/book/searchByTag?tagId=${selectedTagId}"
    </c:if>

    /*分页效果*/
    pagination(pageargs);

    // 加载图书标签复选框
    function loadBookTags(selectedTagIds) {
        $.ajax({
            url: '${pageContext.request.contextPath}/book/getAllTags',
            type: 'GET',
            success: function(data) {
                console.log('获取标签响应:', data);
                if (data.success) {
                    var container = $('#bookTagsContainer');
                    container.empty();

                    $.each(data.data, function(index, tag) {
                        var isChecked = selectedTagIds && selectedTagIds.includes(tag.id) ? 'checked' : '';
                        var checkbox = $('<div class="checkbox-inline">' +
                            '<label><input type="checkbox" name="tags" value="' + tag.id + '" ' + isChecked + '> ' + tag.name + '</label>' +
                            '</div>');
                        container.append(checkbox);
                    });
                } else {
                    console.error('获取标签失败:', data.message);
                    // 即使获取标签失败，也要显示空的标签容器
                    $('#bookTagsContainer').html('<span style="color: #999;">标签加载失败</span>');
                }
            },
            error: function(xhr, status, error) {
                console.error('获取标签请求失败:', error);
                $('#bookTagsContainer').html('<span style="color: #999;">标签加载失败</span>');
            }
        });
    }

    // 查找图书信息并填充表单
    function findBookById(id, type) {
        console.log('查找图书:', id, type);
        $.ajax({
            url: '${pageContext.request.contextPath}/book/findById',
            type: 'GET',
            data: {id: id},
            success: function(data) {
                console.log('获取图书响应:', data);
                if (data.success) {
                    var book = data.data;

                    if (type === 'edit') {
                        // 填充编辑表单
                        $('#ebid').val(book.id);
                        $('#ebname').val(book.name);
                        $('#ebisbn').val(book.isbn);
                        $('#ebpress').val(book.press);
                        $('#ebauthor').val(book.author);
                        $('#ebpagination').val(book.pagination);
                        $('#ebprice').val(book.price);
                        $('#ebstatus').val(book.status);
                        $('#ebdescription').val(book.description || '');

                        // 设置图书封面图片
                        if (book.image) {
                            $('#bookImagePreview').attr('src', '${pageContext.request.contextPath}/img/' + book.image);
                        } else {
                            $('#bookImagePreview').attr('src', '${pageContext.request.contextPath}/img/book-cover.jpg');
                        }

                        // 使用图书对象中的标签数据，而不是单独调用接口
                        // 假设 book.tags 是一个包含标签ID的数组
                        if (book.tags && book.tags.length > 0) {
                            // 将标签对象数组转换为ID数组
                            var tagIds = book.tags.map(function(tag) { return tag.id; });
                            loadBookTags(tagIds);
                        } else {
                            loadBookTags([]);
                        }

                        $("#aoe").attr("disabled", false);
                    } else if (type === 'borrow') {
                        // 填充借阅表单
                        $('#bid').val(book.id);
                        $('#bname').val(book.name);
                        $('#bisbn').val(book.isbn);
                        $('#bpress').val(book.press);
                        $('#bauthor').val(book.author);
                        $('#bpagination').val(book.pagination);
                    }
                } else {
                    alert('获取图书信息失败：' + data.message);
                }
            },
            error: function(xhr, status, error) {
                alert('获取图书信息失败，请稍后重试');
                console.error('获取图书请求失败:', error);
            }
        });
    }

    // 重置表单
    function resetFrom() {
        $('#ebid').val('');
        $('#ebname').val('');
        $('#ebisbn').val('');
        $('#ebpress').val('');
        $('#ebauthor').val('');
        $('#ebpagination').val('');
        $('#ebprice').val('');
        $('#ebstatus').val('0');
        $('#ebdescription').val('');
        $('#bookImagePreview').attr('src', '${pageContext.request.contextPath}/img/book-cover.jpg');

        // 安全地重置文件输入框
        var fileInput = $('#bookImage')[0];
        if (fileInput) {
            fileInput.value = '';
        }

        // 重置标签
        loadBookTags([]);
        $("#aoe").attr("disabled", true);
    }

    // 添加或编辑图书
    function addOrEdit() {
        var formData = new FormData($('#addOrEditBook')[0]);

        // 获取选中的标签ID
        var selectedTags = [];
        $('input[name="tags"]:checked').each(function() {
            selectedTags.push($(this).val());
        });

        console.log('选中的标签:', selectedTags);

        // 添加标签到表单数据
        // 注意：如果后端期望的是一个逗号分隔的字符串，可以这样添加
        if (selectedTags.length > 0) {
            formData.append('tagIds', selectedTags.join(',')); // 假设后端参数名为 tagIds
        } else {
            formData.append('tagIds', ''); // 确保没有标签时也发送空值
        }

        var url = $('#ebid').val() ?
            '${pageContext.request.contextPath}/book/editBook' :
            '${pageContext.request.contextPath}/book/addBook';

        console.log('提交URL:', url);
        // Debugging form data (files won't show content, but keys will)
        /*
        for (var pair of formData.entries()) {
            console.log(pair[0] + ': ' + pair[1]);
        }
        */

        $.ajax({
            url: url,
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            success: function(data) {
                console.log('操作响应:', data);
                if (data.success) {
                    alert(data.message);
                    window.location.reload();
                } else {
                    alert(data.message);
                }
            },
            error: function(xhr, status, error) {
                console.error('操作失败:', error);
                console.log('状态:', xhr.status, '响应:', xhr.responseText);
                alert('操作失败，请稍后重试。状态: ' + xhr.status);
            }
        });
    }

    // 图片预览功能
    function previewBookImage(input) {
        if (input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function(e) {
                $('#bookImagePreview').attr('src', e.target.result);
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // 页面加载时初始化
    $(document).ready(function() {
        // 初始化标签
        loadBookTags([]);

        // 文件选择事件
        $('#bookImage').change(function() {
            previewBookImage(this);
        });

        // 模态窗口显示事件
        $('#addOrEditModal').on('show.bs.modal', function() {
            // 如果是新增，重置表单
            if (!$('#ebid').val()) {
                resetFrom();
            }
        });

        // 检查表单字段变化，启用保存按钮 (简单检查，防止空提交)
        $('#addOrEditBook input, #addOrEditBook select, #addOrEditBook textarea').on('input change', function() {
            var name = $('#ebname').val().trim();
            var isbn = $('#ebisbn').val().trim();
            var author = $('#ebauthor').val().trim();

            if (name && isbn && author) {
                $("#aoe").attr("disabled", false);
            } else {
                $("#aoe").attr("disabled", true);
            }
        });

        // 如果标签下拉框为空，加载标签
        if ($('#tagSelect option').length <= 1) {
            $.ajax({
                url: '${pageContext.request.contextPath}/book/getAllTags',
                type: 'GET',
                success: function(data) {
                    if (data.success) {
                        var tagSelect = $('#tagSelect');
                        // 清空除第一个选项外的所有选项
                        tagSelect.find('option:not(:first)').remove();
                        $.each(data.data, function(index, tag) {
                            tagSelect.append('<option value="' + tag.id + '">' + tag.name + '</option>');
                        });
                    }
                }
            });
        }
    });

    function getProjectPath() {
        //获取主机地址之后的目录，如： cloudlibrary/admin/books.jsp
        var pathName = window.document.location.pathname;
        //获取带"/"的项目名，如：/cloudlibrary
        var projectName = pathName.substring(0, pathName.substr(1).indexOf('/') + 1);
        return projectName;
    }

    // 上架图书函数
function onlineBook(bookId) {
    var r = confirm("确定要上架图书ID为 " + bookId + " 的图书吗?");
    if (r) {
        var url = getProjectPath() + "/book/editBook";
        $.post(url, {
            id: bookId,
            status: "0" // 0 = 可借阅（上架）
        }, function (response) {
            alert(response.message)
            if (response.success == true) {
                window.location.href = getProjectPath() + "/book/search";
            }
        }).fail(function(xhr, status, error) {
            console.error('上架图书请求错误:', error);
            alert('上架图书失败，请稍后重试');
        })
    }
}

// 下架图书函数
function offlineBook(bookId) {
    var r = confirm("确定要下架图书ID为 " + bookId + " 的图书吗?");
    if (r) {
        var url = getProjectPath() + "/book/editBook";
        $.post(url, {
            id: bookId,
            status: "3" // 3 = 已下架
        }, function (response) {
            alert(response.message)
            if (response.success == true) {
                window.location.href = getProjectPath() + "/book/search";
            }
        }).fail(function(xhr, status, error) {
            console.error('下架图书请求错误:', error);
            alert('下架图书失败，请稍后重试');
        })
    }
}

    //归还图书时执行
    function returnBook(bid) {
        var r = confirm("确定归还图书?");
        if (r) {
            var url = getProjectPath()+"/book/returnBook?id=" + bid;
            $.get(url, function (response) {
                alert(response.message)
                //还书成功时，刷新当前借阅的列表数据
                if (response.success == true) {
                    window.location.href = getProjectPath()+"/book/searchBorrowed";
                }
            })
        }
    }
    //确认图书已经归还
    function returnConfirm(bid) {
        var r = confirm("确定图书已归还?");
        if (r) {
            var url = getProjectPath() + "/book/returnConfirm?id=" + bid;
            $.get(url, function (response) {
                alert(response.message)
                //还书确认成功时，刷新当前借阅的列表数据
                if (response.success == true) {
                    window.location.href = getProjectPath() + "/book/searchBorrowed";
                }
            })
        }
    }

    // 点击标签后跳转到借阅页面并自动查询该标签下的图书
    function searchBooksByTag(tagType) {
        // 创建隐藏的表单进行POST提交，与books.jsp中的实现保持一致
        var form = document.createElement('form');
        form.method = 'post';
        form.action = '${pageContext.request.contextPath}/book/searchByTag';
        
        var tagIdInput = document.createElement('input');
        tagIdInput.type = 'hidden';
        tagIdInput.name = 'tagId';
        tagIdInput.value = tagType;
        
        form.appendChild(tagIdInput);
        document.body.appendChild(form);
        
        // 提交表单
        form.submit();
    }

</script>
</div>
</html>