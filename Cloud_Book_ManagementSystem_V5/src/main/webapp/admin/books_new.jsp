<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <meta charset="utf-8">
    <title>新书推荐</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/pagination.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/carousel-3d.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="${pageContext.request.contextPath}/js/pagination.js"></script>
    <script src="${pageContext.request.contextPath}/js/my.js"></script>
    <script src="${pageContext.request.contextPath}/js/carousel-3d.js"></script>
</head>
<body class="hold-transition skin-green sidebar-mini">

<section class="content-header">
    <h1>
        首页概览
        <small>新书推荐与借阅情况</small>
    </h1>
</section>

<section class="content">
    <%-- 简单统计卡片（基于全量图书统计） --%>
    <div class="row">
        <div class="col-lg-3 col-xs-6">
            <div class="small-box bg-aqua" style="cursor: pointer;" onclick="goToPage('${pageContext.request.contextPath}/book/search')">
                <div class="inner">
                    <h3>${totalBooks}</h3>
                    <p>图书总数</p>
                </div>
                <div class="icon">
                    <i class="fa fa-book"></i>
                </div>
            </div>
        </div>
        <div class="col-lg-3 col-xs-6">
            <div class="small-box bg-green" style="cursor: pointer;" onclick="goToPage('${pageContext.request.contextPath}/book/search')">
                <div class="inner">
                    <h3>${availableCount}</h3>
                    <p>当前可借阅</p>
                </div>
                <div class="icon">
                    <i class="fa fa-check"></i>
                </div>
            </div>
        </div>
        <div class="col-lg-3 col-xs-6">
            <div class="small-box bg-yellow" style="cursor: pointer;" onclick="goToPage('${pageContext.request.contextPath}/book/searchBorrowed')">
                <div class="inner">
                    <h3>${borrowedCount}</h3>
                    <p>借阅中</p>
                </div>
                <div class="icon">
                    <i class="fa fa-clock-o"></i>
                </div>
            </div>
        </div>
        <div class="col-lg-3 col-xs-6">
            <div class="small-box bg-red" style="cursor: pointer;" onclick="goToPage('${pageContext.request.contextPath}/book/searchBorrowed')">
                <div class="inner">
                    <h3>${returningCount}</h3>
                    <p>归还中</p>
                </div>
                <div class="icon">
                    <i class="fa fa-undo"></i>
                </div>
            </div>
        </div>
    </div>

    <!-- 3D轮播推荐书籍 -->
    <div class="box">
        <div class="box-header with-border">
            <h3 class="box-title">新书推荐 - 3D轮播</h3>
        </div>
        <div class="box-body" style="padding: 20px; background: #f9f9f9; min-height: 500px; display: flex; align-items: center; justify-content: center;">
            <c:if test="${not empty pageResult.rows}">
                <div class="carousel-3d-container">
                    <div class="carousel-3d-wrapper">
                        <div class="carousel-3d-stage">
                            <c:forEach items="${pageResult.rows}" var="book">
                                <div class="carousel-3d-item" onclick="goToBookDetail('${book.id}')">
                                    <c:choose>
                                        <c:when test="${not empty book.image}">
                                            <img src="${pageContext.request.contextPath}/img/${book.image}"
                                                 onerror="this.src='${pageContext.request.contextPath}/img/book-cover.jpg'; this.onerror=null;"
                                                 alt="${book.name}"
                                                 title="${book.name}">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${pageContext.request.contextPath}/img/book-cover.jpg"
                                                 alt="${book.name}"
                                                 title="${book.name}">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </div>
            </c:if>
            <c:if test="${empty pageResult.rows}">
                <div style="text-align: center; color: #999; padding: 60px 20px;">
                    <p>暂无新书推荐</p>
                </div>
            </c:if>
        </div>
    </div>

    <!-- 热门标签排行 -->
    <div class="box">
        <div class="box-header with-border">
            <h3 class="box-title">热门标签排行</h3>
        </div>
        <div class="box-body">
            <table class="table table-bordered table-hover">
                <thead>
                    <tr>
                        <th style="width: 80px; text-align: center;">排名</th>
                        <th style="text-align: center;">标签</th>
                        <th style="width: 120px; text-align: center;">借阅次数</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${hotTags}" var="tag" varStatus="status">
                        <tr>
                            <td style="text-align: center; vertical-align: middle;">
                                <c:choose>
                                    <c:when test="${status.index == 0}">
                                        <span class="label label-danger">1</span>
                                    </c:when>
                                    <c:when test="${status.index == 1}">
                                        <span class="label label-warning">2</span>
                                    </c:when>
                                    <c:when test="${status.index == 2}">
                                        <span class="label label-info">3</span>
                                    </c:when>
                                    <c:otherwise>
                                        ${status.index + 1}
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td style="text-align: center; vertical-align: middle;">
                                <a href="javascript:void(0);"
                                   onclick="searchBooksByTag('${tag.tagTypeName}')"
                                   style="color: #337ab7; text-decoration: none; cursor: pointer;">
                                    ${tag.tagTypeName}
                                </a>
                            </td>
                            <td style="text-align: center; vertical-align: middle;">${tag.borrowCount}</td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty hotTags}">
                        <tr>
                            <td colspan="3" style="text-align: center; vertical-align: middle;">暂无标签数据</td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <%-- 引入存放模态窗口的页面 --%>
    <jsp:include page="/admin/book_modal.jsp"></jsp:include>
</section>

<script type="text/javascript">
    function goToPage(url) {
        try {
            if (window.parent && window.parent.document) {
                var iframe = window.parent.document.getElementById('iframe');
                if (iframe) {
                    iframe.src = url;
                    return;
                }
            }
        } catch (e) {
            // ignore cross-frame errors, fallback to self navigation
        }
        window.location.href = url;
    }

    function searchBooksByTag(tagTypeName) {
        // 通过AJAX获取所有标签列表，然后根据标签类型找到对应的标签ID
        $.ajax({
            url: '${pageContext.request.contextPath}/book/getAllTags',
            type: 'GET',
            dataType: 'json',
            success: function(result) {
                if (result.success) {
                    // 获取标签列表
                    var tags = result.data;
                    // 在所有标签中查找与tagType匹配的标签
                    var matchedTag = tags.find(function(tag) {
                        return tag.name === tagTypeName;
                    });

                    if (matchedTag) {
                        // 找到匹配的标签，使用标签ID进行查询（GET方式）
                        var url = '${pageContext.request.contextPath}/book/searchByTag?tagId=' + matchedTag.id;
                        goToPage(url);
                    } else {
                        // 没有找到匹配的标签，显示错误信息
                        alert('未找到对应的标签信息');
                    }
                } else {
                    alert('获取标签列表失败：' + result.message);
                }
            },
            error: function() {
                alert('获取标签列表失败，请稍后重试');
            }
        });
    }

    // 3D轮播中点击书籍封面后跳转到图书详情页
    function goToBookDetail(bookId) {
        var url = '${pageContext.request.contextPath}/book/detail?id=' + bookId;
        goToPage(url);
    }
</script>

</body>
</html>
