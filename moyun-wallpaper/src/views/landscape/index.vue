<script setup>
import { computed, ref } from "vue";
import { useRouter } from "vue-router";
import GalleryPagination from "@/components/GalleryPagination.vue";

const router = useRouter();
const fixedWallpapers = [
  { title: "山间晨雾", category: "风景", resolution: "4K", downloads: 3286, gradient: "linear-gradient(135deg,#1f3236,#6c9b8f)", thumb: "https://picsum.photos/seed/landscape-fixed-01/900/600" },
  { title: "海岸日落", category: "风景", resolution: "2K", downloads: 2941, gradient: "linear-gradient(135deg,#263540,#b0795e)", thumb: "https://picsum.photos/seed/landscape-fixed-02/900/600" },
  { title: "都市霓虹", category: "城市", resolution: "4K", downloads: 4218, gradient: "linear-gradient(135deg,#23262f,#6b7a99)", thumb: "https://picsum.photos/seed/landscape-fixed-03/900/600" },
  { title: "雨夜街道", category: "城市", resolution: "1080P", downloads: 2864, gradient: "linear-gradient(135deg,#1b2430,#52647d)", thumb: "https://picsum.photos/seed/landscape-fixed-04/900/600" },
  { title: "纯色留白", category: "极简", resolution: "4K", downloads: 2468, gradient: "linear-gradient(135deg,#35342f,#8a857e)", thumb: "https://picsum.photos/seed/landscape-fixed-05/900/600" },
  { title: "几何光影", category: "极简", resolution: "2K", downloads: 2196, gradient: "linear-gradient(135deg,#3b3831,#998f7f)", thumb: "https://picsum.photos/seed/landscape-fixed-06/900/600" },
  { title: "夏日祭", category: "动漫", resolution: "4K", downloads: 3762, gradient: "linear-gradient(135deg,#3d3028,#c49a6c)", thumb: "https://picsum.photos/seed/landscape-fixed-07/900/600" },
  { title: "樱花列车", category: "动漫", resolution: "1080P", downloads: 2587, gradient: "linear-gradient(135deg,#4b3439,#d9a5ae)", thumb: "https://picsum.photos/seed/landscape-fixed-08/900/600" },
  { title: "雪地狐狸", category: "动物", resolution: "4K", downloads: 3014, gradient: "linear-gradient(135deg,#332c22,#a3865c)", thumb: "https://picsum.photos/seed/landscape-fixed-09/900/600" },
  { title: "窗边橘猫", category: "动物", resolution: "2K", downloads: 2733, gradient: "linear-gradient(135deg,#4a3525,#b78259)", thumb: "https://picsum.photos/seed/landscape-fixed-10/900/600" },
  { title: "赛博街区", category: "游戏", resolution: "4K", downloads: 3891, gradient: "linear-gradient(135deg,#1f2b36,#5f89a8)", thumb: "https://picsum.photos/seed/landscape-fixed-11/900/600" },
  { title: "废土黎明", category: "游戏", resolution: "1080P", downloads: 2375, gradient: "linear-gradient(135deg,#2d2925,#85705b)", thumb: "https://picsum.photos/seed/landscape-fixed-12/900/600" },
];

const wallpapers = Array.from({ length: 72 }, (_, index) => {
  const item = fixedWallpapers[index % fixedWallpapers.length];
  return {
    ...item,
    id: index + 1,
    title: `${item.title} ${String(index + 1).padStart(2, "0")}`,
    orientation: "横屏",
  };
});
const pageSize = 12;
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
  <section class="wallpaper-page landscape-page">
    <div class="gallery landscape">
      <article
        v-for="item in visibleWallpapers"
        :key="item.id"
        class="card"
        :style="{ background: item.gradient }"
        role="button"
        tabindex="0"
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
        <span class="card-badge">{{ item.resolution }}</span>
        <div class="card-hover-info" aria-hidden="true">
          <span class="card-hover-tag">{{ item.category }}</span>
          <p class="card-hover-title">{{ item.title }}</p>
          <p class="card-hover-meta">
            {{ item.resolution }} · {{ item.orientation }} ·
            {{ item.downloads.toLocaleString() }} 下载
          </p>
        </div>
        <div class="card-info">
          <div class="card-title">{{ item.title }}</div>
          <div class="card-meta">
            {{ item.resolution }} · {{ item.downloads }} 次下载
          </div>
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

.gallery {
  flex: 1;
  min-height: 0;
  display: grid;
  grid-template-rows: repeat(3, minmax(0, 1fr));
  gap: 14px;
  overflow: hidden;
}

.gallery.landscape {
  grid-template-columns: repeat(4, minmax(0, 1fr));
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
  transition:
    border-color 0.18s ease,
    box-shadow 0.18s ease;
}

.card:hover {
  box-shadow: 0 18px 40px var(--shadow-color);
}

.card img {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  pointer-events: none;
  transition: transform 0.55s cubic-bezier(0.22, 0.61, 0.36, 1);
}

.card:hover img {
  transform: scale(1.06);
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

.card-badge {
  position: absolute;
  top: 10px;
  left: 10px;
  z-index: 2;
  padding: 3px 9px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--text-primary-color);
  background: var(--media-chip-bg);
  -webkit-backdrop-filter: blur(10px);
  backdrop-filter: blur(10px);
  font-size: 10px;
  font-weight: 600;
  letter-spacing: 0.4px;
  pointer-events: none;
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

.card-info {
  position: absolute;
  right: 0;
  bottom: 0;
  left: 0;
  z-index: 2;
  padding: 10px 14px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-primary-color);
  background: var(--media-panel-bg);
  -webkit-backdrop-filter: blur(18px) saturate(140%);
  backdrop-filter: blur(18px) saturate(140%);
  opacity: 0;
  transition: opacity 0.18s ease;
}

.card:hover .card-info {
  opacity: 1;
}

.card-title {
  overflow: hidden;
  font-size: 13px;
  font-weight: 600;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-meta {
  margin-top: 3px;
  color: var(--text-secondary);
  font-size: 11px;
}
</style>
