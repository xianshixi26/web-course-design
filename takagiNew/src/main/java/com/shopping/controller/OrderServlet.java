package com.shopping.controller;

import com.shopping.model.Order;
import com.shopping.service.OrderService;
import com.shopping.service.impl.OrderServiceImpl;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 订单控制器
 */
@WebServlet("/order")
public class OrderServlet extends HttpServlet {

    private OrderService orderService = new OrderServiceImpl();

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
                    listOrders(req, resp);
                    break;
                case "detail":
                    showOrderDetail(req, resp);
                    break;
                case "checkout":
                    checkout(req, resp);
                    break;
                case "confirm":
                    confirmOrder(req, resp);
                    break;
                case "cancel":
                    cancelOrder(req, resp);
                    break;
                case "pay":
                    showPayPage(req, resp);
                    break;
                default:
                    listOrders(req, resp);
            }
        } catch (Exception e) {
            handleError(req, resp, e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String action = req.getParameter("action");

        if (action == null) {
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        try {
            switch (action) {
                case "create":
                    createOrder(req, resp);
                    break;
                case "pay":
                    payOrder(req, resp);
                    break;
                case "updateAddress":
                    updateShippingAddress(req, resp);
                    break;
                default:
                    resp.sendRedirect(req.getContextPath() + "/order");
            }
        } catch (Exception e) {
            handleError(req, resp, e);
        }
    }

    /**
     * 列出用户所有订单
     */
    private void listOrders(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String statusStr = req.getParameter("status");
        List<Order> orders;

        if (statusStr != null && !statusStr.isEmpty()) {
            int status = Integer.parseInt(statusStr);
            orders = orderService.getUserOrdersByStatus(userId, status);
            req.setAttribute("statusFilter", status);
        } else {
            orders = orderService.getUserOrders(userId);
        }

        // 获取订单统计
        int[] orderStats = orderService.getUserOrderStats(userId);

        req.setAttribute("orders", orders);
        req.setAttribute("orderStats", orderStats);

        // =====【交互效果触发点】=====
        // 订单页面音效
        req.setAttribute("playOrderSound", "true");

        req.getRequestDispatcher("/jsp/order/list.jsp").forward(req, resp);
    }

    /**
     * 显示订单详情
     */
    private void showOrderDetail(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");

        if (orderIdStr == null || orderIdStr.isEmpty()) {
            session.setAttribute("errorMsg", "订单ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权查看此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        Order order = orderService.getOrderById(orderId);

        if (order == null) {
            session.setAttribute("errorMsg", "订单不存在");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        req.setAttribute("order", order);
        req.getRequestDispatcher("/jsp/order/detail.jsp").forward(req, resp);
    }

    /**
     * 结算页面
     */
    private void checkout(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // 检查购物车中是否有选中的商品
        com.shopping.service.CartService cartService =
                new com.shopping.service.impl.CartServiceImpl();
        List<com.shopping.model.Cart> cartItems =
                ((com.shopping.service.impl.CartServiceImpl) cartService).getUserSelectedCart(userId);

        if (cartItems == null || cartItems.isEmpty()) {
            session.setAttribute("errorMsg", "请先在购物车中选择要购买的商品");
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // 计算总金额
        double totalAmount = cartService.getCartTotalAmount(userId);

        req.setAttribute("cartItems", cartItems);
        req.setAttribute("totalAmount", totalAmount);

        // =====【交互效果触发点】=====
        // 结算页面特效
        req.setAttribute("playCheckoutSound", "true");

        req.getRequestDispatcher("/jsp/order/checkout.jsp").forward(req, resp);
    }

    /**
     * 创建订单
     */
    private void createOrder(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String receiverName = req.getParameter("receiverName");
        String receiverPhone = req.getParameter("receiverPhone");
        String shippingAddress = req.getParameter("shippingAddress");
        String paymentTypeStr = req.getParameter("paymentType");

        // 参数验证
        if (receiverName == null || receiverName.trim().isEmpty() ||
                receiverPhone == null || receiverPhone.trim().isEmpty() ||
                shippingAddress == null || shippingAddress.trim().isEmpty()) {
            session.setAttribute("errorMsg", "收货信息不能为空");
            resp.sendRedirect(req.getContextPath() + "/order?action=checkout");
            return;
        }

        int paymentType = 1; // 默认支付宝
        if (paymentTypeStr != null && !paymentTypeStr.isEmpty()) {
            paymentType = Integer.parseInt(paymentTypeStr);
        }

        // 创建订单
        String orderNumber = orderService.createOrderFromCart(userId,
                shippingAddress, receiverName, receiverPhone);

        if (orderNumber == null) {
            session.setAttribute("errorMsg", "创建订单失败，请稍后重试");
            resp.sendRedirect(req.getContextPath() + "/order?action=checkout");
            return;
        }

        // 创建成功，跳转到订单详情页
        session.setAttribute("successMsg", "订单创建成功！订单号：" + orderNumber);

        // =====【交互效果触发点】=====
        // 订单创建成功特效
        session.setAttribute("orderCreatedEffect", "true");

        resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" +
                getOrderIdByNumber(orderNumber));
    }

    /**
     * 显示支付页面
     */
    private void showPayPage(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");

        if (orderIdStr == null || orderIdStr.isEmpty()) {
            session.setAttribute("errorMsg", "订单ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权操作此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        Order order = orderService.getOrderById(orderId);

        if (order == null) {
            session.setAttribute("errorMsg", "订单不存在");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        // 只有待付款订单可以支付
        if (order.getStatus() != 0) {
            session.setAttribute("errorMsg", "订单状态不允许支付");
            resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" + orderId);
            return;
        }

        req.setAttribute("order", order);
        req.getRequestDispatcher("/jsp/order/pay.jsp").forward(req, resp);
    }

    /**
     * 支付订单
     */
    private void payOrder(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");
        String paymentTypeStr = req.getParameter("paymentType");
        String paymentAmountStr = req.getParameter("paymentAmount");

        if (orderIdStr == null || orderIdStr.isEmpty() ||
                paymentTypeStr == null || paymentTypeStr.isEmpty() ||
                paymentAmountStr == null || paymentAmountStr.isEmpty()) {
            session.setAttribute("errorMsg", "支付参数不完整");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);
        int paymentType = Integer.parseInt(paymentTypeStr);
        double paymentAmount = Double.parseDouble(paymentAmountStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权操作此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        // 支付订单
        boolean success = orderService.payOrder(orderId, paymentType, paymentAmount);

        if (success) {
            session.setAttribute("successMsg", "支付成功！");

            // =====【交互效果触发点】=====
            // 支付成功特效
            session.setAttribute("paymentSuccessEffect", "true");
        } else {
            session.setAttribute("errorMsg", "支付失败，请稍后重试");
        }

        resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" + orderId);
    }

    /**
     * 确认收货
     */
    private void confirmOrder(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");

        if (orderIdStr == null || orderIdStr.isEmpty()) {
            session.setAttribute("errorMsg", "订单ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权操作此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        // 确认收货
        boolean success = orderService.confirmOrder(orderId);

        if (success) {
            session.setAttribute("successMsg", "确认收货成功！");
        } else {
            session.setAttribute("errorMsg", "确认收货失败，请检查订单状态");
        }

        resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" + orderId);
    }

    /**
     * 取消订单
     */
    private void cancelOrder(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");

        if (orderIdStr == null || orderIdStr.isEmpty()) {
            session.setAttribute("errorMsg", "订单ID不能为空");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权操作此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        // 取消订单
        boolean success = orderService.cancelOrder(orderId);

        if (success) {
            session.setAttribute("successMsg", "订单已取消");
        } else {
            session.setAttribute("errorMsg", "取消订单失败，请检查订单状态");
        }

        resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" + orderId);
    }

    /**
     * 更新收货地址
     */
    private void updateShippingAddress(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("userId");

        if (userId == null) {
            session.setAttribute("errorMsg", "请先登录");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");
        String receiverName = req.getParameter("receiverName");
        String receiverPhone = req.getParameter("receiverPhone");
        String shippingAddress = req.getParameter("shippingAddress");

        if (orderIdStr == null || orderIdStr.isEmpty() ||
                receiverName == null || receiverName.trim().isEmpty() ||
                receiverPhone == null || receiverPhone.trim().isEmpty() ||
                shippingAddress == null || shippingAddress.trim().isEmpty()) {
            session.setAttribute("errorMsg", "参数不完整");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);

        // 验证订单所有权
        if (!orderService.checkOrderOwnership(orderId, userId)) {
            session.setAttribute("errorMsg", "无权操作此订单");
            resp.sendRedirect(req.getContextPath() + "/order");
            return;
        }

        // 更新收货信息
        boolean success = orderService.updateShippingInfo(orderId,
                receiverName, receiverPhone, shippingAddress);

        if (success) {
            session.setAttribute("successMsg", "收货信息更新成功");
        } else {
            session.setAttribute("errorMsg", "更新失败，请检查订单状态");
        }

        resp.sendRedirect(req.getContextPath() + "/order?action=detail&orderId=" + orderId);
    }

    /**
     * 根据订单号获取订单ID
     */
    private int getOrderIdByNumber(String orderNumber) throws Exception {
        Order order = orderService.getOrderByNumber(orderNumber);
        return order != null ? order.getOrderId() : 0;
    }

    /**
     * 处理错误
     */
    private void handleError(HttpServletRequest req, HttpServletResponse resp, Exception e)
            throws IOException {
        HttpSession session = req.getSession();
        session.setAttribute("errorMsg", "操作失败: " + e.getMessage());
        resp.sendRedirect(req.getContextPath() + "/error.jsp");
    }
}