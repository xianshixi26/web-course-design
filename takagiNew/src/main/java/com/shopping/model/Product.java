package com.shopping.model;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 商品实体类 - 包含完整字段和库存管理功能
 */
public class Product {
    // 基本信息
    private Integer productId;          // 商品ID
    private String productName;         // 商品名称
    private Integer categoryId;         // 分类ID
    private BigDecimal price;           // 价格
    private BigDecimal marketPrice;     // 市场价
    private String description;         // 描述
    private String mainImage;           // 主图
    private String detailImages;        // 详情图
    private Integer status;             // 状态（1-上架，0-下架）
    private Date createTime;            // 创建时间
    private Date updateTime;            // 更新时间

    // 扩展字段（用于显示）
    private String categoryName;        // 分类名称
    private Integer stockQuantity;      // ★ 库存数量
    private Integer soldQuantity;       // ★ 已售数量
    private Integer hotLevel;           // ★ 热门等级

    // =====【构造方法】=====

    /**
     * 默认构造方法
     */
    public Product() {
        super();
    }

    /**
     * 便捷构造方法
     */
    public Product(String productName, Integer categoryId, BigDecimal price,
                   String description, String mainImage) {
        this.productName = productName;
        this.categoryId = categoryId;
        this.price = price;
        this.description = description;
        this.mainImage = mainImage;
        this.status = 1;  // 默认上架
        this.createTime = new Date();
        this.stockQuantity = 0;  // 默认库存为0
        this.soldQuantity = 0;   // 默认已售0
    }

    // =====【库存管理方法】=====

    /**
     * ★ 检查库存是否充足
     * @param quantity 需要购买的数量
     * @return 库存是否足够
     */
    public boolean isStockSufficient(Integer quantity) {
        if (stockQuantity == null || quantity == null) {
            return false;
        }
        return stockQuantity >= quantity;
    }

    /**
     * ★ 获取最大可购买数量
     * @return 当前最大可购买数量
     */
    public Integer getMaxPurchaseQuantity() {
        return stockQuantity != null ? stockQuantity : 0;
    }

    /**
     * ★ 获取库存状态文本
     * @return 库存状态描述
     */
    public String getStockStatusText() {
        if (stockQuantity == null) {
            return "库存未设置";
        }
        if (stockQuantity > 20) {
            return "库存充足";
        } else if (stockQuantity > 0) {
            return "仅剩" + stockQuantity + "件";
        } else {
            return "已售罄";
        }
    }

    /**
     * ★ 获取库存状态样式类
     * @return CSS样式类名
     */
    public String getStockStatusClass() {
        if (stockQuantity == null) {
            return "stock-unknown";
        }
        if (stockQuantity > 20) {
            return "stock-sufficient";
        } else if (stockQuantity > 0) {
            return "stock-low";
        } else {
            return "stock-empty";
        }
    }

    // =====【业务计算方法】=====

    /**
     * 获取折扣信息
     * @return 折扣百分比（如：8.5折返回"15%"）
     */
    public String getDiscount() {
        if (marketPrice != null && marketPrice.compareTo(BigDecimal.ZERO) > 0 &&
                price != null && price.compareTo(BigDecimal.ZERO) > 0) {
            // 计算折扣率 = (市场价-售价)/市场价
            BigDecimal discount = marketPrice.subtract(price)
                    .divide(marketPrice, 4, BigDecimal.ROUND_HALF_UP)  // 保留4位小数
                    .multiply(new BigDecimal(100));  // 转百分比

            return discount.setScale(0, BigDecimal.ROUND_HALF_UP) + "%";  // 四舍五入取整
        }
        return "";
    }

    /**
     * 计算节省金额
     * @return 节省的金额
     */
    public BigDecimal getSaveAmount() {
        if (marketPrice != null && price != null) {
            return marketPrice.subtract(price);
        }
        return BigDecimal.ZERO;
    }

    /**
     * 获取商品小计
     * @param quantity 数量
     * @return 小计金额
     */
    public BigDecimal getSubtotal(Integer quantity) {
        if (price != null && quantity != null && quantity > 0) {
            return price.multiply(new BigDecimal(quantity));
        }
        return BigDecimal.ZERO;
    }

