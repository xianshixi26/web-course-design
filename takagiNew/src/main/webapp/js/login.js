/**
 * 高木购物网 - 登录模块
 * 处理用户登录相关逻辑
 */

// 使用立即执行函数包装，避免全局变量污染
(function() {
    'use strict';

    // =============== 配置 ===============
    const CONFIG = {
        loginEndpoint: '/user',
        timeout: 10000,
        maxAttempts: 3,
        rememberMeDays: 30
    };

    // =============== 状态 ===============
    let state = {
        isSubmitting: false,
        loginAttempts: 0,
        currentRequest: null
    };

    // =============== 工具函数 ===============
    const utils = {
        // Cookie操作
        setCookie(name, value, days) {
            const date = new Date();
            date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
            const expires = `expires=${date.toUTCString()}`;
            document.cookie = `${name}=${value};${expires};path=/`;
        },

        getCookie(name) {
            const nameEQ = `${name}=`;
            const cookies = document.cookie.split(';');

            for (let i = 0; i < cookies.length; i++) {
                let cookie = cookies[i];
                while (cookie.charAt(0) === ' ') {
                    cookie = cookie.substring(1);
                }
                if (cookie.indexOf(nameEQ) === 0) {
                    return cookie.substring(nameEQ.length);
                }
            }

            return null;
        },

        deleteCookie(name) {
            document.cookie = `${name}=;expires=Thu, 01 Jan 1970 00:00:00 GMT;path=/`;
        },

        // 消息显示
        showMessage(message, type) {
            // 使用公共JS的通知系统，如果可用
            if (window.EffectManager && window.EffectManager.showNotification) {
                window.EffectManager.showNotification(message, type === 'success' ? 'success' : 'error');
                return;
            }

            // 否则使用自己的消息系统
            const alertContainer = document.getElementById('alertContainer') ||
                document.querySelector('.login-header')?.parentNode;

            if (!alertContainer) return;

            // 移除现有消息
            const existingAlerts = document.querySelectorAll('.alert-message');
            existingAlerts.forEach(alert => {
                alert.style.animation = 'slideDown 0.3s ease-out reverse';
                setTimeout(() => {
                    if (alert.parentNode) alert.parentNode.removeChild(alert);
                }, 300);
            });

            // 创建新消息
            const alertDiv = document.createElement('div');
            alertDiv.className = `alert-message alert-${type}`;

            const icons = {
                success: 'check-circle',
                error: 'exclamation-circle',
                warning: 'exclamation-triangle',
                info: 'info-circle'
            };

            alertDiv.innerHTML = `<i class="fas fa-${icons[type] || 'info-circle'}"></i><span>${message}</span>`;

            alertContainer.appendChild(alertDiv);

            // 自动消失
            if (type !== 'error') {
                setTimeout(() => {
                    alertDiv.style.animation = 'slideDown 0.3s ease-out reverse';
                    setTimeout(() => {
                        if (alertDiv.parentNode) alertDiv.parentNode.removeChild(alertDiv);
                    }, 300);
                }, 4000);
            }
        },

        // 音效
        playSuccessSound() {
            try {
                // 尝试使用公共音效
                if (window.SoundManager && window.SoundManager.play) {
                    window.SoundManager.play('success');
                    return;
                }

                // 自己的音效
                const audioContext = new (window.AudioContext || window.webkitAudioContext)();
                const oscillator = audioContext.createOscillator();
                const gainNode = audioContext.createGain();

                oscillator.connect(gainNode);
                gainNode.connect(audioContext.destination);

                oscillator.frequency.setValueAtTime(523.25, audioContext.currentTime);
                oscillator.frequency.setValueAtTime(659.25, audioContext.currentTime + 0.1);
                oscillator.frequency.setValueAtTime(783.99, audioContext.currentTime + 0.2);
                oscillator.frequency.setValueAtTime(1046.50, audioContext.currentTime + 0.3);

                gainNode.gain.setValueAtTime(0.05, audioContext.currentTime);
                gainNode.gain.exponentialRampToValueAtTime(0.01, audioContext.currentTime + 0.4);

                oscillator.start();
                oscillator.stop(audioContext.currentTime + 0.4);
            } catch (e) {
                console.log('音效播放失败:', e);
            }
        }
    };

    // =============== 登录管理器 ===============
    const LoginManager = {
        // =============== 初始化 ===============
        init() {
            console.log('登录模块初始化...');

            // 绑定事件
            this.bindEvents();

            // 检查记住的用户名
            this.checkRememberedUser();

            // 检查URL参数
            this.checkUrlParams();

            // 初始化失败计数
            this.loadLoginAttempts();

            console.log('登录模块初始化完成');
        },

        // =============== 事件绑定 ===============
        bindEvents() {
            const form = document.getElementById('loginForm');
            const usernameInput = document.getElementById('username');
            const passwordInput = document.getElementById('password');

            if (!form) {
                console.error('登录表单未找到');
                return;
            }

            // 表单提交事件 - 使用正确的this绑定
            form.addEventListener('submit', (event) => {
                event.preventDefault();
                this.handleSubmit();
            });

            // 输入框验证
            if (usernameInput) {
                usernameInput.addEventListener('input', () =>
                    this.validateField(usernameInput, 'username'));
            }

            if (passwordInput) {
                passwordInput.addEventListener('input', () =>
                    this.validateField(passwordInput, 'password'));
            }

            // 回车键提交
            document.addEventListener('keypress', (event) => {
                if (event.key === 'Enter' && document.activeElement.id === 'password') {
                    event.preventDefault();
                    form.dispatchEvent(new Event('submit'));
                }
            });

            // 快速登录按钮
            const quickLoginButtons = document.querySelectorAll('.quick-login-btn');
            quickLoginButtons.forEach(button => {
                button.addEventListener('click', () => {
                    const type = button.getAttribute('data-type') ||
                        (button.onclick?.toString().match(/'([^']+)'/)?.[1]);
                    if (type) this.quickLogin(type);
                });
            });

            // 移除原有的onclick属性，防止重复绑定
            quickLoginButtons.forEach(button => {
                button.removeAttribute('onclick');
            });
        },

        // =============== 表单提交处理 ===============
        async handleSubmit() {
            // 防止重复提交
            if (state.isSubmitting) {
                utils.showMessage('正在处理中，请稍候...', 'warning');
                return;
            }

            // 验证表单
            if (!this.validateForm()) {
                return;
            }

            // 设置提交状态
            state.isSubmitting = true;
            state.loginAttempts++;
            this.saveLoginAttempts();

            // 显示加载动画
            this.showLoading(true);

            // 准备表单数据
            const formData = this.prepareFormData();

            try {
                // 发送登录请求
                const response = await this.sendLoginRequest(formData);

                // 处理响应
                await this.handleResponse(response);

            } catch (error) {
                this.handleRequestError(error);
            } finally {
                this.cleanup();
            }
        },

        // =============== 表单验证 ===============
        validateForm() {
            const usernameInput = document.getElementById('username');
            const passwordInput = document.getElementById('password');

            if (!usernameInput || !passwordInput) {
                utils.showMessage('表单元素未找到', 'error');
                return false;
            }

            const username = usernameInput.value.trim();
            const password = passwordInput.value.trim();
            let isValid = true;

            // 清除之前的错误样式
            this.clearValidationErrors();

            // 验证用户名
            if (!username) {
                this.showFieldError('username', '请输入用户名');
                isValid = false;
            } else if (username.length < 3) {
                this.showFieldError('username', '用户名至少3个字符');
                isValid = false;
            } else if (username.length > 20) {
                this.showFieldError('username', '用户名不能超过20个字符');
                isValid = false;
            }

            // 验证密码
            if (!password) {
                this.showFieldError('password', '请输入密码');
                isValid = false;
            } else if (password.length < 6) {
                this.showFieldError('password', '密码至少6个字符');
                isValid = false;
            } else if (password.length > 30) {
                this.showFieldError('password', '密码不能超过30个字符');
                isValid = false;
            }

            if (!isValid) {
                utils.showMessage('请检查表单中的错误', 'error');

                // 如果连续失败，显示帮助信息
                if (state.loginAttempts >= 2) {
                    setTimeout(() => {
                        utils.showMessage('提示：您可以使用上方的测试账户快速登录', 'info');
                    }, 500);
                }
            }

            return isValid;
        },

        validateField(field, fieldName) {
            const value = field.value.trim();
            field.classList.remove('error', 'success');

            if (!value) {
                return false;
            }

            let isValid = true;
            let message = '';

            switch(fieldName) {
                case 'username':
                    if (value.length < 3) {
                        message = '用户名至少3个字符';
                        isValid = false;
                    } else if (value.length > 20) {
                        message = '用户名不能超过20个字符';
                        isValid = false;
                    }
                    break;
                case 'password':
                    if (value.length < 6) {
                        message = '密码至少6个字符';
                        isValid = false;
                    } else if (value.length > 30) {
                        message = '密码不能超过30个字符';
                        isValid = false;
                    }
                    break;
            }

            if (!isValid) {
                this.showFieldError(fieldName, message);
            } else {
                this.hideFieldError(fieldName);
                field.classList.add('success');
            }

            return isValid;
        },

        showFieldError(fieldName, message) {
            const field = document.getElementById(fieldName);
            const errorElement = document.getElementById(`${fieldName}Error`);

            if (field) {
                field.classList.add('error');
                field.classList.remove('success');
            }

            if (errorElement) {
                const span = errorElement.querySelector('span');
                if (span) span.textContent = message;
                errorElement.classList.add('show');
            }
        },

        hideFieldError(fieldName) {
            const errorElement = document.getElementById(`${fieldName}Error`);
            if (errorElement) {
                errorElement.classList.remove('show');
            }
        },

        clearValidationErrors() {
            const inputs = document.querySelectorAll('input');
            inputs.forEach(input => {
                input.classList.remove('error', 'success');
            });

            const tooltips = document.querySelectorAll('.error-tooltip');
            tooltips.forEach(tooltip => {
                tooltip.classList.remove('show');
            });
        },

        // =============== 请求处理 ===============
        prepareFormData() {
            const form = document.getElementById('loginForm');
            if (!form) {
                throw new Error('登录表单未找到');
            }

            const formData = new FormData(form);

            // 添加记住我标记
            const rememberMe = document.getElementById('rememberMe');
            if (rememberMe) {
                formData.append('rememberMe', rememberMe.checked ? 'true' : 'false');
            }

            return formData;
        },

        async sendLoginRequest(formData) {
            const contextPath = window.contextPath || '';
            const controller = new AbortController();
            const timeoutId = setTimeout(() => controller.abort(), CONFIG.timeout);

            state.currentRequest = controller;

            const response = await fetch(`${contextPath}${CONFIG.loginEndpoint}`, {
                method: 'POST',
                body: formData,
                headers: {
                    'X-Requested-With': 'XMLHttpRequest',
                    'Accept': 'application/json, text/html, */*'
                },
                credentials: 'same-origin',
                signal: controller.signal
            });

            clearTimeout(timeoutId);
            return response;
        },

        async handleResponse(response) {
            console.group('登录响应详情');
            console.log('状态码:', response.status);
            console.log('状态文本:', response.statusText);
            console.log('内容类型:', response.headers.get('content-type'));
            console.log('响应URL:', response.url);
            console.log('是否重定向:', response.redirected);
            console.groupEnd();

            // 处理重定向
            if (response.redirected) {
                return this.handleRedirect(response);
            }

            // 检查内容类型
            const contentType = response.headers.get('content-type') || '';

            if (contentType.includes('application/json')) {
                return this.handleJsonResponse(response);
            } else if (contentType.includes('text/html')) {
                return this.handleHtmlResponse(response);
            } else {
                return this.handleUnknownResponse(response);
            }
        },

        async handleJsonResponse(response) {
            const data = await response.json();
            console.log('JSON响应:', data);

            if (data.success) {
                this.handleLoginSuccess(data);
            } else {
                this.handleLoginFailure(data.message || '登录失败');
            }
        },

        async handleHtmlResponse(response) {
            const html = await response.text();
            console.log('HTML响应长度:', html.length);

            // 检查响应内容
            if (html.includes('登录成功') || html.includes('欢迎')) {
                const contextPath = window.contextPath || '';
                this.handleLoginSuccess({
                    message: '登录成功！',
                    redirectUrl: `${contextPath}/index.jsp`
                });
            } else if (html.includes('error') || html.includes('失败')) {
                this.handleLoginFailure('用户名或密码错误');
            } else {
                // 可能是重定向页面，尝试提交到原表单action
                const form = document.getElementById('loginForm');
                if (form) {
                    form.submit();
                }
            }
        },

        handleUnknownResponse(response) {
            response.text().then(text => {
                console.log('未知响应:', text.substring(0, 200));
                utils.showMessage('服务器返回了未知的响应格式', 'error');
            });
        },

        handleRedirect(response) {
            console.log('检测到服务器重定向:', response.url);

            // 如果是登录失败重定向回登录页
            if (response.url.includes('login')) {
                this.handleLoginFailure('用户名或密码错误');
            } else {
                // 登录成功，跳转
                window.location.href = response.url;
            }
        },

        // =============== 成功/失败处理 ===============
        handleLoginSuccess(data) {
            console.log('登录成功:', data);

            // 显示成功消息
            utils.showMessage(data.message || '登录成功！正在跳转...', 'success');

            // 播放成功音效
            utils.playSuccessSound();

            // 保存用户名到cookie（记住我）
            this.saveRememberedUser();

            // 清除失败计数
            this.clearLoginAttempts();

            // 延迟跳转
            setTimeout(() => {
                const contextPath = window.contextPath || '';
                const redirectUrl = data.redirectUrl || `${contextPath}/index.jsp`;
                console.log('跳转到:', redirectUrl);
                window.location.href = redirectUrl;
            }, 1500);
        },

        handleLoginFailure(message) {
            console.log('登录失败:', message);

            let userMessage = message;

            // 根据错误类型提供友好的提示
            if (message.includes('密码') || message.toLowerCase().includes('password')) {
                userMessage = '密码错误，请重新输入';
                this.highlightField('password');
            } else if (message.includes('用户') || message.toLowerCase().includes('user')) {
                userMessage = '用户不存在，请检查用户名';
                this.highlightField('username');
            } else if (message.includes('验证码') || message.includes('captcha')) {
                userMessage = '需要验证码验证';
            } else if (message.includes('锁定') || message.includes('locked')) {
                userMessage = '账户已被锁定，请联系管理员';
            }

            utils.showMessage(userMessage, 'error');

            // 如果连续失败多次，显示帮助信息
            if (state.loginAttempts >= 3) {
                setTimeout(() => {
                    utils.showMessage('<strong>连续登录失败提示：</strong><br>' +
                        '1. 请检查用户名和密码<br>' +
                        '2. 可以使用上方测试账户<br>' +
                        '3. 或<a href="#" style="color:#ff6b8b;text-decoration:underline" onclick="alert(\'请联系管理员重置密码\')">找回密码</a>',
                        'warning');
                }, 1000);
            }
        },

        handleRequestError(error) {
            console.error('登录请求错误:', error);

            let message = '登录失败，请检查网络连接';

            if (error.name === 'AbortError') {
                message = '请求超时，请检查网络或稍后重试';
            } else if (error.name === 'TypeError' && error.message.includes('fetch')) {
                message = '网络连接失败，请检查网络设置';
            }

            utils.showMessage(message, 'error');
        },

        highlightField(fieldName) {
            const field = document.getElementById(fieldName);
            if (field) {
                field.classList.add('error');
                field.focus();
            }
        },

        // =============== 快速登录 ===============
        quickLogin(type) {
            const accounts = {
                demo: { username: 'demo_user', password: 'demo123456', name: '演示账户' },
                test1: { username: 'test_user1', password: 'test123456', name: '测试账户1' },
                test2: { username: 'takagi_fan', password: 'takagi123456', name: '高木粉丝账户' }
            };

            const account = accounts[type];
            if (!account) return;

            const usernameInput = document.getElementById('username');
            const passwordInput = document.getElementById('password');

            if (usernameInput) usernameInput.value = account.username;
            if (passwordInput) passwordInput.value = account.password;

            utils.showMessage(`已填充${account.name} (${account.username})`, 'info');

            // 触发验证
            if (usernameInput) this.validateField(usernameInput, 'username');
            if (passwordInput) this.validateField(passwordInput, 'password');

            // 聚焦到密码框
            setTimeout(() => {
                if (passwordInput) passwordInput.focus();
            }, 100);
        },

        // =============== 加载状态 ===============
        showLoading(show) {
            const overlay = document.getElementById('loadingOverlay');
            if (!overlay) return;

            if (show) {
                overlay.classList.add('active');
                document.body.style.overflow = 'hidden';

                // 更新加载状态文本
                const texts = [
                    "正在连接服务器...",
                    "验证用户信息...",
                    "检查登录状态...",
                    "即将完成..."
                ];

                let index = 0;
                const textElement = overlay.querySelector('p');
                if (!textElement) return;

                const originalText = textElement.textContent;

                // 清除之前的定时器
                if (overlay.progressInterval) {
                    clearInterval(overlay.progressInterval);
                }

                overlay.progressInterval = setInterval(() => {
                    if (index < texts.length) {
                        textElement.textContent = texts[index];
                        index++;
                    } else {
                        clearInterval(overlay.progressInterval);
                        textElement.textContent = originalText;
                    }
                }, 1500);

            } else {
                if (overlay.progressInterval) {
                    clearInterval(overlay.progressInterval);
                }

                overlay.classList.remove('active');
                document.body.style.overflow = '';
            }
        },

        // =============== Cookie操作 ===============
        saveRememberedUser() {
            const rememberMe = document.getElementById('rememberMe');
            const usernameInput = document.getElementById('username');

            if (!rememberMe || !usernameInput) return;

            if (rememberMe.checked) {
                utils.setCookie('savedUsername', usernameInput.value, CONFIG.rememberMeDays);
            } else {
                utils.deleteCookie('savedUsername');
            }
        },

        checkRememberedUser() {
            const username = utils.getCookie('savedUsername');
            const usernameInput = document.getElementById('username');
            const rememberMe = document.getElementById('rememberMe');

            if (username && usernameInput) {
                usernameInput.value = username;
                if (rememberMe) rememberMe.checked = true;
            }
        },

        // =============== 登录尝试计数 ===============
        saveLoginAttempts() {
            sessionStorage.setItem('loginAttempts', state.loginAttempts.toString());
        },

        loadLoginAttempts() {
            const attempts = sessionStorage.getItem('loginAttempts');
            state.loginAttempts = attempts ? parseInt(attempts) : 0;
        },

        clearLoginAttempts() {
            state.loginAttempts = 0;
            sessionStorage.removeItem('loginAttempts');
        },

        // =============== URL参数检查 ===============
        checkUrlParams() {
            const params = new URLSearchParams(window.location.search);

            if (params.has('debug')) {
                console.log('调试模式启用');
                this.quickLogin('demo');
            }

            if (params.has('error')) {
                utils.showMessage(params.get('error'), 'error');
            }

            if (params.has('message')) {
                utils.showMessage(params.get('message'), 'info');
            }
        },

        // =============== 清理 ===============
        cleanup() {
            state.isSubmitting = false;
            this.showLoading(false);

            // 重置按钮
            const loginBtn = document.getElementById('loginBtn');
            if (loginBtn) {
                loginBtn.disabled = false;
                loginBtn.innerHTML = '<i class="fas fa-sign-in-alt"></i> 登录';
            }

            // 取消当前请求
            if (state.currentRequest) {
                state.currentRequest.abort();
                state.currentRequest = null;
            }
        },

        // =============== 测试函数 ===============
        testBackendConnection() {
            console.log('测试后端连接...');

            const contextPath = window.contextPath || '';

            fetch(`${contextPath}${CONFIG.loginEndpoint}?action=test`, {
                method: 'GET',
                headers: {
                    'X-Requested-With': 'XMLHttpRequest'
                }
            })
                .then(response => {
                    console.log('后端测试响应:', response.status);
                    return response.text();
                })
                .then(text => {
                    console.log('响应内容:', text.substring(0, 200));
                    utils.showMessage('后端连接正常', 'success');
                })
                .catch(error => {
                    console.error('后端测试失败:', error);
                    utils.showMessage('后端连接失败: ' + error.message, 'error');
                });
        }
    };

    // =============== 初始化登录模块 ===============
    document.addEventListener('DOMContentLoaded', () => {
        LoginManager.init();
    });

    // 暴露到全局
    window.LoginManager = LoginManager;

})(); // 立即执行函数结束