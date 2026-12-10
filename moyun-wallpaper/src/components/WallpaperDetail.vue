<script setup>
import { computed, ref, watch, nextTick } from "vue";
import { useRoute, useRouter } from "vue-router";
import Comment from "./comment/Comment.vue";

const route = useRoute();
const router = useRouter();
const imageError = ref(false);
const following = ref(false);
const device = ref("desktop");

const devices = [
  { key: "desktop", label: "电脑", caption: "本机屏幕" },
  { key: "laptop", label: "笔记本", caption: "笔记本电脑" },
  { key: "tablet", label: "平板", caption: "平板电脑" },
  { key: "phone", label: "手机", caption: "手机屏幕" },
  { key: "ultrawide", label: "带鱼屏", caption: "带鱼屏" },
];

const currentDevice = computed(() => {
  if (device.value === "custom") {
    return { key: "custom", label: "自定义", caption: "自定义尺寸" };
  }
  return devices.find((item) => item.key === device.value) || devices[0];
});

const wallpaper = ref({
  id: 1,
  title: "山间晨雾",
  category: "风景",
  orientation: "横屏",
  resolution: "4K",
  downloads: 3286,
  size: "6.8 MB",
  published: "2026-12-10",
  likes: 486,
  liked: false,
  gradient: "linear-gradient(135deg, #1f3236, #6c9b8f)",
  seed: "moyun-fixed-detail",
  thumb: "https://picsum.photos/seed/moyun-fixed-detail/1600/1000",
  full: "https://picsum.photos/seed/moyun-fixed-detail/3200/2000",
  animated: false,
  anim: null,
  author: "壁屿编辑部",
  isOfficial: true,
  authorAvatar: "屿",
  authorAvatarBg: "linear-gradient(135deg, #3b4149, #15171b)",
  authorStats: "粉丝 1.2万 · 收藏 326 · 获赞 1.7万",
  authorSign: "用一张壁纸，换一种心情。",
});
const initialWallpaper = wallpaper.value;

const fixedComments = ref([
  {
    id: 101,
    author: "星野",
    avatar: "星",
    avatarBg: "#6c8cff",
    content: "这张壁纸的色彩很舒服，锁屏和桌面都很好看。",
    likes: 18,
    liked: false,
    time: "2 小时前",
    level: 1,
    to: "",
    replies: [
      {
        id: 102,
        author: "壁屿编辑部",
        avatar: "屿",
        avatarBg: "#3b62d9",
        content: "感谢支持，后续会继续更新同系列壁纸。",
        likes: 6,
        liked: false,
        time: "1 小时前",
        level: 2,
        to: "星野",
        replies: [],
      },
    ],
  },
  {
    id: 103,
    author: "阿岚",
    avatar: "岚",
    avatarBg: "#f08a5d",
    content: "山里的雾气很有层次，适合做宽屏桌面。",
    likes: 9,
    liked: false,
    time: "昨天",
    level: 1,
    to: "",
    replies: [],
  },
  {
    id: 104,
    author: "云间客",
    avatar: "云",
    avatarBg: "#4bbfa0",
    content: "收藏了，配色很高级。",
    likes: 7,
    liked: false,
    time: "3 小时前",
    level: 1,
    to: "",
    replies: [],
  },
]);

const similar = [
  {
    id: 2,
    title: "海岸日落",
    orientation: "横屏",
    resolution: "4K",
    downloads: 2841,
    thumb: "https://picsum.photos/seed/similar-coast/800/500",
  },
  {
    id: 3,
    title: "森林晨光",
    orientation: "横屏",
    resolution: "2K",
    downloads: 2156,
    thumb: "https://picsum.photos/seed/similar-forest/800/500",
  },
  {
    id: 4,
    title: "雪原寂静",
    orientation: "横屏",
    resolution: "4K",
    downloads: 1988,
    thumb: "https://picsum.photos/seed/similar-snow/800/500",
  },
  {
    id: 5,
    title: "湖泊倒影",
    orientation: "横屏",
    resolution: "1080P",
    downloads: 1762,
    thumb: "https://picsum.photos/seed/similar-lake/800/500",
  },
];

const popular = [
  {
    id: 21,
    title: "都市霓虹",
    orientation: "横屏",
    resolution: "4K",
    downloads: 8236,
    thumb: "https://picsum.photos/seed/popular-city/800/500",
  },
  {
    id: 22,
    title: "星空银河",
    orientation: "横屏",
    resolution: "4K",
    downloads: 7642,
    thumb: "https://picsum.photos/seed/popular-stars/800/500",
  },
  {
    id: 23,
    title: "雨夜街道",
    orientation: "竖屏",
    resolution: "2K",
    downloads: 6984,
    thumb: "https://picsum.photos/seed/popular-rain/800/500",
  },
  {
    id: 24,
    title: "夏日祭",
    orientation: "竖屏",
    resolution: "4K",
    downloads: 6421,
    thumb: "https://picsum.photos/seed/popular-summer/800/500",
  },
];

const recErrors = ref({});
const onRecError = (id) => {
  recErrors.value[id] = true;
};

const openRecommendation = (item) => {
  router.push({ name: "wallpaper", params: { id: item.id } });
};

const recommendationDetails = [...similar, ...popular].map((item, index) => ({
  ...initialWallpaper,
  id: item.id,
  title: item.title,
  orientation: item.orientation,
  resolution: item.resolution,
  downloads: item.downloads,
  size: `${(3.8 + index * 0.4).toFixed(1)} MB`,
  likes: 120 + index * 37,
  liked: false,
  gradient:
    index % 2 === 0
      ? "linear-gradient(135deg, #23262f, #6b7a99)"
      : "linear-gradient(135deg, #1f3236, #6c9b8f)",
  seed: `recommend-${item.id}`,
  thumb: item.thumb,
  full: `https://picsum.photos/seed/recommend-${item.id}/1600/1000`,
  published: `2026-11-${String((index % 20) + 1).padStart(2, "0")}`,
  author: index % 2 === 0 ? "壁屿编辑部" : "光影诗人",
  isOfficial: index % 2 === 0,
  authorAvatar: index % 2 === 0 ? "屿" : "光",
  authorAvatarBg:
    index % 2 === 0
      ? "linear-gradient(135deg, #3b4149, #15171b)"
      : "linear-gradient(135deg, #9d6b3d, #2d2117)",
}));

const fixedDetailWallpapers = [initialWallpaper, ...recommendationDetails];

watch(
  () => route.params.id,
  (id) => {
    const matched = fixedDetailWallpapers.find(
      (item) => item.id === Number(id),
    );
    wallpaper.value = matched || initialWallpaper;
    imageError.value = false;
  },
  { immediate: true },
);

const mixHex = (first, second, weight) => {
  const a = parseInt(first.slice(1), 16);
  const b = parseInt(second.slice(1), 16);
  const channels = [16, 8, 0].map((shift) => {
    const from = (a >> shift) & 255;
    const to = (b >> shift) & 255;
    return Math.round(from + (to - from) * weight);
  });

  return `#${channels
    .map((channel) => channel.toString(16).padStart(2, "0"))
    .join("")}`;
};

const palette = computed(() => {
  if (!wallpaper.value) return [];

  const colors = wallpaper.value.gradient.match(/#[0-9a-fA-F]{6}/g) || [
    "#3b4a5a",
    "#14181e",
  ];
  const first = colors[0];
  const second = colors[1] || first;

  return [
    { color: first, pct: 43 },
    { color: second, pct: 29 },
    { color: mixHex(first, second, 0.55), pct: 23 },
    { color: mixHex(first, "#ffffff", 0.75), pct: 5 },
  ];
});

const pageBackgroundStyle = computed(() => {
  if (!wallpaper.value) return {};

  return {
    backgroundImage: `url("${wallpaper.value.thumb}")`,
  };
});

watch(
  wallpaper,
  (value) => {
    if (!value) return;
    device.value = value.orientation === "竖屏" ? "phone" : "desktop";
  },
  { immediate: true },
);

const goBack = () => {
  router.replace({ name: "landscape" });
};

const showToast = (message) => {
  console.info(message);
};

const rewardOpen = ref(false);
const rewardDone = ref(false);
const rewardOptions = [2, 5, 10, 20];
const rewardAmount = ref(5);
const rewardCustom = ref(false);
const rewardCustomValue = ref("");
const rewardChannel = ref("wechat");
const rewardError = ref("");
const rewardedAmount = ref(0);

const rewardTotal = computed(() => {
  return rewardCustom.value
    ? Number(rewardCustomValue.value) || 0
    : rewardAmount.value;
});

const openReward = () => {
  rewardOpen.value = true;
  rewardDone.value = false;
  rewardAmount.value = 5;
  rewardCustom.value = false;
  rewardCustomValue.value = "";
  rewardChannel.value = "wechat";
  rewardError.value = "";
};

const closeReward = () => {
  rewardOpen.value = false;
};

