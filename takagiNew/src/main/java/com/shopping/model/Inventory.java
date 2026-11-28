package com.shopping.model;

import java.util.Date;

/**
 * 商品库存实体类
 */
public class Inventory {
    private Integer inventoryId;
    private Integer productId;
    private Integer stockQuantity;
    private Integer soldQuantity;
    private Integer warningQuantity;
    private Date lastRestock;

    // 关联商品信息
    private Product product;

    // 构造方法
    public Inventory() {
        super();
    }

    public Inventory(Integer productId, Integer stockQuantity) {
        this.productId = productId;
        this.stockQuantity = stockQuantity;
        this.warningQuantity = 10;
    }

    // getter 和 setter 方法
    public Integer getInventoryId() {
        return inventoryId;
    }

    public void setInventoryId(Integer inventoryId) {
        this.inventoryId = inventoryId;
    }

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public Integer getStockQuantity() {
        return stockQuantity;
    }

    public void setStockQuantity(Integer stockQuantity) {
        this.stockQuantity = stockQuantity;
    }

    public Integer getSoldQuantity() {
        return soldQuantity;
    }

    public void setSoldQuantity(Integer soldQuantity) {
        this.soldQuantity = soldQuantity;
    }

    public Integer getWarningQuantity() {
        return warningQuantity;
    }

    public void setWarningQuantity(Integer warningQuantity) {
        this.warningQuantity = warningQuantity;
    }

    public Date getLastRestock() {
        return lastRestock;
    }

    public void setLastRestock(Date lastRestock) {
        this.lastRestock = lastRestock;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    // 检查库存状态
    public String getStockStatus() {
        if (stockQuantity <= 0) {
            return "缺货";
        } else if (stockQuantity <= warningQuantity) {
            return "库存紧张";
        } else {
            return "有货";
        }
    }

    // 获取库存状态颜色
    public String getStockStatusColor() {
        if (stockQuantity <= 0) {
            return "red";
        } else if (stockQuantity <= warningQuantity) {
            return "orange";
        } else {
            return "green";
        }
    }

    @Override
    public String toString() {
        return "Inventory [inventoryId=" + inventoryId + ", productId=" + productId +
                ", stockQuantity=" + stockQuantity + "]";
    }
}