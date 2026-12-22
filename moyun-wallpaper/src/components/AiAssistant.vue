<script setup>
import { ref, nextTick, watch, onBeforeUnmount } from "vue";

const dialogVisible = ref(false);
const userInput = ref("");
const deepThink = ref(false);
const isStreaming = ref(false);
const messages = ref([]);
const totalTokens = ref(0);
const messagesContainer = ref(null);
const currentModel = ref("Flash");

const quickCommands = [
  { label: "下载壁纸", prompt: "如何下载高清壁纸？" },
  { label: "设备预览", prompt: "支持哪些设备预览？" },
  { label: "裁剪尺寸", prompt: "怎么自定义裁剪和设置下载尺寸？" },
  { label: "分享卡片", prompt: "如何生成分享卡片或链接分享？" },
];

const welcomeText = "你好！我是墨云壁纸AI 助手";
const welcomeDesc = "我可以帮你解答壁纸预览、裁剪下载、分享投稿等问题";

let streamTimer = null;

function toggleDialog() {
  dialogVisible.value = !dialogVisible.value;
  if (dialogVisible.value) {
    clearRestoreTimer();
    scrollToBottom();
  } else {
    scheduleRestore();
  }
}

function closeDialog() {
  dialogVisible.value = false;
  scheduleRestore();
}

function onDocPointerDown(e) {
  if (!dialogVisible.value) return;
  if (e.target?.closest?.(".ai-dialog, .ai-assistant, .ai-clear-layer")) return;
  closeDialog();
}

function togglePageScroll(locked) {
  const value = locked ? "hidden" : "";
  document.documentElement.style.overflow = value;
  document.body.style.overflow = value;
}

watch(dialogVisible, (open) => {
  if (open) {
    document.addEventListener("pointerdown", onDocPointerDown);
    togglePageScroll(true);
  } else {
    document.removeEventListener("pointerdown", onDocPointerDown);
    togglePageScroll(false);
  }
});

function stopStream() {
  if (streamTimer) {
    clearInterval(streamTimer);
    streamTimer = null;
  }
  isStreaming.value = false;
}

const clearConfirmVisible = ref(false);

function clearConversation() {
  if (messages.value.length === 0) return;
  clearConfirmVisible.value = true;
}

function cancelClear() {
  clearConfirmVisible.value = false;
}

function confirmClear() {
  stopStream();
  messages.value = [];
  totalTokens.value = 0;
  clearConfirmVisible.value = false;
}

function formatMessage(content) {
  const plain = String(content ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
  return plain
    .replace(/\n/g, "<br>")
    .replace(/\*\*(.*?)\*\*/g, "<strong>$1</strong>")
    .replace(/`(.*?)`/g, "<code>$1</code>");
}

function scrollToBottom() {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight;
    }
  });
}

async function sendQuickCommand(cmd) {
  userInput.value = cmd.prompt;
  await nextTick();
  const input = document.querySelector(".ai-input");
  input?.focus();
  input?.select();
}

function buildReply(question, think) {
  let reply = "";
  if (/下载|保存/.test(question)) {
    reply =
      "在壁纸详情页点击 **下载** 按钮，会按当前预览设备的比例和分辨率输出图片，不会拉伸变形；也可以在 **自定义** 裁剪弹窗中指定下载尺寸。";
  } else if (/设备|预览|手机|平板|电脑|电视|手表|掌机|车载/.test(question)) {
    reply =
      "详情页支持 **电脑、笔记本、平板、手机、带鱼屏** 以及 **电视、车载、手表、掌机、实景** 等预览方式；选择手机还可以切换 iPhone、华为、小米、三星、OPPO、vivo 等品牌效果。";
  } else if (/裁剪|比例|尺寸/.test(question)) {
    reply =
      "点击设备栏的 **自定义** 即可打开裁剪弹窗，支持 `1:1`、`4:3`、`16:9`、`9:16`、`3:2` 等比例，拖动裁剪框调整区域后按所需尺寸下载。";
  } else if (/投稿|上传|发布/.test(question)) {
    reply =
      "登录后点击右上角 **投稿**，填写作品标题、分类与描述，上传图片或动态壁纸即可发布到社区。";
  } else if (/分享|二维码|卡片/.test(question)) {
    reply =
      "在壁纸详情页点击分享按钮，可选择 **链接分享** 或 **卡片分享**；卡片支持多种样式并自带二维码，扫码即可打开对应壁纸页面。";
  } else if (/登录|注册|账号/.test(question)) {
    reply =
      "点击顶部导航的登录入口即可登录账号，登录后可以使用 **投稿、消息、收藏** 等功能。";
  } else if (/颜色|色值|色系/.test(question)) {
    reply =
      "详情页右侧会展示壁纸主色占比，鼠标悬停色块即可查看对应的十六进制色值。";
  } else {
    reply =
      "我可以帮你解答壁纸浏览、设备预览、裁剪下载、分享和投稿等问题，也可以点击下方快捷指令试试看。";
  }
  if (think) {
    reply +=
      "\n\n> 深度思考：以上建议基于当前站点功能给出，若还有细节问题可以继续追问。";
  }
  return reply;
}