const pickReward = (amount) => {
  rewardAmount.value = amount;
  rewardCustom.value = false;
  rewardError.value = "";
};

const pickCustomReward = () => {
  rewardCustom.value = !rewardCustom.value;
  rewardError.value = "";
};
/* ---------------- 自定义裁剪 ---------------- */
const cropOpen = ref(false);
const cropStageEl = ref(null);
const cropNaturalW = ref(0);
const cropNaturalH = ref(0);
const stageAspect = ref(16 / 9);
const cropX = ref(0.08);
const cropY = ref(0.08);
const cropW = ref(0.84);
const cropH = ref(0.84);
const cropRatio = ref("free");
const cropOutW = ref(1920);
const cropOutH = ref(1080);
let cropDragMode = null;
let cropStart = null;
const cropRatios = [
  { key: "free", label: "自由", a: 0 },
  { key: "1:1", label: "1:1", a: 1 },
  { key: "4:3", label: "4:3", a: 4 / 3 },
  { key: "16:9", label: "16:9", a: 16 / 9 },
  { key: "9:16", label: "9:16", a: 9 / 16 },
  { key: "3:2", label: "3:2", a: 3 / 2 },
  { key: "2:3", label: "2:3", a: 2 / 3 },
  { key: "original", label: "原图", a: 0 },
];

const cropBoxStyle = computed(() => {
  return {
    left: cropX.value * 100 + "%",
    top: cropY.value * 100 + "%",
    width: cropW.value * 100 + "%",
    height: cropH.value * 100 + "%",
  };
});

const cropStageStyle = computed(() => {
  return { aspectRatio: stageAspect.value };
});

const openCropper = () => {
  cropOpen.value = true;
  cropRatio.value = "free";
  nextTick(() => {
    window.addEventListener("mousemove", onCropMove);
    window.addEventListener("mouseup", onCropEnd);
    window.addEventListener("touchmove", onCropMove, { passive: false });
    window.addEventListener("touchend", onCropEnd);
    if (wallpaper.value) {
      const img = document.querySelector(".crop-img");
      if (img && img.complete && img.naturalWidth) {
        cropNaturalW.value = img.naturalWidth;
        cropNaturalH.value = img.naturalHeight;
        stageAspect.value = img.naturalWidth / img.naturalHeight;
        initCropBox();
      } else if (img) {
        img.addEventListener(
          "load",
          () => {
            cropNaturalW.value = img.naturalWidth;
            cropNaturalH.value = img.naturalHeight;
            stageAspect.value = img.naturalWidth / img.naturalHeight;
            initCropBox();
          },
          { once: true },
        );
      }
    }
  });
};

const closeCropper = () => {
  cropOpen.value = false;
  window.removeEventListener("mousemove", onCropMove);
  window.removeEventListener("mouseup", onCropEnd);
  window.removeEventListener("touchmove", onCropMove);
  window.removeEventListener("touchend", onCropEnd);
  device.value = currentDevice.value.key;
};

const onCropImageLoad = (e) => {
  const img = e.target;
  cropNaturalW.value = img.naturalWidth;
  cropNaturalH.value = img.naturalHeight;
  stageAspect.value = img.naturalWidth / img.naturalHeight;
  if (cropOpen.value) initCropBox();
};

const resolveCropAspect = (key) => {
  if (key === "original") {
    if (cropNaturalW.value && cropNaturalH.value)
      return cropNaturalW.value / cropNaturalH.value;
    return 16 / 9;
  }
  const r = cropRatios.find((x) => {
    return x.key === key;
  });
  return r && r.a ? r.a : 0;
};

const initCropBox = () => {
  cropX.value = 0.08;
  cropY.value = 0.08;
  cropW.value = 0.84;
  cropH.value = 0.84;
  if (cropRatio.value !== "free") {
    const ar = resolveCropAspect(cropRatio.value);
    if (ar) applyCropRatio(ar);
  }
  clampCropBox();
  resetCropOut();
};

const setCropRatio = (key) => {
  cropRatio.value = key;
  if (key === "free") return;
  const ar = resolveCropAspect(key);
  if (ar) applyCropRatio(ar);
  resetCropOut();
};

const applyCropRatio = (ratio) => {
  const cx = cropX.value + cropW.value / 2;
  const cy = cropY.value + cropH.value / 2;
  let nw, nh;
  const nhA = cropW.value / ratio;
  const nwB = cropH.value * ratio;
  if (nhA <= 1.0 && nhA <= cropH.value * 1.2) {
    nw = cropW.value;
    nh = nhA;
  } else if (nwB <= 1.0 && nwB <= cropW.value * 1.2) {
    nw = nwB;
    nh = cropH.value;
  } else {
    if (ratio >= 1) {
      nw = 1;
      nh = 1 / ratio;
    } else {
      nh = 1;
      nw = ratio;
    }
  }
  if (nw > 1) {
    nw = 1;
    nh = 1 / ratio;
  }
  if (nh > 1) {
    nh = 1;
    nw = ratio;
  }
  cropW.value = nw;
  cropH.value = nh;
  cropX.value = Math.max(0, Math.min(1 - nw, cx - nw / 2));
  cropY.value = Math.max(0, Math.min(1 - nh, cy - nh / 2));
  clampCropBox();
};

const clampCropBox = () => {
  cropW.value = Math.max(0.05, Math.min(1, cropW.value));
  cropH.value = Math.max(0.05, Math.min(1, cropH.value));
  cropW.value = Math.min(cropW.value, 1 - cropX.value);
  cropH.value = Math.min(cropH.value, 1 - cropY.value);
  cropX.value = Math.max(0, Math.min(1 - cropW.value, cropX.value));
  cropY.value = Math.max(0, Math.min(1 - cropH.value, cropY.value));
};

const stagePx = (evt) => {
  const stage = cropStageEl.value;
  if (!stage) return { x: 0, y: 0, w: 1, h: 1 };
  const rect = stage.getBoundingClientRect();
  const t =
    evt.touches && evt.touches[0]
      ? evt.touches[0]
      : evt.changedTouches && evt.changedTouches[0]
        ? evt.changedTouches[0]
        : evt;
  return {
    x: Math.max(0, Math.min(rect.width, t.clientX - rect.left)),
    y: Math.max(0, Math.min(rect.height, t.clientY - rect.top)),
    w: rect.width,
    h: rect.height,
  };
};

const startCropDrag = (evt) => {
  cropDragMode = "box";
  cropStart = {
    px: stagePx(evt),
    x: cropX.value,
    y: cropY.value,
    w: cropW.value,
    h: cropH.value,
  };
};

const startHandleDrag = (evt, dir) => {
  cropDragMode = dir;
  cropStart = {
    px: stagePx(evt),
    x: cropX.value,
    y: cropY.value,
    w: cropW.value,
    h: cropH.value,
    ratio: cropRatio.value,
  };
};

const onCropMove = (evt) => {
  if (!cropStart || !cropDragMode) return;
  evt.preventDefault && evt.preventDefault();
  const p = stagePx(evt);
  const dx = (p.x - cropStart.px.x) / (cropStart.px.w || 1);
  const dy = (p.y - cropStart.px.y) / (cropStart.px.h || 1);
  let nx = cropStart.x,
    ny = cropStart.y,
    nw = cropStart.w,
    nh = cropStart.h;

  if (cropDragMode === "box") {
    nx = cropStart.x + dx;
    ny = cropStart.y + dy;
  } else {
    const dir = cropDragMode;
    const isFree = cropStart.ratio === "free";

    if (dir.indexOf("w") !== -1) {
      nw = cropStart.w - dx;
      nx = cropStart.x + dx;
    }
    if (dir.indexOf("e") !== -1) {
      nw = cropStart.w + dx;
    }
    if (dir.indexOf("n") !== -1) {
      nh = cropStart.h - dy;
      ny = cropStart.y + dy;
    }
    if (dir.indexOf("s") !== -1) {
      nh = cropStart.h + dy;
    }

    if (!isFree) {
      const ar = resolveCropAspect(cropStart.ratio);
      if (ar) {
        const mainHoriz = Math.abs(dx) >= Math.abs(dy);
        if (mainHoriz) {
          nh = nw / ar;
          if (dir.indexOf("n") !== -1) ny = cropStart.y + cropStart.h - nh;
        } else {
          nw = nh * ar;
          if (dir.indexOf("w") !== -1) nx = cropStart.x + cropStart.w - nw;
        }
      }
    }
  }

  if (nw < 0.05) {
    nw = 0.05;
    if (cropDragMode !== "box") nx = cropStart.x + cropStart.w - nw;
  }
  if (nh < 0.05) {
    nh = 0.05;
    if (cropDragMode !== "box") ny = cropStart.y + cropStart.h - nh;
  }

  cropX.value = nx;
  cropY.value = ny;
  cropW.value = nw;
  cropH.value = nh;
  clampCropBox();
  resetCropOut();
};

const onCropEnd = () => {
  cropDragMode = null;
  cropStart = null;
};

