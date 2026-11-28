package com.shopping.dao;

import java.util.List;
import java.util.Map;

/**
 * 基础DAO接口，定义通用数据访问操作
 * @param <T> 实体类型
 */
public interface BaseDAO<T> {

    /**
     * 添加记录
     */
    int insert(T entity) throws Exception;

    /**
     * 根据ID删除记录
     */
    int deleteById(Object id) throws Exception;

    /**
     * 更新记录
     */
    int update(T entity) throws Exception;

    /**
     * 根据ID查询记录
     */
    T findById(Object id) throws Exception;

    /**
     * 查询所有记录
     */
    List<T> findAll() throws Exception;

    /**
     * 根据条件查询记录
     */
    List<T> findByCondition(Map<String, Object> condition) throws Exception;

    /**
     * 分页查询
     */
    List<T> findByPage(int pageNum, int pageSize) throws Exception;

    /**
     * 统计记录总数
     */
    long count() throws Exception;
}