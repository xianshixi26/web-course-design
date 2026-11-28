<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.shopping.model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
  // 检查用户是否登录
  Integer userId = (Integer) session.getAttribute("userId");
  if (userId == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=order");
    return;
  }

  List<Order> orders = (List<Order>) request.getAttribute("orders");
  Map<String, List<Order>> orderMap = (Map<String, List<Order>>) request.getAttribute("orderMap");
  Integer orderCount = (Integer) request.getAttribute("orderCount");

  if (orders == null) {
    orders = new java.util.ArrayList<>();
  }
  if (orderCount == null) {
    orderCount = 0;
  }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>我的订单 - 高木同学购物网</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/effects.css">

  <style>
    /* 订单页面样式 */
    .orders-page {
      min-height: 100vh;
      background: linear-gradient(135deg, #fdfcfb 0%, #e2d1c3 100%);
      position: relative;
      overflow: hidden;
      padding: 20px;
    }

    .orders-container {
      max-width: 1200px;
      margin: 0 auto;
      position: relative;
      z-index: 1;
    }

    /* 订单头部 */
    .orders-header {
      background: white;
      border-radius: 15px;
      padding: 30px;
      margin-bottom: 30px;
      box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
      position: relative;
      overflow: hidden;
      border: 1px solid #e2d1c3;
    }

    .orders-header::before {
      content: '';
      position: absolute;
      top: 0;
      left: 0;
      right: 0;
      height: 5px;
      background: linear-gradient(90deg, #e2d1c3, #fdfcfb, #fdfcfb, #e2d1c3);
      background-size: 200% 100%;
      animation: gradient 3s ease infinite;
    }

    .orders-title {
      display: flex;
      align-items: center;
      gap: 15px;
      margin-bottom: 20px;
    }

    .orders-title h1 {
      font-size: 2.2em;
      background: linear-gradient(135deg, #d4a574 0%, #8b7355 100%);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      margin: 0;
    }

    .orders-icon {
      font-size: 2.5em;
      color: #d4a574;
      filter: drop-shadow(0 0 10px rgba(212, 165, 116, 0.3));
      animation: orderBounce 2s ease infinite;
    }

    @keyframes orderBounce {
      0%, 100% { transform: translateY(0); }
      50% { transform: translateY(-10px); }
    }

    /* 订单状态筛选 */
    .order-filters {
      display: flex;
      gap: 10px;
      margin-bottom: 20px;
      flex-wrap: wrap;
    }

    .filter-btn {
      padding: 10px 20px;
      border: 2px solid #e2d1c3;
      background: white;
      color: #8b7355;
      border-radius: 25px;
      cursor: pointer;
      font-size: 0.95em;
      font-weight: 500;
      transition: all 0.3s ease;
    }

    .filter-btn.active,
    .filter-btn:hover {
      background: #d4a574;
      color: white;
      border-color: #d4a574;
      transform: translateY(-2px);
    }

    .filter-count {
      background: #f0e6d6;
      color: #8b7355;
      padding: 2px 8px;
      border-radius: 10px;
      font-size: 0.8em;
      margin-left: 5px;
    }

    /* 订单列表 */
    .orders-list {
      display: flex;
      flex-direction: column;
      gap: 20px;
    }

    .order-card {
      background: white;
      border-radius: 15px;
      padding: 25px;
      box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
      border: 1px solid #e2d1c3;
      transition: all 0.3s ease;
      position: relative;
      overflow: hidden;
    }

    .order-card:hover {
      transform: translateY(-5px);
      box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
    }

    .order-card::before {
      content: '';
      position: absolute;
      left: 0;
      top: 0;
      bottom: 0;
      width: 5px;
      background: #d4a574;
      opacity: 0.7;
    }

    .order-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 20px;
      padding-bottom: 15px;
      border-bottom: 1px solid #f0e6d6;
    }

    .order-info {
      display: flex;
      flex-direction: column;
      gap: 5px;
    }

    .order-no {
      font-size: 1.2em;
      font-weight: 600;
      color: #374151;
    }

    .order-time {
      color: #9ca3af;
      font-size: 0.9em;
    }

    .order-status {
      padding: 8px 16px;
      border-radius: 20px;
      font-size: 0.9em;
      font-weight: 500;
    }

    .status-pending { background: #fef3c7; color: #92400e; }
    .status-paid { background: #d1fae5; color: #065f46; }
    .status-shipped { background: #dbeafe; color: #1e40af; }
    .status-completed { background: #f3e8ff; color: #5b21b6; }
    .status-cancelled { background: #fee2e2; color: #991b1b; }

    /* 订单商品 */
    .order-items {
      margin-bottom: 20px;
    }

    .order-item {
      display: flex;
      align-items: center;
      gap: 15px;
      padding: 15px;
      background: #fdfaf6;
      border-radius: 10px;
      margin-bottom: 10px;
    }

    .item-image {
      width: 80px;
      height: 80px;
      border-radius: 10px;
      object-fit: cover;
      border: 1px solid #e2d1c3;
    }

    .item-info {
      flex: 1;
    }

    .item-name {
      font-weight: 500;
      color: #374151;
      margin-bottom: 5px;
    }

    .item-price {
      color: #d4a574;
      font-weight: 600;
    }

    .item-quantity {
      color: #9ca3af;
      font-size: 0.9em;
    }

    /* 订单金额 */
    .order-amount {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding-top: 15px;
      border-top: 1px solid #f0e6d6;
    }

    .total-label {
      color: #6b7280;
    }

    .total-amount {
      font-size: 1.5em;
      font-weight: 700;
      color: #d4a574;
    }

    /* 订单操作 */
    .order-actions {
      display: flex;
      gap: 10px;
      justify-content: flex-end;
      margin-top: 15px;
    }

    .action-btn {
      padding: 10px 20px;
      border: none;
      border-radius: 8px;
      cursor: pointer;
      font-size: 0.9em;
      font-weight: 500;
      transition: all 0.3s ease;
      text-decoration: none;
      display: inline-block;
    }

    .detail-btn {
      background: #f0e6d6;
      color: #8b7355;
    }

    .pay-btn {
      background: #d4a574;
      color: white;
    }

    .cancel-btn {
      background: #fee2e2;
      color: #dc2626;
    }

    .review-btn {
      background: #dbeafe;
      color: #1e40af;
    }

    .action-btn:hover {
      transform: translateY(-2px);
      opacity: 0.9;
    }

    /* 空状态 */
    .empty-orders {
      text-align: center;
      padding: 60px 20px;
      background: white;
      border-radius: 15px;
      box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
    }

    .empty-icon {
      font-size: 4em;
      color: #f0e6d6;
      margin-bottom: 20px;
      animation: pulse 2s ease-in-out infinite;
    }

    .empty-orders h3 {
      color: #4b5563;
      margin-bottom: 10px;
      font-size: 1.5em;
    }

    .empty-orders p {
      color: #9ca3af;
      margin-bottom: 30px;
      font-size: 1.1em;
    }

    /* 响应式设计 */
    @media (max-width: 768px) {
      .orders-page {
        padding: 10px;
      }

      .orders-header {
        padding: 20px;
      }

      .order-header {
        flex-direction: column;
        align-items: flex-start;
        gap: 10px;
      }

      .order-item {
        flex-direction: column;
        text-align: center;
      }

      .order-actions {
        justify-content: center;
      }
    }
  </style>
</head>
<body>
<div class="orders-page">
  <div class="orders-container">
    <!-- 订单头部 -->
    <div class="orders-header">
      <div class="orders-title">
        <span class="orders-icon">📦</span>
        <h1>我的订单</h1>
      </div>
      <p style="color: #6b7280; margin-bottom: 20px;">
        在这里查看和管理你的所有订单
      </p>

      <!-- 订单状态筛选 -->
      <div class="order-filters">
        <button class="filter-btn active" onclick="filterOrders('all')">
          全部订单
          <span class="filter-count"><%= orderCount %></span>
        </button>
        <button class="filter-btn" onclick="filterOrders('pending')">
          待支付
          <span class="filter-count"><%= orderMap != null && orderMap.get("pending") != null ? orderMap.get("pending").size() : 0 %></span>
        </button>
        <button class="filter-btn" onclick="filterOrders('paid')">
          已支付
          <span class="filter-count"><%= orderMap != null && orderMap.get("paid") != null ? orderMap.get("paid").size() : 0 %></span>
        </button>
        <button class="filter-btn" onclick="filterOrders('shipped')">
          已发货
          <span class="filter-count"><%= orderMap != null && orderMap.get("shipped") != null ? orderMap.get("shipped").size() : 0 %></span>
        </button>
        <button class="filter-btn" onclick="filterOrders('completed')">
          已完成
          <span class="filter-count"><%= orderMap != null && orderMap.get("completed") != null ? orderMap.get("completed").size() : 0 %></span>
        </button>
        <button class="filter-btn" onclick="filterOrders('cancelled')">
          已取消
          <span class="filter-count"><%= orderMap != null && orderMap.get("cancelled") != null ? orderMap.get("cancelled").size() : 0 %></span>
        </button>
      </div>
    </div>

    <!-- 订单列表 -->
    <div class="orders-list" id="ordersList">
      <% if (orders.isEmpty()) { %>
      <div class="empty-orders">
        <div class="empty-icon">📦</div>
        <h3>还没有订单哦</h3>
        <p>快去选购心仪的商品吧！</p>
        <a href="${pageContext.request.contextPath}/product" class="action-btn pay-btn">
          去购物
        </a>
      </div>
      <% } else { %>
      <% for (Order order : orders) { %>
      <div class="order-card" data-status="<%= getStatusText(order.getStatus()) %>">
        <div class="order-header">
          <div class="order-info">
            <div class="order-no">订单号：<%= order.getOrderNumber() %></div>
            <div class="order-time">
              下单时间：<%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getCreateTime()) %>
            </div>
          </div>
          <div class="order-status <%= getStatusClass(order.getStatus()) %>">
            <%= getStatusText(order.getStatus()) %>
          </div>
        </div>

        <div class="order-items">
          <!-- 这里可以显示订单商品，需要从订单项中获取 -->
          <div class="order-item">
            <img src="${pageContext.request.contextPath}/images/products/default.jpg"
                 alt="商品图片" class="item-image">
            <div class="item-info">
              <div class="item-name">商品信息加载中...</div>
              <div class="item-price">¥<%= String.format("%.2f", order.getTotalAmount()) %></div>
            </div>
          </div>
        </div>

        <div class="order-amount">
          <div class="total-label">订单总金额：</div>
          <div class="total-amount">¥<%= String.format("%.2f", order.getTotalAmount()) %></div>
        </div>

        <div class="order-actions">
          <a href="${pageContext.request.contextPath}/order?action=detail&orderId=<%= order.getOrderId() %>"
             class="action-btn detail-btn">查看详情</a>

          <% if (order.getStatus() == 0) { %>
          <a href="${pageContext.request.contextPath}/order?action=pay&orderId=<%= order.getOrderId() %>"
             class="action-btn pay-btn">去支付</a>
          <a href="${pageContext.request.contextPath}/order?action=cancel&orderId=<%= order.getOrderId() %>"
             class="action-btn cancel-btn">取消订单</a>
          <% } else if (order.getStatus() == 1) { %>
          <button class="action-btn" onclick="showShippingInfo('<%= order.getOrderNumber() %>')">
            查看物流
          </button>
          <% } else if (order.getStatus() == 3) { %>
          <button class="action-btn review-btn">评价</button>
          <button class="action-btn" onclick="buyAgain(<%= order.getOrderId() %>)">再次购买</button>
          <% } %>
        </div>
      </div>
      <% } %>
      <% } %>
    </div>
  </div>
</div>

<script>
  // =====【页面初始化】=====
  document.addEventListener('DOMContentLoaded', function() {
    // 检查是否有特效需要触发
    <% if (request.getAttribute("playOrderSound") != null) { %>
    playSound('success');
    <% } %>

    // 初始化订单筛选
    initOrderFilters();
  });

  // =====【订单筛选功能】=====
  let currentFilter = 'all';

  function initOrderFilters() {
    const filterBtns = document.querySelectorAll('.filter-btn');
    filterBtns.forEach(btn => {
      btn.addEventListener('click', function() {
        // 移除所有active类
        filterBtns.forEach(b => b.classList.remove('active'));
        // 添加当前active类
        this.classList.add('active');

        const filterType = this.getAttribute('onclick').match(/'([^']+)'/)[1];
        filterOrders(filterType);
      });
    });
  }

  function filterOrders(filterType) {
    currentFilter = filterType;
    const orderCards = document.querySelectorAll('.order-card');

    orderCards.forEach(card => {
      const status = card.getAttribute('data-status');
      const statusMap = {
        '待支付': 'pending',
        '已支付': 'paid',
        '已发货': 'shipped',
        '已完成': 'completed',
        '已取消': 'cancelled'
      };

      if (filterType === 'all' || statusMap[status] === filterType) {
        card.style.display = 'block';
        setTimeout(() => {
          card.style.opacity = '1';
          card.style.transform = 'translateY(0)';
        }, 10);
      } else {
        card.style.opacity = '0';
        card.style.transform = 'translateY(20px)';
        setTimeout(() => {
          card.style.display = 'none';
        }, 300);
      }
    });

    // 播放筛选音效
    playSound('click');
  }

  // =====【订单操作函数】=====
  function showShippingInfo(orderNo) {
    // 模拟显示物流信息
    alert(`订单 ${orderNo} 的物流信息：\n快递公司：韵达快递\n运单号码：YT1234567890\n物流状态：运输中`);
  }

  function buyAgain(orderId) {
    // 播放音效
    playSound('success');

    // 显示确认对话框
    if (confirm('确定要再次购买此订单的所有商品吗？')) {
      // 这里应该调用再次购买的接口
      alert('再次购买功能开发中...');
    }
  }

  // =====【音效函数】=====
  function playSound(type) {
    const sounds = {
      click: 'sounds/click.mp3',
      success: 'sounds/success.mp3'
    };

    const audio = new Audio(sounds[type] || sounds.click);
    audio.volume = 0.3;
    audio.play().catch(e => console.log('音效播放失败:', e));
  }
</script>
</body>
</html>

<%!
  // JSP声明方法 - 获取状态文本
  private String getStatusText(Integer status) {
    if (status == null) return "未知状态";
    switch (status) {
      case 0: return "待支付";
      case 1: return "已支付";
      case 2: return "已发货";
      case 3: return "已完成";
      case 4: return "已取消";
      default: return "未知状态";
    }
  }

  // JSP声明方法 - 获取状态CSS类
  private String getStatusClass(Integer status) {
    if (status == null) return "";
    switch (status) {
      case 0: return "status-pending";
      case 1: return "status-paid";
      case 2: return "status-shipped";
      case 3: return "status-completed";
      case 4: return "status-cancelled";
      default: return "";
    }
  }
%>