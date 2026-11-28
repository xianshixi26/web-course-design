<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.shopping.model.Cart" %>
<%@ page import="com.shopping.model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.math.BigDecimal" %>
<%
  // 检查用户是否登录
  Integer userId = (Integer) session.getAttribute("userId");
  if (userId == null) {
    response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=checkout");
    return;
  }

  List<Cart> cartItems = (List<Cart>) request.getAttribute("cartItems");
  BigDecimal totalAmount = (BigDecimal) request.getAttribute("totalAmount");

  if (cartItems == null || cartItems.isEmpty()) {
    session.setAttribute("errorMsg", "购物车为空");
    response.sendRedirect(request.getContextPath() + "/cart");
    return;
  }

  if (totalAmount == null) {
    totalAmount = BigDecimal.ZERO;
  }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>结算订单 - 高木同学购物网</title>

  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/effects.css">

  <style>
    /* 结算页面样式 */
    .checkout-page {
      min-height: 100vh;
      background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
      padding: 20px;
    }

    .checkout-container {
      max-width: 1200px;
      margin: 0 auto;
      display: grid;
      grid-template-columns: 2fr 1fr;
      gap: 30px;
    }

    /* 结算步骤 */
    .checkout-steps {
      display: flex;
      background: white;
      border-radius: 15px;
      padding: 20px;
      margin-bottom: 30px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.05);
    }

    .step {
      flex: 1;
      text-align: center;
      padding: 10px;
      font-weight: 500;
      color: #9ca3af;
    }

    .step.active {
      color: #667eea;
      border-bottom: 3px solid #667eea;
    }

    /* 表单卡片 */
    .form-card {
      background: white;
      border-radius: 15px;
      padding: 30px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      margin-bottom: 20px;
    }

    .card-title {
      font-size: 1.3em;
      font-weight: 600;
      color: #374151;
      margin-bottom: 20px;
      padding-bottom: 10px;
      border-bottom: 2px solid #f3f4f6;
    }

    .form-group {
      margin-bottom: 20px;
    }

    .form-label {
      display: block;
      margin-bottom: 8px;
      color: #4b5563;
      font-weight: 500;
    }

    .form-input {
      width: 100%;
      padding: 12px 15px;
      border: 2px solid #e5e7eb;
      border-radius: 8px;
      font-size: 1em;
      transition: all 0.3s ease;
    }

    .form-input:focus {
      outline: none;
      border-color: #667eea;
      box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
    }

    /* 支付方式 */
    .payment-methods {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 15px;
    }

    .payment-option {
      border: 2px solid #e5e7eb;
      border-radius: 8px;
      padding: 15px;
      text-align: center;
      cursor: pointer;
      transition: all 0.3s ease;
    }

    .payment-option.selected {
      border-color: #667eea;
      background: #f0f4ff;
    }

    .payment-option:hover {
      border-color: #667eea;
    }

    .payment-icon {
      font-size: 2em;
      margin-bottom: 10px;
    }

    /* 商品清单 */
    .cart-summary {
      background: white;
      border-radius: 15px;
      padding: 25px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.05);
      position: sticky;
      top: 20px;
    }

    .product-item {
      display: flex;
      align-items: center;
      gap: 15px;
      padding: 15px 0;
      border-bottom: 1px solid #f3f4f6;
    }

    .product-item:last-child {
      border-bottom: none;
    }

    .product-img {
      width: 60px;
      height: 60px;
      border-radius: 8px;
      object-fit: cover;
      border: 1px solid #e5e7eb;
    }

    .product-info {
      flex: 1;
    }

    .product-name {
      font-weight: 500;
      margin-bottom: 5px;
    }

    .product-price {
      color: #667eea;
      font-weight: 600;
    }

    /* 金额汇总 */
    .price-summary {
      margin-top: 20px;
      padding-top: 20px;
      border-top: 2px solid #f3f4f6;
    }

    .price-row {
      display: flex;
      justify-content: space-between;
      margin-bottom: 10px;
      color: #6b7280;
    }

    .price-row.total {
      font-size: 1.3em;
      font-weight: 700;
      color: #374151;
      margin-top: 15px;
      padding-top: 15px;
      border-top: 2px solid #e5e7eb;
    }

    /* 提交按钮 */
    .submit-btn {
      width: 100%;
      padding: 16px;
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      color: white;
      border: none;
      border-radius: 10px;
      font-size: 1.1em;
      font-weight: 600;
      cursor: pointer;
      margin-top: 25px;
      transition: all 0.3s ease;
    }

    .submit-btn:hover {
      transform: translateY(-3px);
      box-shadow: 0 10px 20px rgba(102, 126, 234, 0.3);
    }

    .submit-btn:active {
      transform: translateY(-1px);
    }

    /* 响应式设计 */
    @media (max-width: 768px) {
      .checkout-container {
        grid-template-columns: 1fr;
      }

      .checkout-steps {
        flex-direction: column;
      }

      .payment-methods {
        grid-template-columns: 1fr;
      }

      .cart-summary {
        position: static;
      }
    }
  </style>
