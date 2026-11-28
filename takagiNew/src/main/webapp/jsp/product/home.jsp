<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>

<c:set var="categoryName" value="居家生活"/>
<c:set var="categoryDesc" value="温馨家居，打造舒适生活空间！家具、日用、装饰一应俱全。"/>
<c:set var="categoryIcon" value="🏠"/>
<c:set var="bgImage" value="home-bg.jpg"/>
<c:set var="defaultImg" value="${contextPath}/images/default.jpg"/>

<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${categoryName} - 高木同学购物网</title>
    <link rel="stylesheet" href="${contextPath}/css/style.css">
    <link rel="stylesheet" href="${contextPath}/css/takagi-theme.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        /* 居家生活专属样式 - 紫色主题 */
        .home-page {
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
            background: linear-gradient(135deg, #f3e5f5 0%, #e8eaf6 100%);
            font-family: 'Helvetica Neue', Arial, sans-serif;
        }

        /* 粒子容器 */
        .particle-container {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
            overflow: hidden;
        }

        /* 居家主题粒子 */
        .particle {
            position: absolute;
            background-color: #9c27b0;
            border-radius: 50%;
            opacity: 0.6;
            z-index: 1;
            box-shadow: 0 0 3px rgba(156, 39, 176, 0.5);
        }

        /* 居家主题粒子动画 */
        @keyframes particle-fall {
            0% {
                transform: translateY(-100px) translateX(0px) rotate(0deg);
                opacity: 0.8;
            }
            10% {
                transform: translateY(10vh) translateX(10px) rotate(36deg);
                opacity: 1;
            }
            20% {
                transform: translateY(20vh) translateX(-5px) rotate(72deg);
            }
            30% {
                transform: translateY(30vh) translateX(8px) rotate(108deg);
            }
            40% {
                transform: translateY(40vh) translateX(-3px) rotate(144deg);
            }
            50% {
                transform: translateY(50vh) translateX(6px) rotate(180deg);
            }
            60% {
                transform: translateY(60vh) translateX(-2px) rotate(216deg);
            }
            70% {
                transform: translateY(70vh) translateX(4px) rotate(252deg);
            }
            80% {
                transform: translateY(80vh) translateX(-1px) rotate(288deg);
            }
            90% {
                transform: translateY(90vh) translateX(2px) rotate(324deg);
                opacity: 0.7;
            }
            100% {
                transform: translateY(110vh) translateX(0px) rotate(360deg);
                opacity: 0;
            }
        }

        /* 页面容器 */
        .page-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            position: relative;
            z-index: 2;
        }

        /* 分类标题区域 - 紫色主题 */
        .category-header {
            text-align: center;
            margin-bottom: 40px;
            padding: 30px;
            background: linear-gradient(135deg, rgba(156, 39, 176, 0.1) 0%, rgba(123, 31, 162, 0.05) 100%);
            border-radius: 20px;
            box-shadow: 0 8px 32px rgba(156, 39, 176, 0.1);
            position: relative;
            overflow: hidden;
        }

        .category-header::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(156, 39, 176, 0.1) 0%, transparent 70%);
            z-index: -1;
        }

        .category-icon-large {
            font-size: 48px;
            margin-bottom: 15px;
            color: #9c27b0;
            animation: bounce 2s infinite;
            text-shadow: 2px 2px 4px rgba(156, 39, 176, 0.3);
        }

        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }

        .category-title {
            color: #9c27b0;
            font-size: 36px;
            font-weight: bold;
            margin: 15px 0;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.1);
        }

        .category-description {
            color: #666;
            font-size: 18px;
            max-width: 800px;
            margin: 0 auto;
            line-height: 1.6;
            background: rgba(255, 255, 255, 0.8);
            padding: 15px;
            border-radius: 10px;
        }

        /* 筛选区域 - 紫色主题 */
        .filter-section {
            background: white;
            padding: 20px;
            border-radius: 15px;
            margin-bottom: 40px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            border: 1px solid rgba(156, 39, 176, 0.2);
            position: relative;
            overflow: hidden;
        }

        .filter-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 3px;
            background: linear-gradient(90deg, #9c27b0, #ba68c8, #9c27b0);
        }

        .filter-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .search-container {
            flex: 1;
        }

        .search-box {
            display: flex;
            gap: 10px;
        }

        .search-input {
            flex: 1;
            padding: 12px 20px;
            border: 2px solid #9c27b0;
            border-radius: 25px;
            font-size: 16px;
            outline: none;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.9);
        }

        .search-input:focus {
            box-shadow: 0 0 0 3px rgba(156, 39, 176, 0.3);
            border-color: #ba68c8;
        }

        .filter-options {
            display: flex;
            gap: 10px;
        }

        .filter-btn {
            padding: 10px 20px;
            border: 2px solid #9c27b0;
            background: white;
            color: #9c27b0;
            border-radius: 25px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .filter-btn:hover {
            background: #9c27b0;
            color: white;
            transform: translateY(-2px);
        }

        .filter-btn.active {
            background: #9c27b0;
            color: white;
        }

        /* 商品网格 */
        .products-container {
            display: flex;
            justify-content: center;
            margin: 40px auto;
        }

        .products-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 30px;
            width: 100%;
            max-width: 1200px;
        }

        /* 商品卡片样式 - 紫色主题 */
        .product-card {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
            transition: all 0.3s ease;
            position: relative;
            cursor: pointer;
            border: 2px solid transparent;
        }

        .product-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(156, 39, 176, 0.2);
            border-color: #9c27b0;
        }

        .product-badge {
            position: absolute;
            top: 15px;
            left: 15px;
            background: #9c27b0;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            z-index: 2;
        }

        .product-image-wrapper {
            width: 100%;
            height: 220px;
            overflow: hidden;
            position: relative;
            background: #f8f8f8;
            background-image: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><text x="50" y="55" font-size="10" fill="%23ccc" text-anchor="middle">加载中...</text></svg>');
            background-position: center center;
            background-repeat: no-repeat;
        }

        .product-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .product-card:hover .product-image {
            transform: scale(1.05);
        }

        .product-info {
            padding: 20px;
        }

        .product-name {
            font-size: 18px;
            font-weight: bold;
            color: #333;
            margin-bottom: 10px;
            overflow: hidden;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .product-description {
            color: #666;
            font-size: 14px;
            line-height: 1.4;
            margin-bottom: 15px;
            height: 40px;
            overflow: hidden;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
        }

        .product-price-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }

        .product-price {
            color: #9c27b0;
            font-size: 20px;
            font-weight: bold;
        }

        .product-original-price {
            color: #999;
            font-size: 14px;
            text-decoration: line-through;
            margin-left: 10px;
        }

        .product-actions {
            display: flex;
            gap: 10px;
        }

        .add-to-cart-btn {
            flex: 1;
            padding: 10px 15px;
            background: #9c27b0;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            transition: all 0.3s ease;
        }

        .add-to-cart-btn:hover {
            background: #7b1fa2;
            transform: scale(1.05);
        }

        .view-detail-btn {
            padding: 10px 20px;
            background: white;
            color: #9c27b0;
            border: 2px solid #9c27b0;
            border-radius: 8px;
            text-decoration: none;
            font-weight: bold;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .view-detail-btn:hover {
            background: #9c27b0;
            color: white;
        }

        /* 响应式设计 */
        @media (max-width: 1200px) {
            .products-grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }

        @media (max-width: 900px) {
            .products-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .filter-row {
                flex-direction: column;
            }

            .search-box {
                width: 100%;
            }
        }

        @media (max-width: 600px) {
            .products-grid {
                grid-template-columns: 1fr;
            }

            .category-title {
                font-size: 28px;
            }

            .product-actions {
                flex-direction: column;
            }

            .category-header {
                padding: 20px;
            }

            .page-container {
                padding: 10px;
            }
        }
    </style>
</head>
<body>
<div class="takagi-page home-page">
    <!-- 居家粒子动画容器 -->
    <div class="particle-container" id="particleContainer"></div>

    <jsp:include page="../common/header.jsp">
        <jsp:param name="page" value="home"/>
    </jsp:include>

    <div class="page-container">
        <div class="category-header">
            <div class="category-icon-large">${categoryIcon}</div>
            <h1 class="category-title">${categoryName}</h1>
            <p class="category-description">${categoryDesc}</p>
        </div>

        <div class="filter-section">
            <div class="filter-row">
                <div class="search-container">
                    <div class="search-box">
                        <input type="text"
                               class="search-input"
                               placeholder="在${categoryName}中搜索..."
                               id="searchInput">
                        <button class="filter-btn" onclick="searchProducts()">
                            <i class="fas fa-search"></i>搜索
                        </button>
                    </div>
                </div>
                <div class="filter-options">
                    <button class="filter-btn active" onclick="sortProducts('default', this)">
                        <i class="fas fa-sort"></i>默认排序
                    </button>
                    <button class="filter-btn" onclick="sortProducts('price', this)">
                        <i class="fas fa-sort-amount-up"></i>价格排序
                    </button>
                    <button class="filter-btn" onclick="sortProducts('sales', this)">
                        <i class="fas fa-fire"></i>销量排序
                    </button>
                </div>
            </div>
        </div>

        <div class="products-container">
            <div class="products-grid" id="productsGrid">
                <!-- 商品1 -->
                <div class="product-card" onclick="viewDetail(301)">
                    <div class="product-badge">新品</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/light.jpg"
                             alt="创意台灯"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="创意台灯">创意台灯</h3>
                        <p class="product-description">简约设计台灯，可调节亮度，适合学习和阅读。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥129.00</span>
                            <span class="product-original-price">¥159.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 301, '创意台灯')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=301" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品2 -->
                <div class="product-card" onclick="viewDetail(302)">
                    <div class="product-badge">热卖</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/maotan.jpg"
                             alt="毛毯"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="毛毯">毛毯</h3>
                        <p class="product-description">柔软舒适毛毯，保暖性好，适合秋冬季节使用。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥89.00</span>
                            <span class="product-original-price">¥119.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 302, '毛毯')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=302" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品3 -->
                <div class="product-card" onclick="viewDetail(303)">
                    <div class="product-badge">推荐</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/xiangkuang.jpg"
                             alt="相框"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="相框">相框</h3>
                        <p class="product-description">精美相框，可放置照片，装饰家居空间。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥39.00</span>
                            <span class="product-original-price">¥49.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 303, '相框')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=303" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品4 -->
                <div class="product-card" onclick="viewDetail(304)">
                    <div class="product-badge">限时特价</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/box.jpg"
                             alt="收纳盒"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="收纳盒">收纳盒</h3>
                        <p class="product-description">多功能收纳盒，整理杂物，让家居更整洁。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥29.90</span>
                            <span class="product-original-price">¥39.90</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 304, '收纳盒')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=304" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品5 -->
                <div class="product-card" onclick="viewDetail(305)">
                    <div class="product-badge">厨房必备</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/cook.png"
                             alt="厨房餐具套装"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="厨房餐具套装">厨房餐具套装</h3>
                        <p class="product-description">精美餐具套装，包含碗、盘、筷子等，适合家庭使用。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥199.00</span>
                            <span class="product-original-price">¥249.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 305, '厨房餐具套装')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=305" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品6 -->
                <div class="product-card" onclick="viewDetail(306)">
                    <div class="product-badge">装饰</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/wall-art.jpg"
                             alt="墙饰"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="墙饰">墙饰</h3>
                        <p class="product-description">创意墙饰，美化墙面，提升家居艺术感。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥79.00</span>
                            <span class="product-original-price">¥99.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 306, '墙饰')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/jsp/product/detail.jsp?id=306" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    const contextPath = '${contextPath}';

    // 居家粒子动画
    function createParticles() {
        console.log('开始创建居家粒子动画...');
        const container = document.getElementById('particleContainer');
        if (!container) {
            console.error('找不到粒子容器元素');
            return;
        }

        const particleCount = 25; // 粒子数量

        // 清空容器
        container.innerHTML = '';

        for (let i = 0; i < particleCount; i++) {
            const particle = document.createElement('div');
            particle.className = 'particle';

            // 随机大小 (2-8px)
            const size = Math.random() * 6 + 2;
            particle.style.width = `${size}px`;
            particle.style.height = `${size}px`;

            // 随机起始位置
            particle.style.left = `${Math.random() * 100}%`;
            particle.style.top = `-${size}px`;

            // 居家主题颜色
            const colors = ['#9c27b0', '#ba68c8', '#ab47bc', '#8e24aa'];
            const randomColor = colors[Math.floor(Math.random() * colors.length)];
            particle.style.backgroundColor = randomColor;
            particle.style.opacity = (Math.random() * 0.6 + 0.3).toFixed(2);

            particle.style.borderRadius = '50%';

            // 随机动画时长 (8-18秒)
            const duration = Math.random() * 10 + 8;

            // 随机延迟 (0-5秒)
            const delay = Math.random() * 5;

            // 设置动画
            particle.style.animation = `particle-fall ${duration}s linear ${delay}s infinite`;

            // 随机层级
            particle.style.zIndex = Math.floor(Math.random() * 5) + 1;

            container.appendChild(particle);
        }
        console.log(`创建了 ${particleCount} 个居家粒子`);
    }

    // 页面加载完成后初始化
    document.addEventListener('DOMContentLoaded', function() {
        console.log('页面加载完成，初始化居家粒子动画...');

        // 创建居家粒子动画
        createParticles();

        // 窗口大小改变时重新创建粒子
        let resizeTimer;
        window.addEventListener('resize', function() {
            clearTimeout(resizeTimer);
            resizeTimer = setTimeout(function() {
                console.log('窗口大小改变，重新创建粒子...');
                createParticles();
            }, 250);
        });

        // 每隔60秒重新创建粒子
        setInterval(() => {
            console.log('定时重新创建粒子...');
            createParticles();
        }, 60000);

        // 播放页面进入音效
        if (typeof playSound === 'function') {
            playSound('page_transition');
        }
    });

    // 搜索功能
    function searchProducts() {
        const searchInput = document.getElementById('searchInput');
        const keyword = searchInput.value.trim().toLowerCase();
        if (keyword) {
            // 简单的客户端搜索
            const products = document.querySelectorAll('.product-card');
            let foundCount = 0;
            products.forEach(product => {
                const name = product.querySelector('.product-name').textContent.toLowerCase();
                const desc = product.querySelector('.product-description').textContent.toLowerCase();

                if (name.includes(keyword) || desc.includes(keyword)) {
                    product.style.display = 'block';
                    foundCount++;
                    // 添加高亮效果
                    product.style.animation = 'none';
                    setTimeout(() => {
                        product.style.animation = 'highlight 0.5s ease';
                    }, 10);
                } else {
                    product.style.display = 'none';
                }
            });

            // 添加高亮动画
            const style = document.createElement('style');
            style.textContent = `
                @keyframes highlight {
                    0% { box-shadow: 0 5px 15px rgba(0,0,0,0.08); }
                    50% { box-shadow: 0 0 20px 5px rgba(156, 39, 176, 0.5); }
                    100% { box-shadow: 0 5px 15px rgba(0,0,0,0.08); }
                }
            `;
            document.head.appendChild(style);

            // 如果没有找到结果，显示提示
            if (foundCount === 0) {
                showNotification('没有找到相关商品，请尝试其他关键词。', 'info');
            }
        } else {
            // 显示所有商品
            const products = document.querySelectorAll('.product-card');
            products.forEach(product => {
                product.style.display = 'block';
            });
        }
    }

    // 排序功能
    function sortProducts(sortType, element) {
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.classList.remove('active');
        });
        element.classList.add('active');

        // 简单的客户端排序
        const container = document.getElementById('productsGrid');
        const products = Array.from(container.querySelectorAll('.product-card'));

        products.sort((a, b) => {
            if (sortType === 'price') {
                const priceA = parseFloat(a.querySelector('.product-price').textContent.replace('¥', ''));
                const priceB = parseFloat(b.querySelector('.product-price').textContent.replace('¥', ''));
                return priceA - priceB;
            } else if (sortType === 'sales') {
                // 模拟销量排序（随机）
                return Math.random() - 0.5;
            } else {
                // 默认排序（按ID）
                const idA = parseInt(a.getAttribute('onclick').match(/\d+/)[0]);
                const idB = parseInt(b.getAttribute('onclick').match(/\d+/)[0]);
                return idA - idB;
            }
        });

        // 重新排列商品
        products.forEach(product => {
            container.appendChild(product);
        });

        // 添加排序动画
        container.style.animation = 'none';
        setTimeout(() => {
            container.style.animation = 'sortAnimation 0.5s ease';
        }, 10);

        // 添加排序动画样式
        const style = document.createElement('style');
        style.textContent = `
            @keyframes sortAnimation {
                0% { opacity: 0.5; transform: translateY(10px); }
                100% { opacity: 1; transform: translateY(0); }
            }
        `;
        document.head.appendChild(style);
    }

    // 查看商品详情
    function viewDetail(productId) {
        sessionStorage.setItem('playPageSound', 'true');
        window.location.href = contextPath + '/jsp/product/detail.jsp?id=' + productId;
    }

    // 加入购物车
    function addToCart(event, productId, productName) {
        event.stopPropagation();

        // 添加点击效果
        event.target.style.transform = 'scale(0.95)';
        setTimeout(() => {
            event.target.style.transform = 'scale(1)';
        }, 200);

        // 星星特效
        if (typeof createStarEffect === 'function') {
            const rect = event.target.getBoundingClientRect();
            createStarEffect(rect.left + rect.width/2, rect.top + rect.height/2);
        }

        // 播放音效
        if (typeof playSound === 'function') {
            playSound('click');
        }

        // 显示通知
        showNotification(`${productName} 已成功加入购物车！`, 'success');

        // 更新购物车数量
        updateCartCount();
    }

    // 显示通知
    function showNotification(message, type = 'success') {
        // 移除旧的通知
        const oldNotification = document.querySelector('.notification');
        if (oldNotification) {
            oldNotification.remove();
        }

        const notification = document.createElement('div');
        notification.className = 'notification';
        notification.innerHTML = `
            <div style="display: flex; align-items: center; gap: 10px;">
                <i class="fas fa-${type == 'success' ? 'check-circle' : type == 'info' ? 'info-circle' : 'exclamation-circle'}"
                   style="color: ${type == 'success' ? '#4CAF50' : type == 'info' ? '#2196F3' : '#f44336'}; font-size: 20px;"></i>
                <span style="font-weight: 600;">${message}</span>
            </div>
        `;

        notification.style.cssText = `
            position: fixed;
            top: 100px;
            right: 20px;
            padding: 15px 25px;
            background: white;
            color: #333;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
            z-index: 9999;
            animation: slideIn 0.3s ease-out;
            border-left: 4px solid ${type == 'success' ? '#4CAF50' : type == 'info' ? '#2196F3' : '#f44336'};
            font-size: 14px;
        `;

        document.body.appendChild(notification);

        setTimeout(() => {
            notification.style.animation = 'slideOut 0.3s ease-out';
            setTimeout(() => notification.remove(), 300);
        }, 3000);
    }

    // 更新购物车数量
    function updateCartCount() {
        const cartCount = document.querySelector('.cart-count');
        if (cartCount) {
            let count = parseInt(cartCount.textContent) || 0;
            cartCount.textContent = count + 1;
            cartCount.style.animation = 'none';
            setTimeout(() => {
                cartCount.style.animation = 'countBounce 0.3s ease';
            }, 10);
        }

        // 添加数量动画样式
        const style = document.createElement('style');
        style.textContent = `
            @keyframes countBounce {
                0%, 100% { transform: scale(1); }
                50% { transform: scale(1.5); }
            }
        `;
        document.head.appendChild(style);
    }

    // 添加CSS动画
    const style = document.createElement('style');
    style.textContent = `
        @keyframes slideIn {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        @keyframes slideOut {
            from { transform: translateX(0); opacity: 1; }
            to { transform: translateX(100%); opacity: 0; }
        }
    `;
    document.head.appendChild(style);
</script>
</body>
</html>