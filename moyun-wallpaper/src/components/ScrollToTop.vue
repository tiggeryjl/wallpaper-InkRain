<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

// 控制按钮显示/隐藏
const showScrollTop = ref(false)
// 滚动阈值，超过此值显示按钮
const scrollThreshold = 300
// 控制喷射动画状态
const isLaunching = ref(false)

// 节流函数，优化滚动事件性能
const throttle = (fn, delay = 100) => {
  let lastTime = 0
  return (...args) => {
    const now = Date.now()
    if (now - lastTime > delay) {
      lastTime = now
      fn.apply(this, args)
    }
  }
}

// 处理滚动事件
const handleScroll = throttle(() => {
  showScrollTop.value = window.scrollY > scrollThreshold
})

// 滚动到顶部
const scrollToTop = () => {
  // 触发喷射动画
  isLaunching.value = true
  setTimeout(() => {
    isLaunching.value = false
  }, 600)

  // 保存当前滚动位置，用于动画
  const startPosition = window.scrollY
  const startTime = performance.now()
  const duration = 500 // 动画持续时间(ms)

  // 自定义平滑滚动动画
  const animateScroll = (timestamp) => {
    const elapsed = timestamp - startTime
    const progress = Math.min(elapsed / duration, 1)
    const easeProgress = 1 - Math.pow(1 - progress, 3)

    window.scrollTo(0, startPosition * (1 - easeProgress))

    if (progress < 1) {
      requestAnimationFrame(animateScroll)
    }
  }

  requestAnimationFrame(animateScroll)
}

onMounted(() => {
  window.addEventListener('scroll', handleScroll, { passive: true })
  handleScroll()
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
})
</script>

<template>
  <transition name="fade">
    <button
      v-if="showScrollTop"
      type="button"
      class="scroll-top-btn"
      aria-label="回到页面顶部"
      title="回到顶部"
      :class="{ launching: isLaunching }"
      @click="scrollToTop"
    >
      <svg
        class="rocket"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="1.8"
        stroke-linecap="round"
        stroke-linejoin="round"
        aria-hidden="true"
      >
        <path d="M14 5.5c2.9-1 5.6-1 6.5-.1.9.9.9 3.6-.1 6.5-1.1 3.3-3.7 5.9-7 7l-5.3-5.3c1.1-3.3 2.6-6.9 5.9-8.1z"></path>
        <circle cx="15.5" cy="8.5" r="1.6"></circle>
        <path d="m8.1 13.6-4.4 1.1 2.5-4.3M10.4 15.9l-1.1 4.4 4.3-2.5"></path>
      </svg>
      <span class="smoke" aria-hidden="true"></span>
    </button>
  </transition>
</template>

<style scoped>
.scroll-top-btn {
  position: fixed;
  bottom: 30px;
  right: 30px;
  width: 50px;
  height: 50px;
  color: #dce0e6;
  background-color: rgba(18, 21, 27, 0.82);
  border-radius: 50%;
  border: 1px solid rgba(255, 255, 255, 0.12);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow:
    0 12px 30px rgba(0, 0, 0, 0.28),
    inset 0 1px 0 rgba(255, 255, 255, 0.08);
  transition:
    transform 0.25s ease,
    background-color 0.25s ease,
    border-color 0.25s ease;
  z-index: 500;
}

.scroll-top-btn:hover {
  color: #ffffff;
  border-color: rgba(255, 255, 255, 0.28);
  background-color: rgba(28, 32, 40, 0.94);
  transform: translateY(-3px);
}

.scroll-top-btn:active {
  transform: translateY(-1px);
}

.rocket {
  width: 22px;
  height: 22px;
  transform: rotate(-35deg);
}

.smoke {
  position: absolute;
  left: 15px;
  top: 35px;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.55);
  opacity: 0;
}

/* 火箭发射抖动 */
.launching {
  animation: rocket-shake 0.6s ease-out;
}

/* 火焰：放大 + 向下移动 */
.launching .smoke {
  animation: wind-blast 0.6s ease-out;
}

html[data-theme="light"] .scroll-top-btn {
  border-color: rgba(17, 24, 39, 0.12);
  color: #30343b;
  background-color: rgba(255, 255, 255, 0.88);
  box-shadow:
    0 12px 30px rgba(15, 23, 42, 0.14),
    inset 0 1px 0 #ffffff;
}

html[data-theme="light"] .scroll-top-btn:hover {
  border-color: rgba(17, 24, 39, 0.24);
  color: #111827;
  background-color: #ffffff;
}

html[data-theme="light"] .smoke {
  background: rgba(17, 24, 39, 0.4);
}

@keyframes rocket-shake {

  0%,
  100% {
    transform: translateY(0);
  }

  20% {
    transform: translateY(-6px);
  }

  40% {
    transform: translateY(-12px);
  }

  60% {
    transform: translateY(-8px);
  }

  80% {
    transform: translateY(-4px);
  }
}

@keyframes wind-blast {
  0% {
    transform: scale(0.6) translateY(0);
    opacity: 0;
  }

  50% {
    transform: scale(1.4) translateY(7px);
    opacity: 0.85;
  }

  100% {
    transform: scale(2) translateY(13px);
    opacity: 0;
  }
}

/* 淡入淡出过渡效果 */
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
  transform: translateY(20px);
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s, transform 0.3s;
}
</style>
