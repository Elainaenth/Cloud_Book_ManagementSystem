<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <meta charset="utf-8">
    <title>图书详情 - ${book.name}</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="${pageContext.request.contextPath}/js/my.js"></script>
    <style>
        .book-detail-container {
            display: flex;
            padding: 20px;
            background-color: #f8f9fa;
            border-radius: 8px;
            margin: 20px 0;
        }
        .book-image-section {
            width: 250px;
            margin-right: 30px;
        }
        .book-image-section img {
            width: 100%;
            height: auto;
            max-height: 400px;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .book-info-section {
            flex: 1;
            min-width: 0;
        }
        .book-info-section h2 {
            margin-top: 0;
            color: #333;
        }
        .info-item {
            margin-bottom: 15px;
            font-size: 16px;
        }
        .info-label {
            font-weight: bold;
            color: #666;
            display: inline-block;
            width: 100px;
        }
        .description-container {
            margin-top: 20px;
            padding: 15px;
            background-color: white;
            border: 1px solid #ddd;
            border-radius: 4px;
        }
        .description-container h3 {
            margin-top: 0;
            color: #333;
        }
        .book-tags {
            margin-top: 15px;
        }
        .tag {
            display: inline-block;
            background-color: #e9ecef;
            color: #495057;
            padding: 3px 10px;
            border-radius: 15px;
            margin-right: 8px;
            margin-bottom: 8px;
            font-size: 14px;
        }
        .action-buttons {
            margin-top: 20px;
        }
        /* 自定义提示框样式 */
        .custom-alert {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 1050;
            min-width: 300px;
        }
    </style>
</head>
<body style="background-color: #ecf0f5;">
<div class="container" style="max-width: 1100px; margin: 20px auto;">
        <section class="content">
            <div class="row">
                <div class="col-md-12">
                    <div class="box">
                        <div class="box-header with-border">
                            <h3 class="box-title">图书详情</h3>
                            <div class="pull-right">
                                <c:if test="${book.status == 0}">
                                    <button type="button" class="btn btn-success" data-toggle="modal" data-target="#borrowModal" onclick="findBookById(${book.id}, 'borrow')">
                                        立即借阅
                                    </button>
                                </c:if>
                            </div>
                        </div>
                        
                        <div class="box-body">
                            <div class="book-detail-container">
                                <!-- 左侧图书图片 -->
                                <div class="book-image-section">
                                    <c:choose>
                                        <c:when test="${not empty book.image}">
                                            <img src="${pageContext.request.contextPath}/img/${book.image}"
                                                 onerror="this.src='${pageContext.request.contextPath}/img/book-cover.jpg'; this.onerror=null;" 
                                                 alt="${book.name}">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}/img/book-cover.jpg" 
                                                 alt="${book.name}">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                
                                <!-- 右侧图书信息 -->
                                <div class="book-info-section">
                                    <h2>${book.name}</h2>
                                    
                                    <div class="info-item">
                                        <span class="info-label">ISBN：</span>
                                        <span>${book.isbn}</span>
                                    </div>
                                    
                                    <div class="info-item">
                                        <span class="info-label">出版社：</span>
                                        <span>${book.press}</span>
                                    </div>
                                    
                                    <div class="info-item">
                                        <span class="info-label">作者：</span>
                                        <span>${book.author}</span>
                                    </div>
                                    
                                    <div class="info-item">
                                        <span class="info-label">页数：</span>
                                        <span>${book.pagination} 页</span>
                                    </div>
                                    
                                    <div class="info-item">
                                        <span class="info-label">价格：</span>
                                        <span style="color: #e74c3c; font-weight: bold;">¥${book.price}</span>
                                    </div>
                                    
                                    <div class="info-item">
                                        <span class="info-label">状态：</span>
                                        <span>
                                            <c:if test="${book.status == 0}">可借阅</c:if>
                                            <c:if test="${book.status == 1}">借阅中</c:if>
                                            <c:if test="${book.status == 2}">归还中</c:if>
                                            <c:if test="${book.status == 3}">已下架</c:if>
                                        </span>
                                    </div>
                                    
                                    <c:if test="${book.status == 1}">
                                        <div class="info-item">
                                            <span class="info-label">借阅人：</span>
                                            <span>${book.borrower}</span>
                                        </div>
                                        <div class="info-item">
                                            <span class="info-label">借阅时间：</span>
                                            <span>${book.borrowTime}</span>
                                        </div>
                                        <div class="info-item">
                                            <span class="info-label">应还时间：</span>
                                            <span>${book.returnTime}</span>
                                        </div>
                                    </c:if>
                                    
                                    <!-- 图书标签 -->
                                    <div class="book-tags">
                                        <span class="info-label">标签：</span>
                                        <c:if test="${empty tagIds}">
                                            <span>暂无标签</span>
                                        </c:if>
                                        <c:forEach items="${tagIds}" var="tagId" varStatus="status">
                                            <c:set var="tagName" value="未知标签" />
                                            <c:forEach items="${allTags}" var="tag">
                                                <c:if test="${tag.id == tagId}">
                                                    <c:set var="tagName" value="${tag.name}" />
                                                </c:if>
                                            </c:forEach>
                                            <span class="tag">${tagName}</span>
                                            <c:if test="${not status.last}"> </c:if>
                                        </c:forEach>
                                    </div>
                                    
                                    </div>
                                </div>
                            </div>
                            
                            <!-- 内容简介 -->
                            <div class="description-container">
                                <h3>内容简介</h3>
                                <div style="min-height: 100px; line-height: 1.8; font-size: 16px;">
                                    ${empty book.description ? '暂无内容简介' : book.description}
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>
</div>

