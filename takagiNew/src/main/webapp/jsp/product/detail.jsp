<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${product.productName} - 高木同学の购物小铺</title>
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">

    <!-- 商品详情页面专属样式 -->
    <style>
        .product-detail-container {
            max-width: 1200px;
            margin: 30px auto;
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 8px 25px rgba(0,0,0,0.05);
            border: 2px solid var(--takagi-border);
            position: relative;
            z-index: 10;
        }

        .product-detail-header {
            margin-bottom: 30px;
        }

        .product-detail-header h1 {
            color: var(--takagi-text);
            margin: 0 0 10px 0;
            font-size: 28px;
        }

        .breadcrumb {
            color: #888;
            font-size: 14px;
            margin-bottom: 20px;
        }

        .breadcrumb a {
            color: var(--takagi-primary);
            text-decoration: none;
        }

        .breadcrumb a:hover {
            text-decoration: underline;
        }

        .product-detail-content {
            display: flex;
            gap: 40px;
        }

        .product-images {
            flex: 0 0 500px;
        }

        .main-image {
            width: 100%;
            height: 400px;
            border-radius: 15px;
            overflow: hidden;
            margin-bottom: 20px;
            border: 2px solid var(--takagi-border);
        }

        .main-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .main-image:hover img {
            transform: scale(1.05);
        }

        .image-thumbnails {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .thumbnail {
            width: 80px;
            height: 80px;
            border-radius: 10px;
            overflow: hidden;
            cursor: pointer;
            border: 2px solid transparent;
            transition: all 0.3s ease;
        }

        .thumbnail:hover,
        .thumbnail.active {
            border-color: var(--takagi-primary);
            transform: translateY(-3px);
        }

        .thumbnail img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .product-info {
            flex: 1;
        }

        .product-price-section {
            background: #f9f9ff;
            padding: 25px;
            border-radius: 15px;
            margin-bottom: 25px;
            border: 2px solid var(--takagi-border);
        }

        .current-price {
            color: var(--takagi-primary);
            font-size: 36px;
            font-weight: bold;
            margin-right: 15px;
        }

        .original-price {
            color: #ccc;
            text-decoration: line-through;
            font-size: 24px;
            margin-right: 15px;
        }

        .discount-badge {
            background: #ff6b6b;
            color: white;
            padding: 5px 12px;
            border-radius: 15px;
            font-size: 16px;
            font-weight: bold;
        }

        .product-meta {
            display: flex;
            gap: 20px;
            margin: 20px 0;
            color: #666;
            font-size: 14px;
        }

        .meta-item {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .stock-status {
            padding: 8px 15px;
            border-radius: 20px;
            font-weight: bold;
            display: inline-block;
        }

        .in-stock {
            background: #d4edda;
            color: #155724;
        }

        .low-stock {
            background: #fff3cd;
            color: #856404;
        }

        .out-of-stock {
            background: #f8d7da;
            color: #721c24;
        }

        .quantity-selector {
            margin: 25px 0;
        }

        .quantity-label {
            display: block;
            margin-bottom: 10px;
            font-weight: bold;
            color: var(--takagi-text);
        }

        .quantity-controls {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .quantity-btn {
            width: 40px;
            height: 40px;
            background: var(--takagi-primary);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 20px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .quantity-btn:hover {
            background: #ff7eb3;
            transform: scale(1.1);
        }

        .quantity-input {
            width: 70px;
            height: 40px;
            text-align: center;
            border: 2px solid var(--takagi-border);
            border-radius: 10px;
            font-size: 18px;
            font-weight: bold;
        }

        .action-buttons {
            display: flex;
            gap: 15px;
            margin: 30px 0;
        }

        .btn-add-cart {
            flex: 1;
            padding: 15px;
            background: var(--takagi-primary);
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .btn-add-cart:hover {
            background: #ff7eb3;
            transform: translateY(-3px);
            box-shadow: 0 6px 15px rgba(255, 158, 198, 0.3);
        }

        .btn-buy-now {
            flex: 1;
            padding: 15px;
            background: var(--takagi-accent);
            color: var(--takagi-text);
            border: none;
            border-radius: 15px;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        .btn-buy-now:hover {
            background: #ffd166;
            transform: translateY(-3px);
            box-shadow: 0 6px 15px rgba(255, 209, 102, 0.3);
        }

        .product-description {
            margin-top: 40px;
            padding-top: 30px;
            border-top: 2px solid var(--takagi-border);
        }

        .description-title {
            color: var(--takagi-text);
            font-size: 22px;
            margin-bottom: 20px;
        }

        .description-content {
            color: #666;
            line-height: 1.8;
            font-size: 16px;
        }

        .related-products {
            margin-top: 50px;
        }

        .related-title {
            color: var(--takagi-text);
            font-size: 22px;
            margin-bottom: 25px;
            text-align: center;
        }

        .related-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 20px;
        }

        .related-product {
            background: white;
            border-radius: 15px;
            padding: 15px;
            border: 2px solid var(--takagi-border);
            transition: all 0.3s ease;
            text-decoration: none;
            color: inherit;
            display: block;
        }

        .related-product:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.1);
            border-color: var(--takagi-primary);
        }

        .related-image {
            width: 100%;
            height: 150px;
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 15px;
        }

        .related-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .related-name {
            font-size: 14px;
            font-weight: bold;
            margin-bottom: 10px;
            color: var(--takagi-text);
            line-height: 1.4;
            height: 40px;
            overflow: hidden;
        }

        .related-price {
            color: var(--takagi-primary);
            font-weight: bold;
            font-size: 18px;
        }

        /* 动画效果 */
        @keyframes addToCart {
            0% { transform: scale(1); }
            50% { transform: scale(1.1); }
            100% { transform: scale(1); }
        }

        .cart-animation {
            animation: addToCart 0.5s ease;
        }
    </style>

    <!-- 商品详情音效 -->
    <audio id="productSound" preload="auto">
        <source src="<%= contextPath %>/sounds/product_detail.mp3" type="audio/mpeg">
    </audio>

    <script>
        // 商品详情音效
        document.addEventListener('DOMContentLoaded', function() {
            const productSound = document.getElementById('productSound');
            if (${sessionScope.playProductDetailSound == 'true'}) {
                productSound.volume = 0.3;
                productSound.play().catch(e => console.log('音效播放失败:', e));
                <% session.removeAttribute("playProductDetailSound"); %>
            }

            // 图片缩略图切换
            const thumbnails = document.querySelectorAll('.thumbnail');
            const mainImage = document.getElementById('mainImage');

            thumbnails.forEach(thumb => {
                thumb.addEventListener('click', function() {
                    // 移除所有active类
                    thumbnails.forEach(t => t.classList.remove('active'));
                    // 添加active类到当前缩略图
                    this.classList.add('active');
                    // 更新主图
                    const newSrc = this.getAttribute('data-full');
                    mainImage.src = newSrc;
                });
            });

            // 数量选择器
            const minusBtn = document.querySelector('.minus-btn');
            const plusBtn = document.querySelector('.plus-btn');
            const quantityInput = document.querySelector('.quantity-input');

            if (minusBtn && plusBtn && quantityInput) {
                minusBtn.addEventListener('click', function() {
                    let value = parseInt(quantityInput.value) || 1;
                    if (value > 1) {
                        quantityInput.value = value - 1;
                    }
                });

                plusBtn.addEventListener('click', function() {
                    let value = parseInt(quantityInput.value) || 1;
                    const maxStock = ${product.stockQuantity};
                    if (value < maxStock) {
                        quantityInput.value = value + 1;
                    } else {
                        alert('库存不足，最多可购买' + maxStock + '件');
                    }
                });

                quantityInput.addEventListener('change', function() {
                    let value = parseInt(this.value) || 1;
                    const maxStock = ${product.stockQuantity};

                    if (value < 1) {
                        this.value = 1;
                    } else if (value > maxStock) {
                        this.value = maxStock;
                        alert('库存不足，最多可购买' + maxStock + '件');
                    }
                });
            }

            // 添加到购物车动画
            const addCartBtn = document.querySelector('.btn-add-cart');
            if (addCartBtn) {
                addCartBtn.addEventListener('click', function() {
                    this.classList.add('cart-animation');
                    setTimeout(() => {
                        this.classList.remove('cart-animation');
                    }, 500);
                });
            }
        });

        // 添加到购物车函数
        function addToCart() {
            const productId = ${product.productId};
            const quantity = document.querySelector('.quantity-input').value;

            // 检查用户是否登录
            <c:if test="${empty sessionScope.user}">
            if (confirm('您还未登录，是否前往登录页面？')) {
                window.location.href = '<%= contextPath %>/login.jsp';
            }
            return;
            </c:if>

            // 发送AJAX请求
            fetch('<%= contextPath %>/cart', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=add&productId=' + productId + '&quantity=' + quantity
            })
                .then(response => {
                    if (response.redirected) {
                        window.location.href = response.url;
                    } else {
                        // 显示成功消息
                        showSuccessMessage('商品已成功添加到购物车！');

                        // 更新购物车数量
                        updateCartCount();
                    }
                })
                .catch(error => {
                    console.error('添加到购物车失败:', error);
                    alert('添加到购物车失败，请稍后重试');
                });
        }

        // 立即购买函数 - 修改为直接跳转到支付页面
        function buyNow() {
            const productId = ${product.productId};
            const quantity = document.querySelector('.quantity-input').value;

            // 检查用户是否登录
            <c:if test="${empty sessionScope.user}">
            if (confirm('您还未登录，是否前往登录页面？')) {
                window.location.href = '<%= contextPath %>/login.jsp';
            }
            return;
            </c:if>

            // 验证库存
            const maxStock = ${product.stockQuantity};
            if (quantity > maxStock) {
                alert('库存不足，最多可购买' + maxStock + '件');
                return;
            }

            // 计算总金额
            const price = ${product.price};
            const totalAmount = price * quantity;
            const productName = '${product.productName}';

            // 直接跳转到支付页面，传递商品信息作为参数
            const params = new URLSearchParams({
                productId: productId,
                quantity: quantity,
                productName: encodeURIComponent(productName),
                price: price,
                totalAmount: totalAmount,
                from: 'direct' // 标记是从商品详情直接购买
            });

            // 跳转到webapp根目录下的payment.jsp页面
            window.location.href = '<%= contextPath %>/payment.jsp?' + params.toString();
        }

        // 显示成功消息
        function showSuccessMessage(message) {
            const messageDiv = document.createElement('div');
            messageDiv.innerHTML = `
                <div style="position: fixed; top: 100px; right: 20px; background: #06d6a0;
                     color: white; padding: 15px 25px; border-radius: 10px;
                     box-shadow: 0 4px 12px rgba(0,0,0,0.2); z-index: 9999;
                     animation: slideIn 0.3s ease, fadeOut 0.3s ease 2.7s;">
                    <strong>🎉 ${message}</strong>
                </div>
            `;

            document.body.appendChild(messageDiv);

            // 3秒后移除消息
            setTimeout(() => {
                if (messageDiv.parentNode) {
                    messageDiv.parentNode.removeChild(messageDiv);
                }
            }, 3000);
        }

        // 更新购物车数量
        function updateCartCount() {
            fetch('<%= contextPath %>/cart?action=count')
                .then(response => response.json())
                .then(data => {
                    const cartCountElement = document.getElementById('cartCount');
                    if (cartCountElement && data.count > 0) {
                        cartCountElement.textContent = `(${data.count})`;
                    }
                })
                .catch(error => console.log('获取购物车数量失败:', error));
        }
    </script>
</head>
<body>
<!-- 包含公共头部 -->
<jsp:include page="/jsp/common/header.jsp"/>

<!-- 商品详情容器 -->
<div class="product-detail-container">
    <!-- 面包屑导航 -->
    <div class="breadcrumb">
        <a href="<%= contextPath %>/index.jsp">首页</a> &gt;
        <a href="<%= contextPath %>/product?action=category&categoryId=${product.categoryId}">${product.categoryName}</a> &gt;
        <span>${product.productName}</span>
    </div>

    <!-- 商品详情内容 -->
    <div class="product-detail-content">
        <!-- 商品图片 -->
        <div class="product-images">
            <div class="main-image">
                <img id="mainImage" src="<%= contextPath %>/images/${product.mainImage}"
                     alt="${product.productName}">
            </div>

            <div class="image-thumbnails">
                <!-- 主图缩略图 -->
                <div class="thumbnail active" data-full="<%= contextPath %>/images/${product.mainImage}">
                    <img src="<%= contextPath %>/images/${product.mainImage}"
                         alt="${product.productName}">
                </div>

                <!-- 详情图片缩略图（如果有） -->
                <c:if test="${not empty product.detailImages}">
                    <c:forEach var="image" items="${fn:split(product.detailImages, ',')}">
                        <c:if test="${not empty image}">
                            <div class="thumbnail" data-full="<%= contextPath %>/images/${image}">
                                <img src="<%= contextPath %>/images/${image}"
                                     alt="${product.productName}">
                            </div>
                        </c:if>
                    </c:forEach>
                </c:if>
            </div>
        </div>

        <!-- 商品信息 -->
        <div class="product-info">
            <!-- 商品标题 -->
            <div class="product-detail-header">
                <h1>${product.productName}</h1>
                <p style="color: #666; font-size: 14px;">商品ID: ${product.productId} | 上架时间: <fmt:formatDate value="${product.createTime}" pattern="yyyy-MM-dd"/></p>
            </div>

            <!-- 价格区域 -->
            <div class="product-price-section">
                <div style="display: flex; align-items: center; margin-bottom: 15px;">
                    <span class="current-price">¥${product.price}</span>
                    <c:if test="${product.marketPrice != null && product.marketPrice > product.price}">
                        <span class="original-price">¥${product.marketPrice}</span>
                        <span class="discount-badge">
                                -<fmt:formatNumber value="${(product.marketPrice - product.price) / product.marketPrice * 100}" pattern="0"/>% off
                            </span>
                    </c:if>
                </div>

                <!-- 库存状态 -->
                <div class="product-meta">
                    <div class="meta-item">
                        <span>📦 库存:</span>
                        <c:choose>
                            <c:when test="${product.stockQuantity <= 0}">
                                <span class="stock-status out-of-stock">缺货</span>
                            </c:when>
                            <c:when test="${product.stockQuantity <= 10}">
                                <span class="stock-status low-stock">仅剩${product.stockQuantity}件</span>
                            </c:when>
                            <c:otherwise>
                                <span class="stock-status in-stock">有货 (${product.stockQuantity}件)</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="meta-item">
                        <span>🔥 热度:</span>
                        <span>
                                <c:choose>
                                    <c:when test="${product.hotLevel == null || product.hotLevel == 0}">☆☆☆☆☆</c:when>
                                    <c:when test="${product.hotLevel == 1}">★☆☆☆☆</c:when>
                                    <c:when test="${product.hotLevel == 2}">★★☆☆☆</c:when>
                                    <c:when test="${product.hotLevel == 3}">★★★☆☆</c:when>
                                    <c:when test="${product.hotLevel == 4}">★★★★☆</c:when>
                                    <c:when test="${product.hotLevel >= 5}">★★★★★</c:when>
                                </c:choose>
                            </span>
                    </div>
                    <div class="meta-item">
                        <span>📈 销量:</span>
                        <span>${product.soldQuantity != null ? product.soldQuantity : 0}件</span>
                    </div>
                </div>

                <!-- 商品分类 -->
                <div style="color: #666; font-size: 14px;">
                    分类: ${product.categoryName}
                </div>
            </div>

            <!-- 数量选择 -->
            <div class="quantity-selector">
                <label class="quantity-label">购买数量:</label>
                <div class="quantity-controls">
                    <button type="button" class="quantity-btn minus-btn">-</button>
                    <input type="number" class="quantity-input" value="1" min="1"
                           max="${product.stockQuantity}" readonly>
                    <button type="button" class="quantity-btn plus-btn">+</button>
                </div>
            </div>

            <!-- 操作按钮 -->
            <div class="action-buttons">
                <c:choose>
                    <c:when test="${product.stockQuantity <= 0}">
                        <button class="btn-add-cart" disabled style="opacity: 0.6;">
                            <span>🛒 缺货中</span>
                        </button>
                        <button class="btn-buy-now" disabled style="opacity: 0.6;">
                            <span>💰 暂时无法购买</span>
                        </button>
                    </c:when>
                    <c:otherwise>
                        <button class="btn-add-cart" onclick="addToCart()">
                            <span>🛒 加入购物车</span>
                        </button>
                        <button class="btn-buy-now" onclick="buyNow()">
                            <span>💰 立即购买</span>
                        </button>
                    </c:otherwise>
                </c:choose>
            </div>

            <!-- 商品描述 -->
            <div class="product-description">
                <h3 class="description-title">商品详情</h3>
                <div class="description-content">
                    <c:choose>
                        <c:when test="${not empty product.description}">
                            ${product.description}
                        </c:when>
                        <c:otherwise>
                            <p>暂无商品描述</p>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>

    <!-- 相关商品 -->
    <c:if test="${not empty relatedProducts && relatedProducts.size() > 0}">
        <div class="related-products">
            <h3 class="related-title">🎯 你可能也喜欢</h3>
            <div class="related-grid">
                <c:forEach var="related" items="${relatedProducts}">
                    <c:if test="${related.productId != product.productId}">
                        <a href="<%= contextPath %>/product?action=detail&id=${related.productId}"
                           class="related-product">
                            <div class="related-image">
                                <img src="<%= contextPath %>/images/${related.mainImage}"
                                     alt="${related.productName}">
                            </div>
                            <div class="related-name">${related.productName}</div>
                            <div class="related-price">¥${related.price}</div>
                        </a>
                    </c:if>
                </c:forEach>
            </div>
        </div>
    </c:if>
</div>

<!-- 样式动画 -->
<style>
    @keyframes slideIn {
        from { transform: translateX(100%); opacity: 0; }
        to { transform: translateX(0); opacity: 1; }
    }

    @keyframes fadeOut {
        from { opacity: 1; }
        to { opacity: 0; }
    }
</style>
</body>
</html>