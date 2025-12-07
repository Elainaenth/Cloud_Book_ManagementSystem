//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package fanyanzhi.config;

import fanyanzhi.interceptor.ResourcesInterceptor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.*;
import org.springframework.web.multipart.commons.CommonsMultipartResolver;
import org.springframework.web.servlet.DispatcherServlet;
import org.springframework.web.servlet.config.annotation.DefaultServletHandlerConfigurer;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ViewResolverRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.support.AbstractAnnotationConfigDispatcherServletInitializer;

import javax.servlet.ServletRegistration;
import java.util.List;

/**
 * Spring MVC配置类 - 负责Web层的配置管理
 * 这是Spring MVC子容器的配置，专门处理Web相关的组件
 */
@Configuration  // 标识这是一个Spring配置类
@PropertySource({"classpath:ignoreUrl.properties"})  // 加载忽略URL的配置文件
@ComponentScan({"fanyanzhi.controller"})  // 扫描Controller包，自动注册控制器组件
@EnableWebMvc  // 启用Spring MVC框架，替代传统的XML配置
public class SpringMvcConfig implements WebMvcConfigurer {

    /**
     * 从属性文件读取忽略URL列表
     * 格式：ignoreUrl=/login,/register,/css/**,/js/**,/img/**
     */
    @Value("#{'${ignoreUrl}'.split(',')}")
    private List<String> ignoreUrl;

    /**
     * 文件上传解析器配置
     * 用于处理表单中的文件上传请求（如图书封面图片上传）
     * @return CommonsMultipartResolver实例
     */
    @Bean
    public CommonsMultipartResolver multipartResolver() {
        CommonsMultipartResolver resolver = new CommonsMultipartResolver();
        resolver.setDefaultEncoding("UTF-8");  // 设置默认字符编码
        resolver.setMaxUploadSize(8172000L);   // 设置最大上传文件大小（约8MB）
        resolver.setMaxInMemorySize(40960);    // 设置内存缓冲区大小
        return resolver;
    }

    /**
     * 资源拦截器Bean定义
     * 用于权限控制和资源访问控制
     * @return ResourcesInterceptor实例
     */
    @Bean
    public ResourcesInterceptor resourcesInterceptor() {
        return new ResourcesInterceptor(this.ignoreUrl);
    }

    /**
     * 注册拦截器
     * 配置拦截器的拦截路径和排除路径
     * @param registry 拦截器注册器
     */
    public void addInterceptors(InterceptorRegistry registry) {
        // 添加资源拦截器，拦截所有请求，但排除静态资源
        registry.addInterceptor(this.resourcesInterceptor())
                .addPathPatterns(new String[]{"/**"})  // 拦截所有路径
                .excludePathPatterns(new String[]{"/css/**", "/js/**", "/img/**"});  // 排除静态资源
    }

    /**
     * 配置默认Servlet处理
     * 允许静态资源通过默认Servlet访问
     * @param configurer 默认Servlet配置器
     */
    public void configureDefaultServletHandling(DefaultServletHandlerConfigurer configurer) {
        configurer.enable();  // 启用默认Servlet处理静态资源
    }

    /**
     * 配置视图解析器
     * 设置JSP页面的路径规则
     * @param registry 视图解析器注册器
     */
    public void configureViewResolvers(ViewResolverRegistry registry) {
        // 配置JSP视图解析：前缀为/admin/，后缀为.jsp
        // 例如：返回"books"会解析为"/admin/books.jsp"
        registry.jsp("/admin/", ".jsp");
    }
}
