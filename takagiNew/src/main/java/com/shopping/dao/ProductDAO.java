package com.shopping.dao;

import com.shopping.model.Product;
import java.util.List;

/**
 * 商品数据访问接口
 */
public interface ProductDAO extends BaseDAO<Product> {

    /**
     * 根据分类ID查询商品
     */
    List<Product> findByCategoryId(Integer categoryId) throws Exception;

    /**
     * 根据商品名称模糊查询
     */
    List<Product> findByName(String keyword) throws Exception;

    /**
     * 查询热门商品
     */
    List<Product> findHotProducts(int limit) throws Exception;

    /**
     * 查询新品上架
     */
    List<Product> findNewProducts(int limit) throws Exception;

    /**
     * 根据价格区间查询
     */
    List<Product> findByPriceRange(Double minPrice, Double maxPrice) throws Exception;

    /**
     * 更新商品库存
     */
    int updateStock(Integer productId, Integer quantity) throws Exception;

    /**
     * 更新商品销量
     */
    int updateSold(Integer productId, Integer quantity) throws Exception;
}