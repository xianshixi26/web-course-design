package com.shopping.dao.impl;

import com.shopping.dao.ProductDAO;
import com.shopping.model.Product;
import com.shopping.util.JDBCUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 商品数据访问实现类
 */
public class ProductDAOImpl implements ProductDAO {

    @Override
    public int insert(Product product) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "INSERT INTO product(product_name, category_id, price, market_price, " +
                    "description, main_image, detail_images, status) " +
                    "VALUES(?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setString(1, product.getProductName());
            pstmt.setInt(2, product.getCategoryId());
            pstmt.setBigDecimal(3, product.getPrice());
            pstmt.setBigDecimal(4, product.getMarketPrice());
            pstmt.setString(5, product.getDescription());
            pstmt.setString(6, product.getMainImage());
            pstmt.setString(7, product.getDetailImages());
            pstmt.setInt(8, product.getStatus());

            int result = pstmt.executeUpdate();

            // 获取自增主键
            if (result > 0) {
                ResultSet rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    product.setProductId(rs.getInt(1));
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
            String sql = "UPDATE product SET status = 0 WHERE product_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int update(Product product) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE product SET product_name=?, category_id=?, price=?, " +
                    "market_price=?, description=?, main_image=?, detail_images=?, " +
                    "status=? WHERE product_id=?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, product.getProductName());
            pstmt.setInt(2, product.getCategoryId());
            pstmt.setBigDecimal(3, product.getPrice());
            pstmt.setBigDecimal(4, product.getMarketPrice());
            pstmt.setString(5, product.getDescription());
            pstmt.setString(6, product.getMainImage());
            pstmt.setString(7, product.getDetailImages());
            pstmt.setInt(8, product.getStatus());
            pstmt.setInt(9, product.getProductId());

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public Product findById(Object id) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.product_id = ? AND p.status = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToProduct(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findAll() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.status = 1 ORDER BY p.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findByCategoryId(Integer categoryId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.category_id = ? AND p.status = 1 ORDER BY p.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, categoryId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findByName(String keyword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.product_name LIKE ? AND p.status = 1 ORDER BY p.create_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, "%" + keyword + "%");
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findHotProducts(int limit) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE h.hot_level IS NOT NULL AND p.status = 1 " +
                    "ORDER BY h.hot_level DESC, p.create_time DESC LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findNewProducts(int limit) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.status = 1 ORDER BY p.create_time DESC LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<Product> findByCondition(Map<String, Object> condition) throws Exception {
        // 实现条件查询（示例，可根据需要扩展）
        return findAll();
    }

    @Override
    public List<Product> findByPage(int pageNum, int pageSize) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.status = 1 ORDER BY p.create_time DESC LIMIT ?, ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (pageNum - 1) * pageSize);
            pstmt.setInt(2, pageSize);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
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
            String sql = "SELECT COUNT(*) FROM product WHERE status = 1";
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

    @Override
    public int updateStock(Integer productId, Integer quantity) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE inventory SET stock_quantity = stock_quantity - ? " +
                    "WHERE product_id = ? AND stock_quantity >= ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, quantity);
            pstmt.setInt(2, productId);
            pstmt.setInt(3, quantity);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int updateSold(Integer productId, Integer quantity) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE inventory SET sold_quantity = sold_quantity + ? " +
                    "WHERE product_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, quantity);
            pstmt.setInt(2, productId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public List<Product> findByPriceRange(Double minPrice, Double maxPrice) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Product> productList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT p.*, c.category_name, i.stock_quantity, i.sold_quantity, " +
                    "h.hot_level FROM product p " +
                    "LEFT JOIN product_category c ON p.category_id = c.category_id " +
                    "LEFT JOIN inventory i ON p.product_id = i.product_id " +
                    "LEFT JOIN hot_product h ON p.product_id = h.product_id " +
                    "WHERE p.price BETWEEN ? AND ? AND p.status = 1 " +
                    "ORDER BY p.price ASC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setDouble(1, minPrice);
            pstmt.setDouble(2, maxPrice);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                productList.add(mapResultSetToProduct(rs));
            }
            return productList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    /**
     * 将ResultSet映射为Product对象
     */
    private Product mapResultSetToProduct(ResultSet rs) throws SQLException {
        Product product = new Product();
        product.setProductId(rs.getInt("product_id"));
        product.setProductName(rs.getString("product_name"));
        product.setCategoryId(rs.getInt("category_id"));
        product.setPrice(rs.getBigDecimal("price"));
        product.setMarketPrice(rs.getBigDecimal("market_price"));
        product.setDescription(rs.getString("description"));
        product.setMainImage(rs.getString("main_image"));
        product.setDetailImages(rs.getString("detail_images"));
        product.setStatus(rs.getInt("status"));
        product.setCreateTime(rs.getTimestamp("create_time"));
        product.setUpdateTime(rs.getTimestamp("update_time"));

        // 扩展字段
        product.setCategoryName(rs.getString("category_name"));
        product.setStockQuantity(rs.getInt("stock_quantity"));
        product.setSoldQuantity(rs.getInt("sold_quantity"));
        product.setHotLevel(rs.getInt("hot_level"));

        return product;
    }
}