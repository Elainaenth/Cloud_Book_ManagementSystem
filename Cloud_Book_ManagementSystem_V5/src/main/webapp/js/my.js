//借阅窗口中时间标签的内容改变时执行
function cg() {
    $("#savemsg").attr("disabled", false);
    var rt = $("#time").val().split("-");
    var ny = new Date().getFullYear();
    var nm = new Date().getMonth() + 1;
    var nd = new Date().getDate();
    if (rt[0] < ny) {
        alert("日期不能早于今天")
        $("#savemsg").attr("disabled", true);
    } else if (rt[0] == ny) {
        if (rt[1] < nm) {
            alert("日期不能早于今天")
            $("#savemsg").attr("disabled", true);
        } else if (rt[1] == nm) {
            if (rt[2] < nd) {
                alert("日期不能早于今天")
                $("#savemsg").attr("disabled", true);
            } else {
                $("#savemsg").attr("disabled", false);
            }
        }
    }
}
//点击借阅图书时执行
function borrow() {
    var url =getProjectPath()+ "/book/borrowBook";
    $.post(url, $("#borrowBook").serialize(), function (response) {
        alert(response.message)
        if (response.success == true) {
            window.location.href = getProjectPath()+"/book/search";
        }
    })
}

//重置添加和编辑窗口中输入框的内容
function resetFrom() {
    $("#aoe").attr("disabled",true)
    var $vals=$("#addOrEditBook input");
    $vals.each(function(){
        $(this).attr("style","").val("")
    });
    // 重置图片预览为默认图片
    $("#bookImagePreview").attr("src", getProjectPath() + "/img/book-cover.jpg");
}
//重置添加和编辑窗口中输入框的样式
function resetStyle() {
    $("#aoe").attr("disabled",false)
    var $vals=$("#addOrEditBook input");
    $vals.each(function(){
        if($(this).val()!='不能为空！'){
            $(this).attr("style","").val($(this).val())
        }
    });
}

// 图书图片选择时的预览功能
function previewBookImage(input) {
    if (input.files && input.files[0]) {
        var reader = new FileReader();
        reader.onload = function(e) {
            $("#bookImagePreview").attr("src", e.target.result);
        }
        reader.readAsDataURL(input.files[0]);
    }
}
//查询id对应的图书信息，并将图书信息回显到编辑或借阅的窗口中
function findBookById(id,doname) {
    console.log('查询图书ID:', id, '操作:', doname);
    resetStyle()
    var url = getProjectPath()+"/book/findById?id=" + id;
    $.get(url, function (response) {
        console.log('查询图书成功响应:', response);
        if (!response || !response.data) {
            console.error('图书数据无效:', response);
            alert('获取图书信息失败，请稍后重试');
            return;
        }

        //如果是编辑图书，将获取的图书信息回显到编辑的窗口中
        if(doname=='edit'){
            $("#ebid").val(response.data.id);
            $("#ebname").val(response.data.name);
            $("#ebisbn").val(response.data.isbn);
            $("#ebpress").val(response.data.press);
            $("#ebauthor").val(response.data.author);
            $("#ebpagination").val(response.data.pagination);
            $("#ebprice").val(response.data.price);
            $("#ebstatus").val(response.data.status);

            // 设置图书图片预览
            if (response.data.image) {
                $("#bookImagePreview").attr("src", getProjectPath() + response.data.image);
            } else {
                $("#bookImagePreview").attr("src", getProjectPath() + "/img/book-cover.jpg");
            }

            // 处理标签数据 - 选中对应的标签复选框
            if (response.data.tags && response.data.tags.length > 0) {
                // 先取消所有标签的选中状态
                $("input[name='tags']").prop("checked", false);
                // 选中图书已有的标签
                $.each(response.data.tags, function(index, tagId) {
                    $("input[name='tags'][value='" + tagId + "']").prop("checked", true);
                });
            }
        }
        //如果是借阅图书，将获取的图书信息回显到借阅的窗口中
        if(doname=='borrow'){
            $("#savemsg").attr("disabled",true)
            $("#time").val("");
            $("#bid").val(response.data.id);
            $("#bname").val(response.data.name);
            $("#bisbn").val(response.data.isbn);
            $("#bpress").val(response.data.press);
            $("#bauthor").val(response.data.author);
            $("#bpagination").val(response.data.pagination);
        }
    }).fail(function(xhr, status, error) {
        console.error('查询图书请求错误:', error);
        alert('查询图书失败，请稍后重试');
    });
}

