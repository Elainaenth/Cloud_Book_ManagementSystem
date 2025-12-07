package fanyanzhi.controller;
import fanyanzhi.domain.Book;
import fanyanzhi.domain.Tag;
import fanyanzhi.domain.User;
import fanyanzhi.dto.TagBorrowStat;
import fanyanzhi.service.BookService;
import fanyanzhi.entity.PageResult;
import fanyanzhi.entity.Result;
import java.io.File;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

@Controller
@RequestMapping("/book")
public class BookController {
    @Autowired
    private BookService bookService;

    @RequestMapping("/selectNewbooks")
    public ModelAndView selectNewbooks() {
        int pageNum = 1;
        int pageSize = 5;
        PageResult pageResult = bookService.selectNewBooks(pageNum, pageSize);
        ModelAndView modelAndView = new ModelAndView();
        modelAndView.setViewName("books_new");
        modelAndView.addObject("pageResult", pageResult);
        // 首页统计卡片数据：基于全量图书统计
        modelAndView.addObject("totalBooks", bookService.countAllBooks());
        modelAndView.addObject("availableCount", bookService.countBooksByStatus("0"));
        modelAndView.addObject("borrowedCount", bookService.countBooksByStatus("1"));
        modelAndView.addObject("returningCount", bookService.countBooksByStatus("2"));
        // 添加热门标签数据
        modelAndView.addObject("hotTags", bookService.getHotTags(10));
        return modelAndView;
    }

    @ResponseBody
    @RequestMapping("/findById")
    public Result<Book> findById(String id) {
        try {
            Book book=bookService.findById(id);
            if(book==null){
                return new Result(false,"查询图书失败！");
            }
            return new Result(true,"查询图书成功",book);
        }catch (Exception e){
            e.printStackTrace();
            return new Result(false,"查询图书失败！");
        }
    }

    @RequestMapping("/detail")
    public ModelAndView detail(String id) {
        try {
            Book book = bookService.findById(id);
            List<Integer> tagIds = bookService.getBookTags(id);
            List<Tag> allTags = bookService.getAllTags(); // 获取所有标签列表
            
            ModelAndView modelAndView = new ModelAndView();
            modelAndView.setViewName("book_detail");
            modelAndView.addObject("book", book);
            modelAndView.addObject("tagIds", tagIds); // 传递标签ID列表
            modelAndView.addObject("allTags", allTags); // 传递所有标签列表
            return modelAndView;
        } catch (Exception e) {
            e.printStackTrace();
            ModelAndView modelAndView = new ModelAndView();
            modelAndView.setViewName("error");
            modelAndView.addObject("errorMsg", "查看图书详情失败");
            return modelAndView;
        }
    }

    @RequestMapping("/getAllTags")
    @ResponseBody
    public Result getAllTags() {
        try {
            List<Tag> tags = bookService.getAllTags();
            return new Result(true, "获取标签成功", tags);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取标签失败");
        }
    }

