package com.shopping.dao.impl;

import com.shopping.dao.OrderDAO;
import com.shopping.model.Order;
import com.shopping.model.OrderDetail;
import com.shopping.util.JDBCUtil;
import com.shopping.util.StringUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 订单数据访问实现类
 */
public class OrderDAOImpl implements OrderDAO {

    @Override
    public int insert(Order order) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            // 开启事务
            JDBCUtil.beginTransaction(conn);

            // 1. 插入订单主表
            String sql = "INSERT INTO orders(order_number, user_id, total_amount, payment_amount, " +
                    "payment_type, status, shipping_address, receiver_name, receiver_phone) " +
                    "VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            // 生成订单号
            String orderNumber = generateOrderNumber();

            pstmt.setString(1, orderNumber);
            pstmt.setInt(2, order.getUserId());
            pstmt.setBigDecimal(3, order.getTotalAmount());
            pstmt.setBigDecimal(4, order.getPaymentAmount());
            pstmt.setInt(5, order.getPaymentType());
            pstmt.setInt(6, order.getStatus());
            pstmt.setString(7, order.getShippingAddress());
            pstmt.setString(8, order.getReceiverName());
            pstmt.setString(9, order.getReceiverPhone());

            int result = pstmt.executeUpdate();

            if (result <= 0) {
                JDBCUtil.rollbackTransaction(conn);
                return 0;
            }

