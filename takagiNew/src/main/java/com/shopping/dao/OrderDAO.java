package com.shopping.dao;

import com.shopping.model.Order;
import java.util.List;

/**
 * 订单数据访问接口
 */
public interface OrderDAO extends BaseDAO<Order> {

    /**
     * 根据订单号查询订单
     * @param orderNumber 订单号
     * @return 订单对象
     * @throws Exception 数据库操作异常
     */
    Order findByOrderNumber(String orderNumber) throws Exception;

    /**
     * 根据用户ID查询订单
     * @param userId 用户ID
     * @return 订单列表
     * @throws Exception 数据库操作异常
     */
    List<Order> findByUserId(Integer userId) throws Exception;

    /**
     * 根据状态查询订单
     * @param status 订单状态
     * @return 订单列表
     * @throws Exception 数据库操作异常
     */
    List<Order> findByStatus(Integer status) throws Exception;

    /**
     * 根据用户ID和状态查询订单
     * @param userId 用户ID
     * @param status 订单状态
     * @return 订单列表
     * @throws Exception 数据库操作异常
     */
    List<Order> findByUserAndStatus(Integer userId, Integer status) throws Exception;

    /**
     * 更新订单状态
     * @param orderId 订单ID
     * @param status 新状态
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateStatus(Integer orderId, Integer status) throws Exception;

    /**
     * 更新支付信息
     * @param orderId 订单ID
     * @param paymentType 支付方式
     * @param paymentAmount 支付金额
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updatePayment(Integer orderId, Integer paymentType, Double paymentAmount) throws Exception;

    /**
     * 更新收货信息
     * @param orderId 订单ID
     * @param receiverName 收货人姓名
     * @param receiverPhone 收货人电话
     * @param shippingAddress 收货地址
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateShippingInfo(Integer orderId, String receiverName, String receiverPhone,
                           String shippingAddress) throws Exception;

    /**
     * 生成订单号
     * @return 订单号
     * @throws Exception 数据库操作异常
     */
    String generateOrderNumber() throws Exception;

    /**
     * 获取用户订单统计
     * @param userId 用户ID
     * @return 订单统计信息数组 [总订单数, 待付款数, 待发货数, 待收货数]
     * @throws Exception 数据库操作异常
     */
    int[] getUserOrderStats(Integer userId) throws Exception;
}