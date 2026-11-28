package com.shopping.dao;

import com.shopping.model.Cart;
import java.util.List;

/**
 * 购物车数据访问接口
 */
public interface CartDAO extends BaseDAO<Cart> {

    /**
     * 根据用户ID查询购物车
     * @param userId 用户ID
     * @return 购物车列表
     * @throws Exception 数据库操作异常
     */
    List<Cart> findByUserId(Integer userId) throws Exception;

    /**
     * 根据用户ID和商品ID查询购物车项
     * @param userId 用户ID
     * @param productId 商品ID
     * @return 购物车项，如果不存在返回null
     * @throws Exception 数据库操作异常
     */
    Cart findByUserAndProduct(Integer userId, Integer productId) throws Exception;

    /**
     * 更新购物车商品数量
     * @param cartId 购物车ID
     * @param quantity 新数量
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateQuantity(Integer cartId, Integer quantity) throws Exception;

    /**
     * 更新选择状态
     * @param cartId 购物车ID
     * @param selected 是否选中
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int updateSelected(Integer cartId, Boolean selected) throws Exception;

    /**
     * 批量删除购物车项
     * @param cartIds 购物车ID列表
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int batchDelete(List<Integer> cartIds) throws Exception;

    /**
     * 清空用户购物车
     * @param userId 用户ID
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int clearByUserId(Integer userId) throws Exception;

    /**
     * 统计用户购物车商品数量
     * @param userId 用户ID
     * @return 商品总数量
     * @throws Exception 数据库操作异常
     */
    int countByUserId(Integer userId) throws Exception;

    /**
     * 获取用户购物车总金额
     * @param userId 用户ID
     * @return 总金额
     * @throws Exception 数据库操作异常
     */
    double getTotalAmount(Integer userId) throws Exception;

    /**
     * 获取用户已选中的购物车项
     * @param userId 用户ID
     * @return 已选中的购物车列表
     * @throws Exception 数据库操作异常
     */
    List<Cart> findSelectedByUserId(Integer userId) throws Exception;

    /**
     * 批量更新选择状态
     * @param cartIds 购物车ID列表
     * @param selected 选择状态
     * @return 影响的行数
     * @throws Exception 数据库操作异常
     */
    int batchUpdateSelected(List<Integer> cartIds, Boolean selected) throws Exception;
}