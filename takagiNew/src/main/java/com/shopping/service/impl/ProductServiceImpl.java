package com.shopping.service.impl;

import com.shopping.dao.ProductDAO;
import com.shopping.dao.impl.ProductDAOImpl;
import com.shopping.model.Product;
import com.shopping.service.ProductService;
import java.util.List;

/**
 * 商品业务逻辑实现类
 */
public class ProductServiceImpl implements ProductService {

    private ProductDAO productDAO = new ProductDAOImpl();

    @Override
    public boolean addProduct(Product product) throws Exception {
        // 设置默认值
        if (product.getStatus() == null) {
            product.setStatus(1);
        }

        int result = productDAO.insert(product);
        return result > 0;
    }

    @Override
    public boolean deleteProduct(Integer productId) throws Exception {
        int result = productDAO.deleteById(productId);
        return result > 0;
    }

    @Override
    public boolean updateProduct(Product product) throws Exception {
        int result = productDAO.update(product);
        return result > 0;
    }

    @Override
    public Product getProductById(Integer productId) throws Exception {
        return productDAO.findById(productId);
    }

    @Override
    public List<Product> getAllProducts() throws Exception {
        return productDAO.findAll();
    }

    @Override
    public List<Product> getProductsByCategory(Integer categoryId) throws Exception {
        return productDAO.findByCategoryId(categoryId);
    }

    @Override
    public List<Product> searchProducts(String keyword) throws Exception {
        if (keyword == null || keyword.trim().isEmpty()) {
            return getAllProducts();
        }
        return productDAO.findByName(keyword.trim());
    }

    @Override
    public List<Product> getHotProducts(int limit) throws Exception {
        return productDAO.findHotProducts(limit);
    }

    @Override
    public List<Product> getNewProducts(int limit) throws Exception {
        return productDAO.findNewProducts(limit);
    }

    @Override
    public List<Product> getProductsByPage(int pageNum, int pageSize) throws Exception {
        if (pageNum < 1) pageNum = 1;
        if (pageSize < 1) pageSize = 10;
        return productDAO.findByPage(pageNum, pageSize);
    }

    @Override
    public long getProductCount() throws Exception {
        return productDAO.count();
    }

    @Override
    public boolean checkStock(Integer productId, Integer quantity) throws Exception {
        Product product = getProductById(productId);
        if (product == null) {
            return false;
        }
        return product.getStockQuantity() != null && product.getStockQuantity() >= quantity;
    }

    @Override
    public boolean reduceStock(Integer productId, Integer quantity) throws Exception {
        int result = productDAO.updateStock(productId, quantity);
        return result > 0;
    }

    @Override
    public boolean increaseSold(Integer productId, Integer quantity) throws Exception {
        int result = productDAO.updateSold(productId, quantity);
        return result > 0;
    }
}