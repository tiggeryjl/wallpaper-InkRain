<script setup>
import { computed, ref } from "vue";
import { useRouter } from "vue-router";
import GalleryPagination from "@/components/GalleryPagination.vue";
import { createCardTiltHandlers } from "@/utils/cardTilt";

const router = useRouter();
const { handleCardMove, resetCardTilt } = createCardTiltHandlers();
const fixedWallpapers = [
  {
    title: "星空银河",
    category: "风景",
    resolution: "4K",
    downloads: 3126,
    gradient: "linear-gradient(135deg,#1e2735,#536b8f)",
    thumb: "https://picsum.photos/seed/portrait-fixed-01/600/900",
  },
  {
    title: "湖泊倒影",
    category: "风景",
    resolution: "2K",
    downloads: 2738,
    gradient: "linear-gradient(135deg,#1f3236,#6c9b8f)",
    thumb: "https://picsum.photos/seed/portrait-fixed-02/600/900",
  },
  {
    title: "森林晨光",
    category: "风景",
    resolution: "1080P",
    downloads: 2419,
    gradient: "linear-gradient(135deg,#223129,#6d8a70)",
    thumb: "https://picsum.photos/seed/portrait-fixed-03/600/900",
  },
  {
    title: "天际线",
    category: "城市",
    resolution: "4K",
    downloads: 3347,
    gradient: "linear-gradient(135deg,#23262f,#6b7a99)",
    thumb: "https://picsum.photos/seed/portrait-fixed-04/600/900",
  },
  {
    title: "地铁站台",
    category: "城市",
    resolution: "2K",
    downloads: 2296,
    gradient: "linear-gradient(135deg,#292730,#656878)",
    thumb: "https://picsum.photos/seed/portrait-fixed-05/600/900",
  },
  {
    title: "老城巷口",
    category: "城市",
    resolution: "1080P",
    downloads: 2134,
    gradient: "linear-gradient(135deg,#3c3127,#8a7563)",
    thumb: "https://picsum.photos/seed/portrait-fixed-06/600/900",
  },
  {
    title: "一线天",
    category: "极简",
    resolution: "4K",
    downloads: 2891,
    gradient: "linear-gradient(135deg,#35342f,#8a857e)",
    thumb: "https://picsum.photos/seed/portrait-fixed-07/600/900",
  },
  {
    title: "静物微光",
    category: "极简",
    resolution: "2K",
    downloads: 2265,
    gradient: "linear-gradient(135deg,#3b3831,#998f7f)",
    thumb: "https://picsum.photos/seed/portrait-fixed-08/600/900",
  },
  {
    title: "线条构成",
    category: "极简",
    resolution: "1080P",
    downloads: 1987,
    gradient: "linear-gradient(135deg,#303338,#787d83)",
    thumb: "https://picsum.photos/seed/portrait-fixed-09/600/900",
  },
  {
    title: "天空之城",
    category: "动漫",
    resolution: "4K",
    downloads: 3648,
    gradient: "linear-gradient(135deg,#3d3028,#c49a6c)",
    thumb: "https://picsum.photos/seed/portrait-fixed-10/600/900",
  },
  {
    title: "雨后天台",
    category: "动漫",
    resolution: "2K",
    downloads: 2471,
    gradient: "linear-gradient(135deg,#344252,#8ba2bb)",
    thumb: "https://picsum.photos/seed/portrait-fixed-11/600/900",
  },
  {
    title: "海边少年",
    category: "动漫",
    resolution: "1080P",
    downloads: 2318,
    gradient: "linear-gradient(135deg,#2b414d,#8ab1bd)",
    thumb: "https://picsum.photos/seed/portrait-fixed-12/600/900",
  },
  {
    title: "林间鹿影",
    category: "动物",
    resolution: "4K",
    downloads: 2782,
    gradient: "linear-gradient(135deg,#332c22,#a3865c)",
    thumb: "https://picsum.photos/seed/portrait-fixed-13/600/900",
  },
  {
    title: "海鸥掠影",
    category: "动物",
    resolution: "2K",
    downloads: 2175,
    gradient: "linear-gradient(135deg,#293943,#7391a1)",
    thumb: "https://picsum.photos/seed/portrait-fixed-14/600/900",
  },
  {
    title: "草原奔马",
    category: "动物",
    resolution: "1080P",
    downloads: 2034,
    gradient: "linear-gradient(135deg,#3b392b,#8e8a65)",
    thumb: "https://picsum.photos/seed/portrait-fixed-15/600/900",
  },
  {
    title: "像素森林",
    category: "游戏",
    resolution: "4K",
    downloads: 3196,
    gradient: "linear-gradient(135deg,#1f2b36,#5f89a8)",
    thumb: "https://picsum.photos/seed/portrait-fixed-16/600/900",
  },
  {
    title: "魔法遗迹",
    category: "游戏",
    resolution: "2K",
    downloads: 2563,
    gradient: "linear-gradient(135deg,#292337,#6f5f91)",
    thumb: "https://picsum.photos/seed/portrait-fixed-17/600/900",
  },
  {
    title: "深海基地",
    category: "游戏",
    resolution: "1080P",
    downloads: 2281,
    gradient: "linear-gradient(135deg,#14303f,#5f89a8)",
    thumb: "https://picsum.photos/seed/portrait-fixed-18/600/900",
  },
];