    /**
     * ★ 安全减少库存（下单时使用）
     * @param quantity 要减少的数量
     * @return 是否成功
     */
    public boolean safeDecreaseStock(Integer quantity) {
        if (stockQuantity == null || quantity == null || quantity <= 0) {
            return false;
        }
        if (stockQuantity >= quantity) {
            stockQuantity -= quantity;
            if (soldQuantity == null) {
                soldQuantity = 0;
            }
            soldQuantity += quantity;  // 增加已售数量
            return true;
        }
        return false;
    }

    /**
     * ★ 增加库存（补货时使用）
     * @param quantity 要增加的数量
     */
    public void increaseStock(Integer quantity) {
        if (quantity != null && quantity > 0) {
            if (stockQuantity == null) {
                stockQuantity = 0;
            }
            stockQuantity += quantity;
        }
    }

    // =====【商品状态判断方法】=====

    /**
     * 判断商品是否上架
     * @return 是否上架
     */
    public boolean isOnSale() {
        return status != null && status == 1;
    }

    /**
     * 判断商品是否热门
     * @return 是否热门商品
     */
    public boolean isHotProduct() {
        return hotLevel != null && hotLevel > 0;
    }

    // =====【标准getter和setter方法】=====

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public Integer getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(Integer categoryId) {
        this.categoryId = categoryId;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public BigDecimal getMarketPrice() {
        return marketPrice;
    }

    public void setMarketPrice(BigDecimal marketPrice) {
        this.marketPrice = marketPrice;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getMainImage() {
        return mainImage;
    }

    public void setMainImage(String mainImage) {
        this.mainImage = mainImage;
    }

    public String getDetailImages() {
        return detailImages;
    }

    public void setDetailImages(String detailImages) {
        this.detailImages = detailImages;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    // ★ 库存相关getter/setter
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

    public Integer getHotLevel() {
        return hotLevel;
    }

    public void setHotLevel(Integer hotLevel) {
        this.hotLevel = hotLevel;
    }

    // =====【toString方法】=====

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();
        sb.append("Product [")
                .append("productId=").append(productId)
                .append(", productName=").append(productName)
                .append(", price=").append(price)
                .append(", stockQuantity=").append(stockQuantity)  // ★ 显示库存
                .append(", soldQuantity=").append(soldQuantity)    // ★ 显示已售
                .append(", status=").append(status == 1 ? "上架" : "下架")
                .append("]");
        return sb.toString();
    }

    // =====【其他实用方法】=====

    /**
     * 获取完整商品信息（用于日志或调试）
     */
    public String getFullInfo() {
        return String.format("商品ID:%d, 名称:%s, 价格:%.2f, 库存:%d, 已售:%d",
                productId, productName, price, stockQuantity, soldQuantity);
    }

    /**
     * 验证商品数据是否有效
     * @return 错误信息列表，空表示有效
     */
    public String validate() {
        StringBuilder errors = new StringBuilder();

        if (productName == null || productName.trim().isEmpty()) {
            errors.append("商品名称不能为空; ");
        }

        if (price == null || price.compareTo(BigDecimal.ZERO) <= 0) {
            errors.append("商品价格必须大于0; ");
        }

        if (stockQuantity != null && stockQuantity < 0) {
            errors.append("库存数量不能为负数; ");
        }

        return errors.toString();
    }

    /**
     * 克隆当前对象（浅拷贝）
     */
    public Product clone() {
        Product clone = new Product();
        clone.productId = this.productId;
        clone.productName = this.productName;
        clone.categoryId = this.categoryId;
        clone.price = this.price;
        clone.marketPrice = this.marketPrice;
        clone.description = this.description;
        clone.mainImage = this.mainImage;
        clone.detailImages = this.detailImages;
        clone.status = this.status;
        clone.createTime = this.createTime;
        clone.updateTime = this.updateTime;
        clone.categoryName = this.categoryName;
        clone.stockQuantity = this.stockQuantity;
        clone.soldQuantity = this.soldQuantity;
        clone.hotLevel = this.hotLevel;

        return clone;
    }
}