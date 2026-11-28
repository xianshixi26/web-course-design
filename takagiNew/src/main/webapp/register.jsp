<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%-- ** 改进 1: 引入 JSTL 标签库，用于解析 <c:if> 和 EL 表达式 ${...} ** --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>注册 - 高木同学の购物小铺</title>
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">

    <style>
        /* 为了样式正常显示，建议在:root中定义或确保已在style.css中定义 */
        :root {
            --takagi-primary: #ff578f;
            --takagi-accent: #ff9ec6;
            --takagi-border: #ffd1e0;
            --takagi-text: #4c4c4c;
        }

        .register-container {
            max-width: 450px;
            margin: 40px auto;
            padding: 40px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(255, 158, 198, 0.2);
            border: 3px solid var(--takagi-border);
            position: relative;
            z-index: 10;
        }

        .register-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .register-header h1 {
            color: var(--takagi-primary);
            margin-bottom: 10px;
            font-size: 28px;
        }

        .register-header p {
            color: var(--takagi-text);
            opacity: 0.8;
        }

        .register-form .form-group {
            margin-bottom: 20px;
        }

        .register-form label {
            display: block;
            margin-bottom: 8px;
            color: var(--takagi-text);
            font-weight: bold;
        }

        .register-form input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid var(--takagi-border);
            border-radius: 10px;
            font-size: 16px;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .register-form input:focus {
            outline: none;
            border-color: var(--takagi-primary);
            box-shadow: 0 0 0 3px rgba(255, 158, 198, 0.2);
        }

        .register-btn {
            width: 100%;
            padding: 14px;
            background: linear-gradient(135deg, var(--takagi-primary), var(--takagi-accent));
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 18px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 10px;
        }

        .register-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(255, 158, 198, 0.4);
        }

        .register-footer {
            text-align: center;
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #eee;
        }

        .register-footer a {
            color: var(--takagi-primary);
            text-decoration: none;
            font-weight: bold;
        }

        .register-footer a:hover {
            text-decoration: underline;
        }

        .password-strength {
            height: 5px;
            background: #eee;
            border-radius: 5px;
            margin-top: 5px;
            overflow: hidden;
        }

        .strength-meter {
            height: 100%;
            width: 0%;
            transition: all 0.3s ease;
        }

        .strength-weak {
            background: #ff6b6b;
        }

        .strength-medium {
            background: #ffd166;
        }

        .strength-strong {
            background: #06d6a0;
        }

        .form-row {
            display: flex;
            gap: 15px;
        }

        .form-row .form-group {
            flex: 1;
        }

        /* 注册动画 */
        @keyframes registerFloat {
            0%, 100% { transform: translateY(0px) rotate(0deg); }
            25% { transform: translateY(-10px) rotate(5deg); }
            75% { transform: translateY(-5px) rotate(-5deg); }
        }

        .register-decoration {
            position: absolute;
            z-index: 1;
            font-size: 32px;
            animation: registerFloat 4s infinite ease-in-out;
        }

        .decoration-1 {
            top: 15%;
            left: 8%;
            color: #ff9ec6;
        }

        .decoration-2 {
            top: 35%;
            right: 10%;
            color: #b8e6e1;
            animation-delay: 0.5s;
        }

        .decoration-3 {
            bottom: 25%;
            left: 12%;
            color: #ffd166;
            animation-delay: 1s;
        }

        .decoration-4 {
            bottom: 15%;
            right: 8%;
            color: #ff9ec6;
            animation-delay: 1.5s;
        }

        .message {
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
            font-weight: bold;
        }

        .error-message {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
    </style>

    <audio id="registerSound" preload="auto">
        <source src="<%= contextPath %>/sounds/register.mp3" type="audio/mpeg">
    </audio>

    <script>
        // 注册成功音效
        document.addEventListener('DOMContentLoaded', function() {
            const registerSound = document.getElementById('registerSound');

            // 改进 2: 使用 EL 表达式判断是否播放音效的标记
            if ('${sessionScope.playRegisterSound}' === 'true') {
                registerSound.volume = 0.3;
                registerSound.play().catch(e => console.log('音效播放失败:', e));
                // 移除 session 属性的操作将在页面底部由 JSTL c:remove 完成
            }

            // 注册表单动画
            const form = document.querySelector('.register-form');
            if (form) {
                form.style.opacity = '0';
                form.style.transform = 'translateY(20px)';

                setTimeout(() => {
                    form.style.transition = 'all 0.6s ease';
                    form.style.opacity = '1';
                    form.style.transform = 'translateY(0)';
                }, 300);
            }

            // 密码强度检测
            const passwordInput = document.getElementById('password');
            const strengthMeter = document.getElementById('strengthMeter');

            if (passwordInput && strengthMeter) {
                passwordInput.addEventListener('input', function() {
                    const password = this.value;
                    let strength = 0;

                    // 长度检测
                    if (password.length >= 8) strength += 1;
                    if (password.length >= 12) strength += 1;

                    // 复杂度检测
                    if (/[A-Z]/.test(password)) strength += 1;
                    if (/[0-9]/.test(password)) strength += 1;
                    if (/[^A-Za-z0-9]/.test(password)) strength += 1;

                    // 更新强度条
                    let width = 0;
                    let className = '';

                    if (strength <= 2) {
                        width = 30;
                        className = 'strength-weak';
                    } else if (strength <= 4) {
                        width = 60;
                        className = 'strength-medium';
                    } else {
                        width = 100;
                        className = 'strength-strong';
                    }

                    strengthMeter.style.width = width + '%';
                    strengthMeter.className = 'strength-meter ' + className;
                });
            }
        });

        // 表单验证
        function validateRegisterForm() {
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value.trim();
            const confirmPassword = document.getElementById('confirmPassword').value.trim();
            const email = document.getElementById('email').value.trim();

            // 用户名验证
            if (!username) {
                alert('请输入用户名');
                return false;
            }

            if (username.length < 3 || username.length > 20) {
                alert('用户名长度应为3-20个字符');
                return false;
            }

            // 密码验证
            if (!password) {
                alert('请输入密码');
                return false;
            }

            if (password.length < 6) {
                alert('密码长度至少6位');
                return false;
            }

            // 确认密码验证
            if (password !== confirmPassword) {
                alert('两次输入的密码不一致');
                return false;
            }

            // 邮箱验证
            if (!email) {
                alert('请输入邮箱地址');
                return false;
            }

            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailRegex.test(email)) {
                alert('请输入有效的邮箱地址');
                return false;
            }

            return true;
        }

        // 实时用户名检查（AJAX）
        function checkUsernameAvailability() {
            const username = document.getElementById('username').value.trim();

            // 最小长度限制，防止频繁请求
            if (username.length < 3) {
                document.getElementById('usernameFeedback').textContent = '';
                return;
            }

            // 发起异步请求
            fetch('<%= contextPath %>/user?action=checkUsername&username=' + encodeURIComponent(username))
                .then(response => response.json())
                .then(data => {
                    const usernameFeedback = document.getElementById('usernameFeedback');
                    if (data.available) {
                        usernameFeedback.textContent = '✓ 用户名可用';
                        usernameFeedback.style.color = '#06d6a0';
                    } else {
                        usernameFeedback.textContent = '✗ 用户名已存在';
                        usernameFeedback.style.color = '#ef476f';
                    }
                })
                .catch(error => console.error('检查用户名失败:', error)); // 使用 console.error 打印错误
        }
    </script>
