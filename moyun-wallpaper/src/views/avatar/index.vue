<script setup>
import { computed, reactive, ref } from "vue";
import { ElMessage } from "element-plus";
import GalleryPagination from "@/components/GalleryPagination.vue";
import { createCardTiltHandlers } from "@/utils/cardTilt";

const { handleCardMove, resetCardTilt } = createCardTiltHandlers();

const baseAvatars = [
  {
    title: "清新绿植",
    category: "自然",
    resolution: 1024,
    downloads: 1520,
    gradient: "linear-gradient(135deg,#263e35,#6b9b88)",
    thumb: "https://picsum.photos/seed/moyun-avatar-01/600/600",
  },
  {
    title: "海边日落",
    category: "风景",
    resolution: 1024,
    downloads: 1380,
    gradient: "linear-gradient(135deg,#34414b,#b47f68)",
    thumb: "https://picsum.photos/seed/moyun-avatar-02/600/600",
  },
  {
    title: "星空少年",
    category: "动漫",
    resolution: 1024,
    downloads: 1960,
    gradient: "linear-gradient(135deg,#202b47,#7284bd)",
    thumb: "https://picsum.photos/seed/moyun-avatar-03/600/600",
  },
  {
    title: "奶油小猫",
    category: "动物",
    resolution: 800,
    downloads: 1740,
    gradient: "linear-gradient(135deg,#4a3d32,#c5a782)",
    thumb: "https://picsum.photos/seed/moyun-avatar-04/600/600",
  },
  {
    title: "赛博夜景",
    category: "游戏",
    resolution: 1024,
    downloads: 2080,
    gradient: "linear-gradient(135deg,#28243f,#8074ba)",
    thumb: "https://picsum.photos/seed/moyun-avatar-05/600/600",
  },
  {
    title: "极简留白",
    category: "极简",
    resolution: 800,
    downloads: 1260,
    gradient: "linear-gradient(135deg,#3b3935,#9e988e)",
    thumb: "https://picsum.photos/seed/moyun-avatar-06/600/600",
  },
  {
    title: "雨天街角",
    category: "城市",
    resolution: 1024,
    downloads: 1650,
    gradient: "linear-gradient(135deg,#25313f,#627a92)",
    thumb: "https://picsum.photos/seed/moyun-avatar-07/600/600",
  },
  {
    title: "山间晨雾",
    category: "自然",
    resolution: 1024,
    downloads: 1830,
    gradient: "linear-gradient(135deg,#263832,#708e84)",
    thumb: "https://picsum.photos/seed/moyun-avatar-08/600/600",
  },
  {
    title: "粉色晚霞",
    category: "风景",
    resolution: 800,
    downloads: 1490,
    gradient: "linear-gradient(135deg,#4b3741,#c493a7)",
    thumb: "https://picsum.photos/seed/moyun-avatar-09/600/600",
  },
  {
    title: "黑白漫画",
    category: "动漫",
    resolution: 1024,
    downloads: 2210,
    gradient: "linear-gradient(135deg,#26272b,#888b91)",
    thumb: "https://picsum.photos/seed/moyun-avatar-10/600/600",
  },
  {
    title: "暖色窗边",
    category: "治愈",
    resolution: 800,
    downloads: 1320,
    gradient: "linear-gradient(135deg,#45392e,#b99a73)",
    thumb: "https://picsum.photos/seed/moyun-avatar-11/600/600",
  },
  {
    title: "蓝色海洋",
    category: "自然",
    resolution: 1024,
    downloads: 1570,
    gradient: "linear-gradient(135deg,#21374a,#5d8ba8)",
    thumb: "https://picsum.photos/seed/moyun-avatar-12/600/600",
  },
];

const avatars = Array.from({ length: 36 }, (_, index) => {
  const item = baseAvatars[index % baseAvatars.length];
  return {
    ...item,
    id: index + 1,
    title: `${item.title} ${String(index + 1).padStart(2, "0")}`,
    orientation: "1:1",
  };
});

const filteredAvatars = computed(() => avatars);
const pageSize = 18;
const page = ref(1);
const pageCount = computed(() =>
  Math.ceil(filteredAvatars.value.length / pageSize),
);
const visibleAvatars = computed(() => {
  const start = (page.value - 1) * pageSize;
  return filteredAvatars.value.slice(start, start + pageSize);
});

const loadedThumbs = reactive(new Set());
const markThumbLoaded = (id) => loadedThumbs.add(id);
const handleThumbError = (event, id) => {
  markThumbLoaded(id);
  event.currentTarget.remove();
};

const openAvatar = (item) => {
  ElMessage.info(`查看头像模板：${item.title}`);
};

const changePage = (nextPage) => {
  page.value = nextPage;
  window.scrollTo({ top: 0, behavior: "smooth" });
};

