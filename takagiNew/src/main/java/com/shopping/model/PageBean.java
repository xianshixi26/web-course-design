package com.shopping.model;

import java.util.List;

/**
 * 分页实体类
 */
public class PageBean<T> {
    private int currentPage;    // 当前页
    private int pageSize;       // 每页显示条数
    private int totalCount;     // 总记录数
    private int totalPage;      // 总页数
    private List<T> list;       // 当前页数据

    // 构造方法
    public PageBean() {
        super();
    }

    public PageBean(int currentPage, int pageSize, int totalCount) {
        this.currentPage = currentPage;
        this.pageSize = pageSize;
        this.totalCount = totalCount;
        // 计算总页数
        this.totalPage = (int) Math.ceil(totalCount * 1.0 / pageSize);
    }

    // getter 和 setter 方法
    public int getCurrentPage() {
        return currentPage;
    }

    public void setCurrentPage(int currentPage) {
        this.currentPage = currentPage;
    }

    public int getPageSize() {
        return pageSize;
    }

    public void setPageSize(int pageSize) {
        this.pageSize = pageSize;
    }

    public int getTotalCount() {
        return totalCount;
    }

    public void setTotalCount(int totalCount) {
        this.totalCount = totalCount;
        // 重新计算总页数
        this.totalPage = (int) Math.ceil(totalCount * 1.0 / pageSize);
    }

    public int getTotalPage() {
        return totalPage;
    }

    public void setTotalPage(int totalPage) {
        this.totalPage = totalPage;
    }

    public List<T> getList() {
        return list;
    }

    public void setList(List<T> list) {
        this.list = list;
    }

    // 获取起始索引
    public int getStartIndex() {
        return (currentPage - 1) * pageSize;
    }

    // 是否有上一页
    public boolean hasPrevious() {
        return currentPage > 1;
    }

    // 是否有下一页
    public boolean hasNext() {
        return currentPage < totalPage;
    }

    // 获取上一页
    public int getPreviousPage() {
        return hasPrevious() ? currentPage - 1 : 1;
    }

    // 获取下一页
    public int getNextPage() {
        return hasNext() ? currentPage + 1 : totalPage;
    }

    @Override
    public String toString() {
        return "PageBean [currentPage=" + currentPage + ", pageSize=" + pageSize +
                ", totalCount=" + totalCount + ", totalPage=" + totalPage + "]";
    }
}