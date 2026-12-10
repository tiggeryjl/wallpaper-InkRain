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

const pageNumbers = computed(() =>
  Array.from({ length: props.totalPages }, (_, index) => index + 1),
);

const goPage = (target) => {
  emit("change", Math.min(Math.max(1, target), props.totalPages));
};
</script>

<template>
  <footer class="bottombar">
    <span class="page-status">
      共 {{ totalItems }} 张 · 第 {{ currentPage }} / {{ totalPages }} 页
    </span>
    <nav class="pager" aria-label="分页">
      <button
        class="page-btn"
        type="button"
        :disabled="currentPage <= 1"
        aria-label="上一页"
        @click="goPage(currentPage - 1)"
      >
        ‹
      </button>
      <div class="page-numbers">
        <button
          v-for="number in pageNumbers"
          :key="number"
          class="page-num"
          :class="{ active: number === currentPage }"
          type="button"
          @click="goPage(number)"
        >
          {{ number }}
        </button>
      </div>
      <button
        class="page-btn"
        type="button"
        :disabled="currentPage >= totalPages"
        aria-label="下一页"
        @click="goPage(currentPage + 1)"
      >
        ›
      </button>
    </nav>
  </footer>
</template>

<style scoped>
.bottombar {
  flex: 0 0 36px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
  color: var(--text-muted);
  font-size: 12px;
}

.page-status {
  white-space: nowrap;
}

.pager,
.page-numbers {
  display: flex;
  align-items: center;
  gap: 3px;
}

.page-btn,
.page-num {
  position: relative;
  display: grid;
  place-items: center;
  overflow: hidden;
  min-width: 28px;
  height: 28px;
  padding: 0 6px;
  border: 1px solid transparent;
  border-radius: 999px;
  color: var(--text-muted);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
  transition:
    color 0.15s ease,
    background 0.15s ease,
    border-color 0.15s ease;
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
  font-size: 15px;
}

.page-btn:hover:not(:disabled),
.page-num:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.page-btn:disabled {
  cursor: not-allowed;
  opacity: 0.3;
}

.page-num.active {
  border-color: var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  font-weight: 600;
}

@media (prefers-reduced-motion: reduce) {
  .page-btn::after,
  .page-num::after {
    display: none;
  }
}
</style>
