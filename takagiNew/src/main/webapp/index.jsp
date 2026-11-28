<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>高木同学购物网 - 首页</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">

    <style>
        /* ================= 核心变量定义 ================= */
        :root {
            --takagi-pink: #ff6b8b;
            --takagi-pink-hover: #ff4770;
            --takagi-blue: #007bff;
            --takagi-bg: #f8f9fa;
            --takagi-yellow: #ffd166;
            --takagi-purple: #9c27b0;
            --takagi-shadow: 0 10px 20px rgba(0,0,0,0.1);
            --takagi-shadow-hover: 0 15px 30px rgba(0,0,0,0.15);
        }

        /* ================= 全局样式重置与基础 ================= */
        * { box-sizing: border-box; }

        body {
            margin: 0;
            padding: 0;
            font-family: 'Arial', 'Microsoft YaHei', sans-serif;
            color: #333;
        }

        /* 首页容器 */
        .home-page {
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
            background: linear-gradient(135deg, #fff0f5 0%, #e6f7ff 100%);
        }

        /* ================= 动态背景 (优化性能) - 修改 opacity ================= */
        .takagi-background {
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            z-index: 0;
            pointer-events: none;
        }

        .takagi-left, .takagi-right {
            position: absolute;
            width: 250px; /* 减少宽度，避免影响布局 */
            height: 100%;
            transition: transform 0.8s ease;
            will-change: transform;
            background-color: rgba(255, 255, 255, 0.05); /* 添加背景色，图片加载失败时不会空白 */
        }

        .takagi-left {
            left: 0; top: 0;
            background-repeat: no-repeat;
            background-position: left center;
            background-size: contain;
            animation: floatLeft 8s ease-in-out infinite;
        }

        .takagi-right {
            right: 0; top: 0;
            background-repeat: no-repeat;
            background-position: right center;
            background-size: contain;
            animation: floatRight 8s ease-in-out infinite;
        }

        @keyframes floatLeft {
            0%, 100% { transform: translate(0, 0); }
            50% { transform: translate(5px, -15px); }
        }

        @keyframes floatRight {
            0%, 100% { transform: translate(0, 0); }
            50% { transform: translate(-5px, 15px); }
        }

        /* ================= 主布局容器 ================= */
        .content-wrapper {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
            position: relative;
            z-index: 1;
            padding-bottom: 80px;
        }

        /* ================= 欢迎横幅 ================= */
        .welcome-banner {
            background: linear-gradient(135deg, var(--takagi-pink) 0%, var(--takagi-blue) 100%);
            border-radius: 20px;
            padding: 40px;
            margin-bottom: 40px;
            color: white;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 15px 30px rgba(255, 107, 139, 0.3);
            position: relative;
            overflow: hidden;
        }

        .welcome-banner::before {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.2) 10%, transparent 10.5%);
            background-size: 20px 20px;
            opacity: 0.5;
            transform: rotate(45deg);
        }

        .banner-content { flex: 1; z-index: 2; }
        .banner-content h1 { font-size: 2.5em; margin: 0 0 15px 0; font-weight: 700; text-shadow: 0 2px 4px rgba(0,0,0,0.2); }
        .banner-content p { font-size: 1.2em; margin-bottom: 25px; opacity: 0.95; }

        .banner-image {
            width: 300px;
            max-height: 220px;
            object-fit: contain;
            filter: drop-shadow(0 10px 15px rgba(0,0,0,0.3));
            animation: floatBanner 4s ease-in-out infinite;
            z-index: 2;
        }
        @keyframes floatBanner {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }

        /* ================= 分类导航 ================= */
        .category-navigation { margin-bottom: 50px; }
        .section-title {
            font-size: 2em;
            color: var(--takagi-pink);
            margin-bottom: 30px;
            text-align: center;
            font-weight: 700;
            position: relative;
            display: inline-block;
            left: 50%;
            transform: translateX(-50%);
        }

        .section-title::after {
            content: '';
            display: block;
            width: 60px;
            height: 4px;
            background: var(--takagi-pink);
            margin: 10px auto 0;
            border-radius: 2px;
        }

        .category-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 25px;
        }

        .category-card {
            background: rgba(255, 255, 255, 0.9);
            border-radius: 15px;
            padding: 30px 20px;
            text-align: center;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            text-decoration: none;
            color: inherit;
            box-shadow: var(--takagi-shadow);
            border: 2px solid transparent;
            backdrop-filter: blur(5px);
        }

        .category-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--takagi-shadow-hover);
            border-color: var(--takagi-pink);
        }

        .category-icon { font-size: 3.5em; margin-bottom: 15px; display: inline-block; }
        .category-name { font-size: 1.2em; font-weight: bold; color: #333; margin: 10px 0; }
        .category-desc { color: #888; font-size: 0.9em; margin: 0; }

        /* ================= 主布局 (内容 + 侧边栏) ================= */
        .main-layout {
            display: grid;
            grid-template-columns: 1fr 320px;
            gap: 40px;
            align-items: start;
        }

        /* 商品展示区 */
        .product-section {
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: var(--takagi-shadow);
        }

        .product-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
            border-bottom: 2px solid #f0f0f0;
            padding-bottom: 15px;
        }
        .product-header h2 { margin: 0; color: #333; font-size: 1.5em; }
        .view-all { color: var(--takagi-blue); font-weight: 600; text-decoration: none; transition: 0.3s; }
        .view-all:hover { color: var(--takagi-pink); }

        .product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
            gap: 25px;
        }

        /* 商品卡片 */
        .product-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            transition: all 0.3s ease;
            border: 1px solid #eee;
            position: relative;
        }

        .product-card:hover {
            box-shadow: 0 15px 30px rgba(0,0,0,0.1);
            transform: translateY(-5px);
        }

        .product-badge {
            position: absolute;
            top: 10px; left: 10px;
            background: var(--takagi-pink);
            color: white;
            padding: 4px 10px;
            border-radius: 4px;
            font-size: 0.75em;
            font-weight: bold;
            z-index: 5;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2);
        }

        .product-image-wrapper {
            position: relative;
            width: 100%;
            height: 220px;
            overflow: hidden;
            background: #f9f9f9;
        }

        .product-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.6s ease;
        }

        .product-card:hover .product-image { transform: scale(1.08); }

        .product-info { padding: 15px; }
        .product-name { font-size: 1.1em; margin: 0 0 8px 0; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .product-description { font-size: 0.85em; color: #777; margin-bottom: 12px; height: 36px; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }

        .product-price-row { display: flex; align-items: baseline; gap: 8px; margin-bottom: 15px; }
        .product-price { color: #f5222d; font-size: 1.25em; font-weight: bold; }
        .product-original-price { color: #999; text-decoration: line-through; font-size: 0.9em; }

        .product-actions { display: flex; gap: 8px; }

        .btn {
            border: none;
            padding: 8px 12px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 0.9em;
            transition: all 0.2s;
            text-decoration: none;
            text-align: center;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 5px;
        }

        .add-to-cart-btn {
            flex: 2;
            background: var(--takagi-pink);
            color: white;
        }
        .add-to-cart-btn:hover { background: var(--takagi-pink-hover); }

        .view-detail-btn {
            flex: 1;
            background: #f0f2f5;
            color: #555;
        }
        .view-detail-btn:hover { background: #e4e6eb; color: #333; }

        /* ================= 侧边栏 ================= */
        .sidebar-section {
            background: white;
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 25px;
            box-shadow: var(--takagi-shadow);
        }

        .sidebar-section h3 {
            font-size: 1.2em;
            margin: 0 0 15px 0;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
            color: #444;
        }

        /* 用户状态卡片 */
        .user-status {
            text-align: center;
            padding: 25px 20px;
            background: linear-gradient(135deg, var(--takagi-yellow) 0%, #ff9800 100%);
            border-radius: 15px;
            color: white;
            margin-bottom: 25px;
            box-shadow: 0 8px 15px rgba(255, 152, 0, 0.2);
        }

        .login-prompt {
            background: white;
            text-align: center;
            padding: 30px 20px;
            border-radius: 15px;
            box-shadow: var(--takagi-shadow);
            margin-bottom: 25px;
            border-top: 5px solid var(--takagi-pink);
        }

        .login-btn, .register-btn {
            display: inline-block;
            padding: 10px 20px;
            border-radius: 20px;
            text-decoration: none;
            font-weight: bold;
            transition: 0.3s;
        }
        .login-btn { color: var(--takagi-pink); border: 1px solid var(--takagi-pink); margin-right: 10px; }
        .login-btn:hover { background: #fff0f5; }
        .register-btn { background: var(--takagi-pink); color: white; border: 1px solid var(--takagi-pink); }
        .register-btn:hover { background: var(--takagi-pink-hover); }

        /* 热门推荐列表 */
        .hot-product-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 10px;
            margin-bottom: 10px;
            border-radius: 8px;
            transition: background 0.2s;
            text-decoration: none;
            color: inherit;
        }
        .hot-product-item:hover { background: #f9f9f9; }
        .hot-product-img { width: 50px; height: 50px; border-radius: 6px; object-fit: cover; background: #eee; }
        .hot-product-info h4 { margin: 0 0 4px 0; font-size: 0.95em; color: #333; font-weight: normal; }

        /* 快速链接 */
        .quick-links { list-style: none; padding: 0; margin: 0; }
        .quick-links li a {
            display: flex;
            align-items: center;
            padding: 10px 15px;
            color: #666;
            text-decoration: none;
            border-radius: 8px;
            transition: 0.2s;
        }
        .quick-links li a:hover { background: #fff0f5; color: var(--takagi-pink); padding-left: 20px; }
        .quick-links li a i { width: 25px; color: var(--takagi-pink); }

        /* ================= Toast 通知 ================= */
        #toast-container {
            position: fixed;
            top: 20px;
            right: 20px;
            z-index: 9999;
        }
        .toast {
            background: white;
            color: #333;
            padding: 15px 25px;
            border-radius: 8px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 10px;
            border-left: 5px solid var(--takagi-pink);
            animation: slideIn 0.3s ease, fadeOut 0.5s ease 2.5s forwards;
            opacity: 0;
            animation-fill-mode: forwards;
        }
        @keyframes slideIn { from { transform: translateX(100%); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
        @keyframes fadeOut { from { opacity: 1; } to { opacity: 0; } }

        /* ================= 响应式调整 ================= */
        @media (max-width: 992px) {
            .main-layout { grid-template-columns: 1fr; }
            .sidebar { order: 2; }
            .takagi-left, .takagi-right { display: none; }
        }
        @media (max-width: 768px) {
            .welcome-banner { flex-direction: column; text-align: center; }
            .banner-image { margin-top: 20px; width: 80%; }
        }
    </style>
</head>
<body>

<div class="home-page">
    <jsp:include page="/jsp/common/header.jsp">
        <jsp:param name="page" value="home"/>
    </jsp:include>

    <div class="takagi-background">
        <!-- 方案1：如果实际图片是.webp格式（最可能的情况） -->
        <div class="takagi-left" style="background-image: url('<%= contextPath %>/images/takagi2.webp');"></div>
        <div class="takagi-right" style="background-image: url('<%= contextPath %>/images/jing_index.webp');"></div>

        <!-- 方案2：如果实际图片是.png格式 -->
        <!-- <div class="takagi-left" style="background-image: url('<%= contextPath %>/images/takagi2.png');"></div> -->
        <!-- <div class="takagi-right" style="background-image: url('<%= contextPath %>/images/jing_index.png');"></div> -->

        <!-- 方案3：如果实际图片是.jpg格式 -->
        <!-- <div class="takagi-left" style="background-image: url('<%= contextPath %>/images/takagi2.jpg');"></div> -->
        <!-- <div class="takagi-right" style="background-image: url('<%= contextPath %>/images/jing_index.jpg');"></div> -->
    </div>

    <div class="content-wrapper">
        <div class="welcome-banner">
            <div class="banner-content">
                <h1>欢迎来到高木同学购物网！</h1>
                <p>发现二次元世界的精美商品，享受被捉弄般的惊喜~</p>
                <c:if test="${empty sessionScope.user}">
                    <a href="<%= contextPath %>/register.jsp" class="btn" style="background: white; color: var(--takagi-pink); font-weight: bold; margin-top: 10px;">
                        <i class="fas fa-gift"></i> 立即注册，获取新人礼包
                    </a>
                </c:if>
            </div>
            <img src="<%= contextPath %>/images/takagi1.jpg"
                 alt="高木同学" class="banner-image"
                 onerror="this.onerror=null; this.src='https://placehold.co/400x300/ff6b8b/white?text=Takagi+Welcome';">
        </div>

        <div class="category-navigation">
            <h2 class="section-title">📦 商品分类</h2>
            <div class="category-grid">
                <a href="<%= contextPath %>/jsp/product/electronics.jsp" class="category-card">
                    <div class="category-icon" style="color: #007bff;">⚡</div>
                    <div class="category-name">电器数码</div>
                    <p class="category-desc">精选科技与智能设备</p>
                </a>
                <a href="<%= contextPath %>/jsp/product/clothing.jsp" class="category-card">
                    <div class="category-icon" style="color: #ff6b8b;">👕</div>
                    <div class="category-name">衣物服饰</div>
                    <p class="category-desc">高木同款与潮流穿搭</p>
                </a>
                <a href="<%= contextPath %>/jsp/product/food.jsp" class="category-card">
                    <div class="category-icon" style="color: #ff9800;">🍔</div>
                    <div class="category-name">美食饮品</div>
                    <p class="category-desc">西片喜欢的零食美味</p>
                </a>
                <a href="<%= contextPath %>/jsp/product/home.jsp" class="category-card">
                    <div class="category-icon" style="color: #9c27b0;">🏠</div>
                    <div class="category-name">居家生活</div>
                    <p class="category-desc">日常用品与装饰周边</p>
                </a>
                <a href="<%= contextPath %>/jsp/product/sports.jsp" class="category-card">
                    <div class="category-icon" style="color: #4caf50;">⚽</div>
                    <div class="category-name">运动户外</div>
                    <p class="category-desc">体育课必备装备</p>
                </a>
                <a href="<%= contextPath %>/jsp/product/digital.jsp" class="category-card">
                    <div class="category-icon" style="color: #2196f3;">📷</div>
                    <div class="category-name">数码配件</div>
                    <p class="category-desc">耳机壳与创意周边</p>
                </a>
            </div>
        </div>

        <div class="main-layout">
            <section class="main-content">
                <div class="product-section" id="all-products">
                    <div class="product-header">
                        <h2>🔥 今日推荐</h2>
                        <a href="#" class="view-all">查看全部 <i class="fas fa-angle-right"></i></a>
                    </div>

                    <div class="product-grid">
                        <div class="product-card">
                            <div class="product-badge">新品</div>
                            <div class="product-image-wrapper">
                                <img src="<%= contextPath %>/images/takagi_phone.jpg"
                                     alt="高木定制智能手机" class="product-image" loading="lazy"
                                     onerror="this.onerror=null; this.src='https://placehold.co/300x300/ff6b8b/white?text=手机';">
                            </div>
                            <div class="product-info">
                                <h3 class="product-name" title="高木定制智能手机">高木定制智能手机</h3>
                                <p class="product-description">专为高木同学设计的智能手机，搭载最新系统，拍照效果一流。</p>
                                <div class="product-price-row">
                                    <span class="product-price">¥2999.00</span>
                                    <span class="product-original-price">¥3499.00</span>
                                </div>
                                <div class="product-actions">
                                    <button class="btn add-to-cart-btn" onclick="addToCart(event, 1, '高木定制智能手机')">
                                        <i class="fas fa-cart-plus"></i> 加入购物车
                                    </button>
                                    <a href="<%= contextPath %>/product?action=detail&id=1" class="btn view-detail-btn">详情</a>
                                </div>
                            </div>
                        </div>

                        <div class="product-card">
                            <div class="product-badge">热卖</div>
                            <div class="product-image-wrapper">
                                <img src="<%= contextPath %>/images/takagi_cloth.jpg"
                                     alt="高木同款校服" class="product-image" loading="lazy"
                                     onerror="this.onerror=null; this.src='https://placehold.co/300x300/ff6b8b/white?text=校服';">
                            </div>
                            <div class="product-info">
                                <h3 class="product-name" title="高木同款校服">高木同款校服</h3>
                                <p class="product-description">高木同学同款校服，夏季限定款，舒适面料。</p>
                                <div class="product-price-row">
                                    <span class="product-price">¥299.00</span>
                                    <span class="product-original-price">¥399.00</span>
                                </div>
                                <div class="product-actions">
                                    <button class="btn add-to-cart-btn" onclick="addToCart(event, 101, '高木同款校服')">
                                        <i class="fas fa-cart-plus"></i> 加入购物车
                                    </button>
                                    <a href="<%= contextPath %>/product?action=detail&id=101" class="btn view-detail-btn">详情</a>
                                </div>
                            </div>
                        </div>

                        <div class="product-card">
                            <div class="product-badge">推荐</div>
                            <div class="product-image-wrapper">
                                <img src="<%= contextPath %>/images/takagi_cookie.jpg"
                                     alt="高木自制饼干" class="product-image" loading="lazy"
                                     onerror="this.onerror=null; this.src='https://placehold.co/300x300/ff6b8b/white?text=饼干';">
                            </div>
                            <div class="product-info">
                                <h3 class="product-name" title="高木自制饼干">高木自制饼干</h3>
                                <p class="product-description">高木同学亲手制作的饼干，据说有爱情的味道。</p>
                                <div class="product-price-row">
                                    <span class="product-price">¥39.00</span>
                                    <span class="product-original-price">¥49.00</span>
                                </div>
                                <div class="product-actions">
                                    <button class="btn add-to-cart-btn" onclick="addToCart(event, 201, '高木自制饼干')">
                                        <i class="fas fa-cart-plus"></i> 加入购物车
                                    </button>
                                    <a href="<%= contextPath %>/product?action=detail&id=201" class="btn view-detail-btn">详情</a>
                                </div>
                            </div>
                        </div>

                        <div class="product-card">
                            <div class="product-badge">特价</div>
                            <div class="product-image-wrapper">
                                <img src="<%= contextPath %>/images/chongdianbao.jpg"
                                     alt="大容量充电宝" class="product-image" loading="lazy"
                                     onerror="this.onerror=null; this.src='https://placehold.co/300x300/ff6b8b/white?text=充电宝';">
                            </div>
                            <div class="product-info">
                                <h3 class="product-name" title="大容量充电宝">大容量充电宝</h3>
                                <p class="product-description">20000mAh超大容量，支持双向快充。</p>
                                <div class="product-price-row">
                                    <span class="product-price">¥99.00</span>
                                    <span class="product-original-price">¥129.00</span>
                                </div>
                                <div class="product-actions">
                                    <button class="btn add-to-cart-btn" onclick="addToCart(event, 501, '大容量充电宝')">
                                        <i class="fas fa-cart-plus"></i> 加入购物车
                                    </button>
                                    <a href="<%= contextPath %>/product?action=detail&id=501" class="btn view-detail-btn">详情</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <aside class="sidebar">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <div class="user-status">
                            <div style="font-size: 3em; margin-bottom: 10px;">👋</div>
                            <h3 style="margin: 0; font-size: 1.2em;">欢迎回来，${sessionScope.user.username}！</h3>
                            <p style="opacity: 0.9; margin-top: 5px;">今天想被怎么捉弄呢？</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="login-prompt">
                            <div style="font-size: 3em; margin-bottom: 15px; color: var(--takagi-pink);">👤</div>
                            <h3 style="margin-top:0;">登录后享受更多权益</h3>
                            <p style="color:#666; margin-bottom: 20px;">查看订单、积分兑换、专属折扣</p>
                            <div>
                                <a href="<%= contextPath %>/login.jsp" class="login-btn">登录</a>
                                <a href="<%= contextPath %>/register.jsp" class="register-btn">注册</a>
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>

                <div class="sidebar-section">
                    <h3>🔥 热门推荐</h3>
                    <a href="<%= contextPath %>/product?action=detail&id=3" class="hot-product-item">
                        <img src="<%= contextPath %>/images/category1.jpg" alt="手表" class="hot-product-img" onerror="this.src='https://placehold.co/100x100/ff6b8b/white?text=Watch'">
                        <div class="hot-product-info">
                            <h4>Takagi 智能手表</h4>
                            <div style="color: #f5222d; font-weight: bold;">¥899.00</div>
                        </div>
                    </a>
                    <a href="<%= contextPath %>/product?action=detail&id=103" class="hot-product-item">
                        <img src="<%= contextPath %>/images/category2.jpg" alt="运动鞋" class="hot-product-img" onerror="this.src='https://placehold.co/100x100/ff6b8b/white?text=Shoes'">
                        <div class="hot-product-info">
                            <h4>舒适运动鞋</h4>
                            <div style="color: #f5222d; font-weight: bold;">¥399.00</div>
                        </div>
                    </a>
                    <a href="<%= contextPath %>/product?action=detail&id=203" class="hot-product-item">
                        <img src="<%= contextPath %>/images/chocolate.jpg" alt="巧克力" class="hot-product-img" onerror="this.src='https://placehold.co/100x100/ff6b8b/white?text=Choco'">
                        <div class="hot-product-info">
                            <h4>情人节巧克力</h4>
                            <div style="color: #f5222d; font-weight: bold;">¥89.00</div>
                        </div>
                    </a>
                </div>

                <div class="sidebar-section">
                    <h3>🎯 快速导航</h3>
                    <ul class="quick-links">
                        <li><a href="<%= contextPath %>/jsp/cart/cart.jsp"><i class="fas fa-shopping-cart"></i> 我的购物车</a></li>
                        <li><a href="<%= contextPath %>/jsp/order/list.jsp"><i class="fas fa-file-alt"></i> 我的订单</a></li>
                        <li><a href="#"><i class="fas fa-heart"></i> 收藏夹</a></li>
                        <li><a href="#"><i class="fas fa-headset"></i> 客服中心</a></li>
                    </ul>
                </div>
            </aside>
        </div>

        <div class="page-bottom" style="text-align: center; color: #999; margin-top: 60px; border-top: 1px solid #eee; padding-top: 30px;">
            <p>© 2023 高木同学购物网 | 为二次元爱好者打造的专属购物平台</p>
            <p style="font-size: 0.8em; margin-top: 5px;">所有商品图片仅供参考，请以实物为准</p>
        </div>
    </div>
</div>

<div id="toast-container"></div>

<script>
    // 定义上下文路径，供JS使用
    const contextPath = '<%= contextPath %>';

    /**
     * 加入购物车函数
     * @param {Event} event - 点击事件
     * @param {Number} productId - 商品ID
     * @param {String} productName - 商品名称（可选，用于提示）
     */
    function addToCart(event, productId, productName) {
        // 阻止按钮默认提交行为或冒泡
        if (event) event.preventDefault();

        // 模拟加入购物车的逻辑 (实际项目中这里应该是 Ajax 请求)
        console.log("Adding product to cart:", productId);

        // 这里可以使用 fetch 或 XMLHttpRequest 发送请求到后端
        // fetch(contextPath + '/api/cart/add?id=' + productId) ...

        // 显示成功提示
        const name = productName ? `【${productName}】` : '商品';
        showToast(`${name} 已成功加入购物车！`);

        // 可选：更新购物车图标上的数字（如果有的话）
        // updateCartCount();
    }

    /**
     * 显示 Toast 通知
     * @param {String} message - 消息内容
     */
    function showToast(message) {
        const container = document.getElementById('toast-container');
        const toast = document.createElement('div');
        toast.className = 'toast';
        toast.innerHTML = `<i class="fas fa-check-circle" style="color: #4caf50;"></i> <span>${message}</span>`;

        container.appendChild(toast);

        // 3秒后自动移除DOM元素 (动画结束后)
        setTimeout(() => {
            toast.remove();
        }, 3000);
    }
</script>

</body>
</html>