function sendMessage() {
  const content = userInput.value.trim();
  if (!content || isStreaming.value) return;

  messages.value.push({ role: "user", content });
  userInput.value = "";
  scrollToBottom();

  const aiIndex = messages.value.length;
  messages.value.push({ role: "assistant", content: "" });

  isStreaming.value = true;
  const fullText = buildReply(content, deepThink.value);
  let cursor = 0;

  if (streamTimer) clearInterval(streamTimer);
  streamTimer = setInterval(() => {
    cursor = Math.min(fullText.length, cursor + 2);
    messages.value[aiIndex].content = fullText.slice(0, cursor);
    totalTokens.value = Math.ceil(cursor / 1.5);
    scrollToBottom();
    if (cursor >= fullText.length) {
      stopStream();
      scrollToBottom();
    }
  }, 22);
}

watch(messages, () => scrollToBottom(), { deep: true });

/* ========== 悬浮按钮拖拽 ========== */
const fabEl = ref(null);
const fabPos = ref(null);
const isDragging = ref(false);
const isHovered = ref(false);
const FAB_POS_KEY = "moyun-ai-fab-pos";
try {
  const saved = JSON.parse(localStorage.getItem(FAB_POS_KEY) || "null");
  if (saved && Number.isFinite(saved.x) && Number.isFinite(saved.y)) {
    fabPos.value = saved;
  }
} catch (e) {
  /* 忽略读取失败 */
}

const clampPos = (x, y) => {
  const el = fabEl.value;
  const w = el?.offsetWidth || 58;
  const h = el?.offsetHeight || 48;
  const margin = 8;
  return {
    x: Math.min(
      Math.max(x, margin),
      Math.max(margin, window.innerWidth - w - margin),
    ),
    y: Math.min(
      Math.max(y, margin),
      Math.max(margin, window.innerHeight - h - margin),
    ),
  };
};

let dragState = null;
let dragEndAt = 0;
let restoreTimer = null;

function clearRestoreTimer() {
  if (restoreTimer) {
    clearTimeout(restoreTimer);
    restoreTimer = null;
  }
}

function restoreToEdge() {
  restoreTimer = null;
  if (dialogVisible.value || isDragging.value || !fabPos.value) return;
  isHovered.value = false;
  fabPos.value = null;
  try {
    localStorage.removeItem(FAB_POS_KEY);
  } catch (e) {
    /* 忽略存储失败 */
  }
}

function scheduleRestore() {
  clearRestoreTimer();
  if (!fabPos.value) return;
  restoreTimer = setTimeout(restoreToEdge, 3000);
}

function onFabPointerDown(e) {
  if (e.button !== 0) return;
  clearRestoreTimer();
  const el = fabEl.value;
  if (!el) return;
  const rect = el.getBoundingClientRect();
  dragState = {
    startX: e.clientX,
    startY: e.clientY,
    offsetX: e.clientX - rect.left,
    offsetY: e.clientY - rect.top,
    moved: false,
  };
  window.addEventListener("pointermove", onFabPointerMove);
  window.addEventListener("pointerup", onFabPointerUp);
  window.addEventListener("pointercancel", onFabPointerUp);
}

function onFabPointerMove(e) {
  if (!dragState) return;
  const dx = e.clientX - dragState.startX;
  const dy = e.clientY - dragState.startY;
  if (!dragState.moved && Math.hypot(dx, dy) < 5) return;
  dragState.moved = true;
  isDragging.value = true;
  fabPos.value = clampPos(
    e.clientX - dragState.offsetX,
    e.clientY - dragState.offsetY,
  );
}

function onFabPointerUp() {
  if (!dragState) return;
  if (dragState.moved) {
    dragEndAt = Date.now();
    try {
      localStorage.setItem(FAB_POS_KEY, JSON.stringify(fabPos.value));
    } catch (e) {
      /* 忽略存储失败 */
    }
  }
  dragState = null;
  isDragging.value = false;
  window.removeEventListener("pointermove", onFabPointerMove);
  window.removeEventListener("pointerup", onFabPointerUp);
  window.removeEventListener("pointercancel", onFabPointerUp);
  scheduleRestore();
}