</script>

<template>
  <section class="wallpaper-page avatar-page">
    <div v-if="filteredAvatars.length" class="gallery avatar">
      <article
        v-for="item in visibleAvatars"
        :key="item.id"
        class="card"
        :style="{ background: item.gradient }"
        @pointermove="handleCardMove"
        @pointerleave="resetCardTilt"
      >
        <span
          class="card-skeleton"
          :class="{ 'is-hidden': loadedThumbs.has(item.id) }"
          aria-hidden="true"
        ></span>
        <img
          :class="{ 'is-loaded': loadedThumbs.has(item.id) }"
          :src="item.thumb"
          :alt="item.title"
          loading="lazy"
          decoding="async"
          draggable="false"
          @load="markThumbLoaded(item.id)"
          @error="handleThumbError($event, item.id)"
        />
        <div class="card-hover-info">
          <span class="card-hover-tag">{{ item.category }}</span>
          <p class="card-hover-title">{{ item.title }}</p>
          <p class="card-hover-meta">
            <span class="card-hover-meta-item">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path
                  d="M12 3l2.2 5.8L20 11l-5.8 2.2L12 19l-2.2-5.8L4 11l5.8-2.2z"
                ></path>
              </svg>
              {{ item.resolution }} px
            </span>
            <span class="card-hover-meta-item">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <rect x="4" y="4" width="16" height="16" rx="2"></rect>
              </svg>
              {{ item.orientation }}
            </span>
            <span class="card-hover-meta-item">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path d="M12 4v11M7 11l5 5 5-5M5 20h14"></path>
              </svg>
              {{ item.downloads.toLocaleString() }} 下载
            </span>
          </p>
          <button
            type="button"
            class="card-hover-cta"
            @click="openAvatar(item)"
          >
            查看
          </button>
        </div>
      </article>
    </div>

    <div v-else class="filter-empty">
      暂无符合筛选条件的头像，试试调整条件或重置筛选。
    </div>

    <GalleryPagination
      :current-page="page"
      :total-pages="pageCount"
      :total-items="filteredAvatars.length"
      @change="changePage"
    />
  </section>
</template>

<style scoped>
.wallpaper-page {
  display: flex;
  flex-direction: column;
  gap: 14px;
  width: 100%;
  height: calc(100vh - 104px);
  min-height: 520px;
  padding: 0 18px 18px;
  box-sizing: border-box;
  overflow: hidden;
}

.avatar-page {
  height: auto;
  min-height: calc(100vh - 104px);
  overflow: visible;
}

.gallery {
  flex: 1;
  min-height: 0;
  display: grid;
  grid-template-rows: repeat(3, minmax(0, 1fr));
  gap: 14px;
  overflow: hidden;
}

.avatar-page .gallery {
  flex: none;
  grid-template-rows: none;
  grid-auto-rows: auto;
}

.gallery.avatar {
  grid-template-columns: repeat(6, minmax(0, 1fr));
}

.avatar-page .card {
  aspect-ratio: 1 / 1;
}

.filter-empty {
  flex: 1;
  display: grid;
  place-items: center;
  min-height: 240px;
  color: var(--text-muted);
  font-size: 13px;
  text-align: center;
}

.card {
  position: relative;
  min-width: 0;
  min-height: 0;
  overflow: hidden;
  border-radius: 14px;
  background: var(--surface-color);
  cursor: pointer;
  user-select: none;
  transform: perspective(900px) rotateX(var(--rx, 0deg))
    rotateY(var(--ry, 0deg));
  transition:
    transform 0.18s ease-out,
    box-shadow 0.25s ease,
    filter 0.3s ease;
}

.gallery:hover .card:not(:hover) {
  filter: brightness(0.72) saturate(0.86);
}

.card:hover {
  box-shadow:
    0 22px 46px var(--shadow-color),
    0 0 0 1px var(--border-strong);
}

.card img {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  pointer-events: none;
  opacity: 0;
  transition:
    opacity 0.45s ease,
    transform 0.55s cubic-bezier(0.22, 0.61, 0.36, 1);
}

.card img.is-loaded {
  opacity: 1;
}

.card:hover img {
  transform: scale(1.1)
    translate(var(--shift-x, 0px), var(--shift-y, 0px));
}

.card-skeleton {
  position: absolute;
  inset: 0;
  border-radius: inherit;
  background:
    linear-gradient(
      100deg,
      rgba(255, 255, 255, 0.02) 18%,
      rgba(255, 255, 255, 0.09) 40%,
      rgba(255, 255, 255, 0.02) 62%
    ),
    var(--surface-soft);
  background-size: 220% 100%;
  background-repeat: no-repeat;
  animation: cardShimmer 2.2s cubic-bezier(0.4, 0, 0.2, 1) infinite;
  transition: opacity 0.45s ease;
  pointer-events: none;
}