//检查图书信息的窗口中，图书信息填写是否完整
function checkval(){
    var $inputs=$("#addOrEditTab input")
    var count=0;
    $inputs.each(function () {
        if($(this).val()==''||$(this).val()=="不能为空！"){
            count+=1;
        }
    })
    //如果全部输入框都填写完整，解除确认按钮的禁用状态
    if(count==0){
        $("#aoe").attr("disabled",false)
    }
}
//页面加载完成后初始化
$(function() {
    // 设置文件上传表单的enctype属性
    $("#addOrEditBook").attr("enctype", "multipart/form-data");
    $("#addUser").attr("enctype", "multipart/form-data");
    $("#editUser").attr("enctype", "multipart/form-data");

    //给图书模态窗口的输入框绑定失去焦点和获取焦点事件
    var $inputs=$("#addOrEditBook input")
    var eisbn="";
    $inputs.each(function () {
        //给输入框绑定失去焦点事件
        $(this).blur(function () {
            if($(this).val()==''){
                $("#aoe").attr("disabled",true)
                $(this).attr("style","color:red").val("不能为空！")
            }
            else if($(this).attr("name")=="isbn"&&eisbn!==$(this).val()){
                if($(this).val().length!=13){
                    $("#aoe").attr("disabled",true)
                    alert("必须为13位数的标准ISBN，请重新输入！")
                    $(this).val("")
                }
            }else{
                checkval()
            }
        }).focus(function () {
            if($(this).val()=='不能为空！'){
                $(this).attr("style","").val("")
            }else{
                $(this).attr("style","").val($(this).val())
            }
            if($(this).attr("name")=="isbn"){
                eisbn=$(this).val();
            }
        })
    })

    // 为文件上传控件绑定change事件
    $("input[name='avatar']").change(function() {
        previewAvatar(this);
    });
    $("input[name='image']").change(function() {
        previewBookImage(this);
    });
});


function resetUserFrom() {
    $("#savemsg").attr("disabled", true);
    $("#addmsg").html("");
    var $vals = $("#addUser input");
    $vals.each(function() {
        $(this).attr("style", "").val("");
    });
    // 重置头像预览
    $("#avatarPreview").attr("src", getProjectPath() + "/img/user.jpg");
}
function findUserById(uid) {
    console.log('查询用户ID:', uid);
    var url = getProjectPath()+"/user/findById?id=" + uid;
    $.get(url, function (response) {
        console.log('查询用户成功响应:', response);
        if (!response) {
            console.error('用户数据无效:', response);
            alert('获取用户信息失败，请稍后重试');
            return;
        }

        $("#uid").val(response.id);
        $("#uname").val(response.username);
        $("#pw").val(response.password);
        $("#urole").val(response.role);
        $("#uemail").val(response.email);
        $("#uhire").val(response.hiredate);
        // 添加头像处理逻辑
        var avatarSrc;
        // 修改后
        if (response.avatar && response.avatar.trim() !== '') {
            // 先尝试从img目录加载
            var imgPath = getProjectPath() + "/img/" + response.avatar;
            $('#editavatarimg').attr({
                'src': imgPath,
                'onerror': "this.onerror=null;this.src='" + getProjectPath() + "/upload/" + response.avatar + "';"
            });
        } else {
            $('#editavatarimg').attr('src', getProjectPath() + "/img/user.jpg");
        }
    }).fail(function(xhr, status, error) {
        console.error('查询用户请求错误:', error);
        alert('查询用户失败，请稍后重试');
    });
}