function onFabClick() {
  if (Date.now() - dragEndAt < 250) return;
  toggleDialog();
}

function handleResize() {
  if (fabPos.value) {
    fabPos.value = clampPos(fabPos.value.x, fabPos.value.y);
  }
}

watch(fabPos, (pos) => {
  if (pos) {
    window.addEventListener("resize", handleResize);
    if (!isDragging.value) scheduleRestore();
  } else {
    window.removeEventListener("resize", handleResize);
    clearRestoreTimer();
  }
});

onBeforeUnmount(() => {
  stopStream();
  clearRestoreTimer();
  togglePageScroll(false);
  document.removeEventListener("pointerdown", onDocPointerDown);
  window.removeEventListener("resize", handleResize);
  window.removeEventListener("pointermove", onFabPointerMove);
  window.removeEventListener("pointerup", onFabPointerUp);
  window.removeEventListener("pointercancel", onFabPointerUp);
});
</script>

<template>
  <div
    ref="fabEl"
    class="ai-assistant"
    :class="{
      'is-open': dialogVisible,
      'is-dragged': !!fabPos,
      'is-dragging': isDragging,
      'is-hovered': isHovered,
    }"
    :style="
      fabPos
        ? { left: fabPos.x + 'px', top: fabPos.y + 'px', right: 'auto' }
        : null
    "
    @pointerenter="isHovered = true"
    @pointerleave="isHovered = false"
  >
    <div class="ai-hover-hint" aria-hidden="true">
      <strong>墨云壁纸AI 助手</strong>
      <span>点击开始对话</span>
    </div>
    <button
      class="ai-fab"
      type="button"
      aria-label="墨云壁纸AI 助手"
      @pointerdown="onFabPointerDown"
      @click="onFabClick"
    >
      <span class="ai-cloud" aria-hidden="true">
        <span class="wave-col col1"></span>
        <span class="wave-col col2"></span>
        <span class="wave-col col3"></span>
      </span>
    </button>

    <Teleport to="body">
      <Transition name="ai-pop">
        <div v-if="dialogVisible" class="ai-dialog">
          <div class="dialog-header">
            <div class="header-left">
              <div class="cloud-avatar">
                <div class="mini-cloud">
                  <div class="mini-wave-col mw1"></div>
                  <div class="mini-wave-col mw2"></div>
                  <div class="mini-wave-col mw3"></div>
                </div>
              </div>
              <span class="ai-title">墨云壁纸AI 助手</span>
              <span class="model-badge">{{ currentModel }}</span>
            </div>
            <div class="header-actions">
              <button
                class="header-btn"
                title="清除对话"
                @click="clearConversation"
              >
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                >
                  <path
                    d="M3 6h18M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6"
                  />
                </svg>
              </button>
              <button class="header-btn" @click="closeDialog">
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="2"
                >
                  <path d="M18 6L6 18M6 6l12 12" />
                </svg>
              </button>
            </div>
          </div>

          <div ref="messagesContainer" class="dialog-body">
            <div v-if="messages.length === 0" class="empty-state">
              <div class="empty-icon">
                <div class="mini-cloud">
                  <div class="mini-wave-col mw1"></div>
                  <div class="mini-wave-col mw2"></div>
                  <div class="mini-wave-col mw3"></div>
                </div>
              </div>
              <div class="empty-title">{{ welcomeText }}</div>
              <div class="empty-desc">{{ welcomeDesc }}</div>
            </div>
            <div v-else class="messages-list">
              <div
                v-for="(msg, idx) in messages"
                :key="idx"
                class="message-item"
                :class="msg.role"
              >
                <div class="message-avatar">
                  <span v-if="msg.role === 'user'">👤</span>
                  <div v-else class="message-cloud-avatar">
                    <div class="mini-cloud">
                      <div class="mini-wave-col mw1"></div>
                      <div class="mini-wave-col mw2"></div>
                      <div class="mini-wave-col mw3"></div>
                    </div>
                  </div>
                </div>
                <div class="message-content">
                  <span v-html="formatMessage(msg.content)"></span>
                  <span
                    v-if="
                      isStreaming &&
                      msg.role === 'assistant' &&
                      idx === messages.length - 1
                    "
                    class="cursor-blink"
                    >▊</span
                  >
                </div>
              </div>
            </div>
          </div>

          <div class="quick-actions">
            <button
              v-for="cmd in quickCommands"
              :key="cmd.label"
              class="quick-btn"
              @click="sendQuickCommand(cmd)"
            >
              {{ cmd.label }}
            </button>
          </div>

          <div class="dialog-footer">
            <div class="input-wrapper">
              <div class="toolbar-left">
                <button
                  type="button"
                  class="deep-think-btn"
                  :class="{ active: deepThink }"
                  @click="deepThink = !deepThink"
                >
                  <span class="deep-think-dot"></span>
                  深度思考
                </button>
                <span class="token-counter">已用 {{ totalTokens }} Token</span>
              </div>
              <div class="input-right">
                <textarea
                  id="ai-input"
                  name="ai-question"
                  v-model="userInput"
                  class="ai-input"
                  placeholder="输入你的问题... (Ctrl+Enter 发送)"
                  :disabled="isStreaming"
                  @keydown.ctrl.enter="sendMessage"
                />
                <button
                  class="send-btn"
                  :disabled="!userInput.trim() || isStreaming"
                  @click="sendMessage"
                >
                  发送 →
                </button>
              </div>
            </div>
          </div>
        </div>
      </Transition>

      <Transition name="fade">
        <div
          v-if="clearConfirmVisible"
          class="ai-clear-layer"
          @click.self="cancelClear"
        >
          <div
            class="ai-clear-dialog"
            role="alertdialog"
            aria-modal="true"
            aria-labelledby="ai-clear-title"
          >
            <div class="ai-clear-icon" aria-hidden="true">
              <svg
                width="22"
                height="22"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <path
                  d="M3 6h18M8 6V4a1 1 0 0 1 1-1h6a1 1 0 0 1 1 1v2M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6"
                />
                <path d="M10 11v6M14 11v6" />
              </svg>
            </div>
            <h3 id="ai-clear-title">清除对话记录</h3>
            <p>确定要清除所有对话记录吗？清除后无法恢复。</p>
            <div class="ai-clear-actions">
              <button
                type="button"
                class="ai-clear-cancel"
                @click="cancelClear"
              >
                取消
              </button>
              <button type="button" class="ai-clear-ok" @click="confirmClear">
                确定清除
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>
  </div>
