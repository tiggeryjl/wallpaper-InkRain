<script setup>
defineOptions({ name: "CommentItem" });

defineProps({
  item: {
    type: Object,
    required: true,
  },
  followedAuthors: {
    type: Array,
    required: true,
  },
  replyTargetId: {
    type: [Number, String],
    default: null,
  },
  replyText: {
    type: String,
    default: "",
  },
  replyError: {
    type: String,
    default: "",
  },
});

const emit = defineEmits([
  "toggle-follow",
  "toggle-like",
  "start-reply",
  "cancel-reply",
  "submit-reply",
  "update:replyText",
]);
</script>

<template>
  <div class="comment-item" :class="`depth-${Math.min(item.level, 3)}`">
    <div class="comment-row">
      <span class="comment-avatar" :style="{ background: item.avatarBg }">
        {{ item.avatar }}
      </span>
      <div class="comment-body">
        <div class="comment-meta">
          <strong>{{ item.author }}</strong>
          <button
            v-if="item.author !== '我'"
            class="comment-follow"
            :class="{ followed: followedAuthors.includes(item.author) }"
            type="button"
            @click="emit('toggle-follow', item.author)"
          >
            {{ followedAuthors.includes(item.author) ? "已关注" : "关注" }}
          </button>
          <span>{{ item.time }}</span>
        </div>

        <div class="comment-content">
          <p class="comment-text">{{ item.content }}</p>
          <div class="comment-actions">
            <button
              class="comment-like"
              :class="{ liked: item.liked }"
              type="button"
              :aria-label="item.liked ? '取消点赞' : '点赞'"
              @click="emit('toggle-like', item)"
            >
              <span>{{ item.liked ? "♥" : "♡" }}</span>
              {{ item.likes }}
            </button>
            <button
              v-if="item.level < 3"
              class="comment-reply-btn"
              type="button"
              @click="emit('start-reply', item)"
            >
              回复
            </button>
          </div>
        </div>

        <div v-if="replyTargetId === item.id" class="reply-box">
          <div class="reply-head">
            回复 <strong>@{{ item.author }}</strong>
          </div>
          <textarea
            :value="replyText"
            rows="2"
            maxlength="300"
            placeholder="写下你的回复…"
            @input="emit('update:replyText', $event.target.value)"
          ></textarea>
          <div class="reply-actions">
            <span v-if="replyError" class="comment-error">
              {{ replyError }}
            </span>
            <button
              class="reply-cancel"
              type="button"
              @click="emit('cancel-reply')"
            >
              取消
            </button>
            <button
              class="btn btn-primary reply-submit"
              type="button"
              :disabled="!replyText.trim()"
              @click="emit('submit-reply', item)"
            >
              回复
            </button>
          </div>
        </div>
      </div>
    </div>

    <div v-if="item.replies && item.replies.length" class="comment-replies">
      <CommentItem
        v-for="reply in item.replies"
        :key="reply.id"
        :item="reply"
        :followed-authors="followedAuthors"
        :reply-target-id="replyTargetId"
        :reply-text="replyText"
        :reply-error="replyError"
        @toggle-follow="emit('toggle-follow', $event)"
        @toggle-like="emit('toggle-like', $event)"
        @start-reply="emit('start-reply', $event)"
        @cancel-reply="emit('cancel-reply')"
        @submit-reply="emit('submit-reply', $event)"
        @update:reply-text="emit('update:replyText', $event)"
      />
    </div>
  </div>
</template>

<style scoped>
.comment-item {
  position: relative;
  padding: 12px 10px;
  overflow: hidden;
  border-bottom: 1px solid var(--border-soft);
  background: transparent;
  animation: commentIn 0.32s ease both;
  transition: background 0.2s ease;
}

.comment-item:hover {
  background: var(--surface-soft);
}

.comment-item::after {
  content: "";
  position: absolute;
  top: 0;
  left: -80%;
  width: 50%;
  height: 100%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.035),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.6s ease;
  pointer-events: none;
}

.comment-item:hover::after {
  left: 130%;
}

.comment-row {
  display: flex;
  align-items: flex-start;
  gap: 10px;
}

.comment-avatar {
  width: 34px;
  height: 34px;
  flex: 0 0 auto;
  display: grid;
  place-items: center;
  border-radius: 50%;
  color: #ffffff;
  font-size: 14px;
  font-weight: 600;
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.3),
    0 0 0 2px rgba(255, 255, 255, 0.04);
}

.comment-body {
  flex: 1;
  min-width: 0;
}

.comment-meta {
  display: flex;
  align-items: center;
  gap: 8px;
}

.comment-meta strong {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.comment-meta > span {
  color: var(--text-muted);
  font-size: 11px;
}

.comment-follow {
  padding: 2px 10px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--text-secondary);
  background: transparent;
  font-size: 11px;
  line-height: 1.6;
  cursor: pointer;
  transition:
    background 0.18s ease,
    color 0.18s ease,
    border-color 0.18s ease;
}

