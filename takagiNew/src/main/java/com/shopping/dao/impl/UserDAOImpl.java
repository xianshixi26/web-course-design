package com.shopping.dao.impl;

import com.shopping.dao.UserDAO;
import com.shopping.model.User;
import com.shopping.util.JDBCUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 用户数据访问实现类
 */
public class UserDAOImpl implements UserDAO {

    @Override
    public int insert(User user) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "INSERT INTO users(username, password, email, phone, avatar, status) " +
                    "VALUES(?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);

            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword()); // 注意：这里存储的是加密后的密码
            pstmt.setString(3, user.getEmail());
            pstmt.setString(4, user.getPhone());
            pstmt.setString(5, user.getAvatar());
            pstmt.setInt(6, user.getStatus());

            int result = pstmt.executeUpdate();

            // 获取自增主键
            if (result > 0) {
                ResultSet rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    user.setUserId(rs.getInt(1));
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
            // 逻辑删除：将状态改为0（禁用）
            String sql = "UPDATE users SET status = 0 WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int update(User user) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE users SET email=?, phone=?, avatar=?, status=? WHERE user_id=?";
            pstmt = conn.prepareStatement(sql);

            pstmt.setString(1, user.getEmail());
            pstmt.setString(2, user.getPhone());
            pstmt.setString(3, user.getAvatar());
            pstmt.setInt(4, user.getStatus());
            pstmt.setInt(5, user.getUserId());

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public User findById(Object id) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (Integer) id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<User> findAll() throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<User> userList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE status = 1 ORDER BY register_time DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                userList.add(mapResultSetToUser(rs));
            }
            return userList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public User findByUsername(String username) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public User findByEmail(String email) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public User validateLogin(String username, String password) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            // 查询用户并验证密码
            String sql = "SELECT * FROM users WHERE username = ? AND password = ? AND status = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password); // 注意：这里比较的是加密后的密码

            rs = pstmt.executeQuery();

            if (rs.next()) {
                User user = mapResultSetToUser(rs);
                // 更新最后登录时间
                updateLastLogin(user.getUserId());
                return user;
            }
            return null;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int updateLastLogin(Integer userId) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE users SET last_login = NOW() WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public boolean existsUsername(String username) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public boolean existsEmail(String email) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM users WHERE email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public List<User> findByStatus(Integer status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<User> userList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE status = ? ORDER BY register_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                userList.add(mapResultSetToUser(rs));
            }
            return userList;
        } finally {
            JDBCUtil.release(conn, pstmt, rs);
        }
    }

    @Override
    public int updateStatus(Integer userId, Integer status) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE users SET status = ? WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);
            pstmt.setInt(2, userId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public int updatePassword(Integer userId, String newPassword) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = JDBCUtil.getConnection();
            String sql = "UPDATE users SET password = ? WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, newPassword);
            pstmt.setInt(2, userId);

            return pstmt.executeUpdate();
        } finally {
            JDBCUtil.release(conn, pstmt);
        }
    }

    @Override
    public List<User> findByCondition(Map<String, Object> condition) throws Exception {
        // 简化的条件查询实现
        // 实际项目中可以根据condition动态构建SQL
        return findAll();
    }

    @Override
    public List<User> findByPage(int pageNum, int pageSize) throws Exception {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<User> userList = new ArrayList<>();

        try {
            conn = JDBCUtil.getConnection();
            String sql = "SELECT * FROM users WHERE status = 1 ORDER BY register_time DESC LIMIT ?, ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, (pageNum - 1) * pageSize);
            pstmt.setInt(2, pageSize);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                userList.add(mapResultSetToUser(rs));
            }
            return userList;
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
            String sql = "SELECT COUNT(*) FROM users WHERE status = 1";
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
     * 将ResultSet映射为User对象
     * @param rs 结果集
     * @return User对象
     * @throws SQLException SQL异常
     */
    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getInt("user_id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setAvatar(rs.getString("avatar"));
        user.setRegisterTime(rs.getTimestamp("register_time"));
        user.setLastLogin(rs.getTimestamp("last_login"));
        user.setStatus(rs.getInt("status"));
        return user;
    }
}