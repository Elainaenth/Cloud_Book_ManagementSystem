package fanyanzhi.controller;
import fanyanzhi.domain.User;
import fanyanzhi.entity.PageResult;
import fanyanzhi.entity.Result;
import fanyanzhi.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.UUID;
import org.springframework.web.bind.annotation.RequestParam;

/**
 * 用户登录和注销Controller
 */
@Controller
@RequestMapping("/user")
public class UserController {
    @RequestMapping("/toMainPage")
    public String toMainPage() {
        return "main";
    }

    //注入userService
    @Autowired
    private UserService userService;

    /*
   用户登录
    */
    @RequestMapping("/login")
    public String login(User user, HttpServletRequest request) {
        try {
            User u = userService.login(user);
            /*
            用户账号和密码是否查询出用户信息
                是：将用户信息存入Session，并跳转到后台首页
                否：Request域中添加提示信息，并转发到登录页面
             */
            if (u != null) {
                request.getSession().setAttribute("USER_SESSION", u);
                String role = u.getRole();
                if ("ADMIN".equals(role)) {
                    return "redirect:/admin/main.jsp";
                } else {
                    return "redirect:/admin/index.jsp";
                }

            }
            request.setAttribute("msg", "用户名或密码错误");
            return "forward:/admin/login.jsp";
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "系统错误");
            return "forward:/admin/login.jsp";
        }
    }

    /*
    注销登录
     */
    @RequestMapping("/logout")
    public String logout(HttpServletRequest request) {
        try {
            HttpSession session = request.getSession();
            //销毁Session
            session.invalidate();
            return "forward:/admin/login.jsp";
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "系统错误");
            return "forward:/admin/login.jsp";
        }
    }

    /**
     * 新增用户
     *
     * @param avatar 用户头像文件
     */
    // 修改addUser方法
    @ResponseBody
    @RequestMapping("/addUser")
    public Result addUser(
            @RequestParam(value = "username", required = false) String username,
            @RequestParam(value = "password", required = false) String password,
            @RequestParam(value = "email", required = false) String email,
            @RequestParam(value = "role", required = false) String role,
            @RequestParam(value = "hiredate", required = false) String hiredate,
            MultipartFile avatar,
            HttpServletRequest request) {
    
        try {
            // 手动创建User对象并设置属性
            User user = new User();
            user.setUsername(username);
            user.setPassword(password);
            user.setEmail(email);
            user.setRole(role);
            user.setHiredate(hiredate);
            user.setStatus(String.valueOf(0)); // 默认在职状态
    
            // 必填字段验证
            if (username == null || username.trim().isEmpty()) {
                return new Result(false, "用户名不能为空！");
            }
            if (password == null || password.trim().isEmpty()) {
                return new Result(false, "密码不能为空！");
            }
            if (email == null || email.trim().isEmpty()) {
                return new Result(false, "邮箱不能为空！");
            }
            if (hiredate == null || hiredate.trim().isEmpty()) {
                return new Result(false, "入职日期不能为空！");
            }
            if (role == null || role.trim().isEmpty()) {
                user.setRole("USER"); // 默认普通员工
            }
    
            // 检查用户名是否已存在
            Integer nameCount = userService.checkName(username);
            if (nameCount > 0) {
                return new Result(false, "用户名已存在！");
            }
    
            // 检查邮箱是否已存在
            Integer emailCount = userService.checkEmail(email);
            if (emailCount > 0) {
                return new Result(false, "邮箱已存在！");
            }
    
            // 处理头像上传
            if (avatar != null && !avatar.isEmpty()) {
                String fileName = uploadUserAvatar(avatar, request, user.getUsername());
                user.setAvatar(fileName);
            }
    
            userService.addUser(user);
            return new Result(true, "新增成功!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "新增失败!" + e.getMessage());
        }
    }

    @ResponseBody
    @RequestMapping("/editUser")
    public Result editUser(
            @RequestParam(value = "id", required = false) Integer id,
            @RequestParam(value = "username", required = false) String username,
            @RequestParam(value = "password", required = false) String password,
            @RequestParam(value = "email", required = false) String email,
            @RequestParam(value = "role", required = false) String role,
            @RequestParam(value = "hiredate", required = false) String hiredate,
            MultipartFile avatar,
            HttpServletRequest request) {

        try {
            // 手动创建User对象并设置属性
            User user = new User();
            user.setId(id);
            user.setUsername(username);
            user.setPassword(password);
            user.setEmail(email);
            user.setRole(role);
            user.setHiredate(hiredate);

            // 检查用户ID是否正确绑定
            if (user.getId() == null) {
                return new Result(false, "用户ID不能为空！");
            }

            // 处理头像上传
            if (avatar != null && !avatar.isEmpty()) {
                String fileName = uploadUserAvatar(avatar, request, user.getUsername());
                user.setAvatar(fileName);
            } else {
                // 保持原有头像
                User existingUser = userService.findById(user.getId());
                if (existingUser != null) {
                    user.setAvatar(existingUser.getAvatar());
                }
            }

            userService.editUser(user);
            return new Result(true, "修改成功!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "修改失败!" + e.getMessage());
        }
    }

    /**
     * 用户头像上传处理
     */
    private String uploadUserAvatar(MultipartFile avatarFile, HttpServletRequest request, String username) throws
            IOException {
        // 检查文件是否为空
        if (avatarFile == null || avatarFile.isEmpty()) {
            throw new IllegalArgumentException("头像文件不能为空");
        }

        // 1. 获取原始文件名和后缀
        String originalFilename = avatarFile.getOriginalFilename();
        String suffix = ".jpg"; // 默认后缀

        // 如果有原始后缀，使用原始后缀
        if (originalFilename != null && originalFilename.contains(".")) {
            suffix = originalFilename.substring(originalFilename.lastIndexOf("."));
            // 确保后缀是有效的图片格式
            if (!suffix.matches(".*\\.(jpg|jpeg|png|gif|bmp)$")) {
                suffix = ".jpg"; // 如果不是图片格式，强制使用jpg
            }
        }

        // 2. 设置文件存储路径 - 修改为img目录
        String relativePath = "/img/";
        String realPath = request.getServletContext().getRealPath(relativePath);

        // 确保目录存在
        File dir = new File(realPath);
        if (!dir.exists()) {
            boolean created = dir.mkdirs();
            System.out.println("创建上传目录: " + realPath + " - " + (created ? "成功" : "失败"));
        }

        // 3. 构造唯一的文件名，避免覆盖
        String fileName = username + "_avatar_" + System.currentTimeMillis() + suffix;
        File targetFile = new File(realPath, fileName);

        // 4. 保存文件
        avatarFile.transferTo(targetFile);
        System.out.println("文件已保存到: " + targetFile.getAbsolutePath());

        // 5. 返回文件名 (不带路径)
        return fileName;
    }

    /**
     * 消除户
     *
     * @param id 要消除的用户id
     */
    @ResponseBody
    @RequestMapping("/delUser")
    public Result delUser(Integer id) {
        try {
            userService.delUser(id);
            return new Result(true, "离职办理成功!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "离职办理失败!");
        }
    }


    /**
     * 查询用户
     *
     * @param user     查询的条件
     * @param pageNum  数据列表的当前页码
     * @param pageSize 数据列表1页展示多少条数据
     */
    @RequestMapping("/search")
    public ModelAndView search(User user, Integer pageNum, Integer pageSize, HttpServletRequest request) {
        if (pageNum == null) {
            pageNum = 1;
        }
        if (pageSize == null) {
            pageSize = 9;
        }
        PageResult pageResult = userService.searchUsers(user, pageNum, pageSize);
        ModelAndView modelAndView = new ModelAndView();
        modelAndView.setViewName("user");
        modelAndView.addObject("pageResult", pageResult);
        modelAndView.addObject("search", user);
        modelAndView.addObject("pageNum", pageNum);
        modelAndView.addObject("gourl", request.getRequestURI());
        return modelAndView;
    }

    /**
     * 根据id查询用户
     *
     * @param id 用户id，用作查询条件
     */
    @ResponseBody
    @RequestMapping("/findById")
    public User findById(Integer id) {
        return userService.findById(id);
    }


    // 在UserController类中添加
    @ExceptionHandler(Exception.class)
    @ResponseBody
    public Result handleException(Exception e) {
        e.printStackTrace();
        return new Result(false, "系统错误: " + e.getMessage());
    }

    // 添加绑定异常处理
    @ExceptionHandler(org.springframework.validation.BindException.class)
    @ResponseBody
    public Result handleBindException(org.springframework.validation.BindException e) {
        return new Result(false, "数据绑定失败: " + e.getMessage());
    }
}