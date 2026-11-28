/**
 * 高木购物网 - 公共JavaScript函数
 * 所有页面共享的交互逻辑
 */

// =============== 全局配置 ===============
const GLOBAL_CONFIG = {
    contextPath: window.contextPath || '',
    soundEnabled: true,
    animationEnabled: true
};

// =============== 购物车管理 ===============
const ShoppingCart = {
    // 获取购物车数量
    getCount() {
        const cartCount = localStorage.getItem('cartCount');
        return cartCount ? parseInt(cartCount) : 0;
    },

    // 更新购物车数量
    updateCount(change = 1) {
        const currentCount = this.getCount();
        const newCount = currentCount + change;
        localStorage.setItem('cartCount', newCount.toString());
        this.updateUI();
        return newCount;
    },

    // 更新UI显示
    updateUI() {
        const cartCountElements = document.querySelectorAll('.cart-count');
        const count = this.getCount();

        cartCountElements.forEach(element => {
            if (count > 0) {
                element.textContent = count;
                element.style.display = 'flex';
            } else {
                element.style.display = 'none';
            }
        });
    },

    // 添加商品到购物车
    addProduct(productId, productName) {
        this.updateCount(1);
        this.showNotification(`成功将"${productName}"加入购物车！`);

        // 保存到购物车列表
        const cartItems = JSON.parse(localStorage.getItem('cartItems') || '[]');
        const existingItem = cartItems.find(item => item.id === productId);

        if (existingItem) {
            existingItem.quantity += 1;
        } else {
            cartItems.push({
                id: productId,
                name: productName,
                quantity: 1,
                addedAt: new Date().toISOString()
            });
        }

        localStorage.setItem('cartItems', JSON.stringify(cartItems));
    }
};

// =============== 音效管理 ===============
const SoundManager = {
    // 播放音效
    play(soundName) {
        if (!GLOBAL_CONFIG.soundEnabled) return;

        try {
            const audio = new Audio(`${GLOBAL_CONFIG.contextPath}/sounds/${soundName}.mp3`);
            audio.volume = 0.3;
            audio.play();
        } catch (error) {
            console.warn('音效播放失败:', error);
        }
    },

    // 播放点击音效
    playClick() {
        this.play('click');
    },

    // 播放页面跳转音效
    playPageTransition() {
        this.play('page_transition');
    },

    // 播放星星特效音效
    playStar() {
        this.play('star');
    }
};

// =============== 特效管理 ===============
const EffectManager = {
    // 创建星星特效
    createStarEffect(x, y) {
        if (!GLOBAL_CONFIG.animationEnabled) return;

        const starsContainer = document.querySelector('.stars-container') || (() => {
            const container = document.createElement('div');
            container.className = 'stars-container';
            container.style.cssText = `
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                pointer-events: none;
                z-index: 9999;
            `;
            document.body.appendChild(container);
            return container;
        })();

        // 创建星星粒子
        for (let i = 0; i < 6; i++) {
            const star = this.createStarParticle(x, y);
            starsContainer.appendChild(star);

            // 动画结束后移除
            setTimeout(() => {
                if (star.parentNode) {
                    star.remove();
                }
            }, 1000);
        }

        SoundManager.playStar();
    },

    // 创建单个星星粒子
    createStarParticle(x, y) {
        const star = document.createElement('div');
        star.className = 'star-particle';
        star.style.cssText = `
            position: absolute;
            left: ${x}px;
            top: ${y}px;
            width: 10px;
            height: 10px;
            background: radial-gradient(circle, #ffd700 30%, #ff9500 70%);
            border-radius: 50%;
            pointer-events: none;
            z-index: 10000;
            box-shadow: 0 0 20px #ffd700, 0 0 40px #ff9500;
        `;

        // 随机方向运动
        const angle = Math.random() * Math.PI * 2;
        const distance = 30 + Math.random() * 70;
        const duration = 600 + Math.random() * 400;

        star.animate([
            {
                transform: 'translate(0, 0) scale(1)',
                opacity: 1
            },
            {
                transform: `translate(${Math.cos(angle) * distance}px, ${Math.sin(angle) * distance}px) scale(0)`,
                opacity: 0
            }
        ], {
            duration: duration,
            easing: 'cubic-bezier(0.215, 0.61, 0.355, 1)'
        });

        return star;
    },

    // 显示通知
    showNotification(message, type = 'success') {
        const notification = document.createElement('div');
        notification.className = 'notification';
        notification.innerHTML = `
            <div class="notification-content">
                <i class="fas fa-${type === 'success' ? 'check-circle' : 'exclamation-circle'}"></i>
                <span>${message}</span>
            </div>
        `;

        notification.style.cssText = `
            position: fixed;
            top: 100px;
            right: 20px;
            padding: 12px 20px;
            background: white;
            color: #333;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            z-index: 9999;
            animation: slideIn 0.3s ease-out;
            border-left: 4px solid ${type === 'success' ? '#4CAF50' : '#f44336'};
            font-weight: 500;
        `;

        document.body.appendChild(notification);

        setTimeout(() => {
            notification.style.animation = 'slideOut 0.3s ease-out';
            setTimeout(() => notification.remove(), 300);
        }, 2000);
    }
};

