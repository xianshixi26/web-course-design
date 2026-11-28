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
    <title>登录 - 高木同学の购物小铺</title>
    <link rel="stylesheet" href="<%= contextPath %>/css/style.css">

    <style>
        :root {
            /* 假设在 style.css 中定义了这些变量，这里也确保它们被识别 */
            --takagi-primary: #ff578f; /* 粉色系主色 */
            --takagi-accent: #ff9ec6; /* 强调色 */
            --takagi-border: #ffd1e0; /* 边框色 */
            --takagi-text: #4c4c4c; /* 文本色 */
        }

        .login-container {
            max-width: 400px;
            margin: 50px auto;
            padding: 40px;
            background: white;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(255, 158, 198, 0.2);
            border: 3px solid var(--takagi-border);
            position: relative;
            z-index: 10;
        }

        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .login-header h1 {
            color: var(--takagi-primary);
            margin-bottom: 10px;
            font-size: 28px;
        }

        .login-header p {
            color: var(--takagi-text);
            opacity: 0.8;
        }

        .login-form .form-group {
            margin-bottom: 20px;
        }

        .login-form label {
            display: block;
            margin-bottom: 8px;
            color: var(--takagi-text);
            font-weight: bold;
        }

        .login-form input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid var(--takagi-border);
            border-radius: 10px;
            font-size: 16px;
            transition: all 0.3s ease;
            box-sizing: border-box;
        }

        .login-form input:focus {
            outline: none;
            border-color: var(--takagi-primary);
            box-shadow: 0 0 0 3px rgba(255, 158, 198, 0.2);
        }

        .login-btn {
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

        .login-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(255, 158, 198, 0.4);
        }

        .login-footer {
            text-align: center;
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #eee;
        }

        .login-footer a {
            color: var(--takagi-primary);
            text-decoration: none;
            font-weight: bold;
        }

        .login-footer a:hover {
            text-decoration: underline;
        }

        .message {
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
            font-weight: bold;
        }

        .success-message {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .error-message {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }

        /* 登录动画 */
        @keyframes loginFloat {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
        }

        .login-decoration {
            position: absolute;
            z-index: 1;
            font-size: 24px;
            animation: loginFloat 3s infinite ease-in-out;
        }

        .decoration-1 {
            top: 20%;
            left: 10%;
            color: #ff9ec6;
        }

        .decoration-2 {
            top: 40%;
            right: 15%;
            color: #b8e6e1;
            animation-delay: 0.5s;
        }

        .decoration-3 {
            bottom: 30%;
            left: 15%;
            color: #ffd166;
            animation-delay: 1s;
        }
    </style>

    <audio id="loginSound" preload="auto">
        <source src="<%= contextPath %>/sounds/login.mp3" type="audio/mpeg">
    </audio>

    <script>
        // 登录成功音效
        document.addEventListener('DOMContentLoaded', function() {
            const loginSound = document.getElementById('loginSound');

            // 改进: 使用 JSTL/EL 表达式判断是否播放音效的标记
            if ('${sessionScope.playLoginSound}' === 'true') {
                loginSound.volume = 0.3;
                loginSound.play().catch(e => console.log('音效播放失败:', e));

                // 注意：JSTL 标签 c:remove 位于 HTML/JSP 部分，会先于 JS 执行。
                // 如果需要确保在 JS 播放后移除，则移除逻辑应该放在 JS 中。
                // 但考虑到这里是同步加载，直接在 JSP 中使用 c:remove 更简洁，
                // 且 JS 中的 if 判断已经是 EL 表达式的结果。
            }

            // 登录表单动画
            const form = document.querySelector('.login-form');
            if (form) {
                form.style.opacity = '0';
                form.style.transform = 'translateY(20px)';

                setTimeout(() => {
                    form.style.transition = 'all 0.6s ease';
                    form.style.opacity = '1';
                    form.style.transform = 'translateY(0)';
                }, 300);
            }
        });

        // 表单验证
        function validateLoginForm() {
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value.trim();

            if (!username) {
                alert('请输入用户名');
                return false;
            }

            if (!password) {
                alert('请输入密码');
                return false;
            }

            return true;
        }
    </script>
</head>
<body>
<div class="login-decoration decoration-1">🌸</div>
<div class="login-decoration decoration-2">✨</div>
<div class="login-decoration decoration-3">🎀</div>

<div class="login-container">
    <div class="login-header">
        <h1>欢迎回来！</h1>
        <p>登录高木同学の购物小铺，发现更多精彩商品~</p>
    </div>

    <c:if test="${not empty sessionScope.successMsg}">
        <div class="message success-message">
                <%-- ** 改进 2: 提示信息正常显示（JSTL 已引入） ** --%>
                ${sessionScope.successMsg}
        </div>
        <%-- ** 改进 3: 使用 JSTL 标签清除 session 属性，替代脚本 ** --%>
        <c:remove var="successMsg" scope="session"/>
    </c:if>

    <c:if test="${not empty sessionScope.errorMsg}">
        <div class="message error-message">
                <%-- ** 改进 2: 提示信息正常显示（JSTL 已引入） ** --%>
                ${sessionScope.errorMsg}
        </div>
        <%-- ** 改进 3: 使用 JSTL 标签清除 session 属性，替代脚本 ** --%>
        <c:remove var="errorMsg" scope="session"/>
    </c:if>

    <%-- 移除用于控制音效播放的 session 属性 --%>
    <c:if test="${sessionScope.playLoginSound == 'true'}">
        <c:remove var="playLoginSound" scope="session"/>
    </c:if>

    <form class="login-form" action="<%= contextPath %>/user" method="post" onsubmit="return validateLoginForm()">
        <input type="hidden" name="action" value="login">

        <div class="form-group">
            <label for="username">👤 用户名</label>
            <input type="text" id="username" name="username"
                   placeholder="请输入用户名" required>
        </div>

        <div class="form-group">
            <label for="password">🔒 密码</label>
            <input type="password" id="password" name="password"
                   placeholder="请输入密码" required>
        </div>

        <button type="submit" class="login-btn">登录</button>
    </form>

    <div class="login-footer">
        <p>还没有账号？ <a href="<%= contextPath %>/register.jsp">立即注册</a></p>
        <p><a href="<%= contextPath %>/index.jsp">← 返回首页</a></p>
    </div>
</div>

<script src="<%= contextPath %>/js/common.js"></script>
</body>
</html>