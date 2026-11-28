package com.shopping.service;

import com.shopping.model.Order;
import java.util.List;

/**
 * 订单业务逻辑接口
 */
public interface OrderService {

    /**
     * 创建订单
     * @param order 订单信息
     * @return 创建成功返回订单号，失败返回null
     * @throws Exception 业务异常
     */
    String createOrder(Order order) throws Exception;

    /**
     * 从购物车创建订单（快捷方法）
     * @param userId 用户ID
     * @param shippingAddress 收货地址
     * @param receiverName 收货人姓名
     * @param receiverPhone 收货人电话
     * @return 订单号
     * @throws Exception 业务异常
     */
    String createOrderFromCart(Integer userId, String shippingAddress,
                               String receiverName, String receiverPhone) throws Exception;

    /**
     * 取消订单
     * @param orderId 订单ID
     * @return 取消成功返回true
     * @throws Exception 业务异常
     */
    boolean cancelOrder(Integer orderId) throws Exception;

    /**
     * 支付订单
     * @param orderId 订单ID
     * @param paymentType 支付方式
     * @param paymentAmount 支付金额
     * @return 支付成功返回true
     * @throws Exception 业务异常
     */
    boolean payOrder(Integer orderId, Integer paymentType, Double paymentAmount) throws Exception;

    /**
     * 发货订单
     * @param orderId 订单ID
     * @return 发货成功返回true
     * @throws Exception 业务异常
     */
    boolean shipOrder(Integer orderId) throws Exception;

    /**
     * 确认收货
     * @param orderId 订单ID
     * @return 确认成功返回true
     * @throws Exception 业务异常
     */
    boolean confirmOrder(Integer orderId) throws Exception;

    /**
     * 根据ID获取订单
     * @param orderId 订单ID
     * @return 订单对象
     * @throws Exception 业务异常
     */
    Order getOrderById(Integer orderId) throws Exception;

    /**
     * 根据订单号获取订单
     * @param orderNumber 订单号
     * @return 订单对象
     * @throws Exception 业务异常
     */
    Order getOrderByNumber(String orderNumber) throws Exception;

    /**
     * 获取用户所有订单
     * @param userId 用户ID
     * @return 订单列表
     * @throws Exception 业务异常
     */
    List<Order> getUserOrders(Integer userId) throws Exception;

    /**
     * 根据状态获取用户订单
     * @param userId 用户ID
     * @param status 订单状态
     * @return 订单列表
     * @throws Exception 业务异常
     */
    List<Order> getUserOrdersByStatus(Integer userId, Integer status) throws Exception;

    /**
     * 更新收货信息
     * @param orderId 订单ID
     * @param receiverName 收货人姓名
     * @param receiverPhone 收货人电话
     * @param shippingAddress 收货地址
     * @return 更新成功返回true
     * @throws Exception 业务异常
     */
    boolean updateShippingInfo(Integer orderId, String receiverName, String receiverPhone,
                               String shippingAddress) throws Exception;

    /**
     * 获取用户订单统计
     * @param userId 用户ID
     * @return 订单统计信息数组 [总订单数, 待付款数, 待发货数, 待收货数, 已完成数]
     * @throws Exception 业务异常
     */
    int[] getUserOrderStats(Integer userId) throws Exception;

    /**
     * 检查订单是否属于用户
     * @param orderId 订单ID
     * @param userId 用户ID
     * @return 属于返回true
     * @throws Exception 业务异常
     */
    boolean checkOrderOwnership(Integer orderId, Integer userId) throws Exception;
}