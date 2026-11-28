package com.shopping.wrapper;

import com.shopping.model.Cart;

import java.math.BigDecimal;

/**
 * 购物车包装类
 * 为了解决原始 Cart 类缺少方法的问题
 */
public class CartWrapper {
    private Cart cart;

    public CartWrapper(Cart cart) {
        this.cart = cart;
    }

    // 包装方法
    public Integer getId() {
        return cart.getCartId();
    }

    public BigDecimal getPrice() {
        if (cart.getProduct() != null && cart.getProduct().getPrice() != null) {
            return cart.getProduct().getPrice();
        }
        return BigDecimal.ZERO;
    }

    public BigDecimal getSubtotal() {
        return cart.getSubtotal();
    }

    // 代理方法
    public Integer getCartId() {
        return cart.getCartId();
    }

    public Integer getUserId() {
        return cart.getUserId();
    }

    public Integer getProductId() {
        return cart.getProductId();
    }

    public Integer getQuantity() {
        return cart.getQuantity();
    }

    public Boolean getSelected() {
        return cart.getSelected();
    }

    public Object getProduct() {
        return cart.getProduct();
    }

    // 静态工具方法
    public static CartWrapper wrap(Cart cart) {
        return new CartWrapper(cart);
    }
}