<!-- 图书借阅信息的模态窗口 -->
<div class="modal fade" id="borrowModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="myModalLabel">图书借阅</h3>
            </div>
            <div class="modal-body">
                <form id="borrowBook">
                    <table class="table table-bordered table-striped" width="800px">
                        <%--图书的id，不展示在页面--%>
                        <span><input type="hidden" id="bid" name="id"></span>
                        <tr>
                            <td>图书名称</td>
                            <td><input class="form-control" readonly name="name" id="bname"></td>
                            <td>标准ISBN</td>
                            <td><input class="form-control" readonly name="isbn" id="bisbn"></td>
                        </tr>
                        <tr>
                            <td>出版社</td>
                            <td><input class="form-control" readonly name="press" id="bpress"></td>
                            <td>作者</td>
                            <td><input class="form-control" readonly name="author" id="bauthor"></td>
                        </tr>
                        <tr>
                            <td>书籍页数</td>
                            <td><input class="form-control" readonly name="pagination" id="bpagination"></td>
                            <td>归还时间<br/><span style="color: red">*</span></td>
                            <%--时间控件中的内容改变时，调用js文件中的cg()方法--%>
                            <td><input class="form-control" type="date" name="returnTime" id="time" onchange="cg()">
                            </td>
                        </tr>
                    </table>
                </form>
            </div>
            <div class="modal-footer">
                <%--点击保存按钮时，隐藏模态窗口并调用js文件中的borrow()方法--%>
                <button class="btn btn-success" data-dismiss="modal" aria-hidden="true" onclick="borrowBookDetail()"
                        disabled="true" id="savemsg">保存
                </button>
                <button class="btn btn-default" data-dismiss="modal" aria-hidden="true">关闭</button>
            </div>
        </div>
    </div>
</div>

<!-- 操作提示框 -->
<div id="operationAlert" class="alert alert-success custom-alert" style="display: none;">
    <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
    <strong id="alertMessage"></strong>
</div>

<script>
    // 借阅图书函数（专为详情页面定制）
    function borrowBookDetail() {
        // 显示加载状态
        var saveButton = $('#savemsg');
        var originalText = saveButton.text();
        saveButton.text('借阅中...').prop('disabled', true);
        
        $.ajax({
            url: '${pageContext.request.contextPath}/book/borrowBook',
            type: 'POST',
            data: $("#borrowBook").serialize(),
            success: function(data) {
                if (data.success) {
                    // 显示成功提示
                    showAlert('借阅成功！', 'success');
                    
                    // 延迟1秒后刷新页面
                    setTimeout(function() {
                        window.location.reload();
                    }, 1000);
                } else {
                    // 显示错误提示
                    showAlert('借阅失败：' + data.message, 'danger');
                    
                    // 恢复按钮状态
                    saveButton.text(originalText).prop('disabled', false);
                }
            },
            error: function(xhr, status, error) {
                // 显示错误提示
                showAlert('借阅请求失败，请稍后重试', 'danger');
                
                // 恢复按钮状态
                saveButton.text(originalText).prop('disabled', false);
                console.error('借阅请求失败:', error);
            }
        });
    }
    
    // 显示提示框函数
    function showAlert(message, type) {
        var alertDiv = $('#operationAlert');
        var messageSpan = $('#alertMessage');
        
        // 设置提示内容和样式
        alertDiv.removeClass('alert-success alert-danger alert-warning alert-info');
        alertDiv.addClass('alert-' + type);
        messageSpan.text(message);
        
        // 显示提示框
        alertDiv.fadeIn();
        
        // 3秒后自动隐藏
        setTimeout(function() {
            alertDiv.fadeOut();
        }, 3000);
    }
    
    // 页面加载完成后初始化
    $(document).ready(function() {
        // 点击关闭按钮时隐藏提示框
        $('.close').click(function() {
            $('#operationAlert').fadeOut();
        });
        
        // 模态窗口显示时重置表单
        $('#borrowModal').on('show.bs.modal', function() {
            $('#savemsg').attr('disabled', true);
            $('#time').val('');
        });
    });
</script>
</body>
</html>