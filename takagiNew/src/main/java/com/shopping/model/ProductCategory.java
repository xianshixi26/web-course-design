package com.shopping.model;

/**
 * 商品分类实体类
 */
public class ProductCategory {
    private Integer categoryId;
    private String categoryName;
    private Integer parentId;
    private String icon;
    private String description;
    private Integer sortOrder;

    // 构造方法
    public ProductCategory() {
        super();
    }

    public ProductCategory(String categoryName, Integer parentId, String icon) {
        this.categoryName = categoryName;
        this.parentId = parentId;
        this.icon = icon;
    }

    // getter 和 setter 方法
    public Integer getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(Integer categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public Integer getParentId() {
        return parentId;
    }

    public void setParentId(Integer parentId) {
        this.parentId = parentId;
    }

    public String getIcon() {
        return icon;
    }

    public void setIcon(String icon) {
        this.icon = icon;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getSortOrder() {
        return sortOrder;
    }

    public void setSortOrder(Integer sortOrder) {
        this.sortOrder = sortOrder;
    }

    @Override
    public String toString() {
        return "ProductCategory [categoryId=" + categoryId + ", categoryName=" + categoryName + "]";
    }
}