</template>

<style scoped>
/* ========== 右侧居中悬浮窗 ========== */
.ai-assistant {
  position: fixed;
  right: 0;
  bottom: 96px;
  z-index: 999;
  display: flex;
  align-items: center;
  transform: translate(50%, 0);
  transition: transform 0.38s cubic-bezier(0.22, 1.2, 0.36, 1);
  will-change: transform;
}

.ai-assistant.is-hovered,
.ai-assistant.is-open {
  transform: translate(0, 0);
}

.ai-assistant.is-dragged,
.ai-assistant.is-dragged.is-hovered {
  transform: none;
  transition: none;
}

.ai-assistant.is-dragging {
  cursor: grabbing;
}

.ai-assistant.is-dragging .ai-hover-hint {
  opacity: 0;
}

.ai-fab {
  position: relative;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 58px;
  height: 48px;
  padding: 0;
  border: none;
  border-radius: 14px;
  color: var(--text-main);
  background: transparent;
  box-shadow: none;
  outline: none;
  cursor: grab;
  touch-action: none;
  -webkit-tap-highlight-color: transparent;
  animation: aiFloat 4.2s ease-in-out infinite;
}

.ai-fab::before,
.ai-fab::after {
  content: "";
  position: absolute;
  inset: 1px 3px;
  z-index: 0;
  border: 1px solid rgba(90, 150, 255, 0.32);
  border-radius: 18px;
  pointer-events: none;
  animation: aiHalo 3.6s ease-out infinite;
}

.ai-fab::after {
  animation-delay: 1.8s;
}

.ai-fab:active {
  cursor: grabbing;
}

.ai-assistant.is-hovered .ai-fab,
.ai-assistant.is-dragging .ai-fab {
  animation-play-state: paused;
}

@keyframes aiFloat {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-4px);
  }
}

@keyframes aiHalo {
  0% {
    opacity: 0.55;
    transform: scale(0.88);
  }
  70% {
    opacity: 0;
    transform: scale(1.32);
  }
  100% {
    opacity: 0;
    transform: scale(1.32);
  }
}

.ai-fab:focus-visible {
  outline: 2px solid rgba(90, 150, 255, 0.5);
  outline-offset: 2px;
}

