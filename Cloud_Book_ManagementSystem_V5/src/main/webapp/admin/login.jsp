<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>云借阅-图书管理系统</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/webbase.css"/>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/pages-login-manage.css"/>
    <script type="text/javascript" src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
</head>
<body>
<div class="loginmanage">
    <div class="py-container">
        <h4 class="manage-title">云借阅-图书管理系统</h4>
        <div class="loginform">
            <ul class="sui-nav nav-tabs tab-wraped">
                <li class="active">
                    <h3>账户登录</h3>
                </li>
            </ul>
            <div class="tab-content tab-wraped">
                <%-- 登录提示信息 --%>
                <c:if test="${not empty msg}">
                    <div class="login-error">${msg}</div>
                </c:if>
                <div id="profile" class="tab-pane active">
                    <form id="loginform" class="sui-form" action="${pageContext.request.contextPath}/user/login"
                          method="post">
                        <div class="input-prepend">
                            <span class="add-on loginname">邮箱账号</span>
                            <input type="text" placeholder="请输入登录邮箱" class="span2 input-xfat" name="email">
                        </div>
                        <div class="input-prepend">
                            <span class="add-on loginpwd">密码</span>
                            <input type="password" placeholder="请输入密码" class="span2 input-xfat" name="password">
                        </div>
                        <div class="setting">
                            <span class="forget login-tip">忘记密码请联系系统管理员</span>
                        </div>
                        <div class="logined">
                            <button type="submit" class="sui-btn btn-block btn-xlarge btn-danger">
                                登&nbsp;&nbsp;录
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
<script type="text/javascript">
    /**
     * 登录超时 展示区跳出iframe
     */
    var _topWin = window;
    while (_topWin != _topWin.parent.window) {
        _topWin = _topWin.parent.window;
    }
    if (window != _topWin)
        _topWin.document.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
</script>
</html>