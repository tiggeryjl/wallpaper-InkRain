<script setup>
import { computed, ref } from "vue";

const categories = [
  "全部",
  "壁纸分享",
  "桌面搭配",
  "手机美化",
  "设计交流",
  "问题求助",
];

const activeCategory = ref("全部");

const posts = [
  {
    id: 1,
    category: "壁纸分享",
    title: "分享一组近期很喜欢的山野晨雾壁纸",
    excerpt:
      "最近整理了一组偏冷色调的山野壁纸，适合喜欢安静桌面氛围的朋友。",
    author: "山那边",
    avatar: "山",
    avatarBg: "#56756f",
    time: "12 分钟前",
    comments: 18,
    views: 1240,
    tags: ["风景", "冷色调", "4K"],
    cover: "https://picsum.photos/seed/community-mountain/1000/620",
  },
  {
    id: 2,
    category: "桌面搭配",
    title: "深色桌面终于整理好了，分享一下搭配思路",
    excerpt:
      "主要用低饱和壁纸搭配简洁图标，控制在三种以内颜色，桌面看起来会更统一。",
    author: "光影诗人",
    avatar: "光",
    avatarBg: "#4e6483",
    time: "36 分钟前",
    comments: 13,
    views: 862,
    tags: ["桌面", "深色", "极简"],
    cover: "https://picsum.photos/seed/community-desk/1000/620",
  },
  {
    id: 3,
    category: "手机美化",
    title: "手机锁屏和主屏的壁纸应该怎么选？",
    excerpt:
      "想请教一下大家，锁屏和主屏用同系列壁纸好，还是选择不同风格更有层次感？",
    author: "阿岚",
    avatar: "岚",
    avatarBg: "#a56a54",
    time: "1 小时前",
    comments: 27,
    views: 608,
    tags: ["手机", "锁屏", "求助"],
    cover: "",
  },
  {
    id: 4,
    category: "设计交流",
    title: "关于壁纸留白比例的一点小经验",
    excerpt:
      "留白不是单纯把画面变空，而是给图标和文字预留视觉呼吸空间。",
    author: "像素猎人",
    avatar: "像",
    avatarBg: "#725e91",
    time: "2 小时前",
    comments: 22,
    views: 1836,
    tags: ["设计", "构图", "经验"],
    cover: "https://picsum.photos/seed/community-layout/1000/620",
  },
];

const filteredPosts = computed(() =>
  posts.filter(
    (post) =>
      activeCategory.value === "全部" ||
      post.category === activeCategory.value,
  ),
);
</script>

<template>
  <div class="community-page">
    <aside class="community-side left-side">
      <section class="placeholder-card">
        <h2>社区信息</h2>
        <div class="placeholder-lines">
          <span></span>
          <span></span>
          <span></span>
        </div>
      </section>
      <section class="placeholder-card">
        <h2>热门标签</h2>
        <div class="placeholder-tags">
          <i></i>
          <i></i>
          <i></i>
          <i></i>
        </div>
      </section>
    </aside>

    <main class="community-main">
      <nav class="community-categories" aria-label="社区分类">
        <button
          v-for="category in categories"
          :key="category"
          type="button"
          :class="{ active: activeCategory === category }"
          @click="activeCategory = category"
        >
          {{ category }}
        </button>
      </nav>

      <div class="post-list">
        <article v-for="post in filteredPosts" :key="post.id" class="post-card">
          <header class="post-head">
            <span class="post-avatar" :style="{ background: post.avatarBg }">
              {{ post.avatar }}
            </span>
            <div class="post-author">
              <strong>{{ post.author }}</strong>
              <span>{{ post.time }} · {{ post.category }}</span>
            </div>
          </header>

          <div class="post-content">
            <h3>{{ post.title }}</h3>
            <p>{{ post.excerpt }}</p>
            <img
              v-if="post.cover"
              :src="post.cover"
              :alt="post.title"
              loading="lazy"
            />
            <div class="post-tags">
              <span v-for="tag in post.tags" :key="tag">#{{ tag }}</span>
            </div>
          </div>

          <footer class="post-footer">
            <span>{{ post.comments }} 条评论</span>
            <span>{{ post.views }} 次浏览</span>
          </footer>
        </article>
      </div>
    </main>

    <aside class="community-side right-side">
      <section class="placeholder-card">
        <h2>社区公告</h2>
        <div class="placeholder-lines">
          <span></span>
          <span></span>
          <span></span>
        </div>
      </section>
      <section class="placeholder-card">
        <h2>推荐用户</h2>
        <div class="placeholder-users">
          <span></span>
          <span></span>
          <span></span>
        </div>
      </section>
    </aside>
  </div>
