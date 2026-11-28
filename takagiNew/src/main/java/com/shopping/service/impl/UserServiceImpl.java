package com.shopping.service.impl;

import com.shopping.dao.UserDAO;
import com.shopping.dao.impl.UserDAOImpl;
import com.shopping.model.User;
import com.shopping.service.UserService;
import com.shopping.util.StringUtil;

/**
 * 用户业务逻辑实现类
 */
public class UserServiceImpl implements UserService {

    private UserDAO userDAO = new UserDAOImpl();

    /**
     * 简单的密码加密方法（实际项目中应使用更安全的加密方式，如BCrypt）
     * @param password 明文密码
     * @return 加密后的密码
     */
    private String encryptPassword(String password) {
        // 这里使用简单的MD5加密示例
        // 实际项目中建议使用：BCrypt.hashpw(password, BCrypt.gensalt())
        try {
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("MD5");
            byte[] array = md.digest(password.getBytes());
            StringBuilder sb = new StringBuilder();
            for (byte b : array) {
                sb.append(Integer.toHexString((b & 0xFF) | 0x100), 1, 3);
            }
            return sb.toString();
        } catch (java.security.NoSuchAlgorithmException e) {
            return password; // 加密失败返回原密码（不推荐，仅作示例）
        }
    }

    @Override
    public boolean register(User user) throws Exception {
        // 1. 参数校验
        if (user == null || StringUtil.isEmpty(user.getUsername())
                || StringUtil.isEmpty(user.getPassword())
                || StringUtil.isEmpty(user.getEmail())) {
            throw new IllegalArgumentException("用户名、密码和邮箱不能为空");
        }

        // 2. 检查用户名和邮箱是否已存在
        if (userDAO.existsUsername(user.getUsername())) {
            throw new RuntimeException("用户名已存在");
        }
        if (userDAO.existsEmail(user.getEmail())) {
            throw new RuntimeException("邮箱已被注册");
        }

        // 3. 加密密码
        user.setPassword(encryptPassword(user.getPassword()));

        // 4. 设置默认值
        if (user.getStatus() == null) {
            user.setStatus(1); // 默认激活状态
        }
        if (user.getAvatar() == null) {
            user.setAvatar("default_avatar.png"); // 默认头像
        }

        // 5. 保存到数据库
        int result = userDAO.insert(user);
        return result > 0;
    }

    @Override
    public User login(String username, String password) throws Exception {
        // 1. 参数校验
        if (StringUtil.isEmpty(username) || StringUtil.isEmpty(password)) {
            throw new IllegalArgumentException("用户名和密码不能为空");
        }

        // 2. 加密密码
        String encryptedPassword = encryptPassword(password);

        // 3. 验证登录
        return userDAO.validateLogin(username, encryptedPassword);
    }

    @Override
    public User getUserById(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }
        return userDAO.findById(userId);
    }

    @Override
    public boolean updateUser(User user) throws Exception {
        if (user == null || user.getUserId() == null) {
            throw new IllegalArgumentException("用户信息不完整");
        }

        // 不更新密码字段
        User existingUser = userDAO.findById(user.getUserId());
        if (existingUser == null) {
            throw new RuntimeException("用户不存在");
        }

        // 保留原有密码
        user.setPassword(existingUser.getPassword());

        int result = userDAO.update(user);
        return result > 0;
    }

    @Override
    public boolean checkUsernameAvailable(String username) throws Exception {
        if (StringUtil.isEmpty(username)) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        return !userDAO.existsUsername(username);
    }

    @Override
    public boolean checkEmailAvailable(String email) throws Exception {
        if (StringUtil.isEmpty(email)) {
            throw new IllegalArgumentException("邮箱不能为空");
        }
        return !userDAO.existsEmail(email);
    }

    @Override
    public boolean updateAvatar(Integer userId, String avatarPath) throws Exception {
        if (userId == null || userId <= 0 || StringUtil.isEmpty(avatarPath)) {
            throw new IllegalArgumentException("参数无效");
        }

        User user = userDAO.findById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }

        user.setAvatar(avatarPath);
        int result = userDAO.update(user);
        return result > 0;
    }

    @Override
    public boolean changePassword(Integer userId, String oldPassword, String newPassword) throws Exception {
        // 1. 参数校验
        if (userId == null || userId <= 0
                || StringUtil.isEmpty(oldPassword)
                || StringUtil.isEmpty(newPassword)) {
            throw new IllegalArgumentException("参数无效");
        }

        // 2. 获取用户信息
        User user = userDAO.findById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }

        // 3. 验证旧密码
        String encryptedOldPassword = encryptPassword(oldPassword);
        if (!encryptedOldPassword.equals(user.getPassword())) {
            throw new RuntimeException("原密码错误");
        }

        // 4. 更新为新密码
        String encryptedNewPassword = encryptPassword(newPassword);
        int result = userDAO.updatePassword(userId, encryptedNewPassword);
        return result > 0;
    }

    @Override
    public User getUserByUsername(String username) throws Exception {
        if (StringUtil.isEmpty(username)) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        return userDAO.findByUsername(username);
    }

    @Override
    public boolean resetPassword(Integer userId, String newPassword) throws Exception {
        if (userId == null || userId <= 0 || StringUtil.isEmpty(newPassword)) {
            throw new IllegalArgumentException("参数无效");
        }

        User user = userDAO.findById(userId);
        if (user == null) {
            throw new RuntimeException("用户不存在");
        }

        String encryptedPassword = encryptPassword(newPassword);
        int result = userDAO.updatePassword(userId, encryptedPassword);
        return result > 0;
    }
}