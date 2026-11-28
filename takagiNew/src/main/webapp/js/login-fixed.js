/**
 * 高木购物网 - 登录模块（修复版）
 * 处理用户登录相关逻辑 - 解决乱码和重复加载问题
 */
(function() {
    'use strict';

    console.log('登录模块加载 - 修复版');

    // =============== 工具函数 ===============
    const Utils = {
        // 获取ContextPath
        getContextPath() {
            return window.contextPath || '';
        },

        // 显示消息
        showMessage(message, type) {
            console.log(`显示${type}消息:`, message);

            const alertContainer = document.getElementById('alertContainer');
            if (!alertContainer) {
                console.warn('消息容器未找到');
                return;
            }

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

            alertDiv.innerHTML = `
                <i class="fas fa-${icons[type] || 'info-circle'}"></i>
                <span>${message}</span>
            `;

            alertContainer.appendChild(alertDiv);

            // 自动消失
            if (type === 'error' || type === 'warning') {
                setTimeout(() => {
                    if (alertDiv.parentNode) {
                        alertDiv.style.animation = 'slideDown 0.3s ease-out reverse';
                        setTimeout(() => alertDiv.parentNode.removeChild(alertDiv), 300);
                    }
                }, 8000);
            } else {
                setTimeout(() => {
                    if (alertDiv.parentNode) {
                        alertDiv.style.animation = 'slideDown 0.3s ease-out reverse';
                        setTimeout(() => alertDiv.parentNode.removeChild(alertDiv), 300);
                    }
                }, 4000);
            }
        },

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

        // 播放成功音效
        playSuccessSound() {
            try {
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
        isSubmitting: false,
        loginTimeout: null,

        // 初始化
        init() {
            console.log('登录管理器初始化...');

            // 绑定事件
            this.bindEvents();

            // 检查记住的用户名
            this.checkRememberedUser();

            // 检查URL参数
            this.checkUrlParams();

            console.log('登录管理器初始化完成');
        },

        // 绑定事件
        bindEvents() {
            const form = document.getElementById('loginForm');
            if (!form) {
                console.error('登录表单未找到');
                return;
            }

            // 移除可能存在的旧事件监听器
            const newForm = form.cloneNode(true);
            form.parentNode.replaceChild(newForm, form);

            // 重新绑定提交事件
            document.getElementById('loginForm').addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleSubmit(e);
            });

            // 输入验证
            document.getElementById('username')?.addEventListener('input', (e) =>
                this.validateField(e.target, 'username'));
            document.getElementById('password')?.addEventListener('input', (e) =>
                this.validateField(e.target, 'password'));

            // 回车键提交
            document.addEventListener('keypress', (e) => {
                if (e.key === 'Enter' && document.activeElement.id === 'password') {
                    e.preventDefault();
                    document.getElementById('loginForm').dispatchEvent(new Event('submit'));
                }
            });

            // 快速登录按钮 - 移除onclick属性，用事件监听器替代
            document.querySelectorAll('.quick-login-btn').forEach(btn => {
                btn.removeAttribute('onclick');
                btn.addEventListener('click', () => {
                    const icon = btn.querySelector('i');
                    let type = 'demo';
                    if (icon?.classList.contains('fa-star')) type = 'test1';
                    if (icon?.classList.contains('fa-heart')) type = 'test2';
                    this.quickLogin(type);
                });
            });
        },

        // 处理提交
        async handleSubmit(e) {
            if (this.isSubmitting) {
                Utils.showMessage('正在处理中，请稍候...', 'warning');
                return;
            }

            // 验证表单
            if (!this.validateForm()) {
                return;
            }

            // 设置提交状态
            this.isSubmitting = true;
            this.showLoading(true);

            // 更新按钮
            const loginBtn = document.getElementById('loginBtn');
            if (loginBtn) {
                loginBtn.disabled = true;
                loginBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> 登录中...';
            }

            // 设置超时
            this.loginTimeout = setTimeout(() => {
                console.log('登录请求超时');
                this.handleTimeout();
            }, 8000);

            try {
                // 准备表单数据
                const formData = new FormData(document.getElementById('loginForm'));
                const rememberMe = document.getElementById('rememberMe').checked;
                formData.append('rememberMe', rememberMe ? 'true' : 'false');

                // 设置请求头 - 重要：确保UTF-8编码
                const headers = {
                    'X-Requested-With': 'XMLHttpRequest',
                    'Accept': 'application/json, text/html; charset=utf-8',
                    'Accept-Charset': 'utf-8'
                };

                // 发送请求
                const response = await fetch(Utils.getContextPath() + '/user', {
                    method: 'POST',
                    body: formData,
                    headers: headers,
                    credentials: 'same-origin'
                });

                // 清除超时
                clearTimeout(this.loginTimeout);

                // 处理响应
                await this.handleResponse(response);

            } catch (error) {
                console.error('登录请求失败:', error);
                clearTimeout(this.loginTimeout);
                this.handleError(error);
            } finally {
                this.cleanup();
            }
        },

        // 处理响应
        async handleResponse(response) {
            console.log('收到响应:', response.status);

            // 检查内容类型
            const contentType = response.headers.get('content-type') || '';

            // 如果是JSON响应
            if (contentType.includes('application/json')) {
                try {
                    // 将响应转换为文本，然后解析JSON（避免编码问题）
                    const text = await response.text();
                    console.log('原始响应文本:', text.substring(0, 200));

                    // 尝试解析JSON
                    let data;
                    try {
                        data = JSON.parse(text);
                    } catch (parseError) {
                        console.error('JSON解析失败:', parseError);
                        // 尝试修复可能的编码问题
                        const decoder = new TextDecoder('utf-8');
                        const uint8Array = new TextEncoder().encode(text);
                        const decodedText = decoder.decode(uint8Array);
                        data = JSON.parse(decodedText);
                    }

                    console.log('解析后的数据:', data);

                    if (data.success) {
                        // 登录成功
                        Utils.showMessage(data.message || '登录成功！正在跳转...', 'success');
                        Utils.playSuccessSound();

                        // 保存用户名（记住我）
                        if (document.getElementById('rememberMe').checked) {
                            const username = document.getElementById('username').value;
                            Utils.setCookie('savedUsername', username, 30);
                        } else {
                            Utils.deleteCookie('savedUsername');
                        }

                        // 跳转
                        setTimeout(() => {
                            window.location.href = data.redirectUrl || Utils.getContextPath() + '/index.jsp';
                        }, 1500);

                    } else {
                        // 登录失败
                        this.showLoading(false);
                        const message = data.message || '登录失败，请检查用户名和密码';
                        Utils.showMessage(message, 'error');
                    }

                } catch (error) {
                    console.error('响应处理失败:', error);
                    this.showLoading(false);
                    Utils.showMessage('服务器响应格式错误', 'error');
                }

            } else {
                // 处理HTML响应
                const text = await response.text();
                console.log('HTML响应:', text.substring(0, 500));

                if (response.redirected || text.includes('window.location') || text.includes('href=')) {
                    // 重定向情况
                    Utils.showMessage('登录成功！正在跳转...', 'success');
                    setTimeout(() => {
                        window.location.reload();
                    }, 1000);
                } else {
                    this.showLoading(false);
                    Utils.showMessage('登录失败，请检查用户名和密码', 'error');
                }
            }
        },

        // 表单验证
        validateForm() {
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value.trim();
            let isValid = true;

            this.clearValidationErrors();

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
                Utils.showMessage('请检查表单中的错误', 'error');
            }

            return isValid;
        },

        validateField(field, fieldName) {
            const value = field.value.trim();
            field.classList.remove('error', 'success');

            if (!value) {
                this.showFieldError(fieldName, fieldName === 'username' ? '请输入用户名' : '请输入密码');
                return false;
            }

            let isValid = true;

            if (fieldName === 'username') {
                if (value.length < 3) {
                    this.showFieldError('username', '用户名至少3个字符');
                    isValid = false;
                } else if (value.length > 20) {
                    this.showFieldError('username', '用户名不能超过20个字符');
                    isValid = false;
                }
            } else if (fieldName === 'password') {
                if (value.length < 6) {
                    this.showFieldError('password', '密码至少6个字符');
                    isValid = false;
                } else if (value.length > 30) {
                    this.showFieldError('password', '密码不能超过30个字符');
                    isValid = false;
                }
            }

            if (isValid) {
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
            document.querySelectorAll('#username, #password').forEach(input => {
                input.classList.remove('error', 'success');
            });
            document.querySelectorAll('.error-tooltip').forEach(tooltip => {
                tooltip.classList.remove('show');
            });
        },

        // 快速登录
        quickLogin(type) {
            const accounts = {
                demo: { username: 'demo_user', password: 'demo123456', name: '演示账户' },
                test1: { username: 'test_user1', password: 'test123456', name: '测试账户1' },
                test2: { username: 'takagi_fan', password: 'takagi123456', name: '高木粉丝账户' }
            };

            const account = accounts[type];
            if (!account) return;

            document.getElementById('username').value = account.username;
            document.getElementById('password').value = account.password;

            Utils.showMessage(`已填充${account.name} (${account.username})`, 'info');

            // 验证字段
            this.validateField(document.getElementById('username'), 'username');
            this.validateField(document.getElementById('password'), 'password');

            // 聚焦密码框
            setTimeout(() => {
                document.getElementById('password').focus();
            }, 100);
        },

        // 加载状态
        showLoading(show) {
            const overlay = document.getElementById('loadingOverlay');
            if (!overlay) return;

            if (show) {
                overlay.classList.add('active');
                document.body.style.overflow = 'hidden';
            } else {
                overlay.classList.remove('active');
                document.body.style.overflow = '';
            }
        },

        // 检查记住的用户名
        checkRememberedUser() {
            const username = Utils.getCookie('savedUsername');
            if (username) {
                document.getElementById('username').value = username;
                document.getElementById('rememberMe').checked = true;
            }
        },

        // 检查URL参数
        checkUrlParams() {
            const params = new URLSearchParams(window.location.search);
            if (params.has('error')) {
                const errorMsg = decodeURIComponent(params.get('error'));
                Utils.showMessage(errorMsg, 'error');
            }
            if (params.has('message')) {
                const message = decodeURIComponent(params.get('message'));
                Utils.showMessage(message, 'info');
            }
        },

        // 处理超时
        handleTimeout() {
            this.showLoading(false);
            Utils.showMessage('登录超时，请检查网络连接或稍后重试', 'error');
            this.resetButton();
        },

        // 处理错误
        handleError(error) {
            console.error('登录错误:', error);
            this.showLoading(false);

            let message = '登录失败，请检查网络连接';
            if (error.message.includes('NetworkError') || error.message.includes('Failed to fetch')) {
                message = '网络连接失败，请检查网络设置';
            } else if (error.message.includes('timeout')) {
                message = '连接超时，请检查网络或稍后重试';
            }

            Utils.showMessage(message, 'error');
            this.resetButton();
        },

        // 重置按钮
        resetButton() {
            const loginBtn = document.getElementById('loginBtn');
            if (loginBtn) {
                loginBtn.disabled = false;
                loginBtn.innerHTML = '<i class="fas fa-sign-in-alt"></i> 登录';
            }
        },

        // 清理
        cleanup() {
            this.isSubmitting = false;
            this.showLoading(false);
            this.resetButton();
        }
    };

    // =============== 初始化 ===============
    document.addEventListener('DOMContentLoaded', () => {
        console.log('DOM加载完成，初始化登录模块');

        // 确保contextPath已设置
        if (!window.contextPath) {
            window.contextPath = '';
        }

        // 检查是否已经有其他登录脚本运行
        if (window.loginManagerInitialized) {
            console.warn('登录模块已初始化过，跳过重复初始化');
            return;
        }

        // 初始化登录管理器
        LoginManager.init();

        // 标记已初始化
        window.loginManagerInitialized = true;

        // 页面加载动画
        setTimeout(() => {
            const loginForm = document.getElementById('loginForm');
            if (loginForm) {
                loginForm.style.opacity = '1';
                loginForm.style.transform = 'translateY(0)';
            }
        }, 100);
    });

    // 暴露到全局
    window.LoginManager = LoginManager;

})();