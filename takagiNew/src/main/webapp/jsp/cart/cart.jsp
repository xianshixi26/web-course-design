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
    <title>我的购物车 - 高木同学购物网</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* ================= 基础变量 (保持主题一致) ================= */
        :root {
            --takagi-pink: #ff6b8b;
            --takagi-bg: #f0f2f5;
            --takagi-purple: #7266ba; /* 图片中的紫色主调 */
            --takagi-purple-dark: #5d52a0;
            --takagi-text: #333;
        }

        body {
            margin: 0;
            padding: 0;
            font-family: 'Arial', 'Microsoft YaHei', sans-serif;
            background-color: var(--takagi-bg);
            color: var(--takagi-text);
        }

        /* 布局容器 */
        .cart-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 30px 20px;
            padding-bottom: 80px;
        }

        /* ================= 购物车列表卡片 ================= */
        .cart-card {
            background: white;
            border-radius: 12px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            padding: 20px;
            margin-bottom: 30px;
        }

        /* 表格样式 */
        .cart-table {
            width: 100%;
            border-collapse: collapse;
        }

        .cart-table th {
            text-align: left;
            padding: 15px;
            color: #666;
            font-weight: normal;
            font-size: 0.9em;
            border-bottom: 1px solid #eee;
        }

        .cart-table td {
            padding: 20px 15px;
            vertical-align: middle;
            border-bottom: 1px solid #f9f9f9;
        }

        /* 商品信息列 */
        .product-info-col {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .product-img {
            width: 80px;
            height: 80px;
            border-radius: 8px;
            object-fit: cover;
            border: 1px solid #eee;
            background-color: #f9f9f9;
        }

        .product-details h4 {
            margin: 0 0 5px 0;
            font-size: 1em;
            color: #333;
        }

        .product-details p {
            margin: 0;
            font-size: 0.85em;
            color: #999;
            line-height: 1.4;
        }

        .stock-tag {
            color: #007bff;
            font-size: 0.8em;
            margin-top: 4px;
            display: inline-block;
        }

        /* 数量控制器 */
        .qty-control {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .qty-btn {
            width: 30px;
            height: 30px;
            border: none;
            background-color: #e6f7ff; /* 浅蓝色背景 */
            color: #007bff;
            border-radius: 4px;
            cursor: pointer;
            font-weight: bold;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: 0.2s;
        }

        .qty-btn:hover {
            background-color: #007bff;
            color: white;
        }

        .qty-input {
            width: 40px;
            height: 30px;
            text-align: center;
            border: 1px solid #ddd;
            border-radius: 4px;
            color: #333;
        }

        /* 价格样式 */
        .price-text {
            font-weight: bold;
            font-size: 1.1em;
            color: #333;
        }

        .subtotal-text {
            font-weight: bold;
            font-size: 1.1em;
            color: #007bff; /* 蓝色小计 */
        }

        /* 删除按钮 */
        .delete-btn {
            background-color: #fff0f0;
            color: #ff4d4f;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.9em;
            transition: 0.2s;
        }

        .delete-btn:hover {
            background-color: #ff4d4f;
            color: white;
        }

        /* 底部操作栏（清空、继续购物） */
        .cart-actions-row {
            display: flex;
            gap: 15px;
            margin-top: 20px;
        }

        .action-btn {
            padding: 10px 20px;
            border-radius: 6px;
            border: none;
            cursor: pointer;
            font-size: 0.9em;
            text-decoration: none;
            display: inline-block;
            transition: 0.2s;
        }

        .btn-gray { background: #f5f5f5; color: #666; }
        .btn-gray:hover { background: #e0e0e0; }

        .btn-blue { background: #e6f7ff; color: #007bff; }
        .btn-blue:hover { background: #007bff; color: white; }

        /* ================= 订单总结栏 (紫色风格 - 模仿图片) ================= */
        .order-summary-box {
            background: linear-gradient(135deg, #7e72c9 0%, #685bc7 100%); /* 紫色渐变 */
            color: white;
            border-radius: 16px;
            padding: 30px 40px;
            margin-top: 30px;
            box-shadow: 0 10px 30px rgba(114, 102, 186, 0.3);
            position: relative;
            overflow: hidden;
        }

        /* 背景纹理装饰 */
        .order-summary-box::before {
            content: '';
            position: absolute;
            top: -50px; right: -50px;
            width: 200px; height: 200px;
            background: rgba(255,255,255,0.1);
            border-radius: 50%;
        }

        .summary-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 20px;
            border-bottom: 1px solid rgba(255,255,255,0.2);
        }

        .summary-header h2 {
            margin: 0;
            font-size: 1.5em;
        }

        .big-total-price {
            font-size: 2.2em;
            font-weight: bold;
        }

        .summary-rows {
            margin-bottom: 30px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            margin-bottom: 12px;
            font-size: 0.95em;
            opacity: 0.9;
        }

        /* 结算按钮 - 白色 */
        .checkout-btn {
            width: 100%;
            background-color: white;
            color: var(--takagi-purple);
            border: none;
            padding: 16px;
            border-radius: 8px;
            font-size: 1.1em;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s;
            text-align: center;
            display: block;
            text-decoration: none;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        .checkout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(0,0,0,0.2);
            background-color: #f8f9fa;
        }

        .checkout-btn:active {
            transform: scale(0.98);
        }

        /* 空购物车状态 */
        .empty-cart {
            text-align: center;
            padding: 60px;
            background: white;
            border-radius: 12px;
        }

        @media (max-width: 768px) {
            .cart-table thead { display: none; }
            .cart-table, .cart-table tbody, .cart-table tr, .cart-table td {
                display: block;
                width: 100%;
            }
            .cart-table tr {
                margin-bottom: 20px;
                border: 1px solid #eee;
                border-radius: 8px;
                padding: 10px;
            }
            .cart-table td {
                text-align: right;
                padding: 10px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .product-info-col {
                text-align: left;
            }
        }
    </style>
</head>
<body>

<jsp:include page="/jsp/common/header.jsp">
    <jsp:param name="page" value="cart"/>
</jsp:include>

<div class="cart-container">

    <div id="cart-content">

        <div class="cart-card">
            <table class="cart-table">
                <thead>
                <tr>
                    <th width="45%">商品信息</th>
                    <th width="15%">单价</th>
                    <th width="15%">数量</th>
                    <th width="15%">小计</th>
                    <th width="10%">操作</th>
                </tr>
                </thead>
                <tbody>
                <tr class="cart-item" data-price="89.90" data-id="1">
                    <td>
                        <div class="product-info-col">
                            <img src="<%= contextPath %>/images/takagi_cloth.jpg"
                                 alt="高木同学T恤" class="product-img"
                                 onerror="this.src='https://placehold.co/100x100?text=T-Shirt'">
                            <div class="product-details">
                                <h4>高木同学主题T恤</h4>
                                <p>动漫《擅长捉弄的高木同学》主题T恤，纯棉材质</p>
                                <span class="stock-tag">库存: 100件</span>
                            </div>
                        </div>
                    </td>
                    <td>
                        <span class="price-text">¥89.90</span>
                    </td>
                    <td>
                        <div class="qty-control">
                            <button class="qty-btn" onclick="updateQty(this, -1)">-</button>
                            <input type="text" class="qty-input" value="1" readonly>
                            <button class="qty-btn" onclick="updateQty(this, 1)">+</button>
                        </div>
                    </td>
                    <td>
                        <span class="subtotal-text">¥89.90</span>
                    </td>
                    <td>
                        <button class="delete-btn" onclick="removeItem(this)">删除</button>
                    </td>
                </tr>

                <tr class="cart-item" data-price="39.00" data-id="201">
                    <td>
                        <div class="product-info-col">
                            <img src="<%= contextPath %>/images/takagi_cookie.jpg"
                                 alt="手作饼干" class="product-img"
                                 onerror="this.src='https://placehold.co/100x100?text=Cookie'">
                            <div class="product-details">
                                <h4>高木手作饼干</h4>
                                <p>甜度适中，充满心意的礼物</p>
                                <span class="stock-tag">库存: 20件</span>
                            </div>
                        </div>
                    </td>
                    <td>
                        <span class="price-text">¥39.00</span>
                    </td>
                    <td>
                        <div class="qty-control">
                            <button class="qty-btn" onclick="updateQty(this, -1)">-</button>
                            <input type="text" class="qty-input" value="2" readonly>
                            <button class="qty-btn" onclick="updateQty(this, 1)">+</button>
                        </div>
                    </td>
                    <td>
                        <span class="subtotal-text">¥78.00</span>
                    </td>
                    <td>
                        <button class="delete-btn" onclick="removeItem(this)">删除</button>
                    </td>
                </tr>
                </tbody>
            </table>

            <div class="cart-actions-row">
                <button class="action-btn btn-gray" onclick="clearCart()">清空购物车</button>
                <a href="<%= contextPath %>/index.jsp" class="action-btn btn-blue">继续购物</a>
            </div>

            <p style="text-align: right; margin-top: 15px; font-size: 0.85em; color: #999;">
                * 满99元包邮 | 7天无理由退货
            </p>
        </div>

        <div class="order-summary-box">
            <div class="summary-header">
                <h2>订单总计</h2>
                <div class="big-total-price" id="final-total">¥167.90</div>
            </div>

            <div class="summary-rows">
                <div class="summary-row">
                    <span>商品总价</span>
                    <span id="items-total">¥167.90</span>
                </div>
                <div class="summary-row">
                    <span>运费</span>
                    <span>¥0.00</span>
                </div>
                <div class="summary-row">
                    <span>优惠券</span>
                    <span>-¥0.00</span>
                </div>
            </div>

            <button class="checkout-btn" onclick="goToCheckout()">
                去结算 (<span id="total-count">3</span>件商品)
            </button>
        </div>

    </div>

    <div id="empty-cart-msg" class="empty-cart" style="display: none;">
        <i class="fas fa-shopping-cart" style="font-size: 4em; color: #ddd; margin-bottom: 20px;"></i>
        <h3>购物车空空如也</h3>
        <p style="color: #666; margin-bottom: 30px;">高木同学在等你带她回家呢~</p>
        <a href="<%= contextPath %>/index.jsp" class="action-btn btn-blue">去逛逛</a>
    </div>

</div>

<script>
    // 初始化计算
    calculateTotal();

    // 更新数量逻辑
    function updateQty(btn, change) {
        const row = btn.closest('tr');
        const input = row.querySelector('.qty-input');
        let newVal = parseInt(input.value) + change;

        if (newVal < 1) newVal = 1; // 最小为1
        if (newVal > 10) {
            alert("限购10件哦~");
            newVal = 10;
        }

        input.value = newVal;
        updateRowTotal(row);
        calculateTotal();
    }

    // 更新单行小计
    function updateRowTotal(row) {
        const price = parseFloat(row.getAttribute('data-price'));
        const qty = parseInt(row.querySelector('.qty-input').value);
        const subtotal = price * qty;

        row.querySelector('.subtotal-text').innerText = '¥' + subtotal.toFixed(2);
    }

    // 删除商品
    function removeItem(btn) {
        if(confirm('确定要从购物车移除这件商品吗？')) {
            const row = btn.closest('tr');
            row.remove();
            calculateTotal();

            // 检查是否全空
            if(document.querySelectorAll('.cart-item').length === 0) {
                document.getElementById('cart-content').style.display = 'none';
                document.getElementById('empty-cart-msg').style.display = 'block';
            }
        }
    }

    // 清空购物车
    function clearCart() {
        if(confirm('确定要清空购物车吗？')) {
            document.querySelectorAll('.cart-item').forEach(row => row.remove());
            calculateTotal();
            document.getElementById('cart-content').style.display = 'none';
            document.getElementById('empty-cart-msg').style.display = 'block';
        }
    }

    // 计算总价
    function calculateTotal() {
        let total = 0;
        let count = 0;

        document.querySelectorAll('.cart-item').forEach(row => {
            const price = parseFloat(row.getAttribute('data-price'));
            const qty = parseInt(row.querySelector('.qty-input').value);
            total += price * qty;
            count += qty;
        });

        const formattedTotal = '¥' + total.toFixed(2);

        document.getElementById('final-total').innerText = formattedTotal;
        document.getElementById('items-total').innerText = formattedTotal;
        document.getElementById('total-count').innerText = count;
    }

    // 跳转结算
    function goToCheckout() {
        const totalText = document.getElementById('final-total').innerText;
        // 去掉人民币符号，只传数字
        const amount = totalText.replace('¥', '');

        // 跳转到 payment.jsp 并传递总金额
        window.location.href = '<%= contextPath %>/payment.jsp?total=' + amount;
    }
</script>

</body>
</html>