// =============== 页面初始化 ===============
const PageInitializer = {
    // 初始化页面
    init() {
        this.addCSSAnimations();
        this.setupEventDelegation();
        ShoppingCart.updateUI();
        this.setupPageTransition();
    },

    // 添加CSS动画
    addCSSAnimations() {
        if (document.querySelector('#takagi-animations')) return;

        const style = document.createElement('style');
        style.id = 'takagi-animations';
        style.textContent = `
            .notification-content {
                display: flex;
                align-items: center;
                gap: 10px;
            }
            
            @keyframes slideIn {
                from { transform: translateX(100%); opacity: 0; }
                to { transform: translateX(0); opacity: 1; }
            }
            
            @keyframes slideOut {
                from { transform: translateX(0); opacity: 1; }
                to { transform: translateX(100%); opacity: 0; }
            }
        `;
        document.head.appendChild(style);
    },

    // 设置事件委托
    setupEventDelegation() {
        document.addEventListener('click', this.handleClick.bind(this));
        document.addEventListener('mouseenter', this.handleHover.bind(this), true);
        document.addEventListener('mouseleave', this.handleHover.bind(this), true);
    },

    // 处理点击事件
    handleClick(event) {
        // 分类卡片点击
        const categoryCard = event.target.closest('[data-category]');
        if (categoryCard) {
            this.handleCategoryClick(categoryCard, event);
            return;
        }

        // 加入购物车按钮点击
        const addToCartBtn = event.target.closest('.add-to-cart-btn');
        if (addToCartBtn) {
            this.handleAddToCart(addToCartBtn, event);
            return;
        }

        // 商品卡片点击（查看详情）
        const productCard = event.target.closest('.product-card');
        if (productCard && !addToCartBtn) {
            this.handleProductCardClick(productCard, event);
            return;
        }
    },

    // 处理悬停事件
    handleHover(event) {
        const card = event.target.closest('.card');
        if (!card) return;

        if (event.type === 'mouseenter') {
            card.style.transform = 'translateY(-3px)';
            card.style.boxShadow = 'var(--shadow-md)';
        } else {
            card.style.transform = 'translateY(0)';
            card.style.boxShadow = 'var(--shadow-sm)';
        }
    },

    // 处理分类卡片点击
    handleCategoryClick(card, event) {
        event.preventDefault();
        const href = card.getAttribute('href');

        EffectManager.createStarEffect(
            event.clientX,
            event.clientY
        );

        SoundManager.playClick();

        // 设置页面跳转音效
        sessionStorage.setItem('playPageSound', 'true');

        setTimeout(() => {
            window.location.href = href;
        }, 300);
    },

    // 处理加入购物车点击
    handleAddToCart(button, event) {
        event.stopPropagation();
        const productId = button.dataset.productId;
        const productName = button.dataset.productName || '商品';

        EffectManager.createStarEffect(
            event.clientX,
            event.clientY
        );

        SoundManager.playClick();
        ShoppingCart.addProduct(productId, productName);
    },

    // 处理商品卡片点击
    handleProductCardClick(card, event) {
        const productId = card.dataset.productId;
        if (productId) {
            sessionStorage.setItem('playPageSound', 'true');
            window.location.href = `${GLOBAL_CONFIG.contextPath}/jsp/product/detail.jsp?id=${productId}`;
        }
    },

    // 设置页面跳转音效
    setupPageTransition() {
        if (sessionStorage.getItem('playPageSound') === 'true') {
            SoundManager.playPageTransition();
            sessionStorage.removeItem('playPageSound');
        }
    }
};

// =============== 页面加载完成 ===============
document.addEventListener('DOMContentLoaded', function() {
    // 设置全局contextPath
    if (!window.contextPath) {
        const base = document.querySelector('base')?.getAttribute('href') || '';
        window.contextPath = base.replace(/\/$/, '');
    }

    // 初始化页面
    PageInitializer.init();

    console.log('高木购物网 - 页面初始化完成');
});

// =============== 暴露全局API ===============
window.TakagiShop = {
    ShoppingCart,
    SoundManager,
    EffectManager,
    PageInitializer
};