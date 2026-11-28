<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
  String contextPath = request.getContextPath();
  // 模拟订单总金额，实际项目中应从 request 或 session 获取
  String totalAmount = request.getParameter("total") != null ? request.getParameter("total") : "3337.00";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>收银台 - 高木同学购物网</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

  <style>
    /* ================= 复用首页核心变量 ================= */
    :root {
      --takagi-pink: #ff6b8b;
      --takagi-pink-hover: #ff4770;
      --takagi-blue: #007bff;
      --takagi-bg: #f8f9fa;
      --takagi-shadow: 0 10px 20px rgba(0,0,0,0.1);
    }

    body {
      margin: 0;
      padding: 0;
      font-family: 'Arial', 'Microsoft YaHei', sans-serif;
      background: linear-gradient(135deg, #fff0f5 0%, #e6f7ff 100%);
      min-height: 100vh;
      color: #333;
    }

    /* 动态背景 (与首页保持一致) */
    .takagi-background {
      position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: -1; pointer-events: none;
    }
    .takagi-bg-img {
      position: absolute; width: 300px; height: 100%; opacity: 0.15;
      background-repeat: no-repeat; background-size: contain;
    }

    /* ================= 布局容器 ================= */
    .payment-container {
      max-width: 1100px;
      margin: 0 auto;
      padding: 40px 20px;
      display: grid;
      grid-template-columns: 1fr 380px;
      gap: 30px;
    }

    /* ================= 卡片通用样式 ================= */
    .card {
      background: white;
      border-radius: 15px;
      padding: 25px;
      box-shadow: var(--takagi-shadow);
      margin-bottom: 25px;
      position: relative;
      overflow: hidden;
    }

    .card-header {
      font-size: 1.2em;
      font-weight: bold;
      color: #333;
      margin-bottom: 20px;
      padding-bottom: 10px;
      border-bottom: 2px solid #f0f0f0;
      display: flex;
      align-items: center;
      gap: 10px;
    }
    .card-header i { color: var(--takagi-pink); }

    /* ================= 左侧：地址与支付方式 ================= */
    /* 地址信息 */
    .address-item {
      display: flex;
      align-items: flex-start;
      gap: 15px;
      padding: 15px;
      border: 2px solid var(--takagi-pink);
      background: #fff0f5;
      border-radius: 10px;
      cursor: pointer;
    }
    .address-tag {
      background: var(--takagi-pink); color: white; padding: 2px 8px; border-radius: 4px; font-size: 0.8em;
    }

    /* 支付方式选择 */
    .payment-methods {
      display: grid;
      grid-template-columns: repeat(3, 1fr);
      gap: 15px;
      margin-bottom: 20px;
    }

    .pay-method-btn {
      border: 2px solid #eee;
      border-radius: 10px;
      padding: 15px;
      text-align: center;
      cursor: pointer;
      transition: all 0.3s;
      position: relative;
    }

    .pay-method-btn:hover { border-color: var(--takagi-pink); background: #fffdfd; }

    .pay-method-btn.active {
      border-color: var(--takagi-pink);
      background: #fff0f5;
      color: var(--takagi-pink);
    }

    .pay-method-btn.active::after {
      content: '\f00c'; /* FontAwesome check icon */
      font-family: "Font Awesome 6 Free";
      font-weight: 900;
      position: absolute;
      top: -10px; right: -10px;
      background: var(--takagi-pink);
      color: white;
      width: 24px; height: 24px;
      border-radius: 50%;
      display: flex; align-items: center; justify-content: center;
      font-size: 12px;
    }

    .pay-icon { font-size: 24px; margin-bottom: 5px; display: block; }

    /* 扫码区域 */
    .qr-section {
      text-align: center;
      background: #f9f9f9;
      padding: 20px;
      border-radius: 10px;
      border: 1px dashed #ccc;
    }
    .qr-placeholder {
      width: 180px; height: 180px;
      background: white;
      margin: 0 auto 15px;
      display: flex; align-items: center; justify-content: center;
      border: 1px solid #eee;
    }
    .qr-tip { font-size: 0.9em; color: #666; }

    /* ================= 右侧：订单摘要 ================= */
    .summary-row {
      display: flex; justify-content: space-between; margin-bottom: 15px; font-size: 0.95em; color: #666;
    }
    .total-row {
      display: flex; justify-content: space-between; margin-top: 20px; padding-top: 20px; border-top: 2px dashed #eee;
      font-size: 1.2em; font-weight: bold; color: #333;
    }
    .total-price { color: #f5222d; font-size: 1.5em; }

    .pay-now-btn {
      width: 100%;
      background: linear-gradient(135deg, var(--takagi-pink) 0%, #ff8fa3 100%);
      color: white;
      border: none;
      padding: 18px;
      border-radius: 30px;
      font-size: 1.2em;
      font-weight: bold;
      cursor: pointer;
      transition: all 0.3s;
      margin-top: 20px;
      box-shadow: 0 10px 20px rgba(255, 107, 139, 0.4);
      display: flex; align-items: center; justify-content: center; gap: 10px;
    }

    .pay-now-btn:hover {
      transform: translateY(-3px);
      box-shadow: 0 15px 25px rgba(255, 107, 139, 0.5);
    }

    .pay-now-btn:disabled {
      background: #ccc; cursor: not-allowed; transform: none; box-shadow: none;
    }

    /* ================= 支付成功模态框 ================= */
    .modal-overlay {
      position: fixed; top: 0; left: 0; width: 100%; height: 100%;
      background: rgba(0,0,0,0.6);
      backdrop-filter: blur(5px);
      display: none;
      justify-content: center;
      align-items: center;
      z-index: 9999;
      opacity: 0;
      transition: opacity 0.3s;
    }

    .success-modal {
      background: white;
      width: 400px;
      border-radius: 20px;
      padding: 40px 30px;
      text-align: center;
      transform: scale(0.8);
      transition: transform 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
      position: relative;
      box-shadow: 0 20px 50px rgba(0,0,0,0.3);
      border-top: 10px solid var(--takagi-pink);
    }

    .takagi-avatar {
      width: 120px; height: 120px;
      border-radius: 50%;
      object-fit: cover;
      margin: -80px auto 20px;
      border: 5px solid white;
      box-shadow: 0 5px 15px rgba(0,0,0,0.1);
      background: white;
    }

    .success-icon {
      font-size: 50px; color: #52c41a; margin-bottom: 15px; display: block;
    }

    .success-title { font-size: 1.5em; font-weight: bold; margin-bottom: 10px; color: #333; }
    .success-desc { color: #666; margin-bottom: 30px; line-height: 1.6; }

    .back-home-btn {
      display: inline-block;
      padding: 12px 30px;
      background: var(--takagi-blue);
      color: white;
      border-radius: 25px;
      text-decoration: none;
      font-weight: bold;
      transition: 0.3s;
    }
    .back-home-btn:hover { background: #0056b3; transform: translateY(-2px); }

    /* 响应式 */
    @media (max-width: 768px) {
      .payment-container { grid-template-columns: 1fr; }
    }
  </style>
</head>
<body>

<jsp:include page="/jsp/common/header.jsp">
  <jsp:param name="page" value="cart"/>
</jsp:include>

<div class="takagi-background">
  <div class="takagi-bg-img" style="left: 0; background-image: url('<%= contextPath %>/images/takagi2.webp'); opacity: 0.1;"></div>
  <div class="takagi-bg-img" style="right: 0; background-image: url('<%= contextPath %>/images/jing_index.webp'); opacity: 0.1; background-position: right;"></div>
</div>

<div class="payment-container">

  <div class="main-section">
    <div class="card">
      <div class="card-header">
        <i class="fas fa-map-marker-alt"></i> 收货地址
      </div>
      <div class="address-item">
        <div style="flex: 1;">
          <div style="margin-bottom: 5px;">
            <span style="font-weight: bold; font-size: 1.1em;">西片 (Nishikata)</span>
            <span style="color: #666; margin-left: 10px;">138****8888</span>
            <span class="address-tag">默认</span>
          </div>
          <div style="color: #555; font-size: 0.95em;">
            日本香川县小豆岛土庄町某某中学 2年2班
          </div>
        </div>
        <div style="color: var(--takagi-pink); font-weight: bold;">修改</div>
      </div>
    </div>

    <div class="card">
      <div class="card-header">
        <i class="fas fa-wallet"></i> 选择支付方式
      </div>

      <div class="payment-methods">
        <div class="pay-method-btn active" onclick="selectPayment(this, 'alipay')">
          <i class="fab fa-alipay pay-icon" style="color: #1678ff;"></i>
          <div>支付宝</div>
        </div>
        <div class="pay-method-btn" onclick="selectPayment(this, 'wechat')">
          <i class="fab fa-weixin pay-icon" style="color: #09bb07;"></i>
          <div>微信支付</div>
        </div>
        <div class="pay-method-btn" onclick="selectPayment(this, 'takagi')">
          <i class="fas fa-heart pay-icon" style="color: var(--takagi-pink);"></i>
          <div>高木积分</div>
          <div style="font-size: 0.8em; color: #999;">(余额不足)</div>
        </div>
      </div>

      <div class="qr-section" id="qr-container">
        <div class="qr-placeholder">
          <img src="images/erweima1.jpg" alt="支付二维码">
        </div>
        <div class="qr-tip" id="qr-text">
          <i class="fas fa-scan"></i> 请使用 <strong>支付宝</strong> 扫一扫<br>
          <span style="color: var(--takagi-pink); font-size: 0.85em;">"快点扫码哦，不然我要涨价了~" —— 高木</span>
        </div>
      </div>
    </div>
  </div>

  <div class="sidebar">
    <div class="card">
      <div class="card-header">
        <i class="fas fa-receipt"></i> 订单详情
      </div>

      <div class="summary-row">
        <span>商品总额</span>
        <span>¥ <%= totalAmount %></span>
      </div>
      <div class="summary-row">
        <span>运费</span>
        <span style="color: var(--takagi-pink);">免运费</span>
      </div>
      <div class="summary-row">
        <span>活动优惠</span>
        <span style="color: var(--takagi-pink);">-¥ 0.00</span>
      </div>

      <div class="total-row">
        <span>应付金额</span>
        <span class="total-price">¥ <span id="final-price"><%= totalAmount %></span></span>
      </div>

      <button class="pay-now-btn" id="payBtn" onclick="processPayment()">
        <span>立即支付</span>
        <i class="fas fa-arrow-right"></i>
      </button>

      <p style="text-align: center; font-size: 0.8em; color: #999; margin-top: 15px;">
        <i class="fas fa-shield-alt"></i> 安全加密传输，请放心捉弄...啊不对，放心支付
      </p>
    </div>
  </div>
</div>

<div class="modal-overlay" id="successModal">
  <div class="success-modal">
    <img src="<%= contextPath %>/images/takagi1.jpg"
         onerror="this.src='https://placehold.co/120x120/ff6b8b/white?text=Takagi';"
         class="takagi-avatar" alt="Takagi Happy">

    <i class="fas fa-check-circle success-icon"></i>
    <h2 class="success-title">支付成功！</h2>
    <p class="success-desc">
      "嘿嘿，收到你的心意了哦，西片君~<br>
      商品会尽快送到你手上的！"
    </p>

    <a href="<%= contextPath %>/index.jsp" class="back-home-btn">
      返回首页 (<span id="countdown">5</span>s)
    </a>
  </div>
</div>

<script>
  // 切换支付方式
  function selectPayment(element, type) {
    // 移除所有 active 类
    document.querySelectorAll('.pay-method-btn').forEach(btn => btn.classList.remove('active'));
    // 添加当前 active
    element.classList.add('active');

    // 更新提示文案
    const qrText = document.getElementById('qr-text');
    if (type === 'alipay') {
      qrText.innerHTML = '<i class="fas fa-scan"></i> 请使用 <strong>支付宝</strong> 扫一扫<br><span style="color: var(--takagi-pink); font-size: 0.85em;">"快点扫码哦，不然我要涨价了~"</span>';
    } else if (type === 'wechat') {
      qrText.innerHTML = '<i class="fas fa-scan"></i> 请使用 <strong>微信</strong> 扫一扫<br><span style="color: var(--takagi-pink); font-size: 0.85em;">"你会用这个付钱给我的，对吧？"</span>';
    } else if (type === 'takagi') {
      qrText.innerHTML = '<i class="fas fa-heart-broken"></i> 哎呀，你的 <strong>高木积分</strong> 不够哦<br><span style="color: var(--takagi-pink); font-size: 0.85em;">"看来平时被捉弄得还不够多呢~"</span>';
    }
  }

  // 处理支付逻辑
  function processPayment() {
    const btn = document.getElementById('payBtn');
    const modal = document.getElementById('successModal');
    const overlay = document.querySelector('.modal-overlay');

    // 1. 改变按钮状态
    btn.disabled = true;
    btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 支付处理中...';

    // 2. 模拟网络请求延迟 (1.5秒)
    setTimeout(() => {
      // 显示模态框
      overlay.style.display = 'flex';
      // 强制重绘以触发 transition
      setTimeout(() => {
        overlay.style.opacity = '1';
        document.querySelector('.success-modal').style.transform = 'scale(1)';
      }, 10);

      // 3. 倒计时跳转
      let count = 5;
      const countdownSpan = document.getElementById('countdown');
      const timer = setInterval(() => {
        count--;
        countdownSpan.textContent = count;
        if (count <= 0) {
          clearInterval(timer);
          window.location.href = '<%= contextPath %>/index.jsp';
        }
      }, 1000);

    }, 1500);
  }
</script>

</body>
</html>