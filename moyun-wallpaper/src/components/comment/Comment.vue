<script setup>
import { computed, ref, watch } from "vue";
import CommentItem from "./CommentItem.vue";

const props = defineProps({
  wallpaperId: {
    type: [Number, String],
    required: true,
  },
  comments: {
    type: Array,
    required: true,
  },
});

const emit = defineEmits(["toast"]);
const commentText = ref("");
const replyText = ref("");
const replyTargetId = ref(null);
const commentsExpanded = ref(false);
const commentError = ref("");
const replyError = ref("");
const avatarPalette = [
  "#6c8cff",
  "#f08a5d",
  "#4bbfa0",
  "#b07dff",
  "#e46c8e",
  "#5aa9e6",
];
let nextCommentId = 1000;
const nextCommentCounter = () => nextCommentId++;
const TOP_LEVEL_LIMIT = 5;

const followedAuthors = ref(
  JSON.parse(localStorage.getItem("biyu_followed") || "[]"),
);

const currentComments = computed(() => props.comments);

const flattenComments = (list, output = []) => {
  list.forEach((item) => {
    output.push(item);
    if (item.replies?.length) flattenComments(item.replies, output);
  });
  return output;
};

const commentTotal = computed(() => flattenComments(currentComments.value).length);
const hiddenTopLevelCount = computed(() =>
  Math.max(0, currentComments.value.length - TOP_LEVEL_LIMIT),
);
const visibleComments = computed(() => {
  if (commentsExpanded.value || currentComments.value.length <= TOP_LEVEL_LIMIT) {
    return currentComments.value;
  }
  return currentComments.value.slice(0, TOP_LEVEL_LIMIT);
});

const makeComment = (author, content, likes, time, level, avatarBg, to = "") => ({
  id: nextCommentCounter(),
  author,
  avatar: author.slice(0, 1),
  content,
  likes,
  liked: false,
  time,
  level,
  avatarBg,
  to,
  replies: [],
});

const toggleFollow = (author) => {
  const index = followedAuthors.value.indexOf(author);
  if (index >= 0) {
    followedAuthors.value.splice(index, 1);
    emit("toast", `已取消关注 ${author}`);
  } else {
    followedAuthors.value.push(author);
    emit("toast", `已关注 ${author}`);
  }
  localStorage.setItem("biyu_followed", JSON.stringify(followedAuthors.value));
};

const addComment = () => {
  const text = commentText.value.trim();
  if (!text) {
    commentError.value = "评论内容不能为空";
    return;
  }

  const avatarBg = avatarPalette[nextCommentCounter() % avatarPalette.length];
  currentComments.value.push(
    makeComment("游客", text, 0, "刚刚", 1, avatarBg),
  );
  commentText.value = "";
  commentError.value = "";
  emit("toast", "评论已发布");
};

const toggleCommentLike = (item) => {
  item.liked = !item.liked;
  item.likes += item.liked ? 1 : -1;
};

const startReply = (item) => {
  if (item.level >= 3) return;
  if (replyTargetId.value === item.id) {
    cancelReply();
    return;
  }
  replyTargetId.value = item.id;
  replyText.value = "";
  replyError.value = "";
};

const cancelReply = () => {
  replyTargetId.value = null;
  replyText.value = "";
  replyError.value = "";
};

const submitReply = (item) => {
  if (item.level >= 3) return;
  const text = replyText.value.trim();
  if (!text) {
    replyError.value = "回复内容不能为空";
    return;
  }

  const avatarBg = avatarPalette[nextCommentCounter() % avatarPalette.length];
  item.replies.push(
    makeComment("游客", text, 0, "刚刚", item.level + 1, avatarBg, item.author),
  );
  cancelReply();
  emit("toast", "回复已发布");
};

watch(commentText, () => {
  commentError.value = "";
});

watch(replyText, () => {
  replyError.value = "";
});

watch(
  () => props.wallpaperId,
  () => {
    commentText.value = "";
    replyText.value = "";
    replyTargetId.value = null;
    commentError.value = "";
    replyError.value = "";
    commentsExpanded.value = false;
  },
);
</script>

<template>
  <section class="comment-wrap">
    <div class="comment-head">
      <h2>评论</h2>
      <span>{{ commentTotal }}</span>
    </div>

    <div class="comment-editor">
      <span class="comment-avatar editor-avatar">游</span>
      <div class="editor-main">
        <textarea
          v-model="commentText"
          rows="2"
          maxlength="300"
          placeholder="说点什么，和作者聊聊这张壁纸"
        ></textarea>
        <div class="editor-foot">
          <span v-if="commentError" class="comment-error">
            {{ commentError }}
          </span>
          <button
            class="btn btn-primary comment-submit"
            type="button"
            :disabled="!commentText.trim()"
            @click="addComment"
          >
            发表评论
          </button>
        </div>
      </div>
    </div>

    <div v-if="visibleComments.length" class="comment-list">
      <CommentItem
        v-for="item in visibleComments"
        :key="item.id"
        :item="item"
        :followed-authors="followedAuthors"
        :reply-target-id="replyTargetId"
        :reply-text="replyText"
        :reply-error="replyError"
        @toggle-follow="toggleFollow"
        @toggle-like="toggleCommentLike"
        @start-reply="startReply"
        @cancel-reply="cancelReply"
        @submit-reply="submitReply"
        @update:reply-text="replyText = $event"
      />
    </div>

    <button
      v-if="hiddenTopLevelCount > 0"
      class="comment-expand"
      type="button"
      @click="commentsExpanded = !commentsExpanded"
    >
      <span v-if="!commentsExpanded">
        展开其余 {{ hiddenTopLevelCount }} 条评论
      </span>
      <span v-else>收起评论</span>
      <svg
        width="12"
        height="12"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="2"
        stroke-linecap="round"
        stroke-linejoin="round"
        aria-hidden="true"
      >
        <path d="m6 9 6 6 6-6"></path>
      </svg>
    </button>

    <div v-else-if="!visibleComments.length" class="comment-empty">
      <svg
        width="22"
        height="22"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="1.6"
        stroke-linecap="round"
        stroke-linejoin="round"
        aria-hidden="true"
      >
        <path d="M21 12a8 8 0 0 1-8 8H7l-4 3v-6.4A8 8 0 1 1 21 12z"></path>
      </svg>
      <p>还没有评论，来留下第一条吧</p>
    </div>
  </section>
