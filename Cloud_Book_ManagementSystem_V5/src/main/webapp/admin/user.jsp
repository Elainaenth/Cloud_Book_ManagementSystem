<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>

<head>
    <!-- 页面meta -->
    <meta charset="utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <title>人员管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bootstrap.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/AdminLTE.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/pagination.css">
    <script src="${pageContext.request.contextPath}/js/jquery.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/bootstrap.js"></script>
    <script src="${pageContext.request.contextPath}/js/pagination.js"></script>
    <script src="${pageContext.request.contextPath}/js/my.js"></script>
    <script>
        var contextPath = "${pageContext.request.contextPath}";
    </script>
    <script></script>
    </script>
</head>
<body class="hold-transition skin-red sidebar-mini">
<!-- .box-body -->
<div class="box-header with-border">
    <h3 class="box-title">人员管理</h3>
</div>
<div class="box-body">
    <!-- 数据表格 -->
    <div class="table-box">
        <!--工具栏-->
        <div class="pull-left">
            <div class="form-group form-inline">
                <div class="btn-group">
                    <button type="button" class="btn btn-default" title="新建" data-toggle="modal"
                             data-target="#addModal" onclick="resetUserFrom()"><i class="fa fa-file-o" ></i> 新增
                    </button>
                </div>
            </div>
        </div>
        <div class="search-container" style="background: #f5f5f5; padding: 15px; border-radius: 4px; border: 1px solid #ddd;">
            <form action="${pageContext.request.contextPath}/user/search" method="post" style="margin-bottom: 10px; text-align: center;">
                <div class="form-group form-inline">
                    <label style="margin-right: 5px;">工号：</label>
                    <input name="id" value="${user.id}" class="form-control" style="margin-right: 15px; width: 120px;">

                    <label style="margin-right: 5px;">姓名：</label>
                    <input name="username" value="${user.username}" class="form-control" style="margin-right: 15px; width: 120px;">

                    <input class="btn btn-default" type="submit" value="查询">
                </div>
            </form>
        </div>
    </div>
    <!--工具栏/-->
    <!--数据列表-->
    <style>
        /* 9宫格布局 - 外部容器 */
        .user-grid {
            display: flex;
            flex-wrap: wrap;
            margin: 0 -10px; /* 调整间距 */
        }

        .user-grid-item {
            padding: 0 10px;
            margin-bottom: 20px;
            box-sizing: border-box;
        }

        /* 卡片主体：改为水平布局 (row) */
        .user-card {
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

        .user-card:hover {
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            transform: translateY(-2px);
        }

        /* 左侧：头像区域 */
        .user-card-avatar {
            flex: 0 0 90px; /* 固定宽度 */
            margin-right: 15px;
            text-align: center;
        }

        .user-card-avatar img {
            width: 100%;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            border: 2px solid #f0f0f0;
        }

        /* 右侧：内容区域 */
        .user-card-body {
            flex: 1;
            display: flex;
            flex-direction: column;
            overflow: hidden; /* 防止内容溢出 */
        }

        /* 顶部标题栏：Flex布局实现标题和状态标签的两端对齐 */
        .user-card-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 8px;
        }

        .user-card-title {
            font-size: 16px;
            font-weight: bold;
            color: #333;
            margin: 0;
            line-height: 1.2;
        }

        .user-card-title a {
            color: #333;
            text-decoration: none;
        }

        /* 右上角的状态标签 */
        .status-badge {
            font-size: 12px;
            padding: 2px 8px;
            border-radius: 2px;
            color: #fff;
            white-space: nowrap;
            background-color: #00c0ef; /* 默认蓝色 */
        }

        /* 元数据行 (入职时间、邮箱等) */
        .user-meta-info {
            font-size: 12px;
            color: #888;
            line-height: 1.6;
        }

        /* 底部按钮区域 */
        .user-card-footer {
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
    <div class="row user-grid">
        <c:forEach items="${pageResult.rows}" var="user">
            <div class="col-md-4 col-sm-6 col-xs-12 user-grid-item">
                <div class="user-card">
                    <div class="user-card-avatar">
                        <c:choose>
                            <c:when test="${not empty user.avatar}">
                                <img src="${pageContext.request.contextPath}/img/${user.avatar}"
                                     onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/upload/${user.avatar}';"
                                     alt="${user.username}">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/img/user.jpg"
                                     alt="${user.username}">
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="user-card-body">
                        <div class="user-card-header">
                            <div class="user-card-title">
                                ${user.username}
                            </div>
                            <c:choose>
                                <c:when test="${user.status == 0}">
                                    <span class="status-badge" style="background-color: #00a65a;">在职</span>
                                </c:when>
                                <c:when test="${user.status == 1}">
                                    <span class="status-badge" style="background-color: #f39c12;">离职</span>
                                </c:when>
                            </c:choose>
                        </div>

                        <div class="user-meta-info">
                            <div>工号：${user.id}</div>
                            <div>邮箱：${user.email}</div>
                            <div>入职时间：${user.hiredate}</div>
                            <div>角色：${user.role eq 'ADMIN' ? '管理员' : '普通员工'}</div>
                        </div>

                        <div class="user-card-footer">
                            <c:if test="${user.status == 0}">
                                <button type="button" class="btn btn-warning btn-xs-custom"
                                        data-toggle="modal" data-target="#editModal"
                                        onclick="findUserById(${user.id})">
                                    修改
                                </button>
                                <button type="button" class="btn btn-danger btn-xs-custom" onclick="delUser(${user.id})">
                                    离职
                                </button>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
    <!--数据列表/-->
    <div id="pagination" class="pagination"></div>
</div>
<!-- 数据表格 /-->
</div>
<!-- /.box-body -->
<tm-pagination conf="paginationConf"></tm-pagination>

<!-- 新增窗口 -->
<div class="modal fade" id="addModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-hidden="true">×</button>
                <h3 id="myModalLabel">人员信息</h3>
            </div>
            <div class="modal-body">
                <form id="addUser" enctype="multipart/form-data" method="post">
                <table class="table table-bordered table-striped" width="800px">
                        <!-- 新增用户表单中的头像部分 -->
                        <tr>
                            <td>头像</td>
                            <td colspan="3">
                                <img id="avatarPreview" src="${pageContext.request.contextPath}/img/user.jpg"
                                     style="width: 100px; height: 100px; border-radius: 50%; margin-bottom: 10px;">
                                <input type="file" name="avatar" id="addavatar" accept="image/*">
                            </td>
                        </tr>
                        <tr>
                            <td>人员姓名</td>
                            <td><input class="form-control" placeholder="人员姓名" id="adduname" onblur="checkVal()" onfocus="changeVal()" name="username"></td>
                            <td>企业邮箱</td>
                            <td><input class="form-control" placeholder="企业邮箱" id="adduemail" onblur="checkVal()" onfocus="changeVal()" name="email"></td>
                        </tr>
                        <tr>
                            <td>入职时间</td>
                            <td><input type="date" class="form-control" name="hiredate" id="time" onchange="checkVal()"></td>
                            <td>登录密码</td>
                            <td><input class="form-control" placeholder="登录密码" id="addPw" onblur="checkVal()" onfocus="changeVal()" name="password"></td>
                        </tr>
						<tr>
							<td>用户角色</td>
							<td>
								<select class="form-control" name="role" value="USER">
									<option value="USER">普通员工</option>
									<option value="ADMIN">管理员</option>
								</select>
							</td>
                            <td colspan="2"><span style="color: red" id="addmsg"></span></td>
						</tr>
                    </table>
                </form>
            </div>
            <div class="modal-footer">
                <button class="btn btn-success" data-dismiss="modal" aria-hidden="true" id="savemsg" disabled="true"
                        onclick="saveUser()">保存
                </button>
                <button class="btn btn-default" data-dismiss="modal" aria-hidden="true">关闭</button>
            </div>
        </div>
    </div>
</div>

<!-- 编辑窗口 -->
<div class="modal fade" id="editModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-hidden="true">×</button>
                <h3 id="myModalLabe2">人员信息</h3>
            </div>
            <div class="modal-body">
                <form id="editUser" enctype="multipart/form-data" method="post">
                <table class="table table-bordered table-striped" width="800px">
                        <tr>
                            <td>头像</td>
                            <td colspan="3">
                                <c:choose>
                                    <c:when test="${not empty user.avatar}">
                                        <img id="editAvatarPreview" src="${pageContext.request.contextPath}/img/${user.avatar}"
                                             onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/upload/${user.avatar}';"
                                             style="width: 50px; height: 50px; border-radius: 50%;" alt="${user.username}">
                                    </c:when>
                                    <c:otherwise>
                                        <img id="editAvatarPreview" src="${pageContext.request.contextPath}/img/user.jpg"
                                             style="width: 50px; height: 50px; border-radius: 50%;" alt="${user.username}">
                                    </c:otherwise>
                                </c:choose>
                                <input type="file" name="avatar" id="editavatar" accept="image/*">
                            </td>
                        </tr>
                        <tr>
                            <td>人员姓名</td>
                            <td><input class="form-control"  readonly name="username" id="uname"></td>
                            <td>人员工号</td>
                            <td><input class="form-control"  readonly name="id" id="uid"></td>
                        </tr>
                        <tr>
                            <td>企业邮箱</td>
                            <td><input class="form-control" readonly name="email" id="uemail" >
                            </td>
                            <td>入职时间</td>
                            <td><input class="form-control" readonly name="hiredate" id="uhire" ></td>
                        </tr>
                        <tr>
                            <td>登录密码</td>
                            <td><input class="form-control" type="password"  name="password" id="pw"></td>
							<td>用户角色</td>
							<td>
								<select class="form-control" id="urole" name="role" >
									<option value="USER">普通员工</option>
									<option value="ADMIN">管理员</option>
								</select>
							</td>
                        </tr>
                    </table>
                </form>
            </div>
            <div class="modal-footer">
                <button class="btn btn-success" data-dismiss="modal" aria-hidden="true" onclick="editUser()">保存</button>
                <button class="btn btn-default" data-dismiss="modal" aria-hidden="true">关闭</button>
            </div>
        </div>
    </div>
</div>
</body>
<script>
    /*设置每页显示9个用户，实现3*3排列*/
    pageargs.pagesize = 9;
    /*总页数*/
    pageargs.total = Math.ceil(${pageResult.total}/pageargs.pagesize);
    /*当前页数*/
    pageargs.cur=${pageNum}
    /*分页插件页码变化时将跳转到的服务器端的路径*/
    pageargs.gourl="${gourl}"
    /*保存搜索框中的搜索条件，页码变化时携带之前的搜索条件*/
    userVO.id="${search.id}"
    userVO.username="${search.username}"
    /*分页效果*/
    pagination(pageargs);

    // 设置编辑用户时显示头像
    function findUserById(id) {
        $.ajax({
            url: '${pageContext.request.contextPath}/user/findById',
            type: 'post',
            data: {id: id},
            success: function (data) {
                $('#uname').val(data.username);
                $('#uid').val(data.id);
                $('#uemail').val(data.email);
                $('#uhire').val(data.hiredate);
                $('#urole').val(data.role);
                // 设置头像，添加双目录查找逻辑
                if (data.avatar) {
                    $('#editavatarimg').attr({
                        'src': '${pageContext.request.contextPath}/img/' + data.avatar,
                        'onerror': "this.onerror=null;this.src='${pageContext.request.contextPath}/upload/" + data.avatar + "';"
                    });
                } else {
                    $('#editavatarimg').attr('src', '${pageContext.request.contextPath}/img/user.jpg');
                }
            }
        });
    }
</script>
<script>
    // 头像预览（新增）
    $("#addavatar").on("change", function () {
        let file = this.files[0];
        if (!file) return;
        let reader = new FileReader();
        reader.onload = function (e) {
            $("#avatarPreview").attr("src", e.target.result);
        };
        reader.readAsDataURL(file);
    });

    // 头像预览（编辑）
    $("#editavatar").on("change", function () {
        let file = this.files[0];
        if (!file) return;
        let reader = new FileReader();
        reader.onload = function (e) {
            $("#editAvatarPreview").attr("src", e.target.result);
        };
        reader.readAsDataURL(file);
    });
</script>
<script>
    function editUser() {
        var url = getProjectPath() + '/user/editUser';
        var formData = new FormData($('#editUser')[0]);

        // 添加调试信息
        console.log('编辑用户提交数据:');
        for (var pair of formData.entries()) {
            console.log(pair[0] + ': ' + pair[1]);
        }

        $.ajax({
            url: url,
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            success: function(response) {
                console.log('编辑用户成功响应:', response);
                alert(response.message);
                if (response.success == true) {
                    window.location.href = getProjectPath() + '/user/search';
                }
            },
            error: function(xhr, status, error) {
                console.error('编辑用户请求错误:', error);
                console.error('状态码:', xhr.status);
                console.error('响应文本:', xhr.responseText);
                alert('请求出错: ' + xhr.status + ' - ' + error);
            }
        });
    }

    function getProjectPath() {
        //获取主机地址之后的目录，如： cloudlibrary/admin/books.jsp
        var pathName = window.document.location.pathname;
        //获取带"/"的项目名，如：/cloudlibrary
        var projectName = pathName.substring(0, pathName.substr(1).indexOf('/') + 1);
        return projectName;
    }

    
</script>
</html>