.card-skeleton.is-hidden {
  opacity: 0;
  animation: none;
}

@keyframes cardShimmer {
  0% {
    background-position:
      140% 0,
      0 0;
  }
  100% {
    background-position:
      -60% 0,
      0 0;
  }
}

.card::before {
  content: "";
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: inherit;
  background: radial-gradient(
    circle at calc(var(--mx, 0.5) * 100%) calc(var(--my, 0.5) * 100%),
    rgba(255, 255, 255, 0.22),
    transparent 55%
  );
  opacity: 0;
  transition: opacity 0.3s ease;
  pointer-events: none;
}

.card:hover::before {
  opacity: 1;
}

.card::after {
  content: "";
  position: absolute;
  top: 0;
  bottom: 0;
  left: -70%;
  z-index: 1;
  width: 55%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.18),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.65s ease;
  pointer-events: none;
}

.card:hover::after {
  left: 130%;
}

.card-hover-info {
  position: absolute;
  top: 50%;
  left: 50%;
  z-index: 3;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 7px;
  width: min(90%, 220px);
  padding: 16px 20px 14px;
  border: 1px solid var(--border-strong);
  border-radius: 18px;
  background: linear-gradient(
    160deg,
    var(--media-hover-start),
    var(--media-hover-end)
  );
  -webkit-backdrop-filter: blur(12px) saturate(130%);
  backdrop-filter: blur(12px) saturate(130%);
  box-shadow:
    0 16px 44px var(--shadow-color),
    inset 0 1px 0 var(--border-strong);
  text-align: center;
  opacity: 0;
  transform: translate(-50%, -44%) scale(0.9);
  pointer-events: none;
  transition:
    opacity 0.25s ease,
    transform 0.38s cubic-bezier(0.22, 1, 0.36, 1);
}

.card:hover .card-hover-info {
  opacity: 1;
  transform: translate(-50%, -50%) scale(1);
}

.card-hover-tag {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 3px 11px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--tag-color);
  background: linear-gradient(
    135deg,
    var(--media-tag-start),
    var(--media-tag-end)
  );
  font-size: 10px;
  font-weight: 600;
}

.card-hover-tag::before {
  content: "";
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: currentColor;
  box-shadow: 0 0 8px currentColor;
  animation: tagPulse 1.8s ease-in-out infinite;
}

@keyframes tagPulse {
  0%,
  100% {
    opacity: 1;
    transform: scale(1);
  }
  50% {
    opacity: 0.35;
    transform: scale(0.72);
  }
}

.card-hover-title {
  max-width: 100%;
  margin: 0;
  overflow: hidden;
  color: var(--text-primary-color);
  font-size: 14px;
  font-weight: 700;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-hover-meta {
  display: flex;
  align-items: center;
  justify-content: center;
  flex-wrap: wrap;
  gap: 5px 8px;
  margin: 0;
  padding-top: 7px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-secondary);
  font-size: 10px;
  white-space: nowrap;
}

.card-hover-meta-item {
  display: inline-flex;
  align-items: center;
  gap: 3px;
}

.card-hover-meta-item svg {
  width: 10px;
  height: 10px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.8;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.card-hover-cta {
  margin-top: 1px;
  padding: 4px 14px;
  border: 1px solid var(--border-strong);
  border-radius: 8px;
  color: var(--text-main);
  background: var(--surface-soft);
  font-family: inherit;
  font-size: 10px;
  font-weight: 600;
  cursor: pointer;
  pointer-events: auto;
}

.card-hover-cta:hover {
  background: var(--surface-hover);
}

html[data-theme="light"] .card-skeleton {
  background:
    linear-gradient(
      100deg,
      rgba(255, 255, 255, 0) 18%,
      rgba(255, 255, 255, 0.85) 40%,
      rgba(255, 255, 255, 0) 62%
    ),
    var(--surface-soft);
  background-size: 220% 100%;
  background-repeat: no-repeat;
}

@media (max-width: 1100px) {
  .gallery.avatar {
    grid-template-columns: repeat(4, minmax(0, 1fr));
  }
}

@media (max-width: 720px) {
  .wallpaper-page {
    padding: 0 12px 14px;
  }

  .gallery.avatar {
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 10px;
  }
}

@media (max-width: 480px) {
  .gallery.avatar {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (prefers-reduced-motion: reduce) {
  .card,
  .card img,
  .card::before,
  .card::after,
  .card-hover-info {
    transition: none;
  }

  .card {
    transform: none;
  }

  .card-hover-tag::before,
  .card-skeleton {
    animation: none;
  }
}
</style>
