package com.shopping.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.annotation.WebInitParam;
import java.io.IOException;

import org.apache.log4j.Logger;

/**
 * 字符编码过滤器
 * 统一设置请求和响应的编码
 * 使用 Log4j 进行日志管理
 */
@WebFilter(
        filterName = "EncodingFilter",
        urlPatterns = "/*",
        initParams = {
                @WebInitParam(name = "encoding", value = "UTF-8"),
                @WebInitParam(name = "contentType", value = "text/html;charset=UTF-8")
        }
)
public class EncodingFilter implements Filter {

    private static final Logger logger = Logger.getLogger(EncodingFilter.class);

    private String encoding = "UTF-8";
    private String contentType = "text/html;charset=UTF-8";

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        String encodingParam = filterConfig.getInitParameter("encoding");
        String contentTypeParam = filterConfig.getInitParameter("contentType");

        if (encodingParam != null) {
            encoding = encodingParam;
        }
        if (contentTypeParam != null) {
            contentType = contentTypeParam;
        }

        logger.info("字符编码过滤器初始化 - 编码: " + encoding + ", 内容类型: " + contentType);
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        // 设置请求编码
        request.setCharacterEncoding(encoding);
        // 设置响应编码
        response.setCharacterEncoding(encoding);
        response.setContentType(contentType);

        // 记录调试信息
        logger.debug("设置请求/响应编码为: " + encoding);

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
        logger.info("字符编码过滤器销毁...");
    }
}