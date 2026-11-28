package com.shopping.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 购物车实体类
 */
public class Cart {
    private Integer cartId;
    private Integer userId;
    private Integer productId;
    private Integer quantity;
    private Boolean selected;
    private Date addTime;

    // 关联商品信息
    private Product product;

    // 构造方法
    public Cart() {
        super();
    }

    public Cart(Integer userId, Integer productId) {
        this.userId = userId;
        this.productId = productId;
        this.quantity = 1;
        this.selected = true;
        this.addTime = new Date();
    }

    // =====【添加兼容方法，解决编译错误】=====

    /**
     * 兼容方法：getId() 返回 cartId
     * 解决 "Cannot resolve method 'getId' in 'Cart'" 错误
     */
    public Integer getId() {
        return this.cartId;
    }

    /**
     * 兼容方法：setId() 设置 cartId
     */
    public void setId(Integer id) {
        this.cartId = id;
    }

    /**
     * 兼容方法：getPrice() 获取价格
     * 解决 "Cannot resolve method 'getPrice' in 'Cart'" 错误
     * 注意：这里返回的是 BigDecimal，需要正确处理
     */
    public BigDecimal getPrice() {
        if (this.product != null && this.product.getPrice() != null) {
            return this.product.getPrice();
        }
        return BigDecimal.ZERO;
    }

    // =====【计算小计的方法】=====

    /**
     * 方法1：使用 BigDecimal 计算并返回小计
     * 这是正确的方式
     */
    public BigDecimal getSubtotal() {
        if (product != null && product.getPrice() != null) {
            return product.getPrice().multiply(new BigDecimal(quantity));
        }
        return BigDecimal.ZERO;
    }

    /**
     * 方法2：返回 double 类型的小计（如果调用代码需要 double）
     */
    public double getSubtotalDouble() {
        return getSubtotal().doubleValue();
    }

    /**
     * 方法3：计算并返回 double 类型的乘积
     * 用于解决 "Operator '*' cannot be applied" 错误
     */
    public double getQuantityPriceProduct() {
        if (product != null && product.getPrice() != null && quantity != null) {
            return product.getPrice().doubleValue() * quantity;
        }
        return 0.0;
    }

    // =====【原有方法保持不变】=====

    public Integer getCartId() {
        return cartId;
    }

    public void setCartId(Integer cartId) {
        this.cartId = cartId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public Integer getQuantity() {
        return quantity;
    }

    public void setQuantity(Integer quantity) {
        this.quantity = quantity;
    }

    public Boolean getSelected() {
        return selected;
    }

    public void setSelected(Boolean selected) {
        this.selected = selected;
    }

    public Date getAddTime() {
        return addTime;
    }

    public void setAddTime(Date addTime) {
        this.addTime = addTime;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    @Override
    public String toString() {
        return "Cart [cartId=" + cartId + ", userId=" + userId + ", productId=" + productId +
                ", quantity=" + quantity + "]";
    }
}