function changeVal() {
    $("#addmsg").html("")
}

// 头像文件选择时的预览功能
// 修改头像预览函数，使其同时支持新增和编辑表单
function previewAvatar(input) {
    if (input.files && input.files[0]) {
        var reader = new FileReader();
        reader.onload = function(e) {
            // 根据input的ID确定要更新哪个预览图片
            if (input.id === 'addavatar') {
                $('#avatarPreview').attr('src', e.target.result);
            } else if (input.id === 'editavatar') {
                $('#editavatarimg').attr('src', e.target.result);
            }
        }
        reader.readAsDataURL(input.files[0]);
    }
}

// 确保在DOM加载完成后绑定事件
$(document).ready(function() {
    // 为头像上传控件绑定change事件
    $('#addavatar').change(function() {
        previewAvatar(this);
    });
    $('#editavatar').change(function() {
        previewAvatar(this);
    });

    // 确保resetUserFrom函数正确重置头像预览
    function resetUserFrom() {
        $('#savemsg').attr('disabled', true);
        $('#addmsg').html('');
        var $vals = $('#addUser input');
        $vals.each(function() {
            $(this).attr('style', '').val('');
        });
        // 重置头像预览
        $('#avatarPreview').attr('src', getProjectPath() + '/img/user.jpg');
    }
});


// 全局userVO对象，用于JSP页面访问
var userVO = {
    id: '',
    name: ''
}


function checkVal() {
    $("#savemsg").attr("disabled", false);
    $("#addmsg").html("")
    var adduname = $("#adduname").val();
    var adduemail = $("#adduemail").val();
    var addPw = $("#addPw").val();
    var addtime = $("#time").val();
    if ($.trim(adduname) == '') {
        $("#savemsg").attr("disabled", true);
        $("#addmsg").html("姓名不能为空")
    } else {
        checkName(adduname);
        if ($.trim(adduemail) == '') {
            $("#savemsg").attr("disabled", true);
            $("#addmsg").html("邮箱不能为空")
        } else if ($.trim(adduemail) != '') {
            checkEmail(adduemail);
            if ($.trim(addPw) == '') {
                $("#savemsg").attr("disabled", true);
                $("#addmsg").html("密码不能为空")
            }else if($.trim(addPw) != ''){
                if($.trim(addtime) == ''){
                    $("#savemsg").attr("disabled", true);
                    $("#addmsg").html("入职日期不能为空")
                }else{
                    cg();
                }
            }
        }
    }
}


function checkName(name, email) {
    var url = getProjectPath()+"/user/checkName?name=" + name;
    $.post(url, function (response) {
        if (response.success != true) {
            $("#savemsg").attr("disabled", true);
            $("#addmsg").html(response.message)
        }
    })
}

function checkEmail(email) {
    var url = getProjectPath()+"/user/checkEmail?email=" + email;
    $.post(url, function (response) {
        if (response.success != true) {
            $("#savemsg").attr("disabled", true);
            $("#addmsg").html(response.message)
        }
    })
}

function saveUser() {
    // 前端再次验证，确保数据完整性
    var username = $('#adduname').val().trim();
    var email = $('#adduemail').val().trim();
    var password = $('#addPw').val().trim();
    var hiredate = $('#time').val().trim();

    if (!username) {
        alert('用户名不能为空');
        return;
    }
    if (!email) {
        alert('邮箱不能为空');
        return;
    }
    if (!password) {
        alert('密码不能为空');
        return;
    }
    if (!hiredate) {
        alert('入职日期不能为空');
        return;
    }

    var url = getProjectPath() + '/user/addUser';
    // 使用FormData处理文件上传
    var formData = new FormData($('#addUser')[0]);
    $.ajax({
        url: url,
        type: 'POST',
        data: formData,
        processData: false,
        contentType: false,
        success: function(response) {
            console.log('添加用户成功响应:', response);
            alert(response.message);
            if (response.success == true) {
                window.location.href = getProjectPath() + '/user/search';
            }
        },
        error: function(xhr, status, error) {
            console.error('添加用户请求错误:', error);
            console.error('状态码:', xhr.status);
            console.error('响应文本:', xhr.responseText);
            alert('请求出错: ' + xhr.status + ' - ' + error);
        }
    });
}

