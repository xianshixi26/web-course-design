package com.shopping.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.apache.log4j.Logger;

/**
 * 身份认证过滤器
 * 拦截需要登录才能访问的请求
 * 使用 Log4j 进行日志管理，优化性能
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = "/*")
public class AuthFilter implements Filter {

    private static final Logger logger = Logger.getLogger(AuthFilter.class);

    // 不需要过滤的路径（白名单） - 使用静态常量提高效率
    private static final List<String> WHITE_LIST = Arrays.asList(
            "/login.jsp",
            "/register.jsp",
            "/login",           // 登录Servlet
            "/register",        // 注册Servlet
            "/css/",
            "/js/",
            "/images/",
            "/sounds/",
            "/index.jsp",
            "/",                 // 首页
            "/product/list",    // 商品列表（可能需要公共访问）
            "/product/detail"   // 商品详情（可能需要公共访问）
    );

    // 静态资源后缀集合
    private static final Set<String> STATIC_RESOURCE_EXTENSIONS = new HashSet<>(Arrays.asList(
            ".css", ".js", ".png", ".jpg", ".jpeg", ".gif", ".ico",
            ".svg", ".woff", ".woff2", ".ttf", ".eot", ".mp3", ".mp4",
            ".webp", ".bmp"
    ));

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        logger.info("身份认证过滤器初始化...");
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession();

        // 获取请求路径
        String requestURI = req.getRequestURI();
        String contextPath = req.getContextPath();
        String path = requestURI.substring(contextPath.length());

        // 检查是否为静态资源（性能更好）
        if (isStaticResource(path)) {
            // 静态资源直接放行，使用调试级别日志（在生产环境可关闭）
            logger.debug("放行静态资源: " + path);
            chain.doFilter(request, response);
            return;
        }


        // 检查是否为白名单路径
        boolean isWhiteList = checkWhiteList(path);

        if (isWhiteList) {
            // 白名单路径，放行
            logger.debug("放行白名单请求: " + path);
            chain.doFilter(request, response);
            return;
        } else {
            // 非白名单路径，记录信息级别日志
            logger.info("拦截到需要认证的请求: " + path);
        }

        // 检查用户是否已登录
        Object user = session.getAttribute("user");
        if (user == null) {
            // 用户未登录，重定向到登录页面
            session.setAttribute("errorMsg", "请先登录！");
            resp.sendRedirect(contextPath + "/login.jsp");
            logger.warn("用户未登录，重定向到登录页面: " + path);
            return;
        }

        // 用户已登录，放行请求
        chain.doFilter(request, response);
        System.out.println("[临时调试] 路径: " + path +
                ", 静态: " + isStaticResource(path) +
                ", 白名单: " + checkWhiteList(path));
    }

    /**
     * 检查是否为静态资源
     * @param path 请求路径
     * @return 是否为静态资源
     */
    private boolean isStaticResource(String path) {
        if (path == null || path.isEmpty()) {
            return false;
        }

        // 检查是否有静态资源后缀
        int dotIndex = path.lastIndexOf('.');
        if (dotIndex > 0) {
            String extension = path.substring(dotIndex).toLowerCase();
            return STATIC_RESOURCE_EXTENSIONS.contains(extension);
        }

        return false;
    }

    /**
     * 检查是否在白名单中
     * @param path 请求路径
     * @return 是否在白名单中
     */
    private boolean checkWhiteList(String path) {
        if (path == null || path.isEmpty()) {
            return true; // 空路径视为白名单
        }

        // 检查是否为白名单路径
        for (String whitePath : WHITE_LIST) {
            if (path.startsWith(whitePath) || path.equals(whitePath)) {
                return true;
            }
        }

        return false;
    }

    @Override
    public void destroy() {
        logger.info("身份认证过滤器销毁...");
    }
}