const wallpapers = Array.from({ length: 72 }, (_, index) => {
  const item = fixedWallpapers[index % fixedWallpapers.length];
  return {
    ...item,
    id: 1001 + index,
    title: `${item.title} ${String(index + 1).padStart(2, "0")}`,
    orientation: "竖屏",
  };
});
const pageSize = 18;
const page = ref(1);
const pageCount = computed(() => Math.ceil(wallpapers.length / pageSize));
const visibleWallpapers = computed(() => {
  const start = (page.value - 1) * pageSize;
  return wallpapers.slice(start, start + pageSize);
});

const openWallpaper = (item) => {
  router.push({ name: "wallpaper", params: { id: item.id } });
};
</script>

<template>
  <section class="wallpaper-page portrait-page">
    <div class="gallery portrait">
      <article
        v-for="item in visibleWallpapers"
        :key="item.id"
        class="card"
        :style="{ background: item.gradient }"
        role="button"
        tabindex="0"
        @pointermove="handleCardMove"
        @pointerleave="resetCardTilt"
        @click="openWallpaper(item)"
        @keydown.enter.prevent="openWallpaper(item)"
      >
        <img
          :src="item.thumb"
          :alt="item.title"
          loading="lazy"
          draggable="false"
          @error="$event.currentTarget.remove()"
        />
        <div class="card-hover-info" aria-hidden="true">
          <span class="card-hover-tag">{{ item.category }}</span>
          <p class="card-hover-title">{{ item.title }}</p>
          <p class="card-hover-meta">
            {{ item.resolution }} · {{ item.orientation }} ·
            {{ item.downloads.toLocaleString() }} 下载
          </p>
        </div>
      </article>
    </div>

    <GalleryPagination
      :current-page="page"
      :total-pages="pageCount"
      :total-items="wallpapers.length"
      @change="page = $event"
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

.portrait-page {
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

.gallery.portrait {
  grid-template-columns: repeat(6, minmax(0, 1fr));
}

.portrait-page .gallery {
  flex: none;
  grid-template-rows: none;
  grid-auto-rows: auto;
}

.portrait-page .card {
  aspect-ratio: 3 / 4;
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
    transform 0.16s ease-out,
    box-shadow 0.22s ease,
    filter 0.3s ease;
}

.card:hover {
  box-shadow:
    0 22px 48px var(--shadow-color),
    0 0 0 1px var(--border-strong);
}

.gallery:hover .card:not(:hover) {
  filter: brightness(0.76) saturate(0.88);
}

.card::before {
  content: "";
  position: absolute;
  inset: 0;
  z-index: 1;
  border-radius: inherit;
  background: radial-gradient(
    circle at calc(var(--mx, 0.5) * 100%) calc(var(--my, 0.5) * 100%),
    rgba(255, 255, 255, 0.24),
    transparent 56%
  );
  opacity: 0;
  transition: opacity 0.25s ease;
  pointer-events: none;
}

.card:hover::before {
  opacity: 1;
}

.card img {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  pointer-events: none;
  transition: transform 0.28s cubic-bezier(0.22, 0.61, 0.36, 1);
}

.card:hover img {
  transform: scale(1.08)
    translate(var(--shift-x, 0px), var(--shift-y, 0px));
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
  gap: 8px;
  max-width: 86%;
  padding: 18px 26px 16px;
  border: 1px solid var(--border-strong);
  border-radius: 18px;
  background: linear-gradient(
    160deg,
    var(--media-hover-start),
    var(--media-hover-end)
  );
  box-shadow:
    0 12px 40px var(--shadow-color),
    inset 0 1px 0 var(--border-strong);
  text-align: center;
  opacity: 0;
  transform: translate(-50%, -46%) scale(0.94);
  transition:
    opacity 0.22s ease,
    transform 0.22s ease,
    box-shadow 0.22s ease;
  pointer-events: none;
}

.card:hover .card-hover-info {
  opacity: 1;
  transform: translate(-50%, -50%) scale(1);
}

.card-hover-tag {
  padding: 3px 12px;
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
  letter-spacing: 0.1em;
}

.card-hover-title {
  max-width: 100%;
  margin: 0;
  overflow: hidden;
  color: var(--text-primary-color);
  font-size: 15px;
  font-weight: 700;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-hover-meta {
  margin: 0;
  padding-top: 6px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-secondary);
  font-size: 11px;
  letter-spacing: 0.05em;
  white-space: nowrap;
}

.card:hover {
  opacity: 1;
}
</style>