</template>

<style scoped>
.community-page {
  width: 100%;
  max-width: none;
  margin: 0 auto;
  padding: 18px 10% 48px;
  box-sizing: border-box;
  display: grid;
  grid-template-columns: minmax(160px, 1fr) minmax(0, 860px) minmax(160px, 1fr);
  align-items: start;
  gap: 18px;
  color: var(--text-main);
}

.community-side {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.placeholder-card,
.post-card {
  border: 1px solid var(--border-soft);
  border-radius: 17px;
  background: var(--surface-soft);
  box-shadow: inset 0 1px 0 var(--border-soft);
}

.placeholder-card {
  padding: 17px;
}

.placeholder-card h2 {
  margin: 0 0 15px;
  color: var(--text-secondary);
  font-size: 13px;
  font-weight: 600;
}

.placeholder-lines,
.placeholder-users {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.placeholder-lines span,
.placeholder-tags i,
.placeholder-users span {
  display: block;
  border-radius: 8px;
  background: var(--surface-hover);
}

.placeholder-lines span {
  height: 10px;
}

.placeholder-lines span:nth-child(2) {
  width: 78%;
}

.placeholder-lines span:nth-child(3) {
  width: 58%;
}

.placeholder-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.placeholder-tags i {
  width: 64px;
  height: 24px;
}

.placeholder-tags i:nth-child(2) {
  width: 84px;
}

.placeholder-users span {
  height: 38px;
}

.community-main {
  min-width: 0;
}

.community-categories {
  display: flex;
  align-items: center;
  gap: 4px;
  margin-bottom: 14px;
  padding: 6px;
  overflow-x: auto;
  border: 1px solid var(--border-soft);
  border-radius: 15px;
  background: var(--surface-soft);
  scrollbar-width: none;
}

.community-categories::-webkit-scrollbar {
  display: none;
}

.community-categories button {
  height: 34px;
  padding: 0 13px;
  flex: 0 0 auto;
  border: 0;
  border-radius: 9px;
  color: var(--text-muted);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
}

.community-categories button:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.community-categories button.active {
  color: var(--button-text);
  background: var(--button-bg);
  font-weight: 600;
}

.post-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.post-card {
  padding: 18px;
}

.post-head {
  display: flex;
  align-items: center;
  gap: 9px;
}

.post-avatar {
  width: 34px;
  height: 34px;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  border-radius: 50%;
  color: #ffffff;
  font-size: 13px;
  font-weight: 600;
}

.post-author {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.post-author strong {
  color: var(--text-secondary);
  font-size: 12px;
}

.post-author span,
.post-footer {
  color: var(--text-muted);
  font-size: 10px;
}

.post-content {
  padding-left: 43px;
}

.post-content h3 {
  margin: 13px 0 7px;
  color: var(--text-main);
  font-size: 16px;
  line-height: 1.5;
}

.post-content p {
  margin: 0;
  color: var(--text-secondary);
  font-size: 12px;
  line-height: 1.75;
}

.post-content img {
  display: block;
  width: 100%;
  margin-top: 13px;
  aspect-ratio: 16 / 7;
  border-radius: 13px;
  object-fit: cover;
}

.post-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 12px;
}

.post-tags span {
  padding: 3px 8px;
  border-radius: 7px;
  color: var(--tag-color);
  background: var(--tag-bg);
  font-size: 10px;
}

.post-footer {
  display: flex;
  gap: 16px;
  margin: 14px 0 0 43px;
  padding-top: 12px;
  border-top: 1px solid var(--border-soft);
}

@media (max-width: 1050px) {
  .community-page {
    grid-template-columns: 190px minmax(0, 1fr);
  }

  .right-side {
    grid-column: 1 / -1;
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 760px) {
  .community-page {
    padding: 12px 12px 36px;
    grid-template-columns: 1fr;
  }

  .left-side,
  .right-side {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .right-side {
    grid-column: auto;
  }

  .post-content,
  .post-footer {
    padding-left: 0;
    margin-left: 0;
  }
}

@media (max-width: 520px) {
  .left-side,
  .right-side {
    grid-template-columns: 1fr;
  }
}
</style>
