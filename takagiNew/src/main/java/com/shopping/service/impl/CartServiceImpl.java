package com.shopping.service.impl;

import com.shopping.dao.CartDAO;
import com.shopping.dao.impl.CartDAOImpl;
import com.shopping.model.Cart;
import com.shopping.service.CartService;
import com.shopping.service.ProductService;
import com.shopping.service.impl.ProductServiceImpl;
import java.util.List;

/**
 * 购物车业务逻辑实现类
 */
public class CartServiceImpl implements CartService {

    private CartDAO cartDAO = new CartDAOImpl();
    private ProductService productService = new ProductServiceImpl();

    @Override
    public boolean addToCart(Integer userId, Integer productId, Integer quantity) throws Exception {
        // 1. 参数校验
        if (userId == null || userId <= 0 || productId == null || productId <= 0
                || quantity == null || quantity <= 0) {
            throw new IllegalArgumentException("参数无效");
        }

        // 2. 检查商品是否存在且有库存
        boolean hasStock = productService.checkStock(productId, quantity);
        if (!hasStock) {
            throw new RuntimeException("商品库存不足");
        }

        // 3. 创建购物车项
        Cart cart = new Cart();
        cart.setUserId(userId);
        cart.setProductId(productId);
        cart.setQuantity(quantity);
        cart.setSelected(true);

        // 4. 保存到数据库
        int result = cartDAO.insert(cart);
        return result > 0;
    }

    @Override
    public boolean removeFromCart(Integer cartId) throws Exception {
        if (cartId == null || cartId <= 0) {
            throw new IllegalArgumentException("购物车ID无效");
        }

        int result = cartDAO.deleteById(cartId);
        return result > 0;
    }

    @Override
    public boolean updateCartQuantity(Integer cartId, Integer quantity) throws Exception {
        if (cartId == null || cartId <= 0 || quantity == null || quantity <= 0) {
            throw new IllegalArgumentException("参数无效");
        }

        // 获取购物车项
        Cart cart = cartDAO.findById(cartId);
        if (cart == null) {
            throw new RuntimeException("购物车项不存在");
        }

        // 检查库存
        boolean hasStock = productService.checkStock(cart.getProductId(), quantity);
        if (!hasStock) {
            throw new RuntimeException("商品库存不足");
        }

        int result = cartDAO.updateQuantity(cartId, quantity);
        return result > 0;
    }

    @Override
    public boolean updateCartSelected(Integer cartId, Boolean selected) throws Exception {
        if (cartId == null || cartId <= 0 || selected == null) {
            throw new IllegalArgumentException("参数无效");
        }

        int result = cartDAO.updateSelected(cartId, selected);
        return result > 0;
    }

    @Override
    public List<Cart> getUserCart(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return cartDAO.findByUserId(userId);
    }

    @Override
    public Cart getCartItem(Integer cartId) throws Exception {
        if (cartId == null || cartId <= 0) {
            throw new IllegalArgumentException("购物车ID无效");
        }

        return cartDAO.findById(cartId);
    }

    @Override
    public boolean clearUserCart(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        int result = cartDAO.clearByUserId(userId);
        return result > 0;
    }

    @Override
    public boolean batchDeleteCartItems(List<Integer> cartIds) throws Exception {
        if (cartIds == null || cartIds.isEmpty()) {
            throw new IllegalArgumentException("购物车ID列表为空");
        }

        int result = cartDAO.batchDelete(cartIds);
        return result > 0;
    }

    @Override
    public int getCartItemCount(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return cartDAO.countByUserId(userId);
    }

    @Override
    public double getCartTotalAmount(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return cartDAO.getTotalAmount(userId);
    }

    @Override
    public boolean existsInCart(Integer userId, Integer productId) throws Exception {
        if (userId == null || userId <= 0 || productId == null || productId <= 0) {
            throw new IllegalArgumentException("参数无效");
        }

        Cart cart = cartDAO.findByUserAndProduct(userId, productId);
        return cart != null;
    }

    /**
     * 批量更新购物车项选择状态
     * @param cartIds 购物车ID列表
     * @param selected 选择状态
     * @return 更新成功返回true
     * @throws Exception 业务异常
     */
    public boolean batchUpdateCartSelected(List<Integer> cartIds, Boolean selected) throws Exception {
        if (cartIds == null || cartIds.isEmpty() || selected == null) {
            throw new IllegalArgumentException("参数无效");
        }

        int result = cartDAO.batchUpdateSelected(cartIds, selected);
        return result > 0;
    }

    /**
     * 获取用户已选中的购物车项
     * @param userId 用户ID
     * @return 已选中的购物车列表
     * @throws Exception 业务异常
     */
    public List<Cart> getUserSelectedCart(Integer userId) throws Exception {
        if (userId == null || userId <= 0) {
            throw new IllegalArgumentException("用户ID无效");
        }

        return cartDAO.findSelectedByUserId(userId);
    }
}