.comment-follow:hover {
  border-color: var(--border-strong);
  color: var(--text-main);
}

.comment-follow.followed {
  border-color: rgba(125, 255, 196, 0.4);
  color: #7dffc4;
  background: rgba(125, 255, 196, 0.12);
}

.comment-content {
  margin: 5px 0 6px;
  line-height: 1.65;
}

.comment-text {
  display: inline;
  margin: 0;
  color: var(--text-secondary);
  font-size: 13px;
  line-height: 1.65;
  white-space: pre-wrap;
  word-break: break-word;
}

.comment-actions {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  margin-left: 10px;
  vertical-align: middle;
}

.comment-like,
.comment-reply-btn,
.reply-cancel {
  padding: 3px 9px;
  border: 1px solid transparent;
  border-radius: 999px;
  color: var(--text-muted);
  background: transparent;
  font: inherit;
  font-size: 12px;
  cursor: pointer;
  transition:
    background 0.18s ease,
    border-color 0.18s ease,
    color 0.18s ease;
}

.comment-like {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}

.comment-like span {
  font-size: 14px;
  line-height: 1;
}

.comment-like:hover,
.comment-reply-btn:hover,
.reply-cancel:hover {
  border-color: var(--border-soft);
  color: var(--text-main);
  background: var(--surface-hover);
}

.comment-like.liked {
  border-color: rgba(255, 123, 147, 0.26);
  color: #ff7b93;
  background: rgba(255, 123, 147, 0.08);
}

.comment-like.liked span {
  animation: likePop 0.35s ease;
}

.comment-replies {
  display: flex;
  flex-direction: column;
  margin-top: 2px;
  margin-left: 28px;
  padding-left: 14px;
  border-left: 2px solid rgba(255, 255, 255, 0.08);
}

.comment-item.depth-2 {
  margin-left: 18px;
  border-left: 2px solid rgba(120, 165, 255, 0.16);
}

.comment-item.depth-3 {
  margin-left: 36px;
  border-left: 2px solid rgba(125, 255, 196, 0.16);
}

.reply-box {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin-top: 10px;
  padding: 10px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  background: var(--surface-soft);
  animation: replyIn 0.24s ease;
}

.reply-head {
  color: var(--text-muted);
  font-size: 11px;
}

.reply-head strong {
  color: var(--text-secondary);
}

.reply-box textarea {
  width: 100%;
  height: 52px;
  padding: 9px 12px;
  border: 1px solid var(--border-strong);
  border-radius: 10px;
  outline: none;
  color: var(--input-color);
  background: var(--input-bg-color);
  font: inherit;
  font-size: 13px;
  line-height: 1.5;
  resize: none;
}

.reply-box textarea:focus {
  border-color: rgba(120, 165, 255, 0.55);
  box-shadow: 0 0 0 3px rgba(120, 165, 255, 0.12);
}

.reply-actions {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
}

.reply-submit {
  height: 32px;
  padding: 0 14px;
  border: 1px solid var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 12px;
}

.reply-submit:disabled {
  cursor: not-allowed;
  opacity: 0.45;
}

.comment-error {
  margin-right: auto;
  color: #ff9b9b;
  font-size: 12px;
}

@keyframes commentIn {
  from {
    opacity: 0;
    transform: translateY(6px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes replyIn {
  from {
    opacity: 0;
    transform: translateY(-4px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes likePop {
  0% {
    transform: scale(1);
  }
  45% {
    transform: scale(1.35);
  }
  100% {
    transform: scale(1.12);
  }
}

@media (max-width: 760px) {
  .comment-item {
    padding: 10px 12px;
  }

  .comment-avatar {
    width: 30px;
    height: 30px;
    font-size: 13px;
  }

  .comment-item.depth-2 {
    margin-left: 10px;
  }

  .comment-item.depth-3 {
    margin-left: 20px;
  }

  .comment-text {
    font-size: 12px;
  }

  .reply-box textarea {
    font-size: 16px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .comment-item,
  .reply-box,
  .comment-like.liked span {
    animation: none;
  }
}

.comment-item {
  padding: 12px 18px;
  border: 1px solid var(--border-soft);
  border-radius: 14px;
  background: var(--surface-soft);
}

.comment-item:last-child {
  border-bottom: 1px solid var(--border-soft);
}

.comment-item:hover {
  background: var(--surface-hover);
}

.comment-replies {
  margin-top: 6px;
  margin-left: 28px;
  padding-left: 16px;
  border-left: 2px solid rgba(120, 165, 255, 0.22);
}

.comment-item.depth-2,
.comment-item.depth-3 {
  margin-left: 0;
  border-left: 0;
  border-radius: 12px;
}

.comment-item.depth-2 {
  background: rgba(120, 165, 255, 0.05);
}

.comment-item.depth-3 {
  background: rgba(125, 255, 196, 0.04);
}
</style>
