<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}"/>

<c:set var="categoryName" value="衣物服饰"/>
<c:set var="categoryDesc" value="时尚潮流服饰，展现你的个性！服装、鞋帽、配饰应有尽有。"/>
<c:set var="categoryIcon" value="👕"/>
<c:set var="bgImage" value="clothing-bg.jpg"/>
<c:set var="defaultImg" value="${contextPath}/images/products/default.jpg"/>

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
        /* 衣物服饰专属样式 */
        .clothing-page {
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
            background: linear-gradient(135deg, #fff5f7 0%, #ffe6f2 100%);
            font-family: 'Helvetica Neue', Arial, sans-serif;
        }

        /* 樱花动画容器 */
        .sakura-container {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
            overflow: hidden;
        }

        /* 樱花花瓣基础样式 */
        .sakura-petal {
            position: absolute;
            background-color: #ffb6c1;
            border-radius: 50% 0% 50% 50%;
            opacity: 0.7;
            z-index: 1;
        }

        /* 樱花动画关键帧 - 修复版 */
        @keyframes sakura-fall {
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

        /* 页面容器 - 居中布局 */
        .page-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
            position: relative;
            z-index: 2;
        }

        /* 分类标题区域 */
        .category-header {
            text-align: center;
            margin-bottom: 40px;
            padding: 30px;
            background: linear-gradient(135deg, rgba(255, 107, 139, 0.1) 0%, rgba(255, 107, 139, 0.05) 100%);
            border-radius: 20px;
            box-shadow: 0 8px 32px rgba(255, 107, 139, 0.1);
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
            background: radial-gradient(circle, rgba(255, 182, 193, 0.1) 0%, transparent 70%);
            z-index: -1;
        }

        .category-icon-large {
            font-size: 48px;
            margin-bottom: 15px;
            color: #ff6b8b;
            animation: bounce 2s infinite;
            text-shadow: 2px 2px 4px rgba(255, 107, 139, 0.3);
        }

        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }

        .category-title {
            color: #ff6b8b;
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

        /* 筛选区域 */
        .filter-section {
            background: white;
            padding: 20px;
            border-radius: 15px;
            margin-bottom: 40px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            border: 1px solid rgba(255, 107, 139, 0.2);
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
            background: linear-gradient(90deg, #ff6b8b, #ff9eb5, #ff6b8b);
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
            border: 2px solid #ff6b8b;
            border-radius: 25px;
            font-size: 16px;
            outline: none;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.9);
        }

        .search-input:focus {
            box-shadow: 0 0 0 3px rgba(255, 107, 139, 0.3);
            border-color: #ff9eb5;
        }

        .filter-options {
            display: flex;
            gap: 10px;
        }

        .filter-btn {
            padding: 10px 20px;
            border: 2px solid #ff6b8b;
            background: white;
            color: #ff6b8b;
            border-radius: 25px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .filter-btn:hover {
            background: #ff6b8b;
            color: white;
            transform: translateY(-2px);
        }

        .filter-btn.active {
            background: #ff6b8b;
            color: white;
        }

        /* 商品网格 - 居中布局 */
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

        /* 商品卡片样式 */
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
            box-shadow: 0 15px 30px rgba(255, 107, 139, 0.2);
            border-color: #ff6b8b;
        }

        .product-badge {
            position: absolute;
            top: 15px;
            left: 15px;
            background: #ff6b8b;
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
            color: #ff6b8b;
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
            background: #ff6b8b;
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
            background: #ff4757;
            transform: scale(1.05);
        }

        .view-detail-btn {
            padding: 10px 20px;
            background: white;
            color: #ff6b8b;
            border: 2px solid #ff6b8b;
            border-radius: 8px;
            text-decoration: none;
            font-weight: bold;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .view-detail-btn:hover {
            background: #ff6b8b;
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
<div class="takagi-page clothing-page">
    <!-- 樱花动画容器 -->
    <div class="sakura-container" id="sakuraContainer"></div>

    <jsp:include page="../common/header.jsp">
        <jsp:param name="page" value="clothing"/>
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
                <div class="product-card" onclick="viewDetail(101)">
                    <div class="product-badge">新品</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/takagi_cloth.jpg"
                             alt="高木同款校服"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="高木同款校服">高木同款校服</h3>
                        <p class="product-description">高木同学同款校服，夏季限定款，舒适面料。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥299.00</span>
                            <span class="product-original-price">¥399.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 101, '高木同款校服')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=101" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品2 -->
                <div class="product-card" onclick="viewDetail(102)">
                    <div class="product-badge">热卖</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/dress.jpg"
                             alt="休闲连衣裙"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="休闲连衣裙">休闲连衣裙</h3>
                        <p class="product-description">春夏新款连衣裙，甜美风格，适合各种场合。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥189.00</span>
                            <span class="product-original-price">¥259.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 102, '休闲连衣裙')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=102" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品3 -->
                <div class="product-card" onclick="viewDetail(103)">
                    <div class="product-badge">推荐</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/category2.jpg"
                             alt="运动鞋"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="运动鞋">运动鞋</h3>
                        <p class="product-description">舒适运动鞋，轻便透气，适合日常运动和休闲穿着。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥399.00</span>
                            <span class="product-original-price">¥499.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 103, '运动鞋')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=103" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品4 -->
                <div class="product-card" onclick="viewDetail(104)">
                    <div class="product-badge">限时特价</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/schoolbag.jpg"
                             alt="校园背包"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="校园背包">校园背包</h3>
                        <p class="product-description">学生专用背包，大容量设计，多隔层，适合携带书本和文具。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥129.00</span>
                            <span class="product-original-price">¥169.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 104, '校园背包')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=104" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品5 -->
                <div class="product-card" onclick="viewDetail(105)">
                    <div class="product-badge">夏季新品</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/cat.jpg"
                             alt="遮阳帽"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="遮阳帽">遮阳帽</h3>
                        <p class="product-description">夏季必备遮阳帽，防紫外线，时尚设计。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥79.00</span>
                            <span class="product-original-price">¥99.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 105, '遮阳帽')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=105" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>

                <!-- 商品6 -->
                <div class="product-card" onclick="viewDetail(106)">
                    <div class="product-badge">情侣款</div>
                    <div class="product-image-wrapper">
                        <img src="${contextPath}/images/qinglvtishe.jpg"
                             alt="情侣T恤"
                             class="product-image"
                             onerror="this.onerror=null; this.src='${defaultImg}';">
                    </div>
                    <div class="product-info">
                        <h3 class="product-name" title="情侣T恤">情侣T恤</h3>
                        <p class="product-description">高木和西片同款情侣T恤，简约设计，舒适面料。</p>
                        <div class="product-price-row">
                            <span class="product-price">¥159.00</span>
                            <span class="product-original-price">¥199.00</span>
                        </div>
                        <div class="product-actions">
                            <button class="add-to-cart-btn" onclick="addToCart(event, 106, '情侣T恤')">
                                <i class="fas fa-cart-plus"></i>加入购物车
                            </button>
                            <a href="${contextPath}/product?action=detail&id=106" class="view-detail-btn">详情</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    const contextPath = '${contextPath}';

    // 樱花动画 - 修复版
    function createSakura() {
        console.log('开始创建樱花动画...');
        const container = document.getElementById('sakuraContainer');
        if (!container) {
            console.error('找不到樱花容器元素');
            return;
        }

        const sakuraCount = 25; // 樱花数量

        // 清空容器
        container.innerHTML = '';

        for (let i = 0; i < sakuraCount; i++) {
            const petal = document.createElement('div');
            petal.className = 'sakura-petal';

            // 随机大小 (5-20px)
            const size = Math.random() * 15 + 5;
            petal.style.width = `${size}px`;
            petal.style.height = `${size}px`;

            // 随机起始位置 (从屏幕顶部开始)
            petal.style.left = `${Math.random() * 100}%`;
            petal.style.top = `-${size}px`; // 从屏幕上方开始

            // 随机颜色和透明度
            const colors = ['#ffb6c1', '#ff9eb5', '#ffccd5', '#ffadbc', '#ff85a1'];
            const randomColor = colors[Math.floor(Math.random() * colors.length)];
            petal.style.backgroundColor = randomColor;
            petal.style.opacity = (Math.random() * 0.5 + 0.4).toFixed(2);

            // 随机形状
            const shapes = [
                '50% 0% 50% 50%',
                '50% 50% 0% 50%',
                '50% 0% 0% 50%',
                '0% 50% 50% 0%',
                '50% 50% 50% 0%'
            ];
            petal.style.borderRadius = shapes[Math.floor(Math.random() * shapes.length)];

            // 随机动画时长 (10-20秒)
            const duration = Math.random() * 10 + 10;

            // 随机延迟 (0-5秒)
            const delay = Math.random() * 5;

            // 设置动画
            petal.style.animation = `sakura-fall ${duration}s linear ${delay}s infinite`;

            // 随机摆动幅度
            petal.style.setProperty('--swing', `${Math.random() * 20 - 10}px`);

            // 随机旋转角度
            const initialRotation = Math.random() * 360;
            petal.style.transform = `rotate(${initialRotation}deg)`;

            // 随机层级
            petal.style.zIndex = Math.floor(Math.random() * 5) + 1;

            container.appendChild(petal);
        }
        console.log(`创建了 ${sakuraCount} 个樱花花瓣`);
    }

    // 页面加载完成后初始化
    document.addEventListener('DOMContentLoaded', function() {
        console.log('页面加载完成，初始化樱花动画...');

        // 创建樱花动画
        createSakura();

        // 窗口大小改变时重新创建樱花
        let resizeTimer;
        window.addEventListener('resize', function() {
            clearTimeout(resizeTimer);
            resizeTimer = setTimeout(function() {
                console.log('窗口大小改变，重新创建樱花...');
                createSakura();
            }, 250);
        });

        // 每隔60秒重新创建樱花
        setInterval(() => {
            console.log('定时重新创建樱花...');
            createSakura();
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
                    50% { box-shadow: 0 0 20px 5px rgba(255, 107, 139, 0.5); }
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
        window.location.href = contextPath + '/product?action=detail&id=' + productId;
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