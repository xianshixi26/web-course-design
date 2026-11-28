<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>

<style>
    /* 高木同学主题色调：粉色系 */
    :root {
        --takagi-primary: #ff9ec6;    /* 主粉色 */
        --takagi-secondary: #b8e6e1;  /* 次青色 */
        --takagi-accent: #ffd166;     /* 强调黄色 */
        --takagi-bg: #f9f5ff;         /* 背景浅紫色 */
        --takagi-text: #5a5a7a;       /* 文字深蓝灰 */
        --takagi-border: #e0c3fc;     /* 边框浅紫 */
    }

    /* 基础样式 */
    body {
        font-family: 'Arial Rounded MT Bold', 'Arial', sans-serif;
        background-color: var(--takagi-bg);
        color: var(--takagi-text);
        margin: 0;
        padding: 0;
        background-image: url('<%= contextPath %>/images/');
        background-size: 200px;
        background-attachment: fixed;
        position: relative;
        min-height: 100vh;
    }

    /* 浮动的高木同学图片 */
    .takagi-float-left {
        position: fixed;
        left: 10px;
        top: 150px;
        width: 180px;
        z-index: 1;
        animation: floatLeft 20s infinite ease-in-out;
    }

    .takagi-float-right {
        position: fixed;
        right: 10px;
        top: 100px;
        width: 200px;
        z-index: 1;
        animation: floatRight 25s infinite ease-in-out;
    }

    @keyframes floatLeft {
        0%, 100% { transform: translateY(0px) rotate(-2deg); }
        50% { transform: translateY(-20px) rotate(2deg); }
    }

    @keyframes floatRight {
        0%, 100% { transform: translateY(0px) rotate(2deg); }
        50% { transform: translateY(-25px) rotate(-2deg); }
    }

    /* 导航栏样式 */
    .navbar {
        background: linear-gradient(135deg, var(--takagi-primary), var(--takagi-secondary));
        padding: 15px 0;
        box-shadow: 0 4px 15px rgba(255, 158, 198, 0.3);
        position: relative;
        z-index: 1000;
    }

    .nav-container {
        max-width: 1200px;
        margin: 0 auto;
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 0 20px;
    }

    .logo {
        display: flex;
        align-items: center;
        font-size: 28px;
        font-weight: bold;
        color: white;
        text-decoration: none;
        text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
    }

    .logo-icon {
        font-size: 32px;
        margin-right: 10px;
        animation: bounce 2s infinite;
    }

    @keyframes bounce {
        0%, 100% { transform: translateY(0); }
        50% { transform: translateY(-5px); }
    }

    .nav-links {
        display: flex;
        gap: 25px;
        /* 【布局优化1】设置最小宽度，保证登录/未登录状态下宽度稳定 */
        min-width: 400px;
        flex-shrink: 0; /* 防止被挤压 */
        justify-content: flex-end; /* 使链接靠右对齐 */
    }

    .nav-link {
        color: white;
        text-decoration: none;
        font-size: 16px;
        padding: 8px 16px;
        border-radius: 20px;
        transition: all 0.3s ease;
        position: relative;
        overflow: hidden;
    }

    .nav-link:hover {
        background-color: rgba(255, 255, 255, 0.2);
        transform: translateY(-2px);
        box-shadow: 0 4px 8px rgba(0,0,0,0.1);
    }

    .nav-link.active {
        background-color: rgba(255, 255, 255, 0.3);
        box-shadow: inset 0 2px 4px rgba(0,0,0,0.1);
    }

    /* 搜索框样式 */
    .search-container {
        display: flex;
        gap: 10px;
        /* 【布局优化2】设置固定宽度，确保搜索区域不会被导航链接挤压 */
        width: 450px;
        flex-shrink: 0;
    }

    .search-form {
        display: flex;
        gap: 10px;
    }

    .search-input {
        padding: 10px 15px;
        border: 2px solid var(--takagi-border);
        border-radius: 25px;
        width: 300px;
        font-size: 14px;
        background-color: rgba(255, 255, 255, 0.9);
        transition: all 0.3s ease;
        /* 允许搜索框在固定区域内弹性增长 */
        flex-grow: 1;
    }

    .search-input:focus {
        outline: none;
        border-color: var(--takagi-primary);
        box-shadow: 0 0 10px rgba(255, 158, 198, 0.3);
        width: 320px;
    }

    /* 分类标签样式 */
    .category-tabs {
        display: flex;
        justify-content: center;
        gap: 10px;
        margin: 20px 0;
        flex-wrap: wrap;
    }

    .category-tab {
        padding: 10px 24px;
        background: white;
        border: 2px solid var(--takagi-border);
        border-radius: 25px;
        cursor: pointer;
        font-size: 14px;
        font-weight: bold;
        color: var(--takagi-text);
        transition: all 0.3s ease;
        position: relative;
        overflow: hidden;
    }

    .category-tab:hover {
        background: var(--takagi-primary);
        color: white;
        transform: translateY(-3px);
        box-shadow: 0 6px 12px rgba(255, 158, 198, 0.3);
    }

    .category-tab.active {
        background: linear-gradient(135deg, var(--takagi-primary), var(--takagi-accent));
        color: white;
        border-color: var(--takagi-primary);
    }

    /* 用户下拉菜单特定样式 (从内联样式提取) */
    .user-dropdown {
        position: relative;
        /* 确保 user-dropdown 本身不挤压其他 nav-link */
        display: flex;
        align-items: center;
    }

    .dropdown-menu {
        display: none;
        position: absolute;
        top: 100%;
        right: 0;
        background: white;
        box-shadow: 0 4px 12px rgba(0,0,0,0.1); /* 保持原有阴影 */
        border-radius: 10px;
        min-width: 150px;
        z-index: 1000;
        margin-top: 5px; /* 增加一点间距 */
    }

    .dropdown-item {
        display: block;
        padding: 10px 15px;
        color: var(--takagi-text) !important;
        text-decoration: none;
        transition: background-color 0.2s;
    }

    .dropdown-item:hover {
        background-color: var(--takagi-border);
    }