const resetCropOut = () => {
  if (!cropNaturalW.value || !cropNaturalH.value) return;
  // stage 和图片同比例，百分比直接乘原图尺寸
  cropOutW.value = Math.max(100, Math.round(cropW.value * cropNaturalW.value));
  cropOutH.value = Math.max(100, Math.round(cropH.value * cropNaturalH.value));
};

const clampCropOut = () => {
  cropOutW.value = Math.max(
    100,
    Math.min(16384, Math.round(cropOutW.value || 100)),
  );
  cropOutH.value = Math.max(
    100,
    Math.min(16384, Math.round(cropOutH.value || 100)),
  );
};

const handleCropEsc = (e) => {
  if (e.key === "Escape" && cropOpen.value) closeCropper();
};
watch(cropOpen, (open) => {
  if (open) {
    window.addEventListener("keydown", handleCropEsc);
  } else {
    window.removeEventListener("keydown", handleCropEsc);
  }
});
</script>
<template>
  <div ref="pageEl" class="detail-page">
    <div
      class="detail-background"
      :style="pageBackgroundStyle"
      aria-hidden="true"
    ></div>
    <div v-if="wallpaper" class="detail-main">
      <div class="monitor-stage">
        <div class="preview-area">
          <div class="monitor" :class="'device--' + device">
            <div class="monitor-screen">
              <div class="monitor-display">
                <img
                  v-if="!imageError"
                  class="monitor-img"
                  :key="'preview-' + wallpaper.id"
                  :src="wallpaper.thumb"
                  :alt="wallpaper.title"
                  decoding="async"
                  fetchpriority="high"
                  draggable="false"
                  @error="imageError = true"
                />
                <div
                  v-else
                  class="fallback"
                  :style="{ background: wallpaper.gradient }"
                >
                  {{ wallpaper.title }}
                </div>
              </div>
              <span
                v-if="device === 'desktop' || device === 'ultrawide'"
                class="monitor-led"
              ></span>
              <span v-if="device === 'phone'" class="phone-notch"></span>
            </div>
            <template v-if="device === 'desktop' || device === 'ultrawide'">
              <div class="monitor-neck"></div>
              <div class="monitor-base"></div>
            </template>
            <div v-if="device === 'laptop'" class="laptop-base"></div>
          </div>
          <p class="monitor-caption">
            按{{ currentDevice.caption }}预览 · {{ wallpaper.resolution }} ·
            {{ wallpaper.orientation }}
          </p>
        </div>
        <div class="device-dock">
          <button
            v-for="d in devices"
            :key="d.key"
            :class="{ active: device === d.key }"
            @click="device = d.key"
          >
            {{ d.label }}
          </button>
          <button
            class="dock-custom"
            :class="{ active: device === 'custom' }"
            @click="openCropper"
          >
            自定义
          </button>
        </div>
      </div>

      <div class="info-panel">
        <div class="side-scroll">
          <div class="info-head">
            <h1 class="detail-title">{{ wallpaper.title }}</h1>
            <div class="tag-list">
              <span>{{ wallpaper.category }}</span>
              <span>{{ wallpaper.orientation }}</span>
              <span>{{ wallpaper.resolution }}</span>
            </div>
          </div>

          <div class="info-grid">
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path
                  d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z"
                ></path>
              </svg>
              <span>分类</span>
              <strong>{{ wallpaper.category }}</strong>
            </div>
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path d="M3 5h18v12H3zM8 21h8M12 17v4"></path>
              </svg>
              <span>分辨率</span>
              <strong>{{ wallpaper.resolution }}</strong>
            </div>
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path
                  d="M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3-3.6 3-8 3-8-1.3-8-3zM4 6v12c0 1.7 3.6 3 8 3s8-1.3 8-3V6"
                ></path>
              </svg>
              <span>大小</span>
              <strong>{{ wallpaper.size }}</strong>
            </div>
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path d="M4 5h16v16H4zM8 3v4M16 3v4M4 10h16"></path>
              </svg>
              <span>发布时间</span>
              <strong>{{ wallpaper.published }}</strong>
            </div>
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path d="M12 3v12M7 10l5 5 5-5M5 21h14"></path>
              </svg>
              <span>下载量</span>
              <strong>{{ wallpaper.downloads }}</strong>
            </div>
            <div class="info-item">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path
                  d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1L12 21l7.7-7.6 1.1-1a5.5 5.5 0 0 0 0-7.8z"
                ></path>
              </svg>
              <span>收藏量</span>
              <strong>{{ wallpaper.likes }}</strong>
            </div>
          </div>

          <div class="author-row">
            <div
              class="author-avatar"
              :style="{ background: wallpaper.authorAvatarBg }"
            >
              {{ wallpaper.authorAvatar }}<span class="online-dot"></span>
            </div>
            <div class="author-meta">
              <div class="author-name">
                {{ wallpaper.author }}
                <span v-if="wallpaper.isOfficial" class="author-badge"
                  >官方</span
                >
              </div>
              <div class="author-stats">{{ wallpaper.authorStats }}</div>
            </div>
            <div class="author-actions">
              <button class="follow-btn" :class="{ on: following }">
                {{ following ? "已关注" : "关注" }}
              </button>
              <button
                v-if="wallpaper.isOfficial"
                class="reward-btn"
                @click="openReward"
              >
                <svg
                  width="12"
                  height="12"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                >
                  <path
                    d="M20 12v9H4v-9M2 7h20v5H2zM12 22V7M12 7S9.5 7 8.3 6.2A2 2 0 0 1 9.7 3c1.9 0 2.3 4 2.3 4zM12 7s2.5 0 3.7-.8A2 2 0 0 0 14.3 3C12.4 3 12 7 12 7z"
                  ></path>
                </svg>
                打赏
              </button>
            </div>
            <p class="author-sign">{{ wallpaper.authorSign }}</p>
          </div>

          <div class="palette-block">
            <div class="palette-head">
              <svg
                class="info-icon"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <circle cx="12" cy="12" r="9"></circle>
                <circle cx="9" cy="9" r="1"></circle>
                <circle cx="15" cy="9" r="1"></circle>
                <circle cx="9" cy="15" r="1"></circle>
              </svg>
              <span>色系</span>
            </div>
            <div class="palette-bar">
              <i
                v-for="(c, idx) in palette"
                :key="idx"
                :style="{ background: c.color, flex: c.pct }"
              ></i>
            </div>
            <div class="palette-labels">
              <span v-for="(c, idx) in palette" :key="idx"
                ><i :style="{ background: c.color }"></i>{{ c.pct }}%</span
              >
            </div>
          </div>
        </div>

        <div class="side-actions">
          <button class="btn btn-primary side-download">
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <path d="M12 3v12M7 10l5 5 5-5M5 21h14"></path>
            </svg>
            下载
          </button>
          <button class="side-like">
            <span class="heart">{{ wallpaper.liked ? "♥" : "♡" }}</span>
            {{ wallpaper.likes }}
          </button>
          <button class="icon-btn" aria-label="复制链接">
            <svg
              width="15"
              height="15"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="1.8"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <path
                d="M10 13a5 5 0 0 0 7.1 0l1.4-1.4a5 5 0 0 0-7.1-7.1L10 5.9M14 11a5 5 0 0 0-7.1 0l-1.4 1.4a5 5 0 0 0 7.1 7.1l1.4-1.4"
              ></path>
            </svg>
          </button>
        </div>
      </div>
    </div>

    <div v-else class="detail-missing">
      <p>这张壁纸不存在或已下架</p>
      <button class="btn btn-primary" @click="goBack">返回首页</button>
    </div>

    <div v-if="wallpaper">
      <Comment
        :wallpaper-id="wallpaper.id"
        :comments="fixedComments"
        @toast="showToast"
      />

      <div class="rec-wrap">
        <div class="rec-section">
          <div class="rec-head">
            <h2>同类型推荐</h2>
            <span>更多{{ wallpaper.category }}壁纸</span>
          </div>
          <div class="rec-grid">
            <button
              v-for="w in similar"
              :key="w.id"
              class="rec-card"
              type="button"
              @click="openRecommendation(w)"
            >
              <div class="rec-thumb">
                <img
                  v-if="!recErrors[w.id]"
                  :src="w.thumb"
                  :alt="w.title"
                  loading="lazy"
                  @error="onRecError(w.id)"
                />
                <div v-else class="rec-fallback">
                  <span>{{ w.title }}</span>
                </div>
                <span class="rec-badge">{{ w.resolution }}</span>
                <div class="rec-info">
                  <span class="rec-title">{{ w.title }}</span>
                  <span class="rec-sub">{{ w.downloads }} 下载</span>
                </div>
              </div>
            </button>
          </div>
        </div>

        <div class="rec-section">
          <div class="rec-head">
            <h2>热门推荐</h2>
            <span>全站下载热度</span>
          </div>
          <div class="rec-grid">
            <button
              v-for="w in popular"
              :key="w.id"
              class="rec-card"
              type="button"
              @click="openRecommendation(w)"
            >
              <div class="rec-thumb">
                <img
                  v-if="!recErrors[w.id]"
                  :src="w.thumb"
                  :alt="w.title"
                  loading="lazy"
                  @error="onRecError(w.id)"
                />
                <div v-else class="rec-fallback">
                  <span>{{ w.title }}</span>
                </div>
                <span class="rec-badge">{{ w.resolution }}</span>
                <div class="rec-info">
                  <span class="rec-title">{{ w.title }}</span>
                  <span class="rec-sub">{{ w.downloads }} 下载</span>
                </div>
              </div>
            </button>
          </div>
        </div>
      </div>
    </div>

    <div v-if="rewardOpen" class="reward-mask" @click.self="closeReward">
      <div
        class="reward-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="reward-title"
      >
        <button
          class="reward-close"
          @click="closeReward"
          aria-label="关闭打赏弹窗"
        >
          <svg
            width="14"
            height="14"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
          >
            <path d="M6 6l12 12M18 6 6 18"></path>
          </svg>
        </button>

        <template v-if="!rewardDone">
          <div class="reward-head">
            <span class="reward-badge">
              <svg
                width="20"
                height="20"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.7"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <path
                  d="M20 12v9H4v-9M2 7h20v5H2zM12 22V7M12 7S9.5 7 8.3 6.2A2 2 0 0 1 9.7 3c1.9 0 2.3 4 2.3 4zM12 7s2.5 0 3.7-.8A2 2 0 0 0 14.3 3C12.4 3 12 7 12 7z"
                ></path>
              </svg>
            </span>
            <h3 id="reward-title">打赏支持</h3>
            <p>喜欢这张壁纸？请作者喝杯咖啡</p>
          </div>

          <div class="reward-body">
            <div class="reward-group">
              <span class="reward-group-label">选择金额</span>
              <div class="reward-amounts">
                <button
                  v-for="amt in rewardOptions"
                  :key="amt"
                  :class="{ active: !rewardCustom && rewardAmount === amt }"
                  @click="pickReward(amt)"
                >
                  ¥{{ amt }}
                </button>
              </div>
              <div class="reward-custom-row" :class="{ open: rewardCustom }">
                <button
                  class="reward-custom-toggle"
                  :class="{ active: rewardCustom }"
                  @click="pickCustomReward"
                >
                  <svg
                    width="13"
                    height="13"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    stroke-width="1.8"
                    stroke-linecap="round"
                  >
                    <path d="M4 12h16M13 5l7 7-7 7"></path>
                  </svg>
                  <span>{{ rewardCustom ? "切换预设" : "自定义金额" }}</span>
                </button>
                <input
                  v-if="rewardCustom"
                  v-model="rewardCustomValue"
                  class="reward-custom"
                  type="number"
                  min="1"
                  max="1000"
                  placeholder="输入 ¥"
                  @input="rewardError = ''"
                />
              </div>
            </div>

            <div class="reward-group">
              <span class="reward-group-label">支付方式</span>
              <div class="reward-channels">
                <button
                  :class="{ active: rewardChannel === 'wechat' }"
                  @click="rewardChannel = 'wechat'"
                >
                  微信支付
                </button>
                <button
                  :class="{ active: rewardChannel === 'alipay' }"
                  @click="rewardChannel = 'alipay'"
                >
                  支付宝
                </button>
              </div>
            </div>

            <p v-if="rewardError" class="reward-error">{{ rewardError }}</p>

            <button class="reward-submit" :disabled="rewardTotal < 1">
              确认打赏 <em>¥{{ rewardTotal || 0 }}</em>
            </button>

            <p class="reward-tip">
              打赏为自愿行为，金额将用于壁纸创作与站点维护。
            </p>
          </div>
        </template>

        <div v-else class="reward-success">
          <span class="reward-success-icon">
            <svg
              width="28"
              height="28"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2.2"
              stroke-linecap="round"
              stroke-linejoin="round"
            >
              <path d="m4 12 5 5L20 6"></path>
            </svg>
          </span>
          <h3>感谢你的支持</h3>
          <p>
            已为你记录
            <strong>¥{{ rewardedAmount }}</strong>
            的打赏，我们会继续带来更好的壁纸。
          </p>
          <button
            class="reward-submit reward-submit--ghost"
            @click="closeReward"
          >
            好的，继续浏览
          </button>
        </div>
      </div>
    </div>

    <div v-if="cropOpen" class="crop-mask" @click.self="closeCropper">
      <div
        class="crop-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="crop-title"
      >
        <div class="crop-head">
          <div>
            <h3 id="crop-title">自定义裁剪</h3>
            <p>拖动或缩放裁剪框，按下方比例或自由调整</p>
          </div>
          <button
            class="reward-close"
            @click="closeCropper"
            aria-label="关闭裁剪弹窗"
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
            >
              <path d="M6 6l12 12M18 6 6 18"></path>
            </svg>
          </button>
        </div>

        <div class="crop-body">
          <div class="crop-stage" ref="cropStageEl" :style="cropStageStyle">
            <img
              v-if="wallpaper"
              class="crop-img"
              :src="wallpaper.full || wallpaper.thumb"
              alt=""
              draggable="false"
              @load="onCropImageLoad"
            />
            <div
              class="crop-box"
              :style="cropBoxStyle"
              @mousedown="startCropDrag"
              @touchstart.prevent="startCropDrag"
              ref="cropBoxEl"
            >
              <span class="crop-grid crop-grid-h"></span>
              <span class="crop-grid crop-grid-v"></span>
              <span
                v-for="h in ['nw', 'n', 'ne', 'e', 'se', 's', 'sw', 'w']"
                :key="h"
                class="crop-handle"
                :data-dir="h"
                @mousedown.stop="startHandleDrag($event, h)"
                @touchstart.stop.prevent="startHandleDrag($event, h)"
              ></span>
            </div>
          </div>

          <div class="crop-toolbar">
            <div class="crop-group">
              <span class="crop-group-label">比例</span>
              <div class="crop-ratios">
                <button
                  v-for="r in cropRatios"
                  :key="r.key"
                  :class="{ active: cropRatio === r.key }"
                  @click="setCropRatio(r.key)"
                >
                  {{ r.label }}
                </button>
              </div>
            </div>
            <div class="crop-group">
              <span class="crop-group-label">下载尺寸</span>
              <div class="crop-size-row">
                <input
                  type="number"
                  min="100"
                  max="16384"
                  v-model.number="cropOutW"
                  @blur="clampCropOut"
                  @keyup.enter="clampCropOut"
                />
                <span>×</span>
                <input
                  type="number"
                  min="100"
                  max="16384"
                  v-model.number="cropOutH"
                  @blur="clampCropOut"
                  @keyup.enter="clampCropOut"
                />
                <button class="crop-size-reset" @click="resetCropOut">
                  按裁剪框
                </button>
              </div>
              <p class="crop-size-hint">
                原图比例：{{ cropNaturalW }}×{{ cropNaturalH }} px
              </p>
            </div>
          </div>
        </div>

        <div class="crop-foot">
          <button class="btn submit-ghost" @click="closeCropper">取消</button>
          <button
            class="btn btn-primary"
            type="button"
            @click="downloadCropped"
          >
            <svg
              width="14"
              height="14"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
            >
              <path d="M12 3v12M7 10l5 5 5-5M5 21h14"></path>
            </svg>
            下载裁剪 ({{ cropOutW }}×{{ cropOutH }})
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.detail-page {
  position: relative;
  min-height: 100vh;
  min-height: 100dvh;
  margin-top: -20px;
  color: var(--text-primary-color);
  background: var(--detail-page-bg);
  isolation: isolate;
}

