package com.shopping.service;

import com.shopping.model.Cart;
import java.util.List;

/**
 * 购物车业务逻辑接口
 */
public interface CartService {

    /**
     * 添加商品到购物车
     */
    boolean addToCart(Integer userId, Integer productId, Integer quantity) throws Exception;

    /**
     * 从购物车移除商品
     */
    boolean removeFromCart(Integer cartId) throws Exception;

    /**
     * 更新购物车商品数量
     */
    boolean updateCartQuantity(Integer cartId, Integer quantity) throws Exception;

    /**
     * 更新选择状态
     */
    boolean updateCartSelected(Integer cartId, Boolean selected) throws Exception;

    /**
     * 获取用户购物车列表
     */
    List<Cart> getUserCart(Integer userId) throws Exception;

    /**
     * 获取购物车项详情
     */
    Cart getCartItem(Integer cartId) throws Exception;

    /**
     * 清空用户购物车
     */
    boolean clearUserCart(Integer userId) throws Exception;

    /**
     * 批量删除购物车项
     */
    boolean batchDeleteCartItems(List<Integer> cartIds) throws Exception;

    /**
     * 获取用户购物车商品总数
     */
    int getCartItemCount(Integer userId) throws Exception;

    /**
     * 获取用户购物车总金额
     */
    double getCartTotalAmount(Integer userId) throws Exception;

    /**
     * 检查购物车项是否存在
     */
    boolean existsInCart(Integer userId, Integer productId) throws Exception;
}