</head>
<body>
<div class="register-decoration decoration-1">🌸</div>
<div class="register-decoration decoration-2">✨</div>
<div class="register-decoration decoration-3">🎀</div>
<div class="register-decoration decoration-4">🎉</div>

<div class="register-container">
    <div class="register-header">
        <h1>加入我们吧！</h1>
        <p>注册账号，开启愉快的购物之旅~</p>
    </div>

    <c:if test="${not empty sessionScope.errorMsg}">
        <div class="message error-message">
                ${sessionScope.errorMsg}
        </div>
        <%-- 改进 4: 使用 JSTL 标签清除 session 属性，替代脚本 --%>
        <c:remove var="errorMsg" scope="session"/>
    </c:if>

    <%-- 移除用于控制音效播放的 session 属性 --%>
    <c:if test="${sessionScope.playRegisterSound == 'true'}">
        <c:remove var="playRegisterSound" scope="session"/>
    </c:if>

    <form class="register-form" action="<%= contextPath %>/user" method="post" onsubmit="return validateRegisterForm()">
        <input type="hidden" name="action" value="register">

        <div class="form-group">
            <label for="username">👤 用户名</label>
            <input type="text" id="username" name="username"
                   placeholder="3-20个字符，字母、数字或下划线"
                   required oninput="checkUsernameAvailability()">
            <small id="usernameFeedback" style="display: block; margin-top: 5px;"></small>
        </div>

        <div class="form-row">
            <div class="form-group">
                <label for="password">🔒 密码</label>
                <input type="password" id="password" name="password"
                       placeholder="至少6位字符" required>
                <div class="password-strength">
                    <div id="strengthMeter" class="strength-meter"></div>
                </div>
            </div>

            <div class="form-group">
                <label for="confirmPassword">🔒 确认密码</label>
                <input type="password" id="confirmPassword" name="confirmPassword"
                       placeholder="再次输入密码" required>
            </div>
        </div>

        <div class="form-group">
            <label for="email">📧 邮箱地址</label>
            <input type="email" id="email" name="email"
                   placeholder="用于登录和接收订单信息" required>
        </div>

        <div class="form-group">
            <label for="phone">📱 手机号码（可选）</label>
            <input type="tel" id="phone" name="phone"
                   placeholder="用于接收物流信息">
        </div>

        <button type="submit" class="register-btn">立即注册</button>
    </form>

    <div class="register-footer">
        <p>已有账号？ <a href="<%= contextPath %>/login.jsp">立即登录</a></p>
        <p><a href="<%= contextPath %>/index.jsp">← 返回首页</a></p>
    </div>
</div>

<script src="<%= contextPath %>/js/common.js"></script>
</body>
</html>