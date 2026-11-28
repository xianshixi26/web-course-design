<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.shopping.model.Order" %>
<%@ page import="com.shopping.model.OrderDetail" %>
<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%
  // 检查用户是否登录
  Integer userId = (Integer) session.getAttribute("userId");
  if (userId == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=order");
    return;
  }

  Order order = (Order) request.getAttribute("order");
  List<OrderDetail> orderItems = (List<OrderDetail>) request.getAttribute("orderItems");

  if (order == null) {
    response.sendRedirect(request.getContextPath() + "/order?action=list");
    return;
  }

  // 检查订单是否属于当前用户
  if (!order.getUserId().equals(userId)) {
    session.setAttribute("errorMsg", "无权查看此订单");
    response.sendRedirect(request.getContextPath() + "/order?action=list");
    return;
  }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>订单详情 - 高木同学购物网</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/effects.css">

  <style>
    /* 订单详情页面样式 */
    .order-detail-page {
      min-height: 100vh;
      background: linear-gradient(135deg, #fdfcfb 0%, #e2d1c3 100%);
      padding: 20px;
    }

    .order-detail-container {
      max-width: 1000px;
      margin: 0 auto;
    }

    /* 订单状态栏 */
    .order-status-bar {
      background: white;
      border-radius: 15px;
      padding: 25px;
      margin-bottom: 30px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      border: 2px solid #e2d1c3;
    }

    .status-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 20px;
    }

    .order-number {
      font-size: 1.5em;
      font-weight: 600;
      color: #374151;
    }

    .status-badge {
      padding: 8px 20px;
      border-radius: 20px;
      font-weight: 500;
    }

    .status-0 { background: #fef3c7; color: #92400e; }
    .status-1 { background: #d1fae5; color: #065f46; }
    .status-2 { background: #dbeafe; color: #1e40af; }
    .status-3 { background: #f3e8ff; color: #5b21b6; }
    .status-4 { background: #fee2e2; color: #991b1b; }

    .status-progress {
      display: flex;
      justify-content: space-between;
      position: relative;
      padding: 20px 0;
    }

    .status-progress::before {
      content: '';
      position: absolute;
      top: 50%;
      left: 10%;
      right: 10%;
      height: 3px;
      background: #e5e7eb;
      transform: translateY(-50%);
    }

    .progress-step {
      display: flex;
      flex-direction: column;
      align-items: center;
      position: relative;
      z-index: 1;
    }

    .step-icon {
      width: 40px;
      height: 40px;
      border-radius: 50%;
      background: white;
      border: 3px solid #e5e7eb;
      display: flex;
      align-items: center;
      justify-content: center;
      margin-bottom: 10px;
      color: #9ca3af;
    }

    .step-active .step-icon {
      background: #d4a574;
      border-color: #d4a574;
      color: white;
    }

    .step-completed .step-icon {
      background: #10b981;
      border-color: #10b981;
      color: white;
    }

    .step-label {
      font-size: 0.9em;
      color: #6b7280;
    }

    /* 订单信息卡片 */
    .order-info-card {
      background: white;
      border-radius: 15px;
      padding: 25px;
      margin-bottom: 20px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      border: 1px solid #e2d1c3;
    }

    .card-title {
      font-size: 1.2em;
      font-weight: 600;
      color: #374151;
      margin-bottom: 20px;
      padding-bottom: 10px;
      border-bottom: 2px solid #f3f4f6;
    }

    .info-row {
      display: flex;
      margin-bottom: 15px;
    }

    .info-label {
      width: 120px;
      color: #6b7280;
    }

    .info-value {
      flex: 1;
      color: #374151;
      font-weight: 500;
    }

    /* 商品列表 */
    .product-table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 15px;
    }

    .product-table th {
      background: #f9fafb;
      padding: 15px;
      text-align: left;
      color: #6b7280;
      font-weight: 600;
      border-bottom: 2px solid #e5e7eb;
    }

    .product-table td {
      padding: 20px 15px;
      border-bottom: 1px solid #e5e7eb;
    }

    .product-cell {
      display: flex;
      align-items: center;
      gap: 15px;
    }

    .product-img {
      width: 80px;
      height: 80px;
      border-radius: 10px;
      object-fit: cover;
      border: 1px solid #e2d1c3;
    }

    .product-name {
      font-weight: 500;
      color: #374151;
    }

    /* 订单金额汇总 */
    .amount-summary {
      background: #fefaf6;
      border-radius: 10px;
      padding: 20px;
      margin-top: 20px;
    }

    .summary-row {
      display: flex;
      justify-content: space-between;
      margin-bottom: 10px;
    }

    .total-row {
      font-size: 1.3em;
      font-weight: 700;
      color: #d4a574;
      margin-top: 15px;
      padding-top: 15px;
      border-top: 2px solid #e5e7eb;
    }

    /* 操作按钮 */
    .action-buttons {
      display: flex;
      gap: 15px;
      margin-top: 30px;
      justify-content: center;
    }

    .btn {
      padding: 12px 30px;
      border: none;
      border-radius: 8px;
      font-size: 1em;
      font-weight: 500;
      cursor: pointer;
      transition: all 0.3s ease;
      text-decoration: none;
      display: inline-block;
    }

    .btn-primary {
      background: #d4a574;
      color: white;
    }

    .btn-secondary {
      background: #f3f4f6;
      color: #374151;
    }

    .btn-danger {
      background: #fee2e2;
      color: #dc2626;
    }

    .btn:hover {
      transform: translateY(-2px);
      opacity: 0.9;
    }

    /* 响应式设计 */
    @media (max-width: 768px) {
      .order-detail-page {
        padding: 10px;
      }

      .status-progress {
        flex-direction: column;
        gap: 20px;
        align-items: center;
      }

      .status-progress::before {
        display: none;
      }

      .info-row {
        flex-direction: column;
      }

      .product-cell {
        flex-direction: column;
        text-align: center;
      }

      .action-buttons {
        flex-direction: column;
      }
    }
  </style>
</head>
<body>
<div class="order-detail-page">
  <div class="order-detail-container">
    <!-- 返回按钮 -->
    <a href="${pageContext.request.contextPath}/order?action=list"
       style="display: inline-flex; align-items: center; gap: 5px; margin-bottom: 20px; color: #6b7280; text-decoration: none;">
      ← 返回订单列表
    </a>

    <!-- 订单状态栏 -->
    <div class="order-status-bar">
      <div class="status-header">
        <div class="order-number">订单号：<%= order.getOrderNumber() %></div>
        <div class="status-badge status-<%= order.getStatus() %>">
          <%= getStatusText(order.getStatus()) %>
        </div>
      </div>

      <!-- 订单进度 -->
      <div class="status-progress">
        <div class="progress-step <%= getStepClass(0, order.getStatus()) %>">
          <div class="step-icon">1</div>
          <div class="step-label">待付款</div>
        </div>
        <div class="progress-step <%= getStepClass(1, order.getStatus()) %>">
          <div class="step-icon">2</div>
          <div class="step-label">已付款</div>
        </div>
        <div class="progress-step <%= getStepClass(2, order.getStatus()) %>">
          <div class="step-icon">3</div>
          <div class="step-label">已发货</div>
        </div>
        <div class="progress-step <%= getStepClass(3, order.getStatus()) %>">
          <div class="step-icon">4</div>
          <div class="step-label">已完成</div>
        </div>
      </div>
    </div>

    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
      <!-- 收货信息 -->
      <div class="order-info-card">
        <h3 class="card-title">收货信息</h3>
        <div class="info-row">
          <div class="info-label">收货人：</div>
          <div class="info-value"><%= order.getReceiverName() %></div>
        </div>
        <div class="info-row">
          <div class="info-label">联系电话：</div>
          <div class="info-value"><%= order.getReceiverPhone() %></div>
        </div>
        <div class="info-row">
          <div class="info-label">收货地址：</div>
          <div class="info-value"><%= order.getShippingAddress() %></div>
        </div>
      </div>

      <!-- 订单信息 -->
      <div class="order-info-card">
        <h3 class="card-title">订单信息</h3>
        <div class="info-row">
          <div class="info-label">下单时间：</div>
          <div class="info-value">
            <%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getCreateTime()) %>
          </div>
        </div>
        <% if (order.getPayTime() != null) { %>
        <div class="info-row">
          <div class="info-label">付款时间：</div>
          <div class="info-value">
            <%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getPayTime()) %>
          </div>
        </div>
        <% } %>
        <% if (order.getShippingTime() != null) { %>
        <div class="info-row">
          <div class="info-label">发货时间：</div>
          <div class="info-value">
            <%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getShippingTime()) %>
          </div>
        </div>
        <% } %>
        <% if (order.getCompleteTime() != null) { %>
        <div class="info-row">
          <div class="info-label">完成时间：</div>
          <div class="info-value">
            <%= new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(order.getCompleteTime()) %>
          </div>
        </div>
        <% } %>
      </div>
    </div>

    <!-- 商品清单 -->
    <div class="order-info-card">
      <h3 class="card-title">商品清单</h3>
      <table class="product-table">
        <thead>
        <tr>
          <th>商品信息</th>
          <th>单价</th>
          <th>数量</th>
          <th>小计</th>
        </tr>
        </thead>
        <tbody>
        <%
          if (orderItems != null && !orderItems.isEmpty()) {
            for (OrderDetail item : orderItems) {
        %>
        <tr>
          <td>
            <div class="product-cell">
              <!-- 这里需要根据实际情况获取商品图片 -->
              <img src="${pageContext.request.contextPath}/images/products/default.jpg"
                   alt="商品图片" class="product-img">
              <div>
                <div class="product-name">
                  <%= item.getProductName() != null ? item.getProductName() : "商品" %>
                </div>
                <div style="color: #9ca3af; font-size: 0.9em;">
                  商品ID：<%= item.getProductId() %>
                </div>
              </div>
            </div>
          </td>
          <td>
            ¥<%= String.format("%.2f", item.getProductPrice() != null ? item.getProductPrice().doubleValue() : 0) %>
          </td>
          <td><%= item.getQuantity() != null ? item.getQuantity() : 1 %></td>
          <td>
                                <span style="color: #d4a574; font-weight: 600;">
                                    ¥<%= String.format("%.2f", item.getSubtotal() != null ? item.getSubtotal().doubleValue() : 0) %>
                                </span>
          </td>
        </tr>
        <%
          }
        } else {
        %>
        <tr>
          <td colspan="4" style="text-align: center; padding: 40px; color: #9ca3af;">
            暂无商品信息
          </td>
        </tr>
        <% } %>
        </tbody>
      </table>

      <!-- 金额汇总 -->
      <div class="amount-summary">
        <div class="summary-row">
          <span>商品总价：</span>
          <span>¥<%= String.format("%.2f", order.getTotalAmount() != null ? order.getTotalAmount().doubleValue() : 0) %></span>
        </div>
        <div class="summary-row">
          <span>运费：</span>
          <span>¥0.00</span>
        </div>
        <div class="summary-row">
          <span>优惠券：</span>
          <span>-¥0.00</span>
        </div>
        <div class="summary-row total-row">
          <span>实付金额：</span>
          <span>¥<%= String.format("%.2f", order.getPaymentAmount() != null ? order.getPaymentAmount().doubleValue() : 0) %></span>
        </div>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="action-buttons">
      <a href="${pageContext.request.contextPath}/order?action=list"
         class="btn btn-secondary">返回订单列表</a>

      <% if (order.getStatus() != null && order.getStatus() == 0) { %>
      <a href="${pageContext.request.contextPath}/order?action=pay&orderId=<%= order.getOrderId() %>"
         class="btn btn-primary">去支付</a>
      <a href="${pageContext.request.contextPath}/order?action=cancel&orderId=<%= order.getOrderId() %>"
         class="btn btn-danger">取消订单</a>
      <% } else if (order.getStatus() != null && order.getStatus() == 3) { %>
      <button class="btn btn-primary" onclick="buyAgain(<%= order.getOrderId() %>)">再次购买</button>
      <button class="btn btn-secondary" onclick="downloadInvoice(<%= order.getOrderId() %>)">下载发票</button>
      <% } %>
    </div>
  </div>
</div>

<script>
  // 购买按钮点击
  function buyAgain(orderId) {
    if (confirm('确定要再次购买此订单的所有商品吗？')) {
      // 这里应该调用再次购买的接口
      alert('功能开发中...');
    }
  }

  // 下载发票
  function downloadInvoice(orderId) {
    alert('发票下载功能开发中...');
  }
</script>
</body>
</html>

<%!
  // JSP声明方法 - 获取状态文本
  private String getStatusText(Integer status) {
    if (status == null) return "未知状态";
    switch (status) {
      case 0: return "待付款";
      case 1: return "已付款";
      case 2: return "已发货";
      case 3: return "已完成";
      case 4: return "已取消";
      default: return "未知状态";
    }
  }

  // JSP声明方法 - 获取步骤类
  private String getStepClass(int step, Integer currentStatus) {
    if (currentStatus == null) return "";

    if (step <= currentStatus) {
      return "step-completed";
    } else if (step == currentStatus + 1) {
      return "step-active";
    }
    return "";
  }
%>