package com.shopping.controller;

import com.shopping.model.Cart;
import com.shopping.service.CartService;
import com.shopping.service.impl.CartServiceImpl;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;

/**
 * 购物车控制器
 */
@WebServlet("/cart")
public class CartServlet extends HttpServlet {

    private CartService cartService = new CartServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            // 默认显示购物车页面
            showCart(req, resp);
        } else {
            try {
                switch (action) {
                    case "show":
                        showCart(req, resp);
                        break;
                    case "count":
                        getCartCount(req, resp);
                        break;
                    case "total":
                        getCartTotal(req, resp);
                        break;
                    case "view":
                        viewCart(req, resp);
                        break;
                    default:
                        showCart(req, resp);
                }
            } catch (Exception e) {
                handleError(req, resp, e);
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        try {
            switch (action) {
                case "add":
                    addToCart(req, resp);
                    break;
                case "update":
                    updateCart(req, resp);
                    break;
                case "delete":
                    deleteFromCart(req, resp);
                    break;
                case "clear":
                    clearCart(req, resp);
                    break;
                case "batchUpdate":
                    batchUpdateCart(req, resp);
                    break;
                case "addItem":
                    addCartItem(req, resp);
                    break;
                default:
                    showCart(req, resp);
            }
        } catch (Exception e) {
            handleError(req, resp, e);
        }
    }

    /**
     * 显示购物车页面
     */
    private void showCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            List<Cart> cartItems = cartService.getUserCart(userId);
            double totalAmount = cartService.getCartTotalAmount(userId);

            req.setAttribute("cartItems", cartItems);
            req.setAttribute("totalAmount", totalAmount);
            req.setAttribute("itemCount", cartItems.size());

            // =====【交互效果触发点】=====
            // 购物车页面特效
            req.setAttribute("playCartSound", "true");

            req.getRequestDispatcher("/jsp/cart/cart.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("加载购物车失败", e);
        }
    }

    /**
     * AJAX方式查看购物车
     */
    private void viewCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                out.print("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            List<Cart> cartItems = cartService.getUserCart(userId);
            double totalAmount = cartService.getCartTotalAmount(userId);
            int itemCount = cartService.getCartItemCount(userId);

            StringBuilder json = new StringBuilder();
            json.append("{")
                    .append("\"success\": true,")
                    .append("\"itemCount\": ").append(itemCount).append(",")
                    .append("\"totalAmount\": ").append(totalAmount).append(",")
                    .append("\"items\": [");

            for (int i = 0; i < cartItems.size(); i++) {
                Cart cart = cartItems.get(i);
                if (i > 0) json.append(",");

                // 使用新增的方法计算
                double subtotalValue = cart.getQuantityPriceProduct(); // 或者 cart.getSubtotalDouble()
                double priceValue = cart.getPrice().doubleValue();

                json.append("{")
                        .append("\"cartId\": ").append(cart.getId()).append(",")  // 使用 getId()
                        .append("\"productId\": ").append(cart.getProductId()).append(",")
                        .append("\"quantity\": ").append(cart.getQuantity()).append(",")
                        .append("\"price\": ").append(priceValue).append(",")  // 使用 double 值
                        .append("\"subtotal\": ").append(subtotalValue)
                        .append("}");
            }

            json.append("]}");
            out.print(json.toString());
        } catch (Exception e) {
            out.print("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 添加商品到购物车（AJAX方式）
     */
    private void addCartItem(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                out.print("{\"success\": false, \"message\": \"请先登录\"}");
                return;
            }

            String productIdStr = req.getParameter("productId");
            String quantityStr = req.getParameter("quantity");

            if (productIdStr == null || productIdStr.isEmpty()) {
                out.print("{\"success\": false, \"message\": \"商品ID不能为空\"}");
                return;
            }

            int productId = Integer.parseInt(productIdStr);
            int quantity = 1;

            if (quantityStr != null && !quantityStr.isEmpty()) {
                quantity = Integer.parseInt(quantityStr);
            }

            boolean success = cartService.addToCart(userId, productId, quantity);

            if (success) {
                // 获取更新后的购物车信息
                int count = cartService.getCartItemCount(userId);
                double total = cartService.getCartTotalAmount(userId);

                out.print(String.format(
                        "{\"success\": true, \"message\": \"商品已成功添加到购物车！\", " +
                                "\"cartCount\": %d, \"cartTotal\": %.2f}",
                        count, total
                ));

                // =====【交互效果触发点】=====
                // 设置星星特效标记
                session.setAttribute("cartAddEffect", "true");
            } else {
                out.print("{\"success\": false, \"message\": \"添加商品到购物车失败\"}");
            }
        } catch (NumberFormatException e) {
            out.print("{\"success\": false, \"message\": \"参数格式错误\"}");
        } catch (Exception e) {
            out.print("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 添加商品到购物车（传统方式）
     */
    private void addToCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            String productIdStr = req.getParameter("productId");
            String quantityStr = req.getParameter("quantity");

            if (productIdStr == null || productIdStr.isEmpty()) {
                session.setAttribute("errorMsg", "商品ID不能为空");
                resp.sendRedirect(req.getContextPath() + "/product");
                return;
            }

            int productId = Integer.parseInt(productIdStr);
            int quantity = 1;

            if (quantityStr != null && !quantityStr.isEmpty()) {
                quantity = Integer.parseInt(quantityStr);
            }

            boolean success = cartService.addToCart(userId, productId, quantity);

            if (success) {
                session.setAttribute("successMsg", "商品已成功添加到购物车！");

                // =====【交互效果触发点】=====
                // 添加购物车成功特效
                session.setAttribute("cartAddEffect", "true");

                // 设置星星特效
                session.setAttribute("starEffect", "true");
                session.setAttribute("effectPosition", "cart");
            } else {
                session.setAttribute("errorMsg", "添加商品到购物车失败");
            }

            // 返回上一页或商品页
            String referer = req.getHeader("Referer");
            if (referer != null) {
                resp.sendRedirect(referer);
            } else {
                resp.sendRedirect(req.getContextPath() + "/product");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMsg", "参数格式错误");
            resp.sendRedirect(req.getContextPath() + "/product");
        } catch (Exception e) {
            session.setAttribute("errorMsg", "操作失败: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/product");
        }
    }

    /**
     * 更新购物车商品数量
     */
    private void updateCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                sendJsonError(out, "请先登录");
                return;
            }

            String cartIdStr = req.getParameter("cartId");
            String quantityStr = req.getParameter("quantity");

            if (cartIdStr == null || cartIdStr.isEmpty() ||
                    quantityStr == null || quantityStr.isEmpty()) {
                sendJsonError(out, "参数错误");
                return;
            }

            int cartId = Integer.parseInt(cartIdStr);
            int quantity = Integer.parseInt(quantityStr);

            if (quantity <= 0) {
                // 如果数量为0或负数，则删除该商品
                cartService.removeFromCart(cartId);
                sendJsonSuccess(out, "商品已移除");
                return;
            }

            boolean success = cartService.updateCartQuantity(cartId, quantity);

            if (success) {
                // 重新计算总金额
                double totalAmount = cartService.getCartTotalAmount(userId);
                sendJsonSuccess(out, "更新成功", totalAmount);
            } else {
                sendJsonError(out, "更新失败");
            }
        } catch (NumberFormatException e) {
            sendJsonError(out, "参数格式错误");
        } catch (Exception e) {
            sendJsonError(out, "操作失败: " + e.getMessage());
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 从购物车删除商品
     */
    private void deleteFromCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            String cartIdStr = req.getParameter("cartId");

            if (cartIdStr == null || cartIdStr.isEmpty()) {
                session.setAttribute("errorMsg", "购物车项ID不能为空");
                resp.sendRedirect(req.getContextPath() + "/cart");
                return;
            }

            int cartId = Integer.parseInt(cartIdStr);
            boolean success = cartService.removeFromCart(cartId);

            if (success) {
                session.setAttribute("successMsg", "商品已从购物车移除");
                // =====【交互效果触发点】=====
                session.setAttribute("removeEffect", "true");
            } else {
                session.setAttribute("errorMsg", "移除商品失败");
            }

            resp.sendRedirect(req.getContextPath() + "/cart");
        } catch (NumberFormatException e) {
            session.setAttribute("errorMsg", "参数格式错误");
            resp.sendRedirect(req.getContextPath() + "/cart");
        } catch (Exception e) {
            session.setAttribute("errorMsg", "操作失败: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    /**
     * 清空购物车
     */
    private void clearCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        try {
            boolean success = cartService.clearUserCart(userId);

            if (success) {
                session.setAttribute("successMsg", "购物车已清空");
                // =====【交互效果触发点】=====
                session.setAttribute("clearEffect", "true");
            } else {
                session.setAttribute("errorMsg", "清空购物车失败");
            }

            resp.sendRedirect(req.getContextPath() + "/cart");
        } catch (Exception e) {
            session.setAttribute("errorMsg", "操作失败: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }

    /**
     * 批量更新购物车（用于全选/反选等）
     */
    private void batchUpdateCart(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                sendJsonError(out, "请先登录");
                return;
            }

            String[] cartIds = req.getParameterValues("cartIds");
            String selected = req.getParameter("selected");

            if (cartIds == null || cartIds.length == 0 || selected == null) {
                sendJsonError(out, "参数错误");
                return;
            }

            List<Integer> cartIdList = new ArrayList<>();
            for (String cartIdStr : cartIds) {
                cartIdList.add(Integer.parseInt(cartIdStr));
            }

            boolean success = ((com.shopping.service.impl.CartServiceImpl) cartService)
                    .batchUpdateCartSelected(cartIdList, Boolean.parseBoolean(selected));

            if (success) {
                // 重新计算总金额
                double totalAmount = cartService.getCartTotalAmount(userId);
                sendJsonSuccess(out, "更新成功", totalAmount);
            } else {
                sendJsonError(out, "更新失败");
            }
        } catch (NumberFormatException e) {
            sendJsonError(out, "参数格式错误");
        } catch (Exception e) {
            sendJsonError(out, "操作失败: " + e.getMessage());
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 获取购物车商品数量（用于AJAX请求）
     */
    private void getCartCount(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                out.print("{\"count\": 0}");
                return;
            }

            int count = cartService.getCartItemCount(userId);
            out.print("{\"count\": " + count + "}");
        } catch (Exception e) {
            out.print("{\"count\": 0}");
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 获取购物车总金额（用于AJAX请求）
     */
    private void getCartTotal(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        try {
            if (userId == null) {
                out.print("{\"total\": 0}");
                return;
            }

            double total = cartService.getCartTotalAmount(userId);
            out.print("{\"total\": " + total + "}");
        } catch (Exception e) {
            out.print("{\"total\": 0}");
        } finally {
            out.flush();
            out.close();
        }
    }

    /**
     * 发送JSON格式的成功响应
     */
    private void sendJsonSuccess(PrintWriter out, String message) throws IOException {
        sendJsonSuccess(out, message, null);
    }

    private void sendJsonSuccess(PrintWriter out, String message, Object data)
            throws IOException {
        String json;
        if (data != null) {
            json = String.format("{\"success\": true, \"message\": \"%s\", \"data\": %s}",
                    message, data.toString());
        } else {
            json = String.format("{\"success\": true, \"message\": \"%s\"}", message);
        }
        out.print(json);
    }

    /**
     * 发送JSON格式的错误响应
     */
    private void sendJsonError(PrintWriter out, String message) throws IOException {
        String json = String.format("{\"success\": false, \"message\": \"%s\"}", message);
        out.print(json);
    }

    /**
     * 处理错误
     */
    private void handleError(HttpServletRequest req, HttpServletResponse resp, Exception e)
            throws IOException {
        HttpSession session = req.getSession();
        session.setAttribute("errorMsg", "操作失败: " + e.getMessage());

        // 记录错误日志
        e.printStackTrace();

        // 如果是AJAX请求，返回JSON错误
        String requestedWith = req.getHeader("X-Requested-With");
        if ("XMLHttpRequest".equals(requestedWith)) {
            resp.setContentType("application/json;charset=UTF-8");
            PrintWriter out = resp.getWriter();
            sendJsonError(out, e.getMessage());
            out.flush();
            out.close();
        } else {
            resp.sendRedirect(req.getContextPath() + "/cart");
        }
    }
}