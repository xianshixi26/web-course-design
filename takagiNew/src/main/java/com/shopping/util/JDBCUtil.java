package com.shopping.util;

import com.mchange.v2.c3p0.ComboPooledDataSource;
import javax.sql.DataSource;
import java.sql.*;

/**
 * 数据库工具类（使用C3P0连接池）
 */
public class JDBCUtil {
    // 创建C3P0数据源（会自动加载类路径下的c3p0-config.xml）
    private static final DataSource dataSource = new ComboPooledDataSource();

    // 私有构造方法，防止实例化
    private JDBCUtil() {}

    /**
     * 获取数据库连接
     */
    public static Connection getConnection() {
        try {
            return dataSource.getConnection();
        } catch (SQLException e) {
            throw new RuntimeException("获取数据库连接失败", e);
        }
    }

    /**
     * 释放资源（用于查询操作）
     */
    public static void release(Connection conn, Statement stmt, ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        if (stmt != null) {
            try {
                stmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        if (conn != null) {
            try {
                conn.close(); // 这里不是真正关闭，而是将连接归还给连接池
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * 释放资源（用于更新操作）
     */
    public static void release(Connection conn, Statement stmt) {
        release(conn, stmt, null);
    }

    /**
     * 开启事务
     */
    public static void beginTransaction(Connection conn) {
        try {
            if (conn != null && !conn.getAutoCommit()) {
                conn.setAutoCommit(false);
            }
        } catch (SQLException e) {
            throw new RuntimeException("开启事务失败", e);
        }
    }

    /**
     * 提交事务
     */
    public static void commitTransaction(Connection conn) {
        try {
            if (conn != null && !conn.getAutoCommit()) {
                conn.commit();
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException("提交事务失败", e);
        }
    }

    /**
     * 回滚事务
     */
    public static void rollbackTransaction(Connection conn) {
        try {
            if (conn != null && !conn.getAutoCommit()) {
                conn.rollback();
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException("回滚事务失败", e);
        }
    }

    /**
     * 测试数据库连接
     */
    public static boolean testConnection() {
        Connection conn = null;
        try {
            conn = getConnection();
            return conn != null && !conn.isClosed();
        } catch (SQLException e) {
            return false;
        } finally {
            release(conn, null, null);
        }
    }
}