function delUser(uid) {
    var r = confirm("确定办理工号：" + uid + "的离职?");
    if (r) {
        var url = getProjectPath() + "/user/delUser?id=" + uid;
        $.get(url, function (response) {
            alert(response.message)
            if (response.success == true) {
                window.location.href = getProjectPath() + "/user/search";
            }
        })
    }
}
//获取当前项目的名称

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

/**
 * 数据展示页面分页插件的参数
 * cur 当前页
 * total 总页数
 * len   显示多少页数
 * pagesize 1页显示多少条数据
 * gourl 页码变化时 跳转的路径
 * targetId 分页插件作用的id
 */
var pageargs = {
    cur: 1,
    total: 0,
    len: 5,
    pagesize: 10,
    gourl: "",
    targetId: 'pagination',
    callback: function (total) {
        var oPages = document.getElementsByClassName('page-index');
        for (var i = 0; i < oPages.length; i++) {
            oPages[i].onclick = function () {
                changePage(this.getAttribute('data-index'), pageargs.pagesize);
            }
        }
        var goPage = document.getElementById('go-search');
        goPage.onclick = function () {
            var index = document.getElementById('yeshu').value;
            if (!index || (+index > total) || (+index < 1)) {
                return;
            }
            changePage(index, pageargs.pagesize);
        }
    }
}
/**
 *图书查询栏的查询参数
 * name 图书名称
 * author 图书作者
 * press 图书出版社
 */
var bookVO = {
    name: '',
    author: '',
    press: ''
}
/**
 *借阅记录查询栏的查询参数
 * name 图书名称
 * borrower 借阅人
 */
var recordVO = {
    bookname: '',
    borrower: ''
}

//数据展示页面分页插件的页码发送变化时执行
function changePage(pageNo, pageSize) {
    pageargs.cur = pageNo;
    pageargs.pagesize = pageSize;
    document.write("<form action=" + pageargs.gourl + " method=post name=form1 style='display:none'>");
    document.write("<input type=hidden name='pageNum' value=" + pageargs.cur + " >");
    document.write("<input type=hidden name='pageSize' value=" + pageargs.pagesize + " >");
    //如果跳转的是图书信息查询的相关链接，提交图书查询栏中的参数
    if (pageargs.gourl.indexOf("book") >= 0) {
        document.write("<input type=hidden name='name' value=" + bookVO.name + " >");
        document.write("<input type=hidden name='author' value=" + bookVO.author + " >");
        document.write("<input type=hidden name='press' value=" + bookVO.press + " >");
    }
    //如果跳转的是用户管理查询的相关链接，提交用户查询栏中的参数
    if (pageargs.gourl.indexOf("user") >= 0) {
        document.write("<input type=hidden name='id' value=" + userVO.id + " >");
        document.write("<input type=hidden name='username' value=" + userVO.name + " >");
    }
    //如果跳转的是图书记录查询的相关链接，提交图书记录查询栏中的参数
    if (pageargs.gourl.indexOf("record") >= 0) {
        document.write("<input type=hidden name='bookname' value=" + recordVO.bookname + " >");
        document.write("<input type=hidden name='borrower' value=" + recordVO.borrower + " >");
    }
    document.write("</form>");
    document.form1.submit();
    pagination(pageargs);
}