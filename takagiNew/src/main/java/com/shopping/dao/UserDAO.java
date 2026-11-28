package com.shopping.dao;

import com.shopping.model.User;
import java.util.List;

/**
 * 用户数据访问接口
 */
public interface UserDAO extends BaseDAO<User> {

    /**
     * 根据用户名查找用户
     * @param username 用户名
     * @return 用户对象，如果不存在返回null
     * @throws Exception 数据库操作异常
     */
    User findByUsername(String username) throws Exception;

    /**
     * 根据邮箱查找用户
     * @param email 邮箱地址
     * @return 用户对象，如果不存在返回null
     * @throws Exception 数据库操作异常
     */
    User findByEmail(String email) throws Exception;

    /**
     * 验证用户登录
     * @param username 用户名
     * @param password 密码（明文）
     * @return 用户对象，如果验证失败返回null
     * @throws Exception 数据库操作异常
     */
    User validateLogin(String username, String password) throws Exception;

    /**
     * 更新用户最后登录时间
     * @param userId 用户ID
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateLastLogin(Integer userId) throws Exception;

    /**
     * 检查用户名是否存在
     * @param username 用户名
     * @return 存在返回true，不存在返回false
     * @throws Exception 数据库操作异常
     */
    boolean existsUsername(String username) throws Exception;

    /**
     * 检查邮箱是否存在
     * @param email 邮箱地址
     * @return 存在返回true，不存在返回false
     * @throws Exception 数据库操作异常
     */
    boolean existsEmail(String email) throws Exception;

    /**
     * 根据状态查询用户
     * @param status 用户状态（1:正常 0:禁用）
     * @return 用户列表
     * @throws Exception 数据库操作异常
     */
    List<User> findByStatus(Integer status) throws Exception;

    /**
     * 更新用户状态
     * @param userId 用户ID
     * @param status 新状态
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateStatus(Integer userId, Integer status) throws Exception;

    /**
     * 修改密码
     * @param userId 用户ID
     * @param newPassword 新密码（已加密）
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updatePassword(Integer userId, String newPassword) throws Exception;
}