.detail-background {
  position: fixed;
  inset: 0;
  z-index: 0;
  background-position: center;
  background-repeat: no-repeat;
  background-size: cover;
  background-attachment: fixed;
  pointer-events: none;
}

.detail-background::after {
  content: "";
  position: absolute;
  inset: 0;
  background: linear-gradient(
    var(--detail-overlay-start),
    var(--detail-overlay-end)
  );
}

.detail-missing {
  position: relative;
  z-index: 1;
  min-height: 100vh;
  min-height: 100dvh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 14px;
  padding: 24px;
  color: var(--text-muted);
  font-size: 14px;
  text-align: center;
}

.detail-missing p {
  margin: 0;
}

.detail-missing .btn {
  height: 38px;
  padding: 0 18px;
  border: 1px solid var(--border-strong);
  border-radius: 10px;
  color: var(--button-text);
  background: var(--button-bg);
  cursor: pointer;
}

.detail-missing .btn:hover {
  filter: brightness(1.08);
}

.detail-main {
  position: relative;
  z-index: 1;
  width: 100%;
  height: min(82vh, 860px);
  height: min(82dvh, 860px);
  min-height: 0;
  margin: 0 auto;
  padding: 0 0 20px;
  box-sizing: border-box;
  display: grid;
  grid-template-columns: 10% 50% 30% 10%;
  align-items: stretch;
  gap: 0;
  overflow: hidden;
}