.ai-cloud {
  position: relative;
  z-index: 1;
  flex: 0 0 auto;
  width: 52px;
  height: 42px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  border-radius: 24px 24px 9px 24px;
  border: 1px solid rgba(90, 150, 255, 0.35);
  background: linear-gradient(180deg, #ffffff, #f2f6ff);
  box-shadow:
    0 5px 12px rgba(80, 130, 230, 0.25),
    inset 0 1px 0 #ffffff;
  transition: transform 0.36s cubic-bezier(0.34, 1.56, 0.64, 1);
}

.ai-cloud::before {
  content: "";
  position: absolute;
  inset: -8px;
  z-index: -1;
  border-radius: 50%;
  background: radial-gradient(
    circle,
    rgba(90, 160, 255, 0.28) 0%,
    rgba(120, 180, 255, 0.12) 45%,
    transparent 70%
  );
  filter: blur(6px);
  animation: aiCloudGlow 2.8s ease-in-out infinite;
  pointer-events: none;
}

@keyframes aiCloudGlow {
  0%,
  100% {
    opacity: 0.55;
    transform: scale(0.96);
  }
  50% {
    opacity: 1;
    transform: scale(1.05);
  }
}

.ai-assistant.is-hovered .ai-cloud {
  transform: scale(1.12) rotate(-4deg);
}

.ai-assistant.is-open .ai-cloud {
  transform: scale(1.06);
}

.wave-col {
  width: 6px;
  border-radius: 99px;
  background: linear-gradient(180deg, #5fb6ff, #4a8dff);
}

.col1 {
  height: 22px;
  animation: aiWave1 1s infinite alternate ease;
}

.col2 {
  height: 15px;
  animation: aiWave2 0.8s infinite alternate ease;
}

.col3 {
  height: 19px;
  animation: aiWave3 1.2s infinite alternate ease;
}

@keyframes aiWave1 {
  0% {
    height: 14px;
  }
  100% {
    height: 25px;
  }
}

@keyframes aiWave2 {
  0% {
    height: 20px;
  }
  100% {
    height: 12px;
  }
}

@keyframes aiWave3 {
  0% {
    height: 12px;
  }
  100% {
    height: 24px;
  }
}

.ai-hover-hint {
  position: absolute;
  right: 0;
  top: calc(100% + 10px);
  display: flex;
  flex-direction: column;
  gap: 3px;
  padding: 9px 14px;
  border: 1px solid var(--border-strong);
  border-radius: 14px;
  color: var(--text-main);
  background: var(--surface-color);
  box-shadow: 0 14px 34px var(--shadow-color);
  white-space: nowrap;
  opacity: 0;
  visibility: hidden;
  pointer-events: none;
  transform: translate(14px, -4px) scale(0.94);
  transform-origin: right top;
  transition:
    opacity 0.24s ease,
    transform 0.38s cubic-bezier(0.22, 1.2, 0.36, 1),
    visibility 0.24s;
}

.ai-hover-hint::after {
  content: "";
  position: absolute;
  right: 19px;
  top: -5px;
  width: 9px;
  height: 9px;
  border-top: 1px solid var(--border-strong);
  border-left: 1px solid var(--border-strong);
  background: var(--surface-color);
  transform: rotate(45deg);
}

.ai-hover-hint strong {
  font-size: 12px;
  font-weight: 600;
}

.ai-hover-hint span {
  color: var(--text-muted);
  font-size: 10px;
}

.ai-assistant.is-hovered .ai-hover-hint {
  opacity: 1;
  visibility: visible;
  transform: translate(0, 0) scale(1);
}

/* ========== 右侧弹窗 ========== */
.ai-dialog {
  position: fixed;
  right: 72px;
  top: 50%;
  z-index: 1000;
  height: min(720px, 85vh);
  aspect-ratio: 9 / 16;
  width: auto;
  max-width: calc(100vw - 96px);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--border-soft);
  border-radius: 18px;
  background: var(--surface-color);
  box-shadow:
    0 30px 90px rgba(0, 0, 0, 0.3),
    0 0 0 1px rgba(255, 255, 255, 0.04);
  transform: translateY(-50%);
  transform-origin: right center;
  will-change: transform, opacity;
}

.ai-pop-enter-active {
  transition:
    opacity 0.3s ease,
    transform 0.44s cubic-bezier(0.2, 0.9, 0.25, 1.06);
}

.ai-pop-leave-active {
  transition:
    opacity 0.2s ease,
    transform 0.26s cubic-bezier(0.4, 0, 0.7, 0.2);
}

.ai-pop-enter-from {
  opacity: 0;
  transform: translate(48px, -50%) scale(0.93);
}

.ai-pop-leave-to {
  opacity: 0;
  transform: translate(26px, -50%) scale(0.97);
}

.cloud-avatar {
  width: 34px;
  height: 34px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.message-cloud-avatar {
  width: 32px;
  height: 32px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.mini-cloud {
  position: relative;
  width: 100%;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 5px;
  border-radius: 50px;
  border-bottom-right-radius: 10px;
  border: 1px solid var(--border-soft);
  background: #ffffff;
  box-shadow: 0 4px 12px rgba(110, 161, 255, 0.45);
}

.mini-wave-col {
  width: 5px;
  border-radius: 99px;
  background: linear-gradient(180deg, #5fb6ff, #4a8dff);
}

.mw1 {
  height: 18px;
  animation: miniWave1 1s infinite alternate ease;
}

.mw2 {
  height: 13px;
  animation: miniWave2 0.85s infinite alternate ease;
}

.mw3 {
  height: 15px;
  animation: miniWave3 1.15s infinite alternate ease;
}

@keyframes miniWave1 {
  0% {
    height: 13px;
  }
  100% {
    height: 20px;
  }
}

@keyframes miniWave2 {
  0% {
    height: 17px;
  }
  100% {
    height: 11px;
  }
}

@keyframes miniWave3 {
  0% {
    height: 12px;
  }
  100% {
    height: 18px;
  }
}

/* ========== 标题栏 ========== */
.dialog-header {
  position: relative;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 15px 22px;
  border-bottom: 1px solid var(--border-soft);
  background: linear-gradient(
    180deg,
    var(--surface-soft),
    var(--surface-color)
  );
  overflow: hidden;
  animation: aiSectionIn 0.4s cubic-bezier(0.2, 0.8, 0.2, 1) both;
}

.dialog-header::after {
  content: "";
  position: absolute;
  bottom: -1px;
  left: 0;
  width: 36%;
  height: 1px;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(90, 150, 255, 0.62),
    transparent
  );
  opacity: 0;
  animation: aiHeaderLine 5.2s ease-in-out infinite;
  pointer-events: none;
}

@keyframes aiHeaderLine {
  0%,
  100% {
    opacity: 0;
    transform: translateX(-140%);
  }
  50% {
    opacity: 1;
    transform: translateX(250%);
  }
}

@keyframes aiSectionIn {
  from {
    opacity: 0;
    transform: translateY(8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.header-left {
  display: flex;
  align-items: center;
  gap: 10px;
}

.ai-title {
  color: var(--text-main);
  font-size: 16px;
  font-weight: 600;
}

.model-badge {
  padding: 3px 10px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  color: var(--text-muted);
  background: var(--surface-soft);
  font-size: 11px;
  font-weight: 500;
}

.header-actions {
  display: flex;
  gap: 4px;
}

.header-btn {
  padding: 6px 8px;
  border: none;
  border-radius: 6px;
  color: var(--text-muted);
  background: transparent;
  cursor: pointer;
  transition:
    background 0.2s,
    color 0.2s;
}

.header-btn:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

/* ========== 对话区域 ========== */
.dialog-body {
  flex: 1;
  overflow-y: auto;
  padding: 18px 22px;
  background: var(--surface-soft);
}

.messages-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.message-item {
  display: flex;
  gap: 12px;
  max-width: 88%;
  animation: aiMessageIn 0.3s cubic-bezier(0.2, 0.8, 0.2, 1) both;
}

@keyframes aiMessageIn {
  from {
    opacity: 0;
    transform: translateY(8px) scale(0.98);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.message-item.user {
  align-self: flex-end;
  flex-direction: row-reverse;
}

.message-item.user .message-content {
  border: 1px solid transparent;
  border-radius: 18px 6px 18px 18px;
  color: var(--button-text);
  background: var(--button-bg);
  box-shadow: 0 4px 14px var(--shadow-color);
}

.message-item.assistant .message-content {
  border: 1px solid var(--border-soft);
  border-radius: 6px 18px 18px 18px;
  color: var(--text-main);
  background: var(--surface-color);
  box-shadow: 0 4px 14px rgba(31, 35, 41, 0.07);
}

.message-avatar {
  width: 32px;
  height: 32px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 50%;
  background: var(--surface-color);
  font-size: 16px;
}

.message-content {
  min-height: 20px;
  padding: 10px 14px;
  font-size: 14px;
  line-height: 1.7;
  word-break: break-word;
}

.message-content code {
  padding: 1px 6px;
  border-radius: 4px;
  background: var(--surface-soft);
  font-size: 13px;
}

.message-content strong {
  color: var(--text-main);
}

.cursor-blink {
  color: #4a8dff;
  animation: blink 1s infinite;
}

@keyframes blink {
  0%,
  50% {
    opacity: 1;
  }
  51%,
  100% {
    opacity: 0;
  }
}

/* ========== 空状态 ========== */
.empty-state {
  height: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 14px;
  padding: 20px;
  color: var(--text-muted);
}

.empty-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  animation: aiEmptyFloat 3.8s ease-in-out infinite;
}

@keyframes aiEmptyFloat {
  0%,
  100% {
    transform: translateY(0);
  }
  50% {
    transform: translateY(-5px);
  }
}

.empty-icon .mini-cloud {
  width: 52px;
  height: 42px;
}

.empty-title {
  margin: 0;
  color: var(--text-main);
  font-size: 19px;
  font-weight: 600;
  animation: aiSectionIn 0.44s cubic-bezier(0.2, 0.8, 0.2, 1) 0.08s both;
}

.empty-desc {
  margin: 0;
  font-size: 12px;
  text-align: center;
  white-space: nowrap;
  opacity: 0.85;
  animation: aiSectionIn 0.44s cubic-bezier(0.2, 0.8, 0.2, 1) 0.16s both;
}

/* ========== 快捷指令 ========== */
.quick-actions {
  flex-shrink: 0;
  display: flex;
  flex-wrap: nowrap;
  gap: 6px;
  padding: 10px 14px;
  border-top: 1px solid var(--border-soft);
  animation: aiSectionIn 0.42s cubic-bezier(0.2, 0.8, 0.2, 1) 0.12s both;
}

.quick-btn {
  flex: 1;
  min-width: 0;
  padding: 6px 4px;
  border: 1px solid var(--border-strong);
  border-radius: 20px;
  color: var(--text-muted);
  background: var(--surface-soft);
  font-family: inherit;
  font-size: 12px;
  text-align: center;
  white-space: nowrap;
  cursor: pointer;
  transition: all 0.2s;
}

.quick-btn:hover {
  border-color: var(--text-muted);
  color: var(--text-main);
  background: var(--surface-hover);
  transform: translateY(-1px);
  box-shadow: 0 4px 12px var(--shadow-color);
}

/* ========== 输入区域 ========== */
.dialog-footer {
  flex-shrink: 0;
  padding: 10px 14px 12px;
  border-top: 1px solid var(--border-soft);
  background: var(--surface-color);
  animation: aiSectionIn 0.46s cubic-bezier(0.2, 0.8, 0.2, 1) 0.18s both;
}

.input-wrapper {
  display: flex;
  flex-direction: column;
  align-items: stretch;
  gap: 8px;
}

.toolbar-left {
  flex-shrink: 0;
  display: flex;
  flex-direction: row;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

.input-right {
  flex: 1;
  min-width: 0;
  display: flex;
  align-items: stretch;
  justify-content: flex-end;
  gap: 8px;
}

.ai-input {
  flex: 1;
  min-width: 0;
  box-sizing: border-box;
  height: 44px;
  padding: 11px 10px;
  border: 1px solid var(--border-soft);
  border-radius: 2px;
  color: var(--text-main);
  background: var(--surface-soft);
  font-family: inherit;
  font-size: 13px;
  line-height: 20px;
  resize: none;
  overflow-y: auto;
  transition:
    border-color 0.2s,
    box-shadow 0.2s;
}

.ai-input:focus {
  outline: none;
  border-color: var(--text-muted);
  box-shadow: 0 0 0 3px var(--shadow-color);
}

.ai-input:disabled {
  opacity: 0.5;
}

.ai-input::placeholder {
  color: var(--text-muted);
}

.deep-think-btn {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 10px;
  border: 1px solid var(--border-strong);
  border-radius: 8px;
  color: var(--text-muted);
  background: var(--surface-soft);
  font-family: inherit;
  font-size: 12px;
  cursor: pointer;
  transition: all 0.2s;
}

.deep-think-btn:hover {
  border-color: var(--text-muted);
  color: var(--text-main);
}

.deep-think-btn.active {
  border-color: var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  box-shadow: 0 2px 8px var(--shadow-color);
}

.deep-think-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--text-muted);
  transition: background 0.2s;
}

.deep-think-btn.active .deep-think-dot {
  background: var(--button-text);
}

.token-counter {
  color: var(--text-muted);
  font-size: 12px;
}

.send-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  min-width: 82px;
  padding: 0 14px;
  border: none;
  border-radius: 4px;
  color: var(--button-text);
  background: var(--button-bg);
  box-shadow: 0 4px 14px var(--shadow-color);
  font-family: inherit;
  font-size: 13px;
  font-weight: 500;
  white-space: nowrap;
  cursor: pointer;
  transition: all 0.2s;
}

.send-btn:hover:not(:disabled) {
  transform: translateY(-1px);
  box-shadow: 0 8px 22px var(--shadow-color);
}

.send-btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

/* ========== 清除确认弹窗 ========== */
.ai-clear-layer {
  position: fixed;
  inset: 0;
  z-index: 1100;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
  background: rgba(8, 10, 14, 0.42);
  -webkit-backdrop-filter: blur(4px);
  backdrop-filter: blur(4px);
}

.ai-clear-dialog {
  width: min(320px, 100%);
  padding: 22px 22px 18px;
  border: 1px solid var(--border-soft);
  border-radius: 18px;
  background: var(--surface-color);
  box-shadow:
    0 24px 70px rgba(0, 0, 0, 0.35),
    0 0 0 1px rgba(255, 255, 255, 0.04);
  text-align: center;
  animation: clearDialogIn 0.22s cubic-bezier(0.22, 0.61, 0.36, 1);
}

@keyframes clearDialogIn {
  from {
    opacity: 0;
    transform: translateY(10px) scale(0.96);
  }
  to {
    opacity: 1;
    transform: translateY(0) scale(1);
  }
}

.ai-clear-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 44px;
  height: 44px;
  margin-bottom: 12px;
  border: 1px solid rgba(255, 99, 99, 0.25);
  border-radius: 50%;
  color: #ff7b7b;
  background: rgba(255, 99, 99, 0.12);
}

.ai-clear-dialog h3 {
  margin: 0 0 6px;
  color: var(--text-main);
  font-size: 15px;
  font-weight: 700;
}

.ai-clear-dialog p {
  margin: 0 0 18px;
  color: var(--text-muted);
  font-size: 12.5px;
  line-height: 1.6;
}

.ai-clear-actions {
  display: flex;
  gap: 10px;
}

.ai-clear-cancel,
.ai-clear-ok {
  flex: 1;
  height: 36px;
  border-radius: 10px;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
  transition:
    background 0.18s ease,
    border-color 0.18s ease;
}

.ai-clear-cancel {
  border: 1px solid var(--border-strong);
  color: var(--text-secondary);
  background: var(--surface-soft);
}

.ai-clear-cancel:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.ai-clear-ok {
  border: 1px solid rgba(255, 99, 99, 0.55);
  color: #ffffff;
  background: linear-gradient(135deg, #f06565, #d94848);
}

.ai-clear-ok:hover {
  border-color: rgba(255, 99, 99, 0.8);
  background: linear-gradient(135deg, #f37676, #e05252);
}

/* ========== 动画 ========== */
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.25s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

/* ========== 滚动条 ========== */
.dialog-body::-webkit-scrollbar {
  width: 4px;
}

.dialog-body::-webkit-scrollbar-track {
  background: transparent;
}

.dialog-body::-webkit-scrollbar-thumb {
  border-radius: 4px;
  background: var(--border-strong);
}

@media (prefers-reduced-motion: reduce) {
  .ai-assistant,
  .ai-cloud,
  .ai-hover-hint {
    transition-duration: 0.01ms !important;
  }

  .ai-fab,
  .ai-fab::before,
  .ai-fab::after,
  .ai-cloud::before,
  .wave-col,
  .mini-wave-col,
  .dialog-header,
  .dialog-header::after,
  .message-item,
  .empty-icon,
  .empty-title,
  .empty-desc,
  .quick-actions,
  .dialog-footer,
  .cursor-blink {
    animation: none !important;
  }

  .ai-hover-hint {
    display: none;
  }

  .ai-pop-enter-active,
  .ai-pop-leave-active,
  .fade-enter-active,
  .fade-leave-active {
    transition-duration: 0.01ms !important;
  }
}

/* ========== 移动端适配 ========== */
@media (max-width: 768px) {
  .ai-assistant {
    right: 0;
  }

  .ai-dialog {
    right: 12px;
    width: 100%;
    max-width: calc(100vw - 24px);
    height: 78vh;
    max-height: 78vh;
    aspect-ratio: auto;
    border-radius: 16px;
  }

  .dialog-header {
    padding: 12px 14px;
  }

  .dialog-body {
    padding: 12px 14px;
  }

  .quick-actions {
    padding: 8px 12px;
    gap: 4px;
  }

  .quick-btn {
    padding: 6px 2px;
    font-size: 11px;
  }

  .dialog-footer {
    padding: 10px 14px 12px;
  }

  .empty-title {
    font-size: 16px;
  }

  .empty-desc {
    font-size: 11px;
  }
}
</style>
