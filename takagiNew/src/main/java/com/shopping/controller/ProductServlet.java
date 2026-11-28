package com.shopping.controller;

import com.shopping.model.Product;
import com.shopping.service.ProductService;
import com.shopping.service.impl.ProductServiceImpl;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 商品控制器
 * 处理商品相关请求：浏览、搜索、分类查询等
 */
@WebServlet("/product")
public class ProductServlet extends HttpServlet {

    private ProductService productService = new ProductServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "list":
                    listProducts(req, resp);
                    break;
                case "detail":
                    showProductDetail(req, resp);
                    break;
                case "category":
                    listByCategory(req, resp);
                    break;
                case "search":
                    searchProducts(req, resp);
                    break;
                case "hot":
                    listHotProducts(req, resp);
                    break;
                case "new":
                    listNewProducts(req, resp);
                    break;
                default:
                    listProducts(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "操作失败: " + e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
        }
    }

    /**
     * 列出所有商品（主页）
     */
    private void listProducts(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        // 获取页码参数
        int page = 1;
        int pageSize = 12;

        try {
            page = Integer.parseInt(req.getParameter("page"));
        } catch (NumberFormatException e) {
            // 使用默认值
        }

        try {
            pageSize = Integer.parseInt(req.getParameter("pageSize"));
        } catch (NumberFormatException e) {
            // 使用默认值
        }

        // 获取商品数据
        List<Product> products = productService.getProductsByPage(page, pageSize);
        long totalCount = productService.getProductCount();
        int totalPages = (int) Math.ceil(totalCount * 1.0 / pageSize);

        // 获取热门商品（侧边栏显示）
        List<Product> hotProducts = productService.getHotProducts(5);

        // 设置请求属性
        req.setAttribute("products", products);
        req.setAttribute("hotProducts", hotProducts);
        req.setAttribute("currentPage", page);
        req.setAttribute("pageSize", pageSize);
        req.setAttribute("totalCount", totalCount);
        req.setAttribute("totalPages", totalPages);

        // 转发到商品列表页面
        req.getRequestDispatcher("/jsp/product/list.jsp").forward(req, resp);
    }

    /**
     * 显示商品详情
     */
    private void showProductDetail(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        String productIdStr = req.getParameter("id");

        if (productIdStr == null || productIdStr.isEmpty()) {
            req.setAttribute("errorMsg", "商品ID不能为空");
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
            return;
        }

        try {
            int productId = Integer.parseInt(productIdStr);
            Product product = productService.getProductById(productId);

            if (product == null) {
                req.setAttribute("errorMsg", "商品不存在");
                req.getRequestDispatcher("/error.jsp").forward(req, resp);
                return;
            }

            // 获取相关商品（同分类）
            List<Product> relatedProducts = productService.getProductsByCategory(product.getCategoryId());

            req.setAttribute("product", product);
            req.setAttribute("relatedProducts", relatedProducts);

            // =====【交互效果触发点】=====
            // 这里设置一个标志，告诉JSP页面可以播放商品详情页面的特殊音效
            HttpSession session = req.getSession();
            session.setAttribute("playProductDetailSound", "true");

            req.getRequestDispatcher("/jsp/product/detail.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "商品ID格式错误");
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
        }
    }

    /**
     * 按分类列出商品
     */
    private void listByCategory(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        String categoryIdStr = req.getParameter("categoryId");

        if (categoryIdStr == null || categoryIdStr.isEmpty()) {
            listProducts(req, resp);
            return;
        }

        try {
            int categoryId = Integer.parseInt(categoryIdStr);
            List<Product> products = productService.getProductsByCategory(categoryId);

            // 获取热门商品
            List<Product> hotProducts = productService.getHotProducts(5);

            req.setAttribute("products", products);
            req.setAttribute("hotProducts", hotProducts);
            req.setAttribute("categoryId", categoryId);

            // =====【交互效果触发点】=====
            // 分类页面跳转音效
            req.setAttribute("playCategorySound", "true");

            req.getRequestDispatcher("/jsp/product/category.jsp").forward(req, resp);

        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "分类ID格式错误");
            req.getRequestDispatcher("/error.jsp").forward(req, resp);
        }
    }

    /**
     * 搜索商品
     */
    private void searchProducts(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        String keyword = req.getParameter("keyword");

        if (keyword == null || keyword.trim().isEmpty()) {
            listProducts(req, resp);
            return;
        }

        keyword = keyword.trim();
        List<Product> products = productService.searchProducts(keyword);

        // 获取热门商品
        List<Product> hotProducts = productService.getHotProducts(5);

        req.setAttribute("products", products);
        req.setAttribute("hotProducts", hotProducts);
        req.setAttribute("keyword", keyword);
        req.setAttribute("searchCount", products.size());

        // =====【交互效果触发点】=====
        // 搜索成功音效
        if (!products.isEmpty()) {
            req.setAttribute("playSearchSound", "true");
        }

        req.getRequestDispatcher("/jsp/product/search.jsp").forward(req, resp);
    }

    /**
     * 列出热门商品
     */
    private void listHotProducts(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        List<Product> hotProducts = productService.getHotProducts(20);

        req.setAttribute("products", hotProducts);
        req.setAttribute("listType", "hot");

        req.getRequestDispatcher("/jsp/product/list.jsp").forward(req, resp);
    }

    /**
     * 列出新品
     */
    private void listNewProducts(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        List<Product> newProducts = productService.getNewProducts(20);

        req.setAttribute("products", newProducts);
        req.setAttribute("listType", "new");

        req.getRequestDispatcher("/jsp/product/list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}