            // 获取自增主键
            int orderId = 0;
            rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                orderId = rs.getInt(1);
                order.setOrderId(orderId);
                order.setOrderNumber(orderNumber);
            }
            rs.close();
            pstmt.close();

            // 2. 插入订单详情（购物车项）
            if (order.getOrderDetails() != null && !order.getOrderDetails().isEmpty()) {
                String detailSql = "INSERT INTO order_detail(order_id, product_id, product_name, " +
                        "product_price, quantity, subtotal, product_image) " +
                        "VALUES(?, ?, ?, ?, ?, ?, ?)";
                pstmt = conn.prepareStatement(detailSql);

                for (OrderDetail detail : order.getOrderDetails()) {
                    pstmt.setInt(1, orderId);
                    pstmt.setInt(2, detail.getProductId());
                    pstmt.setString(3, detail.getProductName());
                    pstmt.setBigDecimal(4, detail.getProductPrice());
                    pstmt.setInt(5, detail.getQuantity());
                    pstmt.setBigDecimal(6, detail.getSubtotal());
                    pstmt.setString(7, detail.getProductImage());
                    pstmt.addBatch();
                }

                int[] batchResults = pstmt.executeBatch();
                for (int batchResult : batchResults) {
                    if (batchResult <= 0) {
                        JDBCUtil.rollbackTransaction(conn);
                        return 0;
                    }
                }
            }

            // 提交事务
            JDBCUtil.commitTransaction(conn);
            return 1;

        } catch (SQLException e) {
            JDBCUtil.rollbackTransaction(conn);
            throw new Exception("创建订单失败: " + e.getMessage());
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int deleteById(Object id) throws Exception {
        // 订单通常不删除，只做状态变更
        return 0;
    }

    @Override
    public int update(Order order) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE orders SET shipping_address=?, receiver_name=?, " +
                    "receiver_phone=?, status=? WHERE order_id=?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, order.getShippingAddress());
            pstmt.setString(2, order.getReceiverName());
            pstmt.setString(3, order.getReceiverPhone());
            pstmt.setInt(4, order.getStatus());
            pstmt.setInt(5, order.getOrderId());

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public Order findById(Object id) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            // 查询订单主信息
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "WHERE o.order_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                Order order = mapResultSetToOrder(rs);

                // 查询订单详情
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                return order;
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public Order findByOrderNumber(String orderNumber) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "WHERE o.order_number = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, orderNumber);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                return order;
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Order> findAll() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orderList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "ORDER BY o.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                orderList.add(order);
            }
            return orderList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Order> findByUserId(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orderList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "WHERE o.user_id = ? ORDER BY o.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                orderList.add(order);
            }
            return orderList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Order> findByStatus(Integer status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orderList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "WHERE o.status = ? ORDER BY o.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                orderList.add(order);
            }
            return orderList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Order> findByUserAndStatus(Integer userId, Integer status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orderList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "WHERE o.user_id = ? AND o.status = ? ORDER BY o.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, status);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                orderList.add(order);
            }
            return orderList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int updateStatus(Integer orderId, Integer status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE orders SET status = ?";

            // 根据状态更新对应的时间字段
            if (status == 1) { // 已付款
                sql += ", pay_time = NOW()";
            } else if (status == 2) { // 已发货
                sql += ", shipping_time = NOW()";
            } else if (status == 3) { // 已完成
                sql += ", complete_time = NOW()";
            }

            sql += " WHERE order_id = ?";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);
            pstmt.setInt(2, orderId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int updatePayment(Integer orderId, Integer paymentType, Double paymentAmount) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE orders SET payment_type = ?, payment_amount = ?, " +
                    "pay_time = NOW(), status = 1 WHERE order_id = ?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, paymentType);
            pstmt.setDouble(2, paymentAmount);
            pstmt.setInt(3, orderId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int updateShippingInfo(Integer orderId, String receiverName, String receiverPhone,
                                  String shippingAddress) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE orders SET receiver_name = ?, receiver_phone = ?, " +
                    "shipping_address = ? WHERE order_id = ?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, receiverName);
            pstmt.setString(2, receiverPhone);
            pstmt.setString(3, shippingAddress);
            pstmt.setInt(4, orderId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public String generateOrderNumber() throws Exception {
        // 使用工具类生成订单号
        return StringUtil.generateOrderNumber();
    }

    @Override
    public int[] getUserOrderStats(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT " +
                    "COUNT(*) as total, " +
                    "SUM(CASE WHEN status = 0 THEN 1 ELSE 0 END) as pending, " +
                    "SUM(CASE WHEN status = 1 THEN 1 ELSE 0 END) as paid, " +
                    "SUM(CASE WHEN status = 2 THEN 1 ELSE 0 END) as shipped, " +
                    "SUM(CASE WHEN status = 3 THEN 1 ELSE 0 END) as completed " +
                    "FROM orders WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                int[] stats = new int[5];
                stats[0] = rs.getInt("total");      // 总订单数
                stats[1] = rs.getInt("pending");    // 待付款
                stats[2] = rs.getInt("paid");       // 待发货
                stats[3] = rs.getInt("shipped");    // 待收货
                stats[4] = rs.getInt("completed");  // 已完成
                return stats;
            }
            return new int[]{0, 0, 0, 0, 0};
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Order> findByCondition(Map<String, Object> condition) throws Exception {
        // 简化的条件查询实现
        return findAll();
    }

    @Override
    public List<Order> findByPage(int pageNum, int pageSize) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Order> orderList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT o.*, u.username FROM orders o " +
                    "LEFT JOIN users u ON o.user_id = u.user_id " +
                    "ORDER BY o.create_time DESC LIMIT ?, ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (pageNum - 1) * pageSize);
            pstmt.setInt(2, pageSize);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Order order = mapResultSetToOrder(rs);
                order.setOrderDetails(findOrderDetails(order.getOrderId()));
                orderList.add(order);
            }
            return orderList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public long count() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM orders";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getLong(1);
            }
            return 0;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    /**
     * 查询订单详情
     * @param orderId 订单ID
     * @return 订单详情列表
     * @throws Exception 数据库操作异常
     */
    private List<OrderDetail> findOrderDetails(Integer orderId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<OrderDetail> details = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM order_detail WHERE order_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, orderId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                OrderDetail detail = new OrderDetail();
                detail.setDetailId(rs.getInt("detail_id"));
                detail.setOrderId(rs.getInt("order_id"));
                detail.setProductId(rs.getInt("product_id"));
                detail.setProductName(rs.getString("product_name"));
                detail.setProductPrice(rs.getBigDecimal("product_price"));
                detail.setQuantity(rs.getInt("quantity"));
                detail.setSubtotal(rs.getBigDecimal("subtotal"));
                detail.setProductImage(rs.getString("product_image"));
                details.add(detail);
            }
            return details;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    /**
     * 将ResultSet映射为Order对象
     * @param rs 结果集
     * @return Order对象
     * @throws SQLException SQL异常
     */
    private Order mapResultSetToOrder(ResultSet rs) throws SQLException {
        Order order = new Order();
        order.setOrderId(rs.getInt("order_id"));
        order.setOrderNumber(rs.getString("order_number"));
        order.setUserId(rs.getInt("user_id"));
        order.setTotalAmount(rs.getBigDecimal("total_amount"));
        order.setPaymentAmount(rs.getBigDecimal("payment_amount"));
        order.setPaymentType(rs.getInt("payment_type"));
        order.setStatus(rs.getInt("status"));
        order.setCreateTime(rs.getTimestamp("create_time"));
        order.setPayTime(rs.getTimestamp("pay_time"));
        order.setShippingTime(rs.getTimestamp("shipping_time"));
        order.setCompleteTime(rs.getTimestamp("complete_time"));
        order.setShippingAddress(rs.getString("shipping_address"));
        order.setReceiverName(rs.getString("receiver_name"));
        order.setReceiverPhone(rs.getString("receiver_phone"));

        // 设置用户名（如果查询时包含了用户信息）
        try {
            String username = rs.getString("username");
            if (username != null) {
                com.shopping.model.User user = new com.shopping.model.User();
                user.setUsername(username);
                order.setUser(user);
            }
        } catch (SQLException e) {
            // 字段可能不存在，忽略
        }

        return order;
    }
}