    /**
     * 根据图书ID获取图书标签
     */
    @RequestMapping("/getBookTags")
    @ResponseBody
    public Result getBookTags(@RequestParam String bookId) {
        try {
            List<Integer> tags = bookService.getBookTags(bookId);
            return new Result(true, "获取图书标签成功", tags);
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "获取图书标签失败");
        }
    }

    @RequestMapping("/searchByTag")
    public ModelAndView searchByTag(Integer tagId, Integer pageNum, Integer pageSize, HttpServletRequest request) {
        try {
            if (pageNum == null) {
                pageNum = 1;
            }
            if (pageSize == null) {
                pageSize = 10;
            }

            PageResult pageResult = bookService.searchByTag(tagId, pageNum, pageSize);
            List<Tag> allTags = bookService.getAllTags();

            ModelAndView modelAndView = new ModelAndView();
            modelAndView.setViewName("books");
            modelAndView.addObject("pageResult", pageResult);
            modelAndView.addObject("allTags", allTags);
            modelAndView.addObject("selectedTagId", tagId);
            modelAndView.addObject("pageNum", pageNum);
            modelAndView.addObject("pageSize", pageSize);
            modelAndView.addObject("gourl", request.getRequestURI());

            return modelAndView;
        } catch (Exception e) {
            e.printStackTrace();
            ModelAndView modelAndView = new ModelAndView();
            modelAndView.setViewName("error");
            modelAndView.addObject("errorMsg", "按标签查询图书失败");
            return modelAndView;
        }
    }

    @ResponseBody
    @RequestMapping("/borrowBook")
    public Result borrowBook(Book book, HttpSession session) {
        String pname = ((User) session.getAttribute("USER_SESSION")).getUsername();
        book.setBorrower(pname);
        try {
            Integer count = bookService.borrowBook(book);
            if (count != 1) {
                return new Result(false, "借阅图书失败!");
            }
            return new Result(true, "借阅成功，请到行政中心取书!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "借阅图书失败!");
        }
    }

    @RequestMapping("/search")
    public ModelAndView search(Book book, Integer pageNum,Integer pageSize, HttpServletRequest request) {
        if(pageNum==null){
            pageNum=1;
        }
        if(pageSize==null){
            pageSize=9;
        }

        PageResult pageResult = bookService.search(book, pageNum, pageSize);
        List<Tag> allTags = bookService.getAllTags();

        ModelAndView modelAndView = new ModelAndView();
        modelAndView.setViewName("books");
        modelAndView.addObject("search", book);
        modelAndView.addObject("pageResult", pageResult);
        modelAndView.addObject("allTags", allTags);
        modelAndView.addObject("pageNum", pageNum);
        modelAndView.addObject("gourl", request.getRequestURI());
        return modelAndView;
    }

    @RequestMapping("/searchBorrowed")
    public ModelAndView searchBorrowed(Book book, Integer pageNum,Integer pageSize, HttpServletRequest request) {
        if(pageNum==null){
            pageNum=1;
        }
        if(pageSize==null){
            pageSize=10;
        }

        User user  =  (User)request.getSession().getAttribute("USER_SESSION");
        PageResult pageResult = bookService.selectBorrowed(book, user ,pageNum, pageSize);
        ModelAndView modelAndView = new ModelAndView();
        modelAndView.setViewName("book_borrowed");
        modelAndView.addObject("search", book);
        modelAndView.addObject("pageResult", pageResult);
        modelAndView.addObject("pageNum", pageNum);
        modelAndView.addObject("gourl", request.getRequestURI());
        return modelAndView;
    }

    // 图书封面上传方法
    private String uploadBookImage(MultipartFile file, HttpServletRequest request) throws Exception {
        // 修改为img目录
        String realPath = request.getSession().getServletContext().getRealPath("/img/");
        // 判断路径是否存在
        File dir = new File(realPath);
        if (!dir.exists()) {
            dir.mkdirs();
        }
        // 获取上传文件的原始名称
        String originalFilename = file.getOriginalFilename();
        // 修正文件名生成代码，确保能正确获取扩展名
        String fileExtension = originalFilename.substring(originalFilename.lastIndexOf("."));
        // 生成新的文件名，避免文件名重复
        String fileName = UUID.randomUUID().toString() + fileExtension;
        // 创建新的文件
        File newFile = new File(realPath, fileName);
        // 将上传的文件保存到新文件中
        file.transferTo(newFile);
        // 返回文件名（不包含路径）
        return fileName;
    }

    @RequestMapping("/addBook")
    @ResponseBody
    public Result addBook(
            @RequestParam(value = "name", required = false) String name,
            @RequestParam(value = "isbn", required = false) String isbn,
            @RequestParam(value = "press", required = false) String press,
            @RequestParam(value = "author", required = false) String author,
            @RequestParam(value = "pagination", required = false) Integer pagination,
            @RequestParam(value = "price", required = false) Double price,
            @RequestParam(value = "status", required = false) String status,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "tags", required = false) String tags,
            @RequestParam(value = "image", required = false) MultipartFile image,
            HttpServletRequest request) {
        try {
            // 手动创建Book对象并设置属性
            Book book = new Book();
            book.setName(name);
            book.setIsbn(isbn);
            book.setPress(press);
            book.setAuthor(author);
            book.setPagination(pagination);
            book.setPrice(price);
            book.setStatus(status);
            book.setDescription(description);

            // 必填字段验证
            if (name == null || name.trim().isEmpty()) {
                return new Result(false, "图书名称不能为空！");
            }
            if (isbn == null || isbn.trim().isEmpty()) {
                return new Result(false, "ISBN不能为空！");
            }
            if (press == null || press.trim().isEmpty()) {
                return new Result(false, "出版社不能为空！");
            }
            if (author == null || author.trim().isEmpty()) {
                return new Result(false, "作者不能为空！");
            }
            if (pagination == null) {
                return new Result(false, "页数不能为空！");
            }
            if (price == null) {
                return new Result(false, "价格不能为空！");
            }
            if (status == null || status.trim().isEmpty()) {
                book.setStatus("0"); // 默认可借阅状态
            }

            // 处理标签
            if (tags != null && !tags.trim().isEmpty()) {
                List<Integer> tagList = new ArrayList<>();
                String[] tagArray = tags.split(",");
                for (String tagId : tagArray) {
                    if (!tagId.trim().isEmpty()) {
                        tagList.add(Integer.parseInt(tagId.trim()));
                    }
                }
                book.setTags(tagList);
            }

            // 处理图书图片上传
            if (image != null && !image.isEmpty()) {
                String imageName = uploadBookImage(image, request);
                book.setImage(imageName);
            }

            Integer count = bookService.addBook(book);
            if (count == 0) {
                return new Result(false, "添加图书失败!");
            }
            
            // 添加标签关联 - 现在book.getId()已经有值了
            if (book.getTags() != null && !book.getTags().isEmpty()) {
                for (Integer tagId : book.getTags()) {
                    bookService.addBookTag(String.valueOf(book.getId()), tagId);
                }
            }
    
            return new Result(true, "添加图书成功!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "添加图书失败!" + e.getMessage());
        }
    }

    @RequestMapping("/editBook")
    @ResponseBody
    public Result editBook(
            @RequestParam(value = "id", required = false) Integer id,
            @RequestParam(value = "name", required = false) String name,
            @RequestParam(value = "isbn", required = false) String isbn,
            @RequestParam(value = "press", required = false) String press,
            @RequestParam(value = "author", required = false) String author,
            @RequestParam(value = "pagination", required = false) Integer pagination,
            @RequestParam(value = "price", required = false) Double price,
            @RequestParam(value = "status", required = false) String status,
            @RequestParam(value = "description", required = false) String description,
            @RequestParam(value = "tags", required = false) String tags,
            @RequestParam(value = "image", required = false) MultipartFile image,
            HttpServletRequest request) {
        try {
            // 手动创建Book对象并设置属性
            Book book = new Book();
            book.setId(id);
            book.setName(name);
            book.setIsbn(isbn);
            book.setPress(press);
            book.setAuthor(author);
            book.setPagination(pagination);
            book.setPrice(price);
            book.setStatus(status);
            book.setDescription(description);
    
            // 检查图书ID是否正确绑定
            if (book.getId() == null) {
                return new Result(false, "图书ID不能为空！");
            }
    
            // 处理标签
            if (tags != null && !tags.trim().isEmpty()) {
                List<Integer> tagList = new ArrayList<>();
                String[] tagArray = tags.split(",");
                for (String tagId : tagArray) {
                    if (!tagId.trim().isEmpty()) {
                        tagList.add(Integer.parseInt(tagId.trim()));
                    }
                }
                book.setTags(tagList);
            }
    
            // 处理图书图片上传
            if (image != null && !image.isEmpty()) {
                String imageName = uploadBookImage(image, request);
                book.setImage(imageName);
            } else {
                // 保持原有图片
                Book existingBook = bookService.findById(String.valueOf(book.getId()));
                if (existingBook != null) {
                    book.setImage(existingBook.getImage());
                }
            }
    
            Integer count = bookService.editBook(book);
            if (count == 0) {
                return new Result(false, "修改图书失败!");
            }
    
            // 更新标签关联
            if (book.getTags() != null) {
                bookService.removeBookTag(book.getId().toString(), null);
                for (Integer tagId : book.getTags()) {
                    bookService.addBookTag(book.getId().toString(), tagId);
                }
            }
    
            return new Result(true, "修改图书成功!");
        } catch (Exception e) {
            e.printStackTrace();
            return new Result(false, "修改图书失败!" + e.getMessage());
        }
    }

    @ResponseBody
    @RequestMapping("/returnBook")
    public  Result returnBook(String id , HttpSession session){
        User user = (User)session.getAttribute("USER_SESSION");
        boolean flag  = bookService.returnBook(id,user);
        if(flag){
            return new Result(flag,"换书确认中，请到行政中心还书");
        }else{
            return new Result(flag,"您不是该图书的借阅者，不能还书");
        }
    }

    @ResponseBody
    @RequestMapping("/returnConfirm")
    public Result returnConfirm(String id){
        boolean flag = bookService.returnConfirm(id);
        if(flag){
            return new Result(flag,"还书成功");
        }else{
            return new Result(flag,"还书失败");
        }
    }
}