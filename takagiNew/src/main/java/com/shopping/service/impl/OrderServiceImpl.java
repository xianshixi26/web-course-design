package com.shopping.service.impl;

import com.shopping.dao.OrderDAO;
import com.shopping.dao.impl.OrderDAOImpl;
import com.shopping.model.Cart;
import com.shopping.model.Order;
import com.shopping.model.OrderDetail;
import com.shopping.service.CartService;
import com.shopping.service.OrderService;
import com.shopping.service.ProductService;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 订单业务逻辑实现类
 */
public class OrderServiceImpl implements OrderService {

    private OrderDAO orderDAO = new OrderDAOImpl();
    private CartService cartService = new CartServiceImpl();
    private ProductService productService = new ProductServiceImpl();

    @Override
    public String createOrder(Order order) throws Exception {
        // 1. 参数校验
        if (order == null || order.getUserId() == null || order.getUserId() <= 0) {
            throw new IllegalArgumentException("订单信息不完整");
        }

        // 2. 获取用户选中的购物车项
        List<Cart> selectedCarts = ((CartServiceImpl) cartService).getUserSelectedCart(order.getUserId());
        if (selectedCarts == null || selectedCarts.isEmpty()) {
            throw new RuntimeException("请选择要购买的商品");
        }

        // 3. 计算总金额和创建订单详情
        BigDecimal totalAmount = BigDecimal.ZERO;
        List<OrderDetail> orderDetails = new ArrayList<>();

        for (Cart cart : selectedCarts) {
            // 检查库存
            boolean hasStock = productService.checkStock(cart.getProductId(), cart.getQuantity());
            if (!hasStock) {
                throw new RuntimeException("商品 '" + cart.getProduct().getProductName() + "' 库存不足");
            }

            // 创建订单详情
            OrderDetail detail = new OrderDetail();
            detail.setProductId(cart.getProductId());
            detail.setProductName(cart.getProduct().getProductName());
            detail.setProductPrice(cart.getProduct().getPrice());
            detail.setQuantity(cart.getQuantity());
            detail.setSubtotal(cart.getSubtotal());
            detail.setProductImage(cart.getProduct().getMainImage());

            orderDetails.add(detail);
            totalAmount = totalAmount.add(cart.getSubtotal());
        }

        // 4. 设置订单信息
        order.setOrderDetails(orderDetails);
        order.setTotalAmount(totalAmount);
        order.setPaymentAmount(totalAmount); // 默认支付金额等于总金额

        // 设置默认值
        if (order.getStatus() == null) {
            order.setStatus(0); // 待付款
        }
        if (order.getPaymentType() == null) {
            order.setPaymentType(1); // 默认支付宝支付
        }
        if (order.getCreateTime() == null) {
            order.setCreateTime(new Date());
        }

        // 5. 保存订单到数据库
        int result = orderDAO.insert(order);
        if (result > 0) {
            // 6. 减少商品库存
            for (Cart cart : selectedCarts) {
                productService.reduceStock(cart.getProductId(), cart.getQuantity());
            }

            // 7. 清空已购买的购物车项
            List<Integer> cartIds = new ArrayList<>();
            for (Cart cart : selectedCarts) {
                cartIds.add(cart.getCartId());
            }
            cartService.batchDeleteCartItems(cartIds);

            return order.getOrderNumber();
        }

        return null;
    }

    @Override
    public String createOrderFromCart(Integer userId, String shippingAddress,
                                      String receiverName, String receiverPhone) throws Exception {
        Order order = new Order();
        order.setUserId(userId);
        order.setShippingAddress(shippingAddress);
        order.setReceiverName(receiverName);
        order.setReceiverPhone(receiverPhone);

        // 设置默认值
        order.setStatus(0); // 待付款
        order.setPaymentType(1); // 默认支付宝支付
        order.setCreateTime(new Date());

        return createOrder(order);
    }

    @Override
    public boolean cancelOrder(Integer orderId) throws Exception {
        // 1. 参数校验
        if (orderId == null || orderId <= 0) {
            throw new IllegalArgumentException("订单ID无效");
        }

        // 2. 获取订单信息
        Order order = orderDAO.findById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        // 3. 检查订单状态（只有待付款的订单可以取消）
        if (order.getStatus() != 0) {
            throw new RuntimeException("只有待付款的订单可以取消");
        }

        // 4. 更新订单状态为已取消
        int result = orderDAO.updateStatus(orderId, 4); // 4=已取消

        // 5. 恢复库存（如果订单中有商品）
        if (result > 0 && order.getOrderDetails() != null) {
            for (OrderDetail detail : order.getOrderDetails()) {
                // 注意：这里应该增加库存，但ProductService只有减少库存的方法
                // 可以新增一个increaseStock方法，这里暂时不实现
            }
        }

        return result > 0;
    }

    @Override
    public boolean payOrder(Integer orderId, Integer paymentType, Double paymentAmount) throws Exception {
        // 1. 参数校验
        if (orderId == null || orderId <= 0 || paymentType == null || paymentAmount == null) {
            throw new IllegalArgumentException("参数无效");
        }

        // 2. 获取订单信息
        Order order = orderDAO.findById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        // 3. 检查订单状态（只有待付款的订单可以支付）
        if (order.getStatus() != 0) {
            throw new RuntimeException("订单状态不允许支付");
        }

        // 4. 更新支付信息和状态
        int result = orderDAO.updatePayment(orderId, paymentType, paymentAmount);
        return result > 0;
    }