.monitor-stage {
  grid-column: 2;
  min-width: 0;
  min-height: 0;
  height: 100%;
  padding: 0 22px 0 0;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.preview-area {
  flex: 1 1 auto;
  min-height: 0;
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
}

.monitor {
  width: min(100%, 45vw, max(300px, calc((100vh - 240px) * 1.6)));
  max-width: 100%;
}

.monitor.device--desktop {
  width: min(92%, 40vw, 700px);
}

.monitor.device--laptop {
  width: min(88%, 36vw, 660px);
}

.monitor.device--phone {
  width: clamp(110px, calc((100vh - 300px) * 0.5), 300px);
}

.monitor.device--tablet {
  width: min(100%, 640px, max(300px, calc((100vh - 300px) * 1.4)));
}

.monitor-screen {
  position: relative;
  padding: 9px 9px 15px;
  border: 1px solid rgba(255, 255, 255, 0.15);
  border-radius: 10px;
  background: #07080a;
  box-shadow: 0 28px 80px rgba(0, 0, 0, 0.55);
}

.monitor-display {
  position: relative;
  aspect-ratio: 16 / 10;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  border-radius: 3px;
  background: linear-gradient(135deg, #0b0e12, #171c22);
}

.monitor-img {
  position: relative;
  z-index: 1;
  width: 100%;
  height: 100%;
  display: block;
  object-fit: cover;
  border-radius: 3px;
}

.monitor-display .fallback {
  position: relative;
  z-index: 1;
  width: 100%;
  height: 100%;
  display: grid;
  place-items: center;
  color: rgba(255, 255, 255, 0.82);
  font-size: 13px;
}

.monitor-led {
  position: absolute;
  left: 50%;
  bottom: 5px;
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.3);
  transform: translateX(-50%);
}

.monitor-neck {
  width: 34px;
  height: 26px;
  margin: 0 auto;
  background: linear-gradient(180deg, #303338, #17191c);
}

.monitor-base {
  width: 142px;
  height: 7px;
  margin: 0 auto;
  border-radius: 999px;
  background: linear-gradient(180deg, #4c4f55, #1a1c1f);
  box-shadow: 0 10px 20px rgba(0, 0, 0, 0.55);
}

.monitor-caption {
  color: var(--text-muted);
  font-size: 11px;
  text-align: center;
  padding: 7px 13px;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  background: var(--surface-soft);
  white-space: nowrap;
}

.device--laptop .monitor-screen {
  padding: 8px 8px 12px;
  border-radius: 8px;
}

.device--laptop .laptop-base {
  position: relative;
  width: 102%;
  height: 16px;
  margin: -1px auto 0;
  border-radius: 0 0 10px 10px;
  background: linear-gradient(180deg, #3a3d42, #17191c);
  box-shadow: 0 10px 24px rgba(0, 0, 0, 0.5);
}

.device--laptop .laptop-base::after {
  content: "";
  position: absolute;
  top: 0;
  left: 50%;
  width: 84px;
  height: 5px;
  border-radius: 0 0 8px 8px;
  background: rgba(0, 0, 0, 0.45);
  transform: translateX(-50%);
}

.device--tablet .monitor-screen {
  padding: 12px;
  border-radius: 20px;
}

.device--tablet .monitor-display {
  aspect-ratio: 4 / 3;
  border-radius: 10px;
}

.device--phone .monitor-screen {
  padding: 6px;
  border-radius: 28px;
  box-shadow: 0 26px 70px rgba(0, 0, 0, 0.6);
}

.device--phone .monitor-display {
  aspect-ratio: 9 / 19.5;
  border-radius: 23px;
}

.device--ultrawide .monitor-display {
  aspect-ratio: 21 / 9;
}

.phone-notch {
  position: absolute;
  top: 8px;
  left: 50%;
  z-index: 3;
  width: 34%;
  height: 8px;
  border-radius: 999px;
  background: #050608;
  transform: translateX(-50%);
}

.device-dock {
  position: relative;
  flex: 0 0 auto;
  align-self: center;
  display: flex;
  align-items: center;
  gap: 4px;
  max-width: 100%;
  padding: 5px;
  overflow-x: auto;
  border: 1px solid var(--border-strong);
  border-radius: 16px;
  background: linear-gradient(
    135deg,
    var(--media-hover-start),
    var(--surface-soft)
  );
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.35),
    0 14px 40px var(--shadow-color);
  scrollbar-width: none;
}

.device-dock::-webkit-scrollbar {
  display: none;
}

.device-dock::before {
  content: "";
  position: absolute;
  inset: 1px;
  border-radius: 14px;
  background: linear-gradient(
    180deg,
    rgba(255, 255, 255, 0.16),
    transparent 55%
  );
  pointer-events: none;
}

.device-dock button {
  position: relative;
  z-index: 1;
  flex: 0 0 auto;
  height: 34px;
  padding: 0 13px;
  border: 1px solid transparent;
  border-radius: 11px;
  color: var(--text-muted);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
  transition:
    background 0.18s ease,
    color 0.18s ease,
    box-shadow 0.18s ease;
}

.device-dock button:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.device-dock button.active {
  border-color: var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
  box-shadow:
    0 4px 14px var(--shadow-color),
    inset 0 1px 0 var(--border-strong);
  font-weight: 600;
}

.info-panel {
  position: relative;
  grid-column: 3;
  width: min(100%, 25vw);
  height: 100%;
  min-height: 0;
  justify-self: center;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--border-soft);
  border-radius: 20px;
  background: var(--panel-color);
  -webkit-backdrop-filter: blur(18px) saturate(125%);
  backdrop-filter: blur(18px) saturate(125%);
  isolation: isolate;
}

.info-panel::after {
  content: "";
  position: absolute;
  inset: -35% -45%;
  z-index: 2;
  background: linear-gradient(
    105deg,
    transparent 38%,
    rgba(255, 255, 255, 0.13) 49%,
    rgba(150, 205, 255, 0.08) 52%,
    transparent 64%
  );
  transform: translateX(-115%) rotate(4deg);
  animation: detail-sheen 4s ease-in-out infinite;
  pointer-events: none;
}

.side-scroll {
  flex: 1;
  min-height: 0;
  padding: 20px 22px 14px;
  overflow-y: auto;
  scrollbar-width: none;
}

.side-scroll::-webkit-scrollbar {
  display: none;
}

.info-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
}

.detail-title {
  font-size: 20px;
  font-weight: 700;
  line-height: 1.35;
}

.tag-list {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}

.tag-list span {
  padding: 3px 9px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--text-secondary);
  background: var(--surface-soft);
  font-size: 10px;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 12px 18px;
  margin-top: 16px;
  padding-top: 14px;
  border-top: 1px solid var(--border-soft);
}

.info-item {
  min-width: 0;
  display: flex;
  align-items: center;
  gap: 7px;
  color: var(--text-muted);
  font-size: 12px;
}

.info-icon {
  width: 14px;
  height: 14px;
  flex: 0 0 auto;
  opacity: 0.7;
}

.info-item strong {
  margin-left: auto;
  color: var(--text-main);
  font-weight: 500;
  white-space: nowrap;
}

.palette-block {
  margin-top: 15px;
  padding-top: 13px;
  border-top: 1px solid var(--border-soft);
}

.palette-head {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 8px;
  color: var(--text-secondary);
  font-size: 12px;
}

.palette-bar {
  display: flex;
  height: 8px;
  overflow: hidden;
  border-radius: 999px;
}

.palette-bar i {
  display: block;
  height: 100%;
}

.palette-labels {
  display: flex;
  flex-wrap: wrap;
  gap: 6px 12px;
  margin-top: 7px;
}

.palette-labels span {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  color: var(--text-muted);
  font-size: 10px;
}

.palette-labels i {
  width: 6px;
  height: 6px;
  border-radius: 50%;
}

.author-row {
  display: grid;
  grid-template-columns: 38px minmax(0, 1fr) auto;
  align-items: center;
  gap: 7px 10px;
  margin-top: 15px;
  padding-top: 14px;
  border-top: 1px solid var(--border-soft);
}