</style>

<img src="<%= contextPath %>/images/takagi_index.jpg" class="takagi-float-left" alt="高木同学">
<img src="<%= contextPath %>/images/qi_index.jpg" class="takagi-float-right" alt="高木同学">

<nav class="navbar">
    <div class="nav-container">
        <a href="<%= contextPath %>/index.jsp" class="logo">
            <span class="logo-icon">🌸</span>
            <span>高木同学の购物小铺</span>
        </a>

        <div class="search-container">
            <form action="<%= contextPath %>/product" method="get" class="search-form">
                <input type="hidden" name="action" value="search">
                <input type="text" name="keyword" class="search-input"
                       placeholder="寻找心仪的商品..." value="${param.keyword}">
                <button type="submit" class="nav-link" style="border-radius: 25px; padding: 8px 20px;">
                    🔍 搜索
                </button>
            </form>
        </div>

        <div class="nav-links">
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <a href="<%= contextPath %>/index.jsp" class="nav-link ${param.page == 'home' ? 'active' : ''}">
                        🏠 首页
                    </a>
                    <a href="<%= contextPath %>/cart" class="nav-link">
                        🛒 购物车 <span class="cart-count" id="cartCount"></span>
                    </a>
                    <a href="<%= contextPath %>/order" class="nav-link">
                        📦 我的订单
                    </a>
                    <div class="user-dropdown">
                        <a href="javascript:void(0)" class="nav-link user-menu">
                            👤 ${sessionScope.username}
                        </a>
                        <div class="dropdown-menu">
                            <a href="<%= contextPath %>/user?action=profile" class="dropdown-item">
                                📝 个人资料
                            </a>
                            <a href="<%= contextPath %>/user?action=logout" class="dropdown-item">
                                🚪 退出登录
                            </a>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <a href="<%= contextPath %>/index.jsp" class="nav-link ${param.page == 'home' ? 'active' : ''}">
                        🏠 首页
                    </a>
                    <a href="<%= contextPath %>/login.jsp" class="nav-link">
                        🔑 登录
                    </a>
                    <a href="<%= contextPath %>/register.jsp" class="nav-link">
                        📝 注册
                    </a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>

