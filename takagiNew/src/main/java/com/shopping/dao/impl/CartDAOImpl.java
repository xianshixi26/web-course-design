package com.shopping.dao.impl;

import com.shopping.dao.CartDAO;
import com.shopping.model.Cart;
import com.shopping.model.Product;
import com.shopping.util.JDBCUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 购物车数据访问实现类
 */
public class CartDAOImpl implements CartDAO {

    @Override
    public int insert(Cart cart) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();

            // 检查是否已存在相同的用户-商品组合
            Cart existing = findByUserAndProduct(cart.getUserId(), cart.getProductId());
            if (existing != null) {
                // 如果已存在，则更新数量
                return updateQuantity(existing.getCartId(), existing.getQuantity() + cart.getQuantity());
            }

            // 不存在则插入新记录
            String sql = "INSERT INTO cart(user_id, product_id, quantity, selected) VALUES(?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setInt(1, cart.getUserId());
            pstmt.setInt(2, cart.getProductId());
            pstmt.setInt(3, cart.getQuantity());
            pstmt.setBoolean(4, cart.getSelected() != null ? cart.getSelected() : true);

            int result = pstmt.executeUpdate();

            // 获取自增主键
            if (result > 0) {
                ResultSet rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    cart.setCartId(rs.getInt(1));
                }
                JDBCUtil.release(null, null, rs);
            }

            return result;
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int deleteById(Object id) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "DELETE FROM cart WHERE cart_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int update(Cart cart) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE cart SET quantity = ?, selected = ? WHERE cart_id = ?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, cart.getQuantity());
            pstmt.setBoolean(2, cart.getSelected());
            pstmt.setInt(3, cart.getCartId());

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public Cart findById(Object id) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT c.*, p.product_name, p.price, p.main_image, " +
                    "p.description, i.stock_quantity " +
                    "FROM cart c " +
                    "JOIN product p ON c.product_id = p.product_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "WHERE c.cart_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToCart(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Cart> findAll() throws Exception {
        // 通常不需要查询所有购物车，这里返回空列表
        return new ArrayList<>();
    }

    @Override
    public List<Cart> findByUserId(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Cart> cartList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT c.*, p.product_name, p.price, p.market_price, " +
                    "p.main_image, p.description, i.stock_quantity, " +
                    "c.add_time, p.status as product_status " +
                    "FROM cart c " +
                    "JOIN product p ON c.product_id = p.product_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "WHERE c.user_id = ? AND p.status = 1 " +
                    "ORDER BY c.add_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                cartList.add(mapResultSetToCart(rs));
            }
            return cartList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public Cart findByUserAndProduct(Integer userId, Integer productId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT c.*, p.product_name, p.price, p.main_image, " +
                    "p.description, i.stock_quantity " +
                    "FROM cart c " +
                    "JOIN product p ON c.product_id = p.product_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "WHERE c.user_id = ? AND c.product_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, productId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToCart(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int updateQuantity(Integer cartId, Integer quantity) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE cart SET quantity = ? WHERE cart_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, quantity);
            pstmt.setInt(2, cartId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int updateSelected(Integer cartId, Boolean selected) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE cart SET selected = ? WHERE cart_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setBoolean(1, selected);
            pstmt.setInt(2, cartId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int batchDelete(List<Integer> cartIds) throws Exception {
        if (cartIds == null || cartIds.isEmpty()) {
            return 0;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();

            // 构建IN子句的参数占位符
            StringBuilder placeholders = new StringBuilder();
            for (int i = 0; i < cartIds.size(); i++) {
                placeholders.append("?");
                if (i < cartIds.size() - 1) {
                    placeholders.append(",");
                }
            }

            String sql = "DELETE FROM cart WHERE cart_id IN (" + placeholders + ")";
            pstmt = conn.prepareStatement(sql);

            // 设置参数
            for (int i = 0; i < cartIds.size(); i++) {
                pstmt.setInt(i + 1, cartIds.get(i));
            }

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int clearByUserId(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "DELETE FROM cart WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int countByUserId(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT SUM(quantity) FROM cart WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1);
            }
            return 0;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public double getTotalAmount(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT SUM(c.quantity * p.price) as total " +
                    "FROM cart c " +
                    "JOIN product p ON c.product_id = p.product_id " +
                    "WHERE c.user_id = ? AND c.selected = true AND p.status = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getDouble("total");
            }
            return 0.0;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Cart> findSelectedByUserId(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Cart> cartList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT c.*, p.product_name, p.price, p.main_image, " +
                    "p.description, i.stock_quantity " +
                    "FROM cart c " +
                    "JOIN product p ON c.product_id = p.product_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "WHERE c.user_id = ? AND c.selected = true AND p.status = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                cartList.add(mapResultSetToCart(rs));
            }
            return cartList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int batchUpdateSelected(List<Integer> cartIds, Boolean selected) throws Exception {
        if (cartIds == null || cartIds.isEmpty()) {
            return 0;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();

            // 构建IN子句的参数占位符
            StringBuilder placeholders = new StringBuilder();
            for (int i = 0; i < cartIds.size(); i++) {
                placeholders.append("?");
                if (i < cartIds.size() - 1) {
                    placeholders.append(",");
                }
            }

            String sql = "UPDATE cart SET selected = ? WHERE cart_id IN (" + placeholders + ")";
            pstmt = conn.prepareStatement(sql);

            // 设置参数
            pstmt.setBoolean(1, selected);
            for (int i = 0; i < cartIds.size(); i++) {
                pstmt.setInt(i + 2, cartIds.get(i));
            }

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public List<Cart> findByCondition(Map<String, Object> condition) throws Exception {
        // 简化的条件查询实现
        return new ArrayList<>();
    }

    @Override
    public List<Cart> findByPage(int pageNum, int pageSize) throws Exception {
        // 购物车通常不需要分页查询所有数据
        return new ArrayList<>();
    }

    @Override
    public long count() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM cart";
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
     * 将ResultSet映射为Cart对象（包含关联的商品信息）
     * @param rs 结果集
     * @return Cart对象
     * @throws SQLException SQL异常
     */
    private Cart mapResultSetToCart(ResultSet rs) throws SQLException {
        Cart cart = new Cart();
        cart.setCartId(rs.getInt("cart_id"));
        cart.setUserId(rs.getInt("user_id"));
        cart.setProductId(rs.getInt("product_id"));
        cart.setQuantity(rs.getInt("quantity"));
        cart.setSelected(rs.getBoolean("selected"));
        cart.setAddTime(rs.getTimestamp("add_time"));

        // 创建并设置关联的商品信息
        Product product = new Product();
        product.setProductId(rs.getInt("product_id"));
        product.setProductName(rs.getString("product_name"));
        product.setPrice(rs.getBigDecimal("price"));

        // 检查是否有market_price字段
        try {
            product.setMarketPrice(rs.getBigDecimal("market_price"));
        } catch (SQLException e) {
            // 字段可能不存在，使用默认值
        }

        product.setMainImage(rs.getString("main_image"));
        product.setDescription(rs.getString("description"));

        // 检查商品状态
        try {
            int productStatus = rs.getInt("product_status");
            product.setStatus(productStatus);
        } catch (SQLException e) {
            // 字段可能不存在，使用默认值
            product.setStatus(1);
        }

        // 设置库存信息
        try {
            int stockQuantity = rs.getInt("stock_quantity");
            product.setStockQuantity(stockQuantity);
        } catch (SQLException e) {
            // 字段可能不存在，使用默认值
            product.setStockQuantity(0);
        }

        cart.setProduct(product);

        return cart;
    }
}