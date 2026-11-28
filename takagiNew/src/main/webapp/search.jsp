<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
    String keyword = request.getParameter("keyword") != null ? request.getParameter("keyword") : "";
    String category = request.getParameter("category") != null ? request.getParameter("category") : "all";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>搜索商品 - 高木同学购物网</title>
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

    <style>
        /* 定义CSS变量 - 高木同学主题色 */
        :root {
            /* 主色调 */
            --takagi-pink: #ff6b8b;          /* 主粉色 - 高木同学的代表色 */
            --takagi-pink-light: #ffa8c1;    /* 浅粉色 */
            --takagi-pink-lighter: #ffd9e4;  /* 更浅粉色 */
            --takagi-blue: #007bff;          /* 蓝色 */
            --takagi-blue-light: #66b3ff;    /* 浅蓝色 */
            --takagi-yellow: #ffd166;        /* 黄色 */
            --takagi-purple: #9d4edd;        /* 紫色 */
            --takagi-green: #06d6a0;         /* 绿色 */

            /* 中性色 */
            --takagi-bg: #f8f9ff;            /* 背景色 */
            --takagi-bg-light: #ffffff;      /* 浅背景色 */
            --takagi-border: #e6e6fa;        /* 边框色 */
            --takagi-border-light: #f0f0ff;  /* 浅边框色 */

            /* 文本颜色 */
            --takagi-text: #333344;          /* 主要文本 */
            --takagi-text-light: #666677;    /* 次要文本 */
            --takagi-text-lighter: #9999aa;  /* 更浅文本 */

            /* 功能色 */
            --takagi-success: #06d6a0;       /* 成功 */
            --takagi-warning: #ffd166;       /* 警告 */
            --takagi-error: #ef476f;         /* 错误 */
            --takagi-info: #118ab2;          /* 信息 */
        }

        /* 搜索页面样式 */
        .search-page {
            min-height: 100vh;
            background: linear-gradient(135deg, var(--takagi-bg) 0%, #fff5f8 100%);
            position: relative;
            overflow-x: hidden;
            font-family: 'Segoe UI', 'Microsoft YaHei', sans-serif;
        }

        /* 搜索容器 */
        .search-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 30px 20px;
            position: relative;
            z-index: 10;
        }

        /* 搜索标题 */
        .search-header {
            text-align: center;
            margin-bottom: 40px;
        }

        .search-title {
            color: var(--takagi-text);
            font-size: 2.2em;
            margin-bottom: 15px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.1);
            background: linear-gradient(45deg, var(--takagi-pink), var(--takagi-purple));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: inline-block;
        }

        .search-subtitle {
            color: var(--takagi-text-light);
            font-size: 1.1em;
            max-width: 600px;
            margin: 0 auto;
            line-height: 1.6;
        }

        /* 搜索框区域 */
        .search-box-section {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 40px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            border: 2px solid var(--takagi-border);
            backdrop-filter: blur(10px);
        }

        /* 搜索表单 */
        .search-form {
            display: flex;
            gap: 15px;
            margin-bottom: 25px;
        }

        @media (max-width: 768px) {
            .search-form {
                flex-direction: column;
            }
        }

        .search-input-wrapper {
            flex: 1;
            position: relative;
        }

        .search-input {
            width: 100%;
            padding: 15px 50px 15px 20px;
            border: 2px solid var(--takagi-border);
            border-radius: 15px;
            font-size: 16px;
            transition: all 0.3s ease;
            background: white;
            color: var(--takagi-text);
            font-family: inherit;
        }

        .search-input:focus {
            outline: none;
            border-color: var(--takagi-pink);
            box-shadow: 0 0 0 3px rgba(255, 107, 139, 0.2);
        }

        .search-icon {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--takagi-pink);
            font-size: 20px;
            pointer-events: none;
        }

        .search-btn {
            padding: 15px 30px;
            background: var(--takagi-pink);
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 10px;
            white-space: nowrap;
            font-family: inherit;
        }

        .search-btn:hover {
            background: #ff7eb3;
            transform: translateY(-3px);
            box-shadow: 0 6px 15px rgba(255, 158, 198, 0.3);
        }

        /* 分类筛选 */
        .category-filters {
            margin-bottom: 20px;
        }

        .filter-title {
            font-size: 1.1em;
            color: var(--takagi-text);
            margin-bottom: 15px;
            font-weight: 500;
        }

        .filter-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }

        .filter-btn {
            padding: 8px 18px;
            background: var(--takagi-bg);
            color: var(--takagi-text);
            border: 1px solid var(--takagi-border);
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: inherit;
        }

        .filter-btn:hover {
            background: var(--takagi-pink);
            color: white;
            border-color: var(--takagi-pink);
        }

        .filter-btn.active {
            background: var(--takagi-pink);
            color: white;
            border-color: var(--takagi-pink);
        }

        /* 搜索结果信息 */
        .search-results-info {
            background: var(--takagi-bg);
            padding: 20px;
            border-radius: 15px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .results-count {
            color: var(--takagi-text);
            font-size: 1.1em;
            font-weight: 500;
        }

        .results-count strong {
            color: var(--takagi-pink);
        }

        .sort-options {
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .sort-label {
            color: var(--takagi-text-light);
            font-size: 14px;
        }

        .sort-select {
            padding: 8px 15px;
            border: 1px solid var(--takagi-border);
            border-radius: 10px;
            background: white;
            color: var(--takagi-text);
            font-size: 14px;
            cursor: pointer;
            font-family: inherit;
        }

        .sort-select:focus {
            outline: none;
            border-color: var(--takagi-pink);
        }

        /* 搜索结果网格 */
        .search-results-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 25px;
            margin-bottom: 40px;
        }

        @media (max-width: 768px) {
            .search-results-grid {
                grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
                gap: 20px;
            }
        }

        @media (max-width: 576px) {
            .search-results-grid {
                grid-template-columns: 1fr;
            }
        }

        /* 商品卡片 */
        .search-product-card {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
            transition: all 0.3s ease;
            border: 2px solid transparent;
            position: relative;
        }

        .search-product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.15);
            border-color: var(--takagi-pink);
        }

        .search-product-badge {
            position: absolute;
            top: 10px;
            left: 10px;
            background: var(--takagi-pink);
            color: white;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            z-index: 2;
        }

        .search-product-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
            border-bottom: 1px solid var(--takagi-border);
        }

        .search-product-info {
            padding: 20px;
        }

        .search-product-name {
            font-size: 1.1em;
            color: var(--takagi-text);
            margin-bottom: 10px;
            font-weight: 600;
            line-height: 1.4;
            height: 48px;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
        }

        .search-product-desc {
            color: var(--takagi-text-light);
            font-size: 0.9em;
            margin-bottom: 15px;
            line-height: 1.4;
            height: 40px;
            overflow: hidden;
        }

        .search-product-price {
            color: var(--takagi-pink);
            font-size: 1.2em;
            font-weight: bold;
            margin-bottom: 15px;
        }

        .search-product-original-price {
            color: var(--takagi-text-lighter);
            text-decoration: line-through;
            margin-left: 10px;
            font-size: 0.9em;
        }

        .search-product-actions {
            display: flex;
            gap: 10px;
        }

        .search-add-to-cart {
            flex: 2;
            padding: 10px;
            background: var(--takagi-bg);
            color: var(--takagi-pink);
            border: none;
            border-radius: 20px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 5px;
            font-weight: 500;
            font-family: inherit;
        }

        .search-add-to-cart:hover {
            background: var(--takagi-pink);
            color: white;
        }

        .search-view-detail {
            flex: 1;
            padding: 10px;
            background: white;
            color: var(--takagi-blue);
            border: 1px solid var(--takagi-border);
            border-radius: 20px;
            font-size: 14px;
            text-decoration: none;
            text-align: center;
            transition: all 0.3s ease;
            font-weight: 500;
        }

        .search-view-detail:hover {
            background: var(--takagi-blue);
            color: white;
            border-color: var(--takagi-blue);
        }

        /* 空状态 */
        .search-empty-state {
            text-align: center;
            padding: 60px 20px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.08);
            margin: 30px 0;
        }

        .empty-state-icon {
            font-size: 80px;
            margin-bottom: 20px;
            color: var(--takagi-border);
        }

        .empty-state-title {
            color: var(--takagi-text);
            font-size: 1.5em;
            margin-bottom: 15px;
        }

        .empty-state-message {
            color: var(--takagi-text-light);
            font-size: 1em;
            margin-bottom: 25px;
            max-width: 500px;
            margin-left: auto;
            margin-right: auto;
            line-height: 1.6;
        }

        /* 热门搜索 */
        .popular-searches {
            background: white;
            border-radius: 20px;
            padding: 30px;
            margin-top: 40px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.08);
        }

        .popular-title {
            color: var(--takagi-text);
            font-size: 1.3em;
            margin-bottom: 20px;
            font-weight: 500;
        }

        .popular-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }

        .popular-tag {
            padding: 8px 16px;
            background: var(--takagi-bg);
            color: var(--takagi-text);
            border-radius: 20px;
            font-size: 14px;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .popular-tag:hover {
            background: var(--takagi-pink);
            color: white;
            transform: translateY(-2px);
        }

        /* 分页 */
        .pagination {
            display: flex;
            justify-content: center;
            gap: 10px;
            margin-top: 40px;
            flex-wrap: wrap;
        }

        .page-btn {
            padding: 10px 18px;
            background: white;
            color: var(--takagi-text);
            border: 1px solid var(--takagi-border);
            border-radius: 10px;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: inherit;
        }

        .page-btn:hover {
            background: var(--takagi-bg);
            border-color: var(--takagi-pink);
        }

        .page-btn.active {
            background: var(--takagi-pink);
            color: white;
            border-color: var(--takagi-pink);
        }

        .page-btn.disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .page-btn.disabled:hover {
            background: white;
            border-color: var(--takagi-border);
        }

        /* 加载动画 */
        .search-loading {
            text-align: center;
            padding: 40px;
            display: none;
        }

        .loading-spinner {
            width: 50px;
            height: 50px;
            border: 4px solid var(--takagi-bg);
            border-top: 4px solid var(--takagi-pink);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .loading-text {
            color: var(--takagi-text);
            font-size: 1em;
        }
    </style>
</head>
<body class="search-page">
<!-- 包含公共头部 -->
<jsp:include page="/jsp/common/header.jsp"/>

<!-- 搜索容器 -->
<div class="search-container">
    <!-- 搜索标题 -->
    <div class="search-header">
        <h1 class="search-title">🔍 搜索商品</h1>
        <p class="search-subtitle">发现高木同学购物网的精美商品，输入关键词查找您想要的商品</p>
    </div>

    <!-- 搜索框区域 -->
    <div class="search-box-section">
        <!-- 搜索表单 -->
        <form id="searchForm" method="get" action="<%= contextPath %>/jsp/search.jsp" class="search-form">
            <div class="search-input-wrapper">
                <input type="text"
                       name="keyword"
                       id="searchInput"
                       class="search-input"
                       placeholder="输入商品名称、描述或关键词..."
                       value="<%= keyword %>"
                       autocomplete="off">
                <div class="search-icon">
                    <i class="fas fa-search"></i>
                </div>
            </div>
            <button type="submit" class="search-btn" id="searchButton">
                <i class="fas fa-search"></i> 搜索商品
            </button>
        </form>

        <!-- 分类筛选 -->
        <div class="category-filters">
            <div class="filter-title">📂 按分类筛选:</div>
            <div class="filter-buttons" id="categoryFilters">
                <button type="button" class="filter-btn <%= "all".equals(category) ? "active" : "" %>" data-category="all">全部商品</button>
                <button type="button" class="filter-btn <%= "electronics".equals(category) ? "active" : "" %>" data-category="electronics">电器数码</button>
                <button type="button" class="filter-btn <%= "clothing".equals(category) ? "active" : "" %>" data-category="clothing">衣物服饰</button>
                <button type="button" class="filter-btn <%= "food".equals(category) ? "active" : "" %>" data-category="food">美食饮品</button>
                <button type="button" class="filter-btn <%= "home".equals(category) ? "active" : "" %>" data-category="home">居家生活</button>
                <button type="button" class="filter-btn <%= "sports".equals(category) ? "active" : "" %>" data-category="sports">运动户外</button>
                <button type="button" class="filter-btn <%= "digital".equals(category) ? "active" : "" %>" data-category="digital">数码配件</button>
            </div>
        </div>
    </div>

    <!-- 加载动画 -->
    <div class="search-loading" id="searchLoading">
        <div class="loading-spinner"></div>
        <div class="loading-text">正在搜索商品...</div>
    </div>

    <!-- 搜索结果区域 -->
    <div id="searchResultsSection" style="display: <%= keyword.isEmpty() ? "none" : "block" %>">
        <!-- 搜索结果信息 -->
        <div class="search-results-info">
            <div class="results-count">
                找到 <strong id="resultsCount">0</strong> 个相关商品
                <c:if test="<%= !keyword.isEmpty() %>">
                    关于 "<strong><%= keyword %></strong>"
                </c:if>
            </div>
            <div class="sort-options">
                <span class="sort-label">排序:</span>
                <select class="sort-select" id="sortSelect">
                    <option value="relevance">相关度优先</option>
                    <option value="price_asc">价格从低到高</option>
                    <option value="price_desc">价格从高到低</option>
                    <option value="newest">最新上架</option>
                    <option value="popular">最受欢迎</option>
                </select>
            </div>
        </div>

        <!-- 搜索结果网格 -->
        <div class="search-results-grid" id="searchResultsGrid">
            <!-- 搜索结果会通过JavaScript动态加载 -->
        </div>

        <!-- 分页 -->
        <div class="pagination" id="pagination">
            <!-- 分页按钮会通过JavaScript动态生成 -->
        </div>
    </div>

    <!-- 空状态 -->
    <div id="searchEmptyState" class="search-empty-state" style="display: <%= keyword.isEmpty() ? "block" : "none" %>">
        <div class="empty-state-icon">🔍</div>
        <h2 class="empty-state-title">
            <c:choose>
                <c:when test="<%= keyword.isEmpty() %>">
                    请输入搜索关键词
                </c:when>
                <c:otherwise>
                    没有找到相关商品
                </c:otherwise>
            </c:choose>
        </h2>
        <p class="empty-state-message">
            <c:choose>
                <c:when test="<%= keyword.isEmpty() %>">
                    在搜索框中输入商品名称、描述或关键词，点击搜索按钮开始查找
                </c:when>
                <c:otherwise>
                    抱歉，没有找到与 "<%= keyword %>" 相关的商品<br>
                    请尝试其他关键词或浏览热门商品
                </c:otherwise>
            </c:choose>
        </p>
    </div>

    <!-- 热门搜索 -->
    <div class="popular-searches">
        <h3 class="popular-title">🔥 热门搜索:</h3>
        <div class="popular-tags">
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=高木" class="popular-tag">高木</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=智能手机" class="popular-tag">智能手机</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=校服" class="popular-tag">校服</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=饼干" class="popular-tag">饼干</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=充电宝" class="popular-tag">充电宝</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=智能手表" class="popular-tag">智能手表</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=运动鞋" class="popular-tag">运动鞋</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=巧克力" class="popular-tag">巧克力</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=二次元" class="popular-tag">二次元</a>
            <a href="<%= contextPath %>/jsp/search.jsp?keyword=动漫周边" class="popular-tag">动漫周边</a>
        </div>
    </div>
</div>

<!-- 简化的JavaScript -->
<script>
    document.addEventListener('DOMContentLoaded', function() {
        // 初始化搜索表单
        initSearchForm();

        // 如果有搜索关键词，显示结果
        const keyword = '<%= keyword %>';
        if (keyword && keyword.trim() !== '') {
            performSearch(keyword, '<%= category %>');
        }
    });

    function initSearchForm() {
        const searchForm = document.getElementById('searchForm');
        const searchInput = document.getElementById('searchInput');
        const categoryButtons = document.querySelectorAll('.filter-btn');

        // 表单提交
        if (searchForm) {
            searchForm.addEventListener('submit', function(e) {
                e.preventDefault();
                const keyword = searchInput.value.trim();
                const category = document.querySelector('.filter-btn.active').getAttribute('data-category');

                if (!keyword) {
                    alert('请输入搜索关键词');
                    searchInput.focus();
                    return;
                }

                // 执行搜索
                performSearch(keyword, category);
            });
        }

        // 分类按钮点击
        categoryButtons.forEach(btn => {
            btn.addEventListener('click', function() {
                categoryButtons.forEach(b => b.classList.remove('active'));
                this.classList.add('active');

                const keyword = searchInput.value.trim();
                if (keyword) {
                    performSearch(keyword, this.getAttribute('data-category'));
                }
            });
        });

        // 热门标签点击
        document.querySelectorAll('.popular-tag').forEach(tag => {
            tag.addEventListener('click', function(e) {
                e.preventDefault();
                const href = this.getAttribute('href');
                window.location.href = href;
            });
        });
    }

    function performSearch(keyword, category) {
        const loadingEl = document.getElementById('searchLoading');
        const resultsSection = document.getElementById('searchResultsSection');
        const emptyState = document.getElementById('searchEmptyState');

        // 显示加载
        if (loadingEl) loadingEl.style.display = 'block';
        if (resultsSection) resultsSection.style.display = 'none';
        if (emptyState) emptyState.style.display = 'none';

        // 模拟延迟
        setTimeout(() => {
            // 模拟数据
            const results = simulateSearchResults(keyword, category);

            // 隐藏加载
            if (loadingEl) loadingEl.style.display = 'none';

            // 显示结果
            if (results.length > 0) {
                if (resultsSection) resultsSection.style.display = 'block';
                displayResults(results, keyword);
            } else {
                if (emptyState) {
                    emptyState.style.display = 'block';
                    emptyState.querySelector('.empty-state-title').textContent = '没有找到相关商品';
                    emptyState.querySelector('.empty-state-message').innerHTML =
                        '抱歉，没有找到与 "' + keyword + '" 相关的商品<br>请尝试其他关键词或浏览热门商品';
                }
            }
        }, 800);
    }

    function simulateSearchResults(keyword, category) {
        // 模拟商品数据
        const products = [
            {id: 1, name: '高木定制智能手机', desc: '专为高木同学设计的智能手机', price: 2999, originalPrice: 3499, category: 'electronics', badge: '新品'},
            {id: 101, name: '高木同款校服', desc: '高木同学同款校服', price: 299, originalPrice: 399, category: 'clothing', badge: '热卖'},
            {id: 201, name: '高木自制饼干', desc: '高木同学亲手制作的饼干', price: 39, originalPrice: 49, category: 'food', badge: '推荐'},
            {id: 501, name: '大容量充电宝', desc: '支持快充，便携设计', price: 99, originalPrice: 129, category: 'electronics', badge: '特价'},
            {id: 3, name: 'Takagi智能手表', desc: '智能运动手表', price: 899, originalPrice: 1099, category: 'electronics', badge: '热卖'},
            {id: 103, name: '舒适运动鞋', desc: '专业运动鞋', price: 399, originalPrice: 499, category: 'sports', badge: '推荐'},
            {id: 203, name: '巧克力礼盒', desc: '精选进口巧克力', price: 89, originalPrice: 119, category: 'food', badge: '新品'}
        ];

        // 过滤
        const searchLower = keyword.toLowerCase();
        let filtered = products.filter(p =>
            p.name.toLowerCase().includes(searchLower) ||
            p.desc.toLowerCase().includes(searchLower)
        );

        if (category !== 'all') {
            filtered = filtered.filter(p => p.category === category);
        }

        return filtered;
    }

    function displayResults(products, keyword) {
        const grid = document.getElementById('searchResultsGrid');
        const countEl = document.getElementById('resultsCount');

        if (countEl) countEl.textContent = products.length;

        let html = '';
        products.forEach(p => {
            html += `
                <div class="search-product-card">
                    <div class="search-product-badge">${p.badge}</div>
                    <img src="<%= contextPath %>/images/default-product.jpg" alt="${p.name}" class="search-product-image">
                    <div class="search-product-info">
                        <h3 class="search-product-name">${p.name}</h3>
                        <p class="search-product-desc">${p.desc}</p>
                        <div class="search-product-price">
                            ¥${p.price.toFixed(2)}
                            <span class="search-product-original-price">¥${p.originalPrice.toFixed(2)}</span>
                        </div>
                        <div class="search-product-actions">
                            <button class="search-add-to-cart" onclick="addToCart(${p.id})">
                                <i class="fas fa-cart-plus"></i> 加入购物车
                            </button>
                            <a href="<%= contextPath %>/jsp/product/detail.jsp?id=${p.id}" class="search-view-detail">详情</a>
                        </div>
                    </div>
                </div>
                `;
        });

        if (grid) grid.innerHTML = html;

        // 更新分页
        updatePagination(products.length);
    }

    function updatePagination(total) {
        const pagination = document.getElementById('pagination');
        if (total <= 8) {
            pagination.innerHTML = '';
            return;
        }

        pagination.innerHTML = `
                <button class="page-btn disabled">上一页</button>
                <button class="page-btn active">1</button>
                <button class="page-btn">2</button>
                <button class="page-btn">3</button>
                <button class="page-btn">下一页</button>
            `;
    }

    function addToCart(productId) {
        alert('商品已添加到购物车！商品ID: ' + productId);
        // 在实际应用中，这里应该调用添加购物车的API
    }
</script>
</body>
</html>