<div class="category-tabs">
    <a href="<%= contextPath %>/product?action=category&categoryId=1"
       class="category-tab ${param.categoryId == '1' ? 'active' : ''}">
        ⚡ 电器
    </a>
    <a href="<%= contextPath %>/product?action=category&categoryId=2"
       class="category-tab ${param.categoryId == '2' ? 'active' : ''}">
        👕 衣物
    </a>
    <a href="<%= contextPath %>/product?action=category&categoryId=3"
       class="category-tab ${param.categoryId == '3' ? 'active' : ''}">
        🍡 美食
    </a>
    <a href="<%= contextPath %>/product?action=category&categoryId=4"
       class="category-tab ${param.categoryId == '4' ? 'active' : ''}">
        🏠 居家
    </a>
    <a href="<%= contextPath %>/product?action=category&categoryId=5"
       class="category-tab ${param.categoryId == '5' ? 'active' : ''}">
        🏃 运动
    </a>
    <a href="<%= contextPath %>/product?action=category&categoryId=6"
       class="category-tab ${param.categoryId == '6' ? 'active' : ''}">
        📱 数码
    </a>
    <a href="<%= contextPath %>/product?action=hot"
       class="category-tab ${param.action == 'hot' ? 'active' : ''}">
        🔥 热门商品
    </a>
    <a href="<%= contextPath %>/product?action=new"
       class="category-tab ${param.action == 'new' ? 'active' : ''}">
        🆕 新品上架
    </a>
</div>

<script>
    // 用户菜单下拉效果
    document.addEventListener('DOMContentLoaded', function() {
        const userMenu = document.querySelector('.user-menu');
        const dropdownMenu = document.querySelector('.dropdown-menu');

        if (userMenu && dropdownMenu) {
            userMenu.addEventListener('click', function(e) {
                e.stopPropagation();
                dropdownMenu.style.display =
                    dropdownMenu.style.display === 'block' ? 'none' : 'block';
            });

            // 点击其他地方关闭下拉菜单
            document.addEventListener('click', function() {
                if (dropdownMenu.style.display === 'block') {
                    dropdownMenu.style.display = 'none';
                }
            });
            // 阻止点击下拉菜单本身时，菜单关闭
            dropdownMenu.addEventListener('click', function(e) {
                e.stopPropagation();
            });
        }

        // 动态更新购物车数量
        updateCartCount();

        // =====【星星点击特效】=====
        document.addEventListener('click', function(e) {
            // 为所有按钮添加星星特效
            if (e.target.tagName === 'BUTTON' ||
                e.target.classList.contains('nav-link') ||
                e.target.classList.contains('category-tab') ||
                e.target.classList.contains('dropdown-item')) { // 确保下拉菜单项也有特效
                createStarEffect(e);
            }
        });
    });

    // 创建星星特效
    function createStarEffect(event) {
        const x = event.clientX;
        const y = event.clientY;

        for (let i = 0; i < 8; i++) {
            const star = document.createElement('div');
            star.innerHTML = '★';
            star.style.position = 'fixed';
            star.style.left = (x - 10) + 'px';
            star.style.top = (y - 10) + 'px';
            star.style.color = '#ff9ec6';
            star.style.fontSize = '20px';
            star.style.zIndex = '9999';
            star.style.pointerEvents = 'none';
            star.style.opacity = '1';
            star.style.transition = 'all 0.6s ease-out';

            document.body.appendChild(star);

            // 随机分散动画
            const angle = Math.random() * Math.PI * 2;
            const distance = 50 + Math.random() * 100;
            const targetX = x + Math.cos(angle) * distance;
            const targetY = y + Math.sin(angle) * distance;

            setTimeout(() => {
                star.style.left = targetX + 'px';
                star.style.top = targetY + 'px';
                star.style.opacity = '0';
                star.style.transform = 'scale(0.5)';
            }, 10);

            // 移除星星元素
            setTimeout(() => {
                if (star.parentNode) {
                    star.parentNode.removeChild(star);
                }
            }, 700);
        }
    }

    // 更新购物车数量
    function updateCartCount() {
        const cartCountElement = document.getElementById('cartCount');
        if (cartCountElement) {
            // 这里可以从服务器获取购物车数量
            // 暂时显示0，后续可以通过AJAX更新
            cartCountElement.textContent = '';
        }
    }
</script>