.author-avatar {
  position: relative;
  width: 38px;
  height: 38px;
  display: grid;
  place-items: center;
  border: 1px solid var(--border-strong);
  border-radius: 50%;
  color: var(--text-main);
  background: linear-gradient(135deg, #3b4149, #15171b);
  font-size: 14px;
  font-weight: 700;
}

.online-dot {
  position: absolute;
  right: -1px;
  bottom: 0;
  width: 9px;
  height: 9px;
  border: 2px solid var(--panel-solid);
  border-radius: 50%;
  background: #5fd39a;
}

.author-meta {
  min-width: 0;
}

.author-name {
  display: flex;
  align-items: center;
  gap: 5px;
  color: var(--text-main);
  font-size: 12px;
  font-weight: 600;
}

.author-badge {
  padding: 1px 5px;
  border-radius: 4px;
  color: #7fe0b3;
  background: rgba(95, 211, 154, 0.14);
  font-size: 9px;
}

.author-stats {
  margin-top: 3px;
  overflow: hidden;
  color: var(--text-muted);
  font-size: 10px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.author-actions {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 6px;
}

.follow-btn {
  height: 26px;
  padding: 0 10px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--text-secondary);
  background: var(--surface-soft);
  font-size: 11px;
}

.follow-btn.on {
  border-color: var(--button-bg);
  color: var(--button-text);
  background: var(--button-bg);
}

.reward-btn {
  height: 24px;
  padding: 0 10px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  border: 1px solid rgba(255, 190, 120, 0.28);
  border-radius: 999px;
  color: #ffd9a3;
  background: linear-gradient(
    145deg,
    rgba(255, 200, 120, 0.14),
    rgba(255, 255, 255, 0.02)
  );
  font-size: 11px;
  cursor: pointer;
  transition:
    transform 0.18s ease,
    background 0.18s ease,
    border-color 0.18s ease;
}

.reward-btn:hover {
  transform: translateY(-1px);
  border-color: rgba(255, 200, 120, 0.58);
  background: linear-gradient(
    145deg,
    rgba(255, 210, 140, 0.24),
    rgba(255, 255, 255, 0.05)
  );
}

.author-sign {
  grid-column: 2 / 4;
  color: var(--text-muted);
  font-size: 11px;
}

.side-actions {
  flex: 0 0 auto;
  display: flex;
  gap: 8px;
  padding: 12px 22px 16px;
  border-top: 1px solid var(--border-soft);
}

.device-dock button,
.follow-btn,
.reward-btn,
.side-download,
.side-like,
.icon-btn,
.reward-amounts button,
.reward-channels button,
.reward-submit,
.crop-foot .btn {
  position: relative;
  overflow: hidden;
  isolation: isolate;
}

.device-dock button::after,
.follow-btn::after,
.reward-btn::after,
.side-download::after,
.side-like::after,
.icon-btn::after,
.reward-amounts button::after,
.reward-channels button::after,
.reward-submit::after,
.crop-foot .btn::after {
  content: "";
  position: absolute;
  top: -70%;
  bottom: -70%;
  left: -115%;
  width: 48%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.38),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.5s ease;
  pointer-events: none;
}

.device-dock button:hover::after,
.follow-btn:hover::after,
.reward-btn:hover::after,
.side-download:hover::after,
.side-like:hover::after,
.icon-btn:hover::after,
.reward-amounts button:hover::after,
.reward-channels button:hover::after,
.reward-submit:hover::after,
.crop-foot .btn:hover::after {
  left: 140%;
}

.monitor-screen {
  overflow: hidden;
}

.monitor-screen::after {
  content: "";
  position: absolute;
  inset: -40% -70%;
  z-index: 2;
  background: linear-gradient(
    105deg,
    transparent 42%,
    rgba(255, 255, 255, 0.12) 50%,
    transparent 58%
  );
  transform: translateX(-120%) rotate(5deg);
  animation: screen-sheen 4.5s ease-in-out infinite;
  pointer-events: none;
}

@keyframes detail-sheen {
  0%,
  68% {
    transform: translateX(-115%) rotate(4deg);
    opacity: 0;
  }
  74% {
    opacity: 1;
  }
  100% {
    transform: translateX(115%) rotate(4deg);
    opacity: 0;
  }
}

@keyframes screen-sheen {
  0%,
  62% {
    transform: translateX(-120%) rotate(5deg);
    opacity: 0;
  }
  70% {
    opacity: 1;
  }
  100% {
    transform: translateX(120%) rotate(5deg);
    opacity: 0;
  }
}

@media (prefers-reduced-motion: reduce) {
  .info-panel::after,
  .monitor-screen::after {
    animation: none;
  }

  .nav-login::after,
  .nav-announcement::after,
  .nav-submit::after,
  .device-dock button::after,
  .follow-btn::after,
  .reward-btn::after,
  .side-download::after,
  .side-like::after,
  .icon-btn::after,
  .reward-amounts button::after,
  .reward-channels button::after,
  .reward-submit::after,
  .crop-foot .btn::after {
    display: none;
  }
}

.side-download {
  flex: 1;
  height: 42px;
  padding: 0 16px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  border: 0;
  border-radius: 999px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 13px;
}

.side-like {
  height: 42px;
  padding: 0 13px;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--text-secondary);
  background: var(--surface-soft);
  font-size: 12px;
}

.side-like .heart {
  color: #f0a3a3;
  font-size: 15px;
}

.icon-btn {
  width: 42px;
  height: 42px;
  flex: 0 0 auto;
  display: grid;
  place-items: center;
  border: 1px solid var(--border-strong);
  border-radius: 50%;
  color: var(--text-secondary);
  background: var(--surface-soft);
}

@media (max-height: 700px) {
  .side-scroll {
    padding: 14px 18px 10px;
  }

  .detail-title {
    font-size: 18px;
  }

  .info-grid {
    gap: 9px 16px;
    margin-top: 12px;
    padding-top: 11px;
  }

  .palette-block {
    margin-top: 10px;
    padding-top: 9px;
  }

  .author-row {
    margin-top: 10px;
    padding-top: 10px;
  }

  .author-sign {
    display: none;
  }
}

@media (max-width: 820px) {
  .detail-main {
    height: auto;
    max-width: none;
    padding: 12px 12px 24px;
    display: flex;
    flex-direction: column;
    align-items: center;
    overflow: visible;
  }

  .monitor-stage {
    width: 100%;
    padding: 4px 0 0;
  }

  .monitor {
    width: min(100%, 420px);
  }

  .info-panel {
    width: 100%;
    max-width: 620px;
    height: auto;
    margin-top: 12px;
  }

  .side-scroll {
    flex: none;
    overflow: visible;
    padding: 16px 16px 12px;
  }

  .side-actions {
    padding: 12px 16px 16px;
  }
}

@media (max-width: 760px) {
  .monitor-caption {
    font-size: 10px;
  }

  .side-download {
    padding: 0 12px;
    font-size: 12px;
  }
}
/* ---------- 裁剪弹窗 ---------- */
.crop-mask {
  position: fixed;
  inset: 0;
  z-index: 60;
  padding: 32px;
  background: rgba(8, 10, 14, 0.62);
  -webkit-backdrop-filter: blur(14px) saturate(140%);
  backdrop-filter: blur(14px) saturate(140%);
  display: grid;
  place-items: center;
  animation: fadeIn 0.22s ease both;
}
.crop-modal {
  width: min(1000px, 100%);
  max-height: calc(100dvh - 64px);
  border-radius: 22px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  background: #141820;
  color: #e8eaed;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  box-shadow: 0 40px 120px rgba(0, 0, 0, 0.55);
}
.crop-head {
  flex-shrink: 0;
  padding: 18px 22px 16px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.06);
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
}
.crop-head h3 {
  font-size: 17px;
  font-weight: 600;
  margin-bottom: 3px;
}
.crop-head p {
  font-size: 12px;
  color: #8b919b;
}
.crop-body {
  flex: 1;
  min-height: 0;
  display: flex;
  gap: 20px;
  padding: 18px 22px;
  overflow: hidden;
}
.crop-stage {
  flex: 1;
  min-width: 0;
  min-height: 0;
  position: relative;
  background: #0a0c10;
  border-radius: 12px;
  overflow: hidden;
  cursor: move;
  user-select: none;
}
.crop-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
  display: block;
  -webkit-user-drag: none;
  user-select: none;
}
.crop-box {
  position: absolute;
  border: 1.5px solid #fff;
  box-shadow: 0 0 0 999px rgba(0, 0, 0, 0.5);
  outline: 1px solid rgba(0, 0, 0, 0.4);
  cursor: move;
  touch-action: none;
  transition: box-shadow 0.15s;
}
.crop-grid {
  position: absolute;
  background: rgba(255, 255, 255, 0.38);
  pointer-events: none;
}
.crop-grid-h {
  left: 33.33%;
  right: 33.33%;
  top: 50%;
  height: 1px;
  transform: translateY(-0.5px);
}
.crop-grid-v {
  top: 33.33%;
  bottom: 33.33%;
  left: 50%;
  width: 1px;
  transform: translateX(-0.5px);
}
.crop-handle {
  position: absolute;
  width: 14px;
  height: 14px;
  border-radius: 3px;
  background: #fff;
  border: 1px solid rgba(0, 0, 0, 0.45);
  touch-action: none;
}
.crop-handle[data-dir="nw"] {
  top: -7px;
  left: -7px;
  cursor: nwse-resize;
}
.crop-handle[data-dir="n"] {
  top: -7px;
  left: 50%;
  transform: translateX(-50%);
  width: 20px;
  height: 6px;
  cursor: ns-resize;
}
.crop-handle[data-dir="ne"] {
  top: -7px;
  right: -7px;
  cursor: nesw-resize;
}
.crop-handle[data-dir="e"] {
  top: 50%;
  right: -7px;
  transform: translateY(-50%);
  width: 6px;
  height: 20px;
  cursor: ew-resize;
}
.crop-handle[data-dir="se"] {
  bottom: -7px;
  right: -7px;
  cursor: nwse-resize;
}
.crop-handle[data-dir="s"] {
  bottom: -7px;
  left: 50%;
  transform: translateX(-50%);
  width: 20px;
  height: 6px;
  cursor: ns-resize;
}
.crop-handle[data-dir="sw"] {
  bottom: -7px;
  left: -7px;
  cursor: nesw-resize;
}
.crop-handle[data-dir="w"] {
  top: 50%;
  left: -7px;
  transform: translateY(-50%);
  width: 6px;
  height: 20px;
  cursor: ew-resize;
}

