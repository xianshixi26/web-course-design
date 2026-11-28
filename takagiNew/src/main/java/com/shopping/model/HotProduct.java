package com.shopping.model;

import java.util.Date;

/**
 * 热门商品实体类
 */
public class HotProduct {
    private Integer hotId;
    private Integer productId;
    private Integer hotLevel;
    private Date startTime;
    private Date endTime;

    // 关联商品信息（用于显示）
    private Product product;

    // 构造方法
    public HotProduct() {
        super();
    }

    public HotProduct(Integer productId, Integer hotLevel) {
        this.productId = productId;
        this.hotLevel = hotLevel;
        this.startTime = new Date();
    }

    // getter 和 setter 方法
    public Integer getHotId() {
        return hotId;
    }

    public void setHotId(Integer hotId) {
        this.hotId = hotId;
    }

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public Integer getHotLevel() {
        return hotLevel;
    }

    public void setHotLevel(Integer hotLevel) {
        this.hotLevel = hotLevel;
    }

    public Date getStartTime() {
        return startTime;
    }

    public void setStartTime(Date startTime) {
        this.startTime = startTime;
    }

    public Date getEndTime() {
        return endTime;
    }

    public void setEndTime(Date endTime) {
        this.endTime = endTime;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    // 根据热度等级获取星星数量
    public String getHotStars() {
        StringBuilder stars = new StringBuilder();
        for (int i = 0; i < hotLevel; i++) {
            stars.append("★");
        }
        for (int i = hotLevel; i < 5; i++) {
            stars.append("☆");
        }
        return stars.toString();
    }

    @Override
    public String toString() {
        return "HotProduct [hotId=" + hotId + ", productId=" + productId + ", hotLevel=" + hotLevel + "]";
    }
}