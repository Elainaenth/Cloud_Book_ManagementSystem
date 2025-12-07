<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<head>
    <meta charset="utf-8">
    <title>当前借阅</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/pagination.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="${pageContext.request.contextPath}/js/pagination.js"></script>
    <script src="${pageContext.request.contextPath}/js/my.js"></script>
</head>

<body class="hold-transition skin-red sidebar-mini">
<!-- 正确的AdminLTE布局结构 -->
<div class="box">
    <div class="box-header with-border">
        <h3 class="box-title">当前借阅</h3>
    </div>
    
    <!-- 查询功能区域 -->
    <div class="box-body" style="border-bottom: 1px solid #f4f4f4; margin-bottom: 15px;">
        <!-- 查询功能区域 -->
        <div class="search-container" style="background: #f5f5f5; padding: 15px; border-radius: 4px; border: 1px solid #ddd;">
            <form action="${pageContext.request.contextPath}/book/searchBorrowed" method="post">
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
        </div>
    </div>
<div class="box-body">
    <!--数据列表-->
    <div class="table-box">
        <!-- 卡片网格 -->
        <style>
            .book-card {
                display: flex;
                align-items: flex-start;
                padding: 12px 14px;
                border-radius: 6px;
                background-color: #ffffff;
                box-shadow: 0 1px 3px rgba(0,0,0,0.06);
                transition: box-shadow .2s ease, transform .1s ease;
                min-height: 110px;
            }
            .book-card-cover {
                flex: 0 0 50px;
                margin-right: 10px;
            }
            .book-card-cover img {
                width: 50px;
                height: 70px;
                object-fit: cover;
                border-radius: 4px;
            }
            .book-card-body {
                flex: 1;
                min-width: 0;
            }
            .book-card-title a {
                color: inherit;
            }
            .book-card-title {
                font-size: 18px;
                font-weight: 600;
                margin: 0 0 4px;
                color: #333;
                display: flex;
                align-items: center;
                justify-content: space-between;
            }
            .book-card-desc {
                font-size: 14px;
                color: #666;
                margin: 0;
                max-height: 40px;
                overflow: hidden;
                text-overflow: ellipsis;
                display: -webkit-box;
                -webkit-line-clamp: 2;
                -webkit-box-orient: vertical;
            }
            .book-card-status {
                font-size: 12px;
                margin-left: 6px;
            }
            .book-grid-item {
                margin-bottom: 15px;
            }
            .book-meta-line {
                font-size: 12px;
                color: #999;
                margin-top: 4px;
            }
        </style>
        <div class="row">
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
                                        <img src="${pageContext.request.contextPath}/img/book-cover.jpg"
                                             alt="${book.name}">
                                    </c:otherwise>
                                </c:choose>
                            </a>
                        </div>
                        <div class="book-card-body">
                            <div class="book-card-title">
                                <a href="${pageContext.request.contextPath}/book/detail?id=${book.id}">
                                    ${book.name}
                                </a>
                                <span class="book-card-status">
                                    <c:if test="${book.status ==1}"><span class="label label-warning">借阅中</span></c:if>
                                    <c:if test="${book.status ==2}"><span class="label label-info">归还中</span></c:if>
                                </span>
                            </div>
                            <p class="book-card-desc">
                                <c:choose>
                                    <c:when test="${not empty book.description}">
                                        ${book.description}
                                    </c:when>
                                    <c:otherwise>
                                        暂无图书简介。
                                    </c:otherwise>
                                </c:choose>
                            </p>
                            <div class="book-meta-line">
                                借阅人：${book.borrower}
                            </div>
                            <div class="book-meta-line">
                                借阅时间：${book.borrowTime}
                            </div>
                            <div class="book-meta-line">
                                应归还时间：${book.returnTime}
                            </div>
                            <div style="margin-top:6px;">
                                <c:if test="${book.status ==1}">
                                    <button type="button" class="btn btn-success btn-xs"
                                            onclick="returnBook(${book.id})">归还
                                    </button>
                                </c:if>
                                <c:if test="${book.status ==2}">
                                    <button type="button" class="btn btn-default btn-xs" disabled="true">归还中</button>
                                    <c:if test="${USER_SESSION.role =='ADMIN'}">
                                        <button type="button" class="btn btn-success btn-xs"
                                                onclick="returnConfirm(${book.id})">
                                            归还确认
                                        </button>
                                    </c:if>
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
    <!-- 卡片网格 /-->
</div>
<!-- /.box-body -->
</body>
<script>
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
	/*分页效果*/
    pagination(pageargs);
</script>
<script>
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
    function getProjectPath() {
        //获取主机地址之后的目录
        var pathName = window.document.location.pathname;
        //获取带"/"的项目名
        var projectName = pathName.substring(0, pathName.substr(1).indexOf('/') + 1);
        return projectName;
    }
</script>
</div>
</html>