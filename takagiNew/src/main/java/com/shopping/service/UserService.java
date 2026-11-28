package com.shopping.service;

import com.shopping.model.User;

/**
 * 用户业务逻辑接口
 */
public interface UserService {

    /**
     * 用户注册
     * @param user 用户信息
     * @return 注册成功返回true，失败返回false
     * @throws Exception 业务异常
     */
    boolean register(User user) throws Exception;

    /**
     * 用户登录
     * @param username 用户名
     * @param password 密码（明文）
     * @return 登录成功返回用户对象，失败返回null
     * @throws Exception 业务异常
     */
    User login(String username, String password) throws Exception;

    /**
     * 根据ID获取用户信息
     * @param userId 用户ID
     * @return 用户对象
     * @throws Exception 业务异常
     */
    User getUserById(Integer userId) throws Exception;

    /**
     * 更新用户信息（不更新密码）
     * @param user 用户信息
     * @return 更新成功返回true
     * @throws Exception 业务异常
     */
    boolean updateUser(User user) throws Exception;

    /**
     * 检查用户名是否可用
     * @param username 用户名
     * @return 可用返回true，已存在返回false
     * @throws Exception 业务异常
     */
    boolean checkUsernameAvailable(String username) throws Exception;

    /**
     * 检查邮箱是否可用
     * @param email 邮箱
     * @return 可用返回true，已存在返回false
     * @throws Exception 业务异常
     */
    boolean checkEmailAvailable(String email) throws Exception;

    /**
     * 更新用户头像
     * @param userId 用户ID
     * @param avatarPath 头像路径
     * @return 更新成功返回true
     * @throws Exception 业务异常
     */
    boolean updateAvatar(Integer userId, String avatarPath) throws Exception;

    /**
     * 修改密码
     * @param userId 用户ID
     * @param oldPassword 旧密码（明文）
     * @param newPassword 新密码（明文）
     * @return 修改成功返回true
     * @throws Exception 业务异常
     */
    boolean changePassword(Integer userId, String oldPassword, String newPassword) throws Exception;

    /**
     * 根据用户名获取用户信息
     * @param username 用户名
     * @return 用户对象
     * @throws Exception 业务异常
     */
    User getUserByUsername(String username) throws Exception;

    /**
     * 重置密码（管理员功能）
     * @param userId 用户ID
     * @param newPassword 新密码（明文）
     * @return 重置成功返回true
     * @throws Exception 业务异常
     */
    boolean resetPassword(Integer userId, String newPassword) throws Exception;
}