.crop-toolbar {
  width: 260px;
  flex-shrink: 0;
  display: flex;
  flex-direction: column;
  gap: 18px;
  overflow-y: auto;
}
.crop-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}
.crop-group-label {
  font-size: 11px;
  color: #7f858f;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}
.crop-ratios {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.crop-ratios button {
  flex: 0 0 auto;
  padding: 5px 10px;
  border-radius: 8px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  background: rgba(255, 255, 255, 0.04);
  color: #cfd3da;
  font-size: 11px;
  cursor: pointer;
  transition:
    background 0.15s ease,
    border-color 0.15s ease,
    color 0.15s ease;
}
.crop-ratios button:hover {
  background: rgba(255, 255, 255, 0.09);
  border-color: rgba(255, 255, 255, 0.28);
}
.crop-ratios button.active {
  background: #fff;
  color: #111;
  border-color: #fff;
}
.crop-size-row {
  display: flex;
  align-items: center;
  gap: 6px;
}
.crop-size-row input {
  flex: 1;
  min-width: 0;
  height: 32px;
  padding: 0 8px;
  border-radius: 8px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  background: rgba(255, 255, 255, 0.04);
  color: #e8eaed;
  font-size: 12px;
  text-align: center;
}
.crop-size-row input::-webkit-outer-spin-button,
.crop-size-row input::-webkit-inner-spin-button {
  -webkit-appearance: none;
  margin: 0;
}
.crop-size-row input[type="number"] {
  -moz-appearance: textfield;
}
.crop-size-row span {
  color: #7f858f;
  font-size: 12px;
}
.crop-size-reset {
  padding: 6px 10px;
  border-radius: 8px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  background: rgba(255, 255, 255, 0.04);
  color: #cfd3da;
  font-size: 11px;
  cursor: pointer;
  white-space: nowrap;
}
.crop-size-reset:hover {
  background: rgba(255, 255, 255, 0.1);
}
.crop-size-hint {
  margin: 4px 0 0;
  font-size: 11px;
  color: #6b7280;
}
.crop-foot {
  flex-shrink: 0;
  padding: 14px 22px 16px;
  border-top: 1px solid rgba(255, 255, 255, 0.06);
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

html[data-theme="light"] .crop-mask {
  background: rgba(30, 38, 52, 0.32);
}
html[data-theme="light"] .crop-modal {
  border-color: rgba(15, 23, 42, 0.08);
  background: #fff;
  color: #1f2329;
  box-shadow: 0 40px 100px rgba(15, 23, 42, 0.24);
}
html[data-theme="light"] .crop-head {
  border-bottom-color: rgba(15, 23, 42, 0.08);
}
html[data-theme="light"] .crop-head h3 {
  color: #111827;
}
html[data-theme="light"] .crop-head p {
  color: #6b7280;
}
html[data-theme="light"] .crop-stage {
  background: #eef1f5;
  outline: 1px solid rgba(15, 23, 42, 0.08);
}
html[data-theme="light"] .crop-box {
  border-color: #111827;
}
html[data-theme="light"] .crop-grid {
  background: rgba(17, 24, 39, 0.4);
}
html[data-theme="light"] .crop-handle {
  background: #111827;
  border-color: #fff;
}
html[data-theme="light"] .crop-group-label {
  color: #6b7280;
}
html[data-theme="light"] .crop-ratios button {
  color: #4b5563;
  background: #fff;
  border-color: rgba(15, 23, 42, 0.14);
}
html[data-theme="light"] .crop-ratios button:hover {
  background: rgba(15, 23, 42, 0.06);
}
html[data-theme="light"] .crop-ratios button.active {
  background: #111827;
  color: #fff;
  border-color: #111827;
}
html[data-theme="light"] .crop-size-row input {
  color: #1f2329;
  background: #fff;
  border-color: rgba(15, 23, 42, 0.14);
}
html[data-theme="light"] .crop-size-reset {
  color: #4b5563;
  background: #fff;
  border-color: rgba(15, 23, 42, 0.14);
}
html[data-theme="light"] .crop-size-reset:hover {
  background: rgba(15, 23, 42, 0.06);
}
html[data-theme="light"] .crop-size-hint {
  color: #6b7280;
}
html[data-theme="light"] .crop-foot {
  border-top-color: rgba(15, 23, 42, 0.08);
}

/* 移动响应 */
@media (max-width: 760px) {
  .crop-mask {
    padding: 12px;
  }
  .crop-modal {
    max-height: 94dvh;
    border-radius: 18px;
  }
  .crop-head {
    padding: 14px 16px 12px;
  }
  .crop-head h3 {
    font-size: 15px;
  }
  .crop-body {
    flex-direction: column;
    padding: 14px 16px;
    gap: 14px;
  }
  .crop-toolbar {
    width: 100%;
    max-height: 210px;
  }
  .crop-stage {
    min-height: 50vh;
    max-height: 58vh;
  }
  .crop-foot {
    padding: 12px 16px 14px;
  }
  .crop-handle {
    width: 12px;
    height: 12px;
  }
  .crop-handle[data-dir="n"],
  .crop-handle[data-dir="s"] {
    width: 16px;
    height: 5px;
  }
  .crop-handle[data-dir="e"],
  .crop-handle[data-dir="w"] {
    width: 5px;
    height: 16px;
  }
}

.crop-head .reward-close {
  width: 30px;
  height: 30px;
  flex: 0 0 auto;
  display: grid;
  place-items: center;
  padding: 0;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 50%;
  color: #c9cdd4;
  background: rgba(255, 255, 255, 0.04);
  cursor: pointer;
}

.crop-head .reward-close:hover {
  border-color: rgba(255, 255, 255, 0.3);
  color: #ffffff;
  background: rgba(255, 255, 255, 0.1);
}

.crop-foot .btn {
  height: 36px;
  padding: 0 16px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  border: 1px solid transparent;
  border-radius: 9px;
  font-size: 12px;
  cursor: pointer;
}

.crop-foot .submit-ghost {
  border-color: rgba(255, 255, 255, 0.14);
  color: #cfd3da;
  background: transparent;
}

.crop-foot .btn-primary {
  color: #111111;
  background: #ffffff;
}

:global(html[data-theme="light"]) .crop-head .reward-close {
  border-color: rgba(17, 24, 39, 0.12);
  color: #4b5563;
  background: rgba(17, 24, 39, 0.04);
}

:global(html[data-theme="light"]) .crop-foot .submit-ghost {
  border-color: rgba(17, 24, 39, 0.14);
  color: #4b5563;
}

:global(html[data-theme="light"]) .crop-foot .btn-primary {
  color: #ffffff;
  background: #14181f;
}

.rec-wrap {
  position: relative;
  z-index: 1;
  width: auto;
  max-width: none;
  margin: 0 clamp(24px, 4.5vw, 88px) 18px;
  padding: 20px clamp(20px, 2.4vw, 28px) 40px;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  gap: 28px;
}

.rec-section {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.rec-section + .rec-section {
  padding-top: 26px;
  border-top: 1px solid var(--border-soft);
}

.rec-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 12px;
}

.rec-head h2 {
  color: var(--text-main);
  font-size: 19px;
  font-weight: 700;
  letter-spacing: 0.3px;
}

.rec-head span {
  color: var(--text-muted);
  font-size: 11px;
}

.rec-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
}

.rec-card {
  padding: 0;
  overflow: hidden;
  border: 0;
  border-radius: 12px;
  color: inherit;
  background: transparent;
  text-align: left;
  cursor: pointer;
}

.rec-thumb {
  position: relative;
  aspect-ratio: 16 / 10;
  overflow: hidden;
  border-radius: 12px;
  background: var(--panel-solid);
  box-shadow: 0 10px 26px var(--shadow-color);
}

.rec-thumb::after {
  content: "";
  position: absolute;
  top: -45%;
  bottom: -45%;
  left: -125%;
  z-index: 2;
  width: 55%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.36),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.5s ease;
  pointer-events: none;
}

.rec-card:hover .rec-thumb::after {
  left: 145%;
}

.rec-thumb img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: filter 0.18s ease;
}

