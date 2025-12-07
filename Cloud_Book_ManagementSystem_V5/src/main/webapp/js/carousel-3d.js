// 3D轮播组件
class Carousel3D {
    constructor(container, options = {}) {
        this.container = container;
        this.options = {
            autoPlay: options.autoPlay !== false,  // 默认自动播放
            interval: options.interval || 3000,     // 3秒间隔
            pauseOnHover: options.pauseOnHover !== false, // 悬停暂停
            ...options
        };

        this.currentIndex = 0;
        this.items = [];
        this.interval = null;
        this.isPaused = false;

        this.init();
    }

    init() {
        // 获取所有轮播项
        this.items = Array.from(this.container.querySelectorAll('.carousel-3d-item'));
        if (this.items.length === 0) return;

        // 创建控制按钮和指示点
        this.createControls();
        this.createIndicators();

        // 初始化第一个项目
        this.showItem(0);

        // 设置自动播放
        if (this.options.autoPlay) {
            this.startAutoPlay();
        }

        // 设置悬停暂停
        if (this.options.pauseOnHover) {
            this.setupPauseOnHover();
        }

        // 设置键盘控制
        this.setupKeyboardControls();
    }

    createControls() {
        const wrapper = this.container.querySelector('.carousel-3d-wrapper');
        const controlsContainer = document.createElement('div');
        controlsContainer.className = 'carousel-3d-controls';

        // 创建上一个按钮
        const prevBtn = document.createElement('button');
        prevBtn.className = 'carousel-3d-btn prev';
        prevBtn.addEventListener('click', () => this.prev());

        // 创建下一个按钮
        const nextBtn = document.createElement('button');
        nextBtn.className = 'carousel-3d-btn next';
        nextBtn.addEventListener('click', () => this.next());

        controlsContainer.appendChild(prevBtn);
        controlsContainer.appendChild(nextBtn);

        // 添加触摸事件支持
        let startX = 0;
        let isDragging = false;

        wrapper.addEventListener('mousedown', (e) => {
            startX = e.clientX;
            isDragging = true;
            wrapper.style.cursor = 'grabbing';
        });

        wrapper.addEventListener('mousemove', (e) => {
            if (!isDragging) return;
            const diff = e.clientX - startX;
            if (Math.abs(diff) > 50) {
                if (diff > 0) {
                    this.prev();
                } else {
                    this.next();
                }
                isDragging = false;
                wrapper.style.cursor = 'grab';
            }
        });

        wrapper.addEventListener('mouseup', () => {
            isDragging = false;
            wrapper.style.cursor = 'grab';
        });

        wrapper.addEventListener('mouseleave', () => {
            isDragging = false;
            wrapper.style.cursor = 'grab';
        });

        wrapper.appendChild(controlsContainer);
    }

    createIndicators() {
        if (this.items.length <= 1) return;

        const wrapper = this.container.querySelector('.carousel-3d-wrapper');
        const indicatorsContainer = document.createElement('div');
        indicatorsContainer.className = 'carousel-3d-indicators';

        for (let i = 0; i < this.items.length; i++) {
            const dot = document.createElement('button');
            dot.className = 'carousel-3d-dot';
            if (i === 0) dot.classList.add('active');

            dot.addEventListener('click', () => {
                this.showItem(i);
                this.restartAutoPlay();
            });

            indicatorsContainer.appendChild(dot);
        }

        wrapper.appendChild(indicatorsContainer);
        this.updateIndicators();
    }

    setupPauseOnHover() {
        const wrapper = this.container.querySelector('.carousel-3d-wrapper');

        wrapper.addEventListener('mouseenter', () => {
            this.isPaused = true;
            wrapper.classList.add('paused');
        });

        wrapper.addEventListener('mouseleave', () => {
            this.isPaused = false;
            wrapper.classList.remove('paused');
            this.restartAutoPlay();
        });
    }

    setupKeyboardControls() {
        document.addEventListener('keydown', (e) => {
            if (e.key === 'ArrowLeft') {
                this.prev();
                this.restartAutoPlay();
            } else if (e.key === 'ArrowRight') {
                this.next();
                this.restartAutoPlay();
            }
        });
    }

    showItem(index) {
        if (index < 0) index = this.items.length - 1;
        if (index >= this.items.length) index = 0;

        this.currentIndex = index;

        // 计算每个项目的位置和样式
        this.items.forEach((item, i) => {
            item.classList.remove('active', 'prev', 'next', 'far-prev', 'far-next');

            let diff = i - this.currentIndex;
            if (diff < 0) diff += this.items.length;
            if (diff > this.items.length / 2) diff -= this.items.length;

            switch(diff) {
                case 0:
                    item.classList.add('active');
                    break;
                case 1:
                case -(this.items.length - 1):
                    item.classList.add('next');
                    break;
                case -1:
                case (this.items.length - 1):
                    item.classList.add('prev');
                    break;
                case 2:
                case -(this.items.length - 2):
                    item.classList.add('far-next');
                    break;
                case -2:
                case (this.items.length - 2):
                    item.classList.add('far-prev');
                    break;
                default:
                    item.classList.add('far-prev');
                    item.style.opacity = '0';
            }
        });

        this.updateIndicators();
    }

    updateIndicators() {
        const dots = this.container.querySelectorAll('.carousel-3d-dot');
        dots.forEach((dot, i) => {
            if (i === this.currentIndex) {
                dot.classList.add('active');
            } else {
                dot.classList.remove('active');
            }
        });
    }

    next() {
        this.showItem(this.currentIndex + 1);
    }

    prev() {
        this.showItem(this.currentIndex - 1);
    }

    startAutoPlay() {
        if (this.interval) return;

        this.interval = setInterval(() => {
            if (!this.isPaused) {
                this.next();
            }
        }, this.options.interval);
    }

    stopAutoPlay() {
        if (this.interval) {
            clearInterval(this.interval);
            this.interval = null;
        }
    }

    restartAutoPlay() {
        if (this.options.autoPlay) {
            this.stopAutoPlay();
            this.startAutoPlay();
        }
    }

    destroy() {
        this.stopAutoPlay();
        // 清理事件监听器等
    }
}

// 初始化轮播
document.addEventListener('DOMContentLoaded', function() {
    const carouselContainer = document.querySelector('.carousel-3d-container');
    if (carouselContainer) {
        window.carousel3d = new Carousel3D(carouselContainer, {
            autoPlay: true,
            interval: 3000,
            pauseOnHover: true
        });
    }
});

// 提供全局访问
window.Carousel3D = Carousel3D;