</head>
<body>
<div class="checkout-page">
  <div class="checkout-container">
    <!-- 左侧：表单区域 -->
    <div>
      <!-- 结算步骤 -->
      <div class="checkout-steps">
        <div class="step active">1. 确认订单</div>
        <div class="step">2. 支付</div>
        <div class="step">3. 完成</div>
      </div>

      <!-- 收货信息表单 -->
      <div class="form-card">
        <h3 class="card-title">收货信息</h3>
        <form id="checkoutForm" action="${pageContext.request.contextPath}/order" method="POST">
          <input type="hidden" name="action" value="create">

          <div class="form-group">
            <label class="form-label">收货人姓名</label>
            <input type="text"
                   name="receiverName"
                   class="form-input"
                   required
                   placeholder="请输入收货人姓名">
          </div>

          <div class="form-group">
            <label class="form-label">联系电话</label>
            <input type="tel"
                   name="receiverPhone"
                   class="form-input"
                   required
                   placeholder="请输入联系电话">
          </div>

          <div class="form-group">
            <label class="form-label">收货地址</label>
            <textarea name="receiverAddress"
                      class="form-input"
                      rows="3"
                      required
                      placeholder="请输入详细收货地址"></textarea>
          </div>

          <div class="form-group">
            <label class="form-label">备注信息</label>
            <textarea name="remark"
                      class="form-input"
                      rows="2"
                      placeholder="选填：订单备注信息"></textarea>
          </div>

          <h3 class="card-title" style="margin-top: 30px;">支付方式</h3>

          <div class="payment-methods">
            <div class="payment-option selected" data-value="1">
              <div class="payment-icon">💳</div>
              <div>支付宝</div>
            </div>
            <div class="payment-option" data-value="2">
              <div class="payment-icon">💰</div>
              <div>微信支付</div>
            </div>
            <div class="payment-option" data-value="3">
              <div class="payment-icon">💎</div>
              <div>银行卡</div>
            </div>
          </div>

          <input type="hidden" name="paymentMethod" id="paymentMethod" value="1">
        </form>
      </div>
    </div>

    <!-- 右侧：商品清单 -->
    <div class="cart-summary">
      <h3 class="card-title">商品清单</h3>

      <% for (Cart cart : cartItems) {
        Product product = cart.getProduct();
        if (product == null) continue;
      %>
      <div class="product-item">
        <img src="${pageContext.request.contextPath}/<%= product.getMainImage() != null ? product.getMainImage() : "images/products/default.jpg" %>"
             alt="<%= product.getProductName() %>"
             class="product-img">
        <div class="product-info">
          <div class="product-name">
            <%= product.getProductName() %>
          </div>
          <div class="product-price">
            ¥<%= String.format("%.2f", product.getPrice() != null ? product.getPrice().doubleValue() : 0) %> × <%= cart.getQuantity() %>
          </div>
        </div>
        <div style="font-weight: 600; color: #374151;">
          ¥<%= String.format("%.2f", cart.getSubtotal() != null ? cart.getSubtotal().doubleValue() : 0) %>
        </div>
      </div>
      <% } %>

      <div class="price-summary">
        <div class="price-row">
          <span>商品总价</span>
          <span>¥<%= String.format("%.2f", totalAmount.doubleValue()) %></span>
        </div>
        <div class="price-row">
          <span>运费</span>
          <span>¥0.00</span>
        </div>
        <div class="price-row">
          <span>优惠券</span>
          <span>-¥0.00</span>
        </div>
        <div class="price-row total">
          <span>实付金额</span>
          <span>¥<%= String.format("%.2f", totalAmount.doubleValue()) %></span>
        </div>
      </div>

      <button type="button" class="submit-btn" onclick="submitOrder()">
        提交订单 (¥<%= String.format("%.2f", totalAmount.doubleValue()) %>)
      </button>

      <p style="text-align: center; color: #9ca3af; font-size: 0.9em; margin-top: 15px;">
        点击提交订单即表示您同意我们的服务条款
      </p>
    </div>
  </div>
</div>

<script>
  // 支付方式选择
  document.querySelectorAll('.payment-option').forEach(option => {
    option.addEventListener('click', function() {
      document.querySelectorAll('.payment-option').forEach(o => {
        o.classList.remove('selected');
      });
      this.classList.add('selected');
      document.getElementById('paymentMethod').value = this.dataset.value;
    });
  });

  // 提交订单
  function submitOrder() {
    const form = document.getElementById('checkoutForm');
    const receiverName = form.receiverName.value.trim();
    const receiverPhone = form.receiverPhone.value.trim();
    const receiverAddress = form.receiverAddress.value.trim();

    // 简单验证
    if (!receiverName || !receiverPhone || !receiverAddress) {
      alert('请填写完整的收货信息');
      return;
    }

    // 手机号验证
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(receiverPhone)) {
      alert('请输入正确的手机号码');
      return;
    }

    // 显示加载动画
    const submitBtn = document.querySelector('.submit-btn');
    const originalText = submitBtn.textContent;
    submitBtn.textContent = '正在提交...';
    submitBtn.disabled = true;

    // 提交表单
    form.submit();
  }

  // 页面加载时显示动画
  document.addEventListener('DOMContentLoaded', function() {
    // 可以添加一些初始动画效果
    document.querySelectorAll('.product-item').forEach((item, index) => {
      item.style.opacity = '0';
      item.style.transform = 'translateX(-20px)';

      setTimeout(() => {
        item.style.transition = 'all 0.5s ease';
        item.style.opacity = '1';
        item.style.transform = 'translateX(0)';
      }, index * 100);
    });
  });
</script>
</body>
</html>