.rec-card:hover .rec-thumb img {
  filter: brightness(1.06);
}

.rec-fallback {
  width: 100%;
  height: 100%;
  display: grid;
  place-items: center;
  padding: 10px;
  color: var(--text-muted);
  background: var(--surface-color);
  font-size: 11px;
  text-align: center;
}

.rec-badge {
  position: absolute;
  top: 8px;
  left: 8px;
  z-index: 2;
  padding: 2px 7px;
  border-radius: 6px;
  color: var(--text-primary-color);
  background: var(--media-panel-bg);
  font-size: 9px;
}

.rec-info {
  position: absolute;
  right: 0;
  bottom: 0;
  left: 0;
  z-index: 3;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 22px 10px 9px;
  background: linear-gradient(180deg, transparent, var(--overlay-color));
  opacity: 0;
  transition: opacity 0.2s ease;
  pointer-events: none;
}

.rec-card:hover .rec-info {
  opacity: 1;
}

.rec-title {
  min-width: 0;
  overflow: hidden;
  color: var(--text-primary-color);
  font-size: 12px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.rec-sub {
  flex: 0 0 auto;
  color: var(--text-secondary);
  font-size: 10px;
  white-space: nowrap;
}

@media (max-width: 760px) {
  .rec-wrap {
    margin: 0 14px 14px;
    padding: 16px 14px 32px;
    gap: 24px;
  }
}

@media (hover: none) {
  .rec-info {
    opacity: 1;
  }
}

.reward-mask {
  position: fixed;
  inset: 0;
  z-index: 120;
  display: grid;
  place-items: center;
  padding: 24px;
  background: rgba(5, 7, 10, 0.62);
  -webkit-backdrop-filter: blur(14px) saturate(140%);
  backdrop-filter: blur(14px) saturate(140%);
}

.reward-modal {
  position: relative;
  width: min(430px, 100%);
  overflow: hidden;
  border: 1px solid rgba(255, 255, 255, 0.14);
  border-radius: 22px;
  color: #f2f4f7;
  background:
    radial-gradient(
      110% 80% at 50% 0,
      rgba(255, 196, 120, 0.16),
      transparent 62%
    ),
    rgba(18, 20, 26, 0.96);
  box-shadow:
    0 40px 100px rgba(0, 0, 0, 0.52),
    inset 0 1px 0 rgba(255, 255, 255, 0.14);
}

.reward-close {
  position: absolute;
  top: 14px;
  right: 14px;
  z-index: 2;
  width: 30px;
  height: 30px;
  display: grid;
  place-items: center;
  padding: 0;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 50%;
  color: #c9cdd4;
  background: rgba(255, 255, 255, 0.04);
  cursor: pointer;
}

.reward-close:hover {
  border-color: rgba(255, 255, 255, 0.3);
  color: #ffffff;
  background: rgba(255, 255, 255, 0.1);
}

.reward-head {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 7px;
  padding: 28px 24px 20px;
  text-align: center;
  background: linear-gradient(180deg, rgba(255, 200, 110, 0.12), transparent);
}

.reward-badge {
  width: 54px;
  height: 54px;
  display: grid;
  place-items: center;
  border: 1px solid rgba(255, 205, 140, 0.35);
  border-radius: 17px;
  color: #ffd9a3;
  background: linear-gradient(
    145deg,
    rgba(255, 205, 140, 0.28),
    rgba(255, 255, 255, 0.04)
  );
  box-shadow:
    inset 0 1px 0 rgba(255, 255, 255, 0.3),
    0 10px 28px rgba(255, 180, 90, 0.18);
}

.reward-head h3 {
  margin: 0;
  color: #f2f4f7;
  font-size: 18px;
  font-weight: 600;
}

.reward-head p {
  margin: 0;
  color: #8b919b;
  font-size: 12px;
}

.reward-body {
  display: flex;
  flex-direction: column;
  gap: 18px;
  padding: 0 24px 22px;
}

.reward-group {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.reward-group-label {
  color: #7f858f;
  font-size: 11px;
  letter-spacing: 0.5px;
}

.reward-amounts,
.reward-channels {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 9px;
}

.reward-channels {
  grid-template-columns: repeat(2, minmax(0, 1fr));
}

.reward-amounts button,
.reward-channels button {
  height: 42px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 11px;
  color: #c9cdd4;
  background: rgba(255, 255, 255, 0.04);
  font-size: 13px;
  cursor: pointer;
  transition:
    background 0.18s ease,
    border-color 0.18s ease,
    color 0.18s ease;
}

.reward-amounts button:hover,
.reward-channels button:hover {
  border-color: rgba(255, 255, 255, 0.28);
  color: #ffffff;
  background: rgba(255, 255, 255, 0.08);
}

.reward-amounts button.active,
.reward-channels button.active {
  border-color: rgba(255, 205, 140, 0.62);
  color: #ffe7bd;
  background: linear-gradient(
    150deg,
    rgba(255, 205, 140, 0.26),
    rgba(255, 255, 255, 0.05)
  );
}

.reward-custom-row {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 2px;
}

.reward-custom-toggle {
  height: 36px;
  padding: 0 11px;
  display: inline-flex;
  align-items: center;
  gap: 5px;
  border: 1px dashed rgba(255, 255, 255, 0.18);
  border-radius: 10px;
  color: #a0a7b4;
  background: rgba(255, 255, 255, 0.03);
  font-size: 12px;
  cursor: pointer;
}

.reward-custom-toggle.active {
  border-style: solid;
  border-color: rgba(255, 205, 140, 0.5);
  color: #ffd9a3;
  background: rgba(255, 205, 140, 0.1);
}

.reward-custom {
  min-width: 0;
  height: 36px;
  flex: 1;
  padding: 0 12px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  border-radius: 10px;
  outline: none;
  color: #ffffff;
  background: rgba(255, 255, 255, 0.04);
}

.reward-custom:focus {
  border-color: rgba(255, 205, 140, 0.55);
}

.reward-submit {
  height: 46px;
  border: 0;
  border-radius: 999px;
  color: #1a1308;
  background: linear-gradient(135deg, #ffe2ad, #ffc96d);
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
}

.reward-submit em {
  font-style: normal;
}

.reward-submit:disabled {
  cursor: not-allowed;
  opacity: 0.45;
}

.reward-tip {
  margin: -8px 0 0;
  color: #737b87;
  font-size: 10px;
  text-align: center;
}

.reward-error {
  margin: -5px 0;
  color: #ff9b9b;
  font-size: 11px;
}

.reward-success {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
  padding: 36px 28px 30px;
  text-align: center;
}

.reward-success-icon {
  width: 58px;
  height: 58px;
  display: grid;
  place-items: center;
  border: 1px solid rgba(20, 190, 120, 0.35);
  border-radius: 50%;
  color: #7dffc4;
  background: rgba(20, 190, 120, 0.1);
}

.reward-success h3 {
  margin: 0;
  color: #f2f4f7;
  font-size: 18px;
}

.reward-success p {
  margin: 0;
  color: #8b919b;
  font-size: 12px;
}

.reward-submit--ghost {
  width: 100%;
  margin-top: 8px;
  color: #d6d9de;
  background: rgba(255, 255, 255, 0.06);
}

:global(html[data-theme="light"]) .reward-modal {
  border-color: rgba(15, 23, 42, 0.1);
  color: #1f2329;
  background:
    radial-gradient(
      110% 80% at 50% 0,
      rgba(255, 196, 120, 0.16),
      transparent 62%
    ),
    #ffffff;
  box-shadow: 0 36px 90px rgba(15, 23, 42, 0.24);
}

:global(html[data-theme="light"]) .reward-close {
  border-color: rgba(17, 24, 39, 0.12);
  color: #4b5563;
  background: rgba(17, 24, 39, 0.04);
}

:global(html[data-theme="light"]) .reward-head h3,
:global(html[data-theme="light"]) .reward-success h3 {
  color: #111827;
}

:global(html[data-theme="light"]) .reward-head p,
:global(html[data-theme="light"]) .reward-success p,
:global(html[data-theme="light"]) .reward-tip {
  color: #6b7280;
}

:global(html[data-theme="light"]) .reward-amounts button,
:global(html[data-theme="light"]) .reward-channels button {
  border-color: rgba(17, 24, 39, 0.12);
  color: #4b5563;
  background: #ffffff;
}

:global(html[data-theme="light"]) .reward-custom {
  border-color: rgba(17, 24, 39, 0.12);
  color: #1f2329;
  background: #ffffff;
}

@media (max-width: 560px) {
  .reward-mask {
    padding: 14px;
  }

  .reward-modal {
    border-radius: 18px;
  }

  .reward-head {
    padding: 24px 18px 17px;
  }

  .reward-body {
    padding: 0 18px 18px;
  }

  .reward-amounts {
    gap: 7px;
  }

  .reward-amounts button {
    font-size: 12px;
  }
}
</style>
