<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.shopping.model.Order" %>
<%@ page import="com.shopping.model.OrderDetail" %>
<%@ page import="com.shopping.model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.math.BigDecimal" %>
<%
    // 获取上下文路径
    String contextPath = request.getContextPath();

    // 检查用户是否登录
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect(contextPath + "/jsp/user/login.jsp?redirect=order");
        return;
    }

    // 获取订单数据
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    Map<Integer, List<OrderDetail>> orderDetailsMap = (Map<Integer, List<OrderDetail>>) request.getAttribute("orderDetailsMap");

    if (orders == null) {
        orders = new java.util.ArrayList<>();
    }
    if (orderDetailsMap == null) {
        orderDetailsMap = new HashMap<>();
    }

    // 计算订单统计信息
    int totalOrders = orders.size();
    int pendingOrders = 0;
    int shippedOrders = 0;
    int completedOrders = 0;
    BigDecimal totalAmount = BigDecimal.ZERO;

    for (Order order : orders) {
        if (order.getTotalAmount() != null) {
            totalAmount = totalAmount.add(order.getTotalAmount());
        }

        if (order.getStatus() != null) {
            switch (order.getStatus()) {
                case 0: pendingOrders++; break;  // 待付款
                case 1: pendingOrders++; break;  // 待发货
                case 2: shippedOrders++; break;  // 已发货
                case 3: completedOrders++; break; // 已完成
                case 4: break; // 已取消
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的订单 - 高木同学购物网</title>

    <!-- 引入CSS文件 -->
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        /* 订单页面样式 */
        .order-page {
            min-height: 100vh;
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
            padding: 20px 0;
        }

        .order-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* 页面标题 */
        .page-header {
            margin-bottom: 30px;
            text-align: center;
        }

        .page-header h1 {
            font-size: 2.5rem;
            color: #333;
            margin-bottom: 10px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: inline-block;
        }

        .page-subtitle {
            color: #666;
            font-size: 1.1rem;
            max-width: 600px;
            margin: 0 auto;
        }

        /* 订单统计 */
        .order-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }

        .stat-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.08);
            text-align: center;
            transition: transform 0.3s ease;
            border: 1px solid #e0e6ff;
            position: relative;
            overflow: hidden;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: linear-gradient(90deg, #667eea, #764ba2);
        }

        .stat-icon {
            font-size: 2.5rem;
            margin-bottom: 15px;
            display: inline-block;
        }

        .stat-card:nth-child(1) .stat-icon { color: #667eea; }
        .stat-card:nth-child(2) .stat-icon { color: #10b981; }
        .stat-card:nth-child(3) .stat-icon { color: #f59e0b; }
        .stat-card:nth-child(4) .stat-icon { color: #3b82f6; }

        .stat-number {
            font-size: 2rem;
            font-weight: bold;
            color: #333;
            margin-bottom: 5px;
        }

        .stat-label {
            color: #666;
            font-size: 0.9rem;
        }

        /* 订单筛选 */
        .order-filter {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
            border: 1px solid #e0e6ff;
        }

        .filter-title {
            font-size: 1.2rem;
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .filter-options {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
        }

        .filter-btn {
            padding: 10px 20px;
            background: #f8fafc;
            border: 2px solid #e2e8f0;
            border-radius: 25px;
            color: #4a5568;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .filter-btn:hover {
            background: #edf2f7;
            border-color: #cbd5e0;
        }

        .filter-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }

        /* 订单列表 */
        .order-list {
            margin-bottom: 40px;
        }

        .order-item {
            background: white;
            border-radius: 15px;
            margin-bottom: 20px;
            overflow: hidden;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid #e0e6ff;
            transition: all 0.3s ease;
        }

        .order-item:hover {
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.12);
        }

        .order-header {
            background: #f8fafc;
            padding: 20px;
            border-bottom: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .order-info {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
        }

        .order-field {
            display: flex;
            flex-direction: column;
        }

        .field-label {
            font-size: 0.85rem;
            color: #718096;
            margin-bottom: 5px;
        }

        .field-value {
            font-weight: 600;
            color: #333;
        }

        .order-status {
            padding: 8px 20px;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 600;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .status-shipped {
            background: #dbeafe;
            color: #1e40af;
        }

        .status-completed {
            background: #d1fae5;
            color: #065f46;
        }

        .status-cancelled {
            background: #fee2e2;
            color: #991b1b;
        }

        /* 订单商品 */
        .order-products {
            padding: 20px;
        }

        .product-item {
            display: flex;
            align-items: center;
            padding: 15px;
            border-bottom: 1px solid #f1f5f9;
            transition: background-color 0.2s;
        }

        .product-item:last-child {
            border-bottom: none;
        }

        .product-item:hover {
            background: #f8fafc;
        }

        .product-image {
            width: 80px;
            height: 80px;
            border-radius: 10px;
            object-fit: cover;
            margin-right: 20px;
            border: 1px solid #e2e8f0;
        }

        .product-details {
            flex: 1;
        }

        .product-name {
            font-weight: 600;
            color: #333;
            margin-bottom: 5px;
            display: block;
            text-decoration: none;
            transition: color 0.2s;
        }

        .product-name:hover {
            color: #667eea;
        }

        .product-price {
            color: #667eea;
            font-weight: 600;
        }

        .product-quantity {
            color: #666;
        }

        /* 订单底部 */
        .order-footer {
            background: #f8fafc;
            padding: 20px;
            border-top: 1px solid #e2e8f0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .order-total {
            font-size: 1.2rem;
            font-weight: bold;
            color: #333;
        }

        .order-actions {
            display: flex;
            gap: 10px;
        }

        .action-btn {
            padding: 10px 25px;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
            border: none;
            text-decoration: none;
            display: inline-block;
            text-align: center;
        }

        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(102, 126, 234, 0.3);
        }

        .btn-secondary {
            background: white;
            color: #667eea;
            border: 2px solid #667eea;
        }

        .btn-secondary:hover {
            background: #f8fafc;
            transform: translateY(-2px);
        }

        .btn-danger {
            background: #fee2e2;
            color: #dc2626;
            border: 2px solid #fecaca;
        }

        .btn-danger:hover {
            background: #fecaca;
        }

        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            background: white;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.05);
            border: 1px solid #e0e6ff;
        }

        .empty-icon {
            font-size: 4rem;
            color: #cbd5e0;
            margin-bottom: 20px;
            opacity: 0.7;
        }

        .empty-state h3 {
            color: #4a5568;
            margin-bottom: 10px;
            font-size: 1.5rem;
        }

        .empty-state p {
            color: #718096;
            margin-bottom: 30px;
            max-width: 400px;
            margin-left: auto;
            margin-right: auto;
        }

        /* 分页 */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            margin-top: 40px;
        }

        .page-btn {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            background: white;
            border: 2px solid #e2e8f0;
            color: #4a5568;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .page-btn:hover {
            background: #f8fafc;
            border-color: #cbd5e0;
        }

        .page-btn.active {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-color: transparent;
        }

        .page-ellipsis {
            color: #a0aec0;
            padding: 0 10px;
        }

        /* 响应式设计 */
        @media (max-width: 768px) {
            .order-stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .order-header {
                flex-direction: column;
                align-items: flex-start;
                gap: 15px;
            }

            .order-info {
                width: 100%;
            }

            .order-footer {
                flex-direction: column;
                gap: 15px;
                align-items: stretch;
            }

            .order-actions {
                width: 100%;
                flex-wrap: wrap;
            }

            .action-btn {
                flex: 1;
                min-width: 120px;
            }

            .product-item {
                flex-direction: column;
                align-items: flex-start;
            }

            .product-image {
                margin-right: 0;
                margin-bottom: 15px;
            }
        }

        @media (max-width: 480px) {
            .order-stats {
                grid-template-columns: 1fr;
            }

            .filter-options {
                flex-direction: column;
                align-items: stretch;
            }

            .filter-btn {
                text-align: center;
            }
        }
    </style>
</head>
<body>
<div class="order-page">
    <div class="order-container">
        <!-- 页面标题 -->
        <div class="page-header">
            <h1>我的订单</h1>
            <p class="page-subtitle">在这里查看和管理您的所有订单记录，追踪物流状态</p>
        </div>

        <!-- 订单统计 -->
        <div class="order-stats">
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-shopping-bag"></i>
                </div>
                <div class="stat-number"><%= totalOrders %></div>
                <div class="stat-label">全部订单</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="stat-number"><%= pendingOrders %></div>
                <div class="stat-label">待处理</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-truck"></i>
                </div>
                <div class="stat-number"><%= shippedOrders %></div>
                <div class="stat-label">已发货</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-number"><%= completedOrders %></div>
                <div class="stat-label">已完成</div>
            </div>
        </div>

        <!-- 订单筛选 -->
        <div class="order-filter">
            <div class="filter-title">
                <i class="fas fa-filter"></i>
                <span>订单筛选</span>
            </div>
            <div class="filter-options">
                <button class="filter-btn active" onclick="filterOrders('all')">全部订单</button>
                <button class="filter-btn" onclick="filterOrders('pending')">待付款/发货</button>
                <button class="filter-btn" onclick="filterOrders('shipped')">已发货</button>
                <button class="filter-btn" onclick="filterOrders('completed')">已完成</button>
                <button class="filter-btn" onclick="filterOrders('cancelled')">已取消</button>
            </div>
        </div>

        <!-- 订单列表 -->
        <div class="order-list" id="orderList">
            <% if (orders.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-icon">
                    <i class="fas fa-box-open"></i>
                </div>
                <h3>暂无订单</h3>
                <p>您还没有下过订单，快去挑选心仪的商品吧！</p>
                <a href="<%= contextPath %>/product" class="action-btn btn-primary" style="text-decoration: none;">
                    去购物
                </a>
            </div>
            <% } else {
                for (Order order : orders) {
                    List<OrderDetail> details = orderDetailsMap.get(order.getOrderId());
                    if (details == null) {
                        details = new java.util.ArrayList<>();
                    }

                    // 获取状态文本和样式
                    String statusText = "";
                    String statusClass = "";

                    if (order.getStatus() != null) {
                        switch (order.getStatus()) {
                            case 0: // 待付款
                                statusText = "待付款";
                                statusClass = "status-pending";
                                break;
                            case 1: // 待发货
                                statusText = "待发货";
                                statusClass = "status-pending";
                                break;
                            case 2: // 已发货
                                statusText = "已发货";
                                statusClass = "status-shipped";
                                break;
                            case 3: // 已完成
                                statusText = "已完成";
                                statusClass = "status-completed";
                                break;
                            case 4: // 已取消
                                statusText = "已取消";
                                statusClass = "status-cancelled";
                                break;
                            default:
                                statusText = "未知状态";
                                statusClass = "status-pending";
                        }
                    }
            %>
            <div class="order-item" data-status="<%= order.getStatus() %>">
                <!-- 订单头部 -->
                <div class="order-header">
                    <div class="order-info">
                        <div class="order-field">
                            <span class="field-label">订单号</span>
                            <span class="field-value">#<%= order.getOrderId() %></span>
                        </div>
                        <div class="order-field">
                            <span class="field-label">下单时间</span>
                            <span class="field-value">
                                <%= order.getCreateTime() != null ?
                                        new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getCreateTime()) :
                                        "未知" %>
                            </span>
                        </div>
                        <div class="order-field">
                            <span class="field-label">收货人</span>
                            <span class="field-value"><%= order.getReceiverName() != null ? order.getReceiverName() : "未设置" %></span>
                        </div>
                    </div>
                    <div class="order-status <%= statusClass %>">
                        <%= statusText %>
                    </div>
                </div>

                <!-- 订单商品 -->
                <div class="order-products">
                    <% for (OrderDetail detail : details) {
                        // 直接使用OrderDetail中的信息
                        String productName = detail.getProductName();
                        BigDecimal price = detail.getProductPrice();
                        Integer quantity = detail.getQuantity();
                        String imageName = detail.getProductImage();

                        // 如果没有图片，使用默认图片
                        if (imageName == null || imageName.trim().isEmpty()) {
                            imageName = "default.jpg";
                        }
                    %>
                    <div class="product-item">
                        <img src="<%= contextPath %>/images/products/<%= imageName %>"
                             alt="<%= productName %>"
                             class="product-image"
                             onerror="this.onerror=null; this.src='<%= contextPath %>/images/default-product.jpg'">
                        <div class="product-details">
                            <a href="<%= contextPath %>/product?action=detail&id=<%= detail.getProductId() %>"
                               class="product-name">
                                <%= productName %>
                            </a>
                            <div style="display: flex; justify-content: space-between; align-items: center;">
                                <span class="product-price">
                                    ¥<%= price != null ? String.format("%.2f", price) : "0.00" %>
                                </span>
                                <span class="product-quantity">
                                    ×<%= quantity != null ? quantity : 1 %>
                                </span>
                            </div>
                        </div>
                    </div>
                    <% } %>
                </div>

                <!-- 订单底部 -->
                <div class="order-footer">
                    <div class="order-total">
                        订单金额: ¥<%= order.getTotalAmount() != null ? String.format("%.2f", order.getTotalAmount()) : "0.00" %>
                    </div>
                    <div class="order-actions">
                        <% if (order.getStatus() != null && order.getStatus() == 0) { %>
                        <button class="action-btn btn-primary" onclick="payOrder(<%= order.getOrderId() %>)">
                            立即支付
                        </button>
                        <button class="action-btn btn-danger" onclick="cancelOrder(<%= order.getOrderId() %>)">
                            取消订单
                        </button>
                        <% } else if (order.getStatus() != null && order.getStatus() == 2) { %>
                        <button class="action-btn btn-primary" onclick="confirmReceipt(<%= order.getOrderId() %>)">
                            确认收货
                        </button>
                        <button class="action-btn btn-secondary" onclick="viewLogistics(<%= order.getOrderId() %>)">
                            查看物流
                        </button>
                        <% } %>
                        <button class="action-btn btn-secondary" onclick="viewOrderDetail(<%= order.getOrderId() %>)">
                            订单详情
                        </button>
                        <% if (order.getStatus() != null && order.getStatus() == 3) { %>
                        <button class="action-btn btn-secondary" onclick="applyRefund(<%= order.getOrderId() %>)">
                            申请售后
                        </button>
                        <% } %>
                    </div>
                </div>
            </div>
            <% } } %>
        </div>

        <!-- 分页 -->
        <% if (!orders.isEmpty()) { %>
        <div class="pagination">
            <button class="page-btn">
                <i class="fas fa-chevron-left"></i>
            </button>
            <button class="page-btn active">1</button>
            <button class="page-btn">2</button>
            <button class="page-btn">3</button>
            <span class="page-ellipsis">...</span>
            <button class="page-btn">10</button>
            <button class="page-btn">
                <i class="fas fa-chevron-right"></i>
            </button>
        </div>
        <% } %>
    </div>
</div>

<!-- JavaScript -->
<script>
    // 订单筛选功能
    function filterOrders(status) {
        // 更新筛选按钮状态
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.classList.remove('active');
        });
        event.target.classList.add('active');

        // 筛选订单
        const orderItems = document.querySelectorAll('.order-item');
        orderItems.forEach(item => {
            const itemStatus = item.getAttribute('data-status');
            let shouldShow = false;

            switch (status) {
                case 'all':
                    shouldShow = true;
                    break;
                case 'pending':
                    shouldShow = itemStatus === '0' || itemStatus === '1';
                    break;
                case 'shipped':
                    shouldShow = itemStatus === '2';
                    break;
                case 'completed':
                    shouldShow = itemStatus === '3';
                    break;
                case 'cancelled':
                    shouldShow = itemStatus === '4';
                    break;
            }

            if (shouldShow) {
                item.style.display = 'block';
                // 添加淡入动画
                item.style.opacity = '0';
                item.style.transform = 'translateY(20px)';
                setTimeout(() => {
                    item.style.transition = 'all 0.5s ease';
                    item.style.opacity = '1';
                    item.style.transform = 'translateY(0)';
                }, 10);
            } else {
                item.style.display = 'none';
            }
        });

        // 检查是否还有可见的订单
        const visibleItems = document.querySelectorAll('.order-item[style*="display: block"]');
        if (visibleItems.length === 0) {
            showNoOrdersMessage(status);
        }
    }

    function showNoOrdersMessage(status) {
        let message = '';
        switch (status) {
            case 'pending': message = '暂无待处理的订单'; break;
            case 'shipped': message = '暂无已发货的订单'; break;
            case 'completed': message = '暂无已完成的订单'; break;
            case 'cancelled': message = '暂无已取消的订单'; break;
            default: message = '暂无订单';
        }

        // 创建消息元素
        const messageDiv = document.createElement('div');
        messageDiv.className = 'empty-state';
        messageDiv.innerHTML = `
            <div class="empty-icon">
                <i class="fas fa-search"></i>
            </div>
            <h3>${message}</h3>
            <p>去其他分类看看吧</p>
        `;

        // 添加到页面
        const orderList = document.getElementById('orderList');
        orderList.innerHTML = '';
        orderList.appendChild(messageDiv);
    }

    // 订单操作函数
    function viewOrderDetail(orderId) {
        window.location.href = '<%= contextPath %>/order?action=detail&id=' + orderId;
    }

    function payOrder(orderId) {
        if (confirm('确定要支付订单 #' + orderId + ' 吗？')) {
            fetch('<%= contextPath %>/order', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=pay&orderId=' + orderId
            })
                .then(response => {
                    if (response.ok) {
                        alert('支付成功！');
                        location.reload();
                    } else {
                        alert('支付失败，请重试');
                    }
                })
                .catch(error => {
                    console.error('支付失败:', error);
                    alert('支付失败，请检查网络连接');
                });
        }
    }

    function cancelOrder(orderId) {
        if (confirm('确定要取消订单 #' + orderId + ' 吗？')) {
            fetch('<%= contextPath %>/order', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=cancel&orderId=' + orderId
            })
                .then(response => {
                    if (response.ok) {
                        alert('订单已取消');
                        location.reload();
                    } else {
                        alert('取消订单失败，请重试');
                    }
                })
                .catch(error => {
                    console.error('取消订单失败:', error);
                    alert('取消订单失败，请检查网络连接');
                });
        }
    }

    function confirmReceipt(orderId) {
        if (confirm('确认收到订单 #' + orderId + ' 的商品吗？')) {
            fetch('<%= contextPath %>/order', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=confirm&orderId=' + orderId
            })
                .then(response => {
                    if (response.ok) {
                        alert('确认收货成功！');
                        location.reload();
                    } else {
                        alert('确认收货失败，请重试');
                    }
                })
                .catch(error => {
                    console.error('确认收货失败:', error);
                    alert('确认收货失败，请检查网络连接');
                });
        }
    }

    function viewLogistics(orderId) {
        alert('物流信息页面正在开发中...');
    }

    function applyRefund(orderId) {
        alert('售后服务页面正在开发中...');
    }

    // 页面加载后初始化
    document.addEventListener('DOMContentLoaded', function() {
        // 为所有订单项添加动画
        const orderItems = document.querySelectorAll('.order-item');
        orderItems.forEach((item, index) => {
            item.style.opacity = '0';
            item.style.transform = 'translateY(20px)';

            setTimeout(() => {
                item.style.transition = 'all 0.5s ease';
                item.style.opacity = '1';
                item.style.transform = 'translateY(0)';
            }, index * 100);
        });
    });
</script>
</body>
</html>