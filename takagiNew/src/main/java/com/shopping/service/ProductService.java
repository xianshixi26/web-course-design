package com.shopping.service;

import com.shopping.model.Product;
import java.util.List;

/**
 * 商品业务逻辑接口
 */
public interface ProductService {

    /**
     * 添加商品
     */
    boolean addProduct(Product product) throws Exception;

    /**
     * 删除商品（逻辑删除）
     */
    boolean deleteProduct(Integer productId) throws Exception;

    /**
     * 更新商品信息
     */
    boolean updateProduct(Product product) throws Exception;

    /**
     * 根据ID获取商品详情
     */
    Product getProductById(Integer productId) throws Exception;

    /**
     * 获取所有商品
     */
    List<Product> getAllProducts() throws Exception;

    /**
     * 根据分类获取商品
     */
    List<Product> getProductsByCategory(Integer categoryId) throws Exception;

    /**
     * 搜索商品
     */
    List<Product> searchProducts(String keyword) throws Exception;

    /**
     * 获取热门商品
     */
    List<Product> getHotProducts(int limit) throws Exception;

    /**
     * 获取新品
     */
    List<Product> getNewProducts(int limit) throws Exception;

    /**
     * 分页获取商品
     */
    List<Product> getProductsByPage(int pageNum, int pageSize) throws Exception;

    /**
     * 获取商品总数
     */
    long getProductCount() throws Exception;

    /**
     * 检查商品库存
     */
    boolean checkStock(Integer productId, Integer quantity) throws Exception;

    /**
     * 更新商品库存（减库存）
     */
    boolean reduceStock(Integer productId, Integer quantity) throws Exception;

    /**
     * 更新商品销量（增销量）
     */
    boolean increaseSold(Integer productId, Integer quantity) throws Exception;
}