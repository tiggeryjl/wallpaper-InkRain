<script setup>
import { computed } from "vue";

const props = defineProps({
  currentPage: {
    type: Number,
    required: true,
  },
  totalPages: {
    type: Number,
    required: true,
  },
  totalItems: {
    type: Number,
    required: true,
  },
});

const emit = defineEmits(["change"]);

const pageNumbers = computed(() => {
  const total = props.totalPages;
  const current = props.currentPage;
  if (total <= 7) {
    return Array.from({ length: total }, (_, index) => index + 1);
  }
  if (current <= 4) {
    return [1, 2, 3, 4, 5, "ellipsis-end", total];
  }
  if (current >= total - 3) {
    return [
      1,
      "ellipsis-start",
      total - 4,
      total - 3,
      total - 2,
      total - 1,
      total,
    ];
  }
  return [
    1,
    "ellipsis-start",
    current - 1,
    current,
    current + 1,
    "ellipsis-end",
    total,
  ];
});

const goPage = (target) => {
  emit("change", Math.min(Math.max(1, target), props.totalPages));
};
</script>

<template>
  <footer class="bottombar">
    <div class="pager-shell">
      <span class="page-status">
        共 <strong>{{ totalItems }}</strong> 张
        <span class="status-dot">·</span>
        第 <strong>{{ currentPage }}</strong> / {{ totalPages }} 页
      </span>

      <span class="pager-divider" aria-hidden="true"></span>

      <nav class="pager" aria-label="分页">
        <button
          class="page-btn"
          type="button"
          :disabled="currentPage <= 1"
          aria-label="上一页"
          @click="goPage(currentPage - 1)"
        >
          <svg
            width="14"
            height="14"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
            aria-hidden="true"
          >
            <path d="m15 18-6-6 6-6"></path>
          </svg>
        </button>
        <div class="page-numbers">
          <template v-for="number in pageNumbers" :key="number">
            <span
              v-if="typeof number === 'string'"
              class="page-ellipsis"
              aria-hidden="true"
            >
              …
            </span>
            <button
              v-else
              class="page-num"
              :class="{ active: number === currentPage }"
              type="button"
              @click="goPage(number)"
            >
              {{ number }}
            </button>
          </template>
        </div>
        <button
          class="page-btn"
          type="button"
          :disabled="currentPage >= totalPages"
          aria-label="下一页"
          @click="goPage(currentPage + 1)"
        >
          <svg
            width="14"
            height="14"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
            aria-hidden="true"
          >
            <path d="m9 18 6-6-6-6"></path>
          </svg>
        </button>
      </nav>
    </div>
  </footer>
</template>

<style scoped>
.bottombar {
  flex: 0 0 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--text-muted);
  font-size: 12px;
}

.pager-shell {
  display: inline-flex;
  align-items: center;
  gap: 14px;
  padding: 6px 8px 6px 18px;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  background: var(--surface-soft);
  box-shadow: inset 0 1px 0 var(--border-soft);
}

.page-status {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--text-muted);
  white-space: nowrap;
}

.page-status strong {
  color: var(--text-main);
  font-weight: 600;
}

.status-dot {
  margin: 0 2px;
  color: var(--text-muted);
  opacity: 0.6;
}

.pager-divider {
  width: 1px;
  height: 16px;
  background: var(--border-soft);
}

.pager,
.page-numbers {
  display: flex;
  align-items: center;
  gap: 4px;
}

.page-btn,
.page-num {
  position: relative;
  display: grid;
  place-items: center;
  overflow: hidden;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 1px solid transparent;
  border-radius: 999px;
  color: var(--text-secondary);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
  transition:
    color 0.18s ease,
    background 0.18s ease,
    border-color 0.18s ease,
    transform 0.22s cubic-bezier(0.22, 1, 0.36, 1),
    box-shadow 0.22s ease;
}

.page-btn::after,
.page-num::after {
  content: "";
  position: absolute;
  top: -80%;
  bottom: -80%;
  left: -130%;
  width: 55%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.42),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.42s ease;
  pointer-events: none;
}

.page-btn:hover:not(:disabled)::after,
.page-num:hover::after {
  left: 145%;
}

.page-btn {
  border-color: var(--border-soft);
}

.page-btn:hover:not(:disabled) {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.page-btn:disabled {
  cursor: not-allowed;
  opacity: 0.32;
}

.page-num:hover {
  color: var(--text-main);
  background: var(--surface-hover);
  transform: translateY(-1px);
}

.page-ellipsis {
  display: grid;
  place-items: center;
  width: 24px;
  height: 30px;
  color: var(--text-muted);
  font-size: 12px;
  letter-spacing: 1px;
  user-select: none;
}

.page-num.active {
  border-color: var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  font-weight: 600;
  box-shadow: 0 6px 16px var(--shadow-color);
  animation: pagePop 0.3s cubic-bezier(0.22, 1, 0.36, 1);
}

@keyframes pagePop {
  0% {
    transform: scale(0.82);
  }
  60% {
    transform: scale(1.08);
  }
  100% {
    transform: scale(1);
  }
}

@media (max-width: 560px) {
  .pager-shell {
    gap: 8px;
    padding: 5px 6px 5px 12px;
  }

  .pager-divider {
    display: none;
  }

  .page-btn,
  .page-num {
    width: 26px;
    height: 26px;
    font-size: 11px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .page-btn::after,
  .page-num::after {
    display: none;
  }

  .page-num.active {
    animation: none;
  }
}
</style>