    @Override
    public boolean shipOrder(Integer orderId) throws Exception {
        // 1. 参数校验
        if (orderId == null || orderId <= 0) {
            throw new IllegalArgumentException("订单ID无效");
        }

        // 2. 获取订单信息
        Order order = orderDAO.findById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        // 3. 检查订单状态（只有已付款的订单可以发货）
        if (order.getStatus() != 1) {
            throw new RuntimeException("只有已付款的订单可以发货");
        }

        // 4. 更新订单状态为已发货
        int result = orderDAO.updateStatus(orderId, 2); // 2=已发货
        return result > 0;
    }

    @Override
    public boolean confirmOrder(Integer orderId) throws Exception {
        // 1. 参数校验
        if (orderId == null || orderId <= 0) {
            throw new IllegalArgumentException("订单ID无效");
        }

        // 2. 获取订单信息
        Order order = orderDAO.findById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        // 3. 检查订单状态（只有已发货的订单可以确认收货）
        if (order.getStatus() != 2) {
            throw new RuntimeException("只有已发货的订单可以确认收货");
        }

        // 4. 更新订单状态为已完成
        int result = orderDAO.updateStatus(orderId, 3); // 3=已完成

        // 5. 增加商品销量
        if (result > 0 && order.getOrderDetails() != null) {
            for (OrderDetail detail : order.getOrderDetails()) {
                productService.increaseSold(detail.getProductId(), detail.getQuantity());
            }
        }

        return result > 0;
    }

    @Override
    public Order getOrderById(Integer orderId) throws Exception {
        if (orderId == null || orderId <= 0) {
            throw new IllegalArgumentException("订单ID无效");
        }

        return orderDAO.findById(orderId);
    }

    @Override
    public Order getOrderByNumber(String orderNumber) throws Exception {
        if (orderNumber == null || orderNumber.trim().isEmpty()) {
            throw new IllegalArgumentException("订单号不能为空");
        }

        return orderDAO.findByOrderNumber(orderNumber.trim());
    }

    @Override
    public List<Order> getUserOrders(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return orderDAO.findByUserId(userId);
    }

    @Override
    public List<Order> getUserOrdersByStatus(Integer userId, Integer status) throws Exception {
        if (userId == null || userId <= 0 || status == null) {
            throw new IllegalArgumentException("参数无效");
        }

        return orderDAO.findByUserAndStatus(userId, status);
    }

    @Override
    public boolean updateShippingInfo(Integer orderId, String receiverName, String receiverPhone,
                                      String shippingAddress) throws Exception {
        if (orderId == null || orderId <= 0 || receiverName == null || receiverPhone == null ||
                shippingAddress == null) {
            throw new IllegalArgumentException("参数无效");
        }

        // 检查订单是否属于待付款或已付款状态（可以修改收货信息）
        Order order = orderDAO.findById(orderId);
        if (order == null) {
            throw new RuntimeException("订单不存在");
        }

        if (order.getStatus() > 1) { // 已发货或之后的订单不能修改收货信息
            throw new RuntimeException("订单已发货，不能修改收货信息");
        }

        int result = orderDAO.updateShippingInfo(orderId, receiverName, receiverPhone, shippingAddress);
        return result > 0;
    }

    @Override
    public int[] getUserOrderStats(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return orderDAO.getUserOrderStats(userId);
    }

    @Override
    public boolean checkOrderOwnership(Integer orderId, Integer userId) throws Exception {
        if (orderId == null || userId == null) {
            return false;
        }

        Order order = orderDAO.findById(orderId);
        return order != null && order.getUserId().equals(userId);
    }

    /**
     * 从购物车创建订单（快捷方法）- 已经通过接口实现
     * 注意：这个方法已经作为接口方法实现，此处保留供参考
     */
    public String createOrderFromCartQuick(Integer userId, String shippingAddress,
                                           String receiverName, String receiverPhone) throws Exception {
        // 这个方法与接口方法功能相同，但名称不同
        // 实际应该使用接口定义的方法
        return createOrderFromCart(userId, shippingAddress, receiverName, receiverPhone);
    }

    /**
     * 检查库存是否足够
     * @param order 订单
     * @return 库存足够返回true
     * @throws Exception 业务异常
     */
    private boolean checkStockForOrder(Order order) throws Exception {
        if (order == null || order.getOrderDetails() == null) {
            return false;
        }

        for (OrderDetail detail : order.getOrderDetails()) {
            boolean hasStock = productService.checkStock(detail.getProductId(), detail.getQuantity());
            if (!hasStock) {
                return false;
            }
        }
        return true;
    }

    /**
     * 获取订单总金额
     * @param orderDetails 订单详情列表
     * @return 总金额
     */
    private BigDecimal calculateTotalAmount(List<OrderDetail> orderDetails) {
        if (orderDetails == null || orderDetails.isEmpty()) {
            return BigDecimal.ZERO;
        }

        BigDecimal total = BigDecimal.ZERO;
        for (OrderDetail detail : orderDetails) {
            total = total.add(detail.getSubtotal());
        }
        return total;
    }
}