</template>

<style scoped>
.comment-wrap {
  position: relative;
  z-index: 1;
  flex: 0 0 auto;
  width: auto;
  margin: 0 clamp(24px, 4.5vw, 88px) 18px;
  padding: 18px clamp(20px, 2.4vw, 28px) 8px;
  overflow: hidden;
  border-radius: 18px;
  background: transparent;
  isolation: isolate;
}

.comment-wrap::before {
  content: "";
  position: absolute;
  z-index: 0;
  inset: -30% -10% auto;
  height: 72%;
  background:
    radial-gradient(
      circle at 30% 30%,
      rgba(120, 165, 255, 0.06),
      transparent 60%
    ),
    radial-gradient(
      circle at 72% 58%,
      rgba(125, 255, 196, 0.04),
      transparent 62%
    );
  filter: blur(48px);
  animation: commentAurora 16s ease-in-out infinite alternate;
  pointer-events: none;
}

.comment-head,
.comment-editor,
.comment-list,
.comment-empty {
  position: relative;
  z-index: 1;
}

.comment-head {
  display: flex;
  align-items: baseline;
  gap: 10px;
  margin-bottom: 12px;
}

.comment-head h2 {
  margin: 0;
  color: var(--text-main);
  font-size: 17px;
  font-weight: 600;
}

.comment-head span {
  padding: 3px 9px;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  color: var(--text-muted);
  font-size: 12px;
}

.comment-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.comment-editor {
  display: flex;
  gap: 12px;
  margin-bottom: 16px;
  padding: 14px;
  border: 1px solid var(--border-soft);
  border-radius: 16px;
  background: var(--surface-soft);
  -webkit-backdrop-filter: blur(10px);
  backdrop-filter: blur(10px);
  transition:
    border-color 0.25s ease,
    box-shadow 0.25s ease;
}

.comment-editor:focus-within {
  border-color: rgba(120, 165, 255, 0.3);
  box-shadow: 0 0 0 3px rgba(120, 165, 255, 0.07);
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
}

.editor-avatar {
  color: #08111f;
  background: linear-gradient(135deg, #78a5ff, #7dffc4);
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.3),
    0 0 14px rgba(120, 165, 255, 0.2);
}

.editor-main {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.editor-main textarea {
  width: 100%;
  height: 60px;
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
  transition:
    border-color 0.18s ease,
    box-shadow 0.18s ease;
}

.editor-main textarea:focus {
  border-color: rgba(120, 165, 255, 0.55);
  box-shadow: 0 0 0 3px rgba(120, 165, 255, 0.12);
}

.editor-foot {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 10px;
}

.comment-error {
  margin-right: auto;
  color: #ff9b9b;
  font-size: 12px;
}

.comment-submit {
  height: 32px;
  padding: 0 16px;
  border: 1px solid var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 12px;
}

.comment-submit:disabled {
  cursor: not-allowed;
  opacity: 0.45;
}

.comment-expand {
  position: relative;
  z-index: 1;
  width: 100%;
  margin-top: 12px;
  padding: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  color: var(--text-secondary);
  background: var(--surface-soft);
  font-size: 12.5px;
  cursor: pointer;
}

.comment-expand:hover {
  border-color: var(--border-strong);
  color: var(--text-main);
  background: var(--surface-hover);
}

.comment-empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  padding: 14px 0 8px;
  color: var(--text-muted);
  font-size: 13px;
}

.comment-empty p {
  margin: 0;
}

:global(html[data-theme="light"]) .comment-wrap::before {
  background:
    radial-gradient(
      circle at 30% 30%,
      rgba(120, 165, 255, 0.04),
      transparent 60%
    ),
    radial-gradient(
      circle at 72% 58%,
      rgba(125, 255, 196, 0.03),
      transparent 62%
    );
}

@keyframes commentAurora {
  from {
    transform: translate3d(-3%, 0, 0) scale(1);
  }
  to {
    transform: translate3d(4%, 2%, 0) scale(1.08);
  }
}

@media (max-width: 760px) {
  .comment-wrap {
    margin: 0 14px 14px;
    padding: 14px 14px 6px;
    border-radius: 16px;
  }

  .comment-editor {
    gap: 10px;
    padding: 12px;
  }

  .comment-head h2 {
    font-size: 16px;
  }

  .editor-main textarea {
    font-size: 16px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .comment-wrap::before {
    animation: none;
  }
}
</style>
