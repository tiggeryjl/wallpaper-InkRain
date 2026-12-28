<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from "vue";
import logoImg from "@/assets/moyun-logo.png";
import logoLightImg from "@/assets/moyun-logo-light.png";
import appBgLight from "@/assets/wallpapers/app-bg-ink.jpg";
import appBgDark from "@/assets/wallpapers/app-bg-ink-dark.jpg";

const wallpaperPool = [
  "https://picsum.photos/seed/moyun-app-01/900/600",
  "https://picsum.photos/seed/moyun-app-02/900/600",
  "https://picsum.photos/seed/moyun-app-03/900/600",
  "https://picsum.photos/seed/moyun-app-04/900/600",
  "https://picsum.photos/seed/moyun-app-05/900/600",
  "https://picsum.photos/seed/moyun-app-06/900/600",
  "https://picsum.photos/seed/moyun-app-07/900/600",
  "https://picsum.photos/seed/moyun-app-08/900/600",
];

const landscapeShots = [...wallpaperPool];
const portraitShots = wallpaperPool.slice(0, 6);
const avatarShots = [0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3].map(
  (index) => wallpaperPool[index],
);

const appTabs = [
  { key: "landscape", label: "横屏", icon: "M3 6h18v12H3zM9 21h6" },
  { key: "portrait", label: "竖屏", icon: "M7 3h10v18H7zM11 18h2" },
  {
    key: "avatar",
    label: "头像",
    icon: "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18M15.1 10a3.1 3.1 0 1 1-6.2 0 3.1 3.1 0 0 1 6.2 0M6.4 18.7a6.2 6.2 0 0 1 11.2 0",
  },
  {
    key: "community",
    label: "社区",
    icon: "M3.5 5.5h10a3 3 0 0 1 3 3v3.5a3 3 0 0 1-3 3H8l-3.5 2.8v-2.8H3.5a1 1 0 0 1-1-1V6.5a1 1 0 0 1 1-1zM17.5 9.5h2a1.5 1.5 0 0 1 1.5 1.5v5l-2 2v-2h-4.5",
  },
  {
    key: "mine",
    label: "我的",
    icon: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4.5 20a7.5 7.5 0 0 1 15 0",
  },
];

const showcaseItems = [
  {
    key: "landscape",
    title: "横屏壁纸",
    desc: "精选高清横屏壁纸，桌面一换即变",
  },
  {
    key: "portrait",
    title: "竖屏壁纸",
    desc: "锁屏与主屏，竖屏壁纸随心切换",
  },
  {
    key: "avatar",
    title: "头像制作",
    desc: "多种风格头像，一键裁剪生成",
  },
  {
    key: "community",
    title: "社区交流",
    desc: "分享壁纸灵感，与同好互动",
  },
];

const prefersReduced =
  typeof window !== "undefined" &&
  window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;

const activeIndex = ref(0);
const activeItem = computed(() => showcaseItems[activeIndex.value]);
let autoTimer = null;
let autoPaused = false;

const stopAuto = () => {
  if (!autoTimer) return;
  window.clearInterval(autoTimer);
  autoTimer = null;
};

const startAuto = () => {
  stopAuto();
  if (prefersReduced || autoPaused) return;
  autoTimer = window.setInterval(() => {
    activeIndex.value = (activeIndex.value + 1) % showcaseItems.length;
  }, 5000);
};

const selectFeature = (index) => {
  activeIndex.value = index;
  startAuto();
};

const selectTab = (tab) => {
  const index = showcaseItems.findIndex((item) => item.key === tab.key);
  if (index >= 0) selectFeature(index);
};

const pauseAuto = () => {
  autoPaused = true;
  stopAuto();
};

const resumeAuto = () => {
  autoPaused = false;
  startAuto();
};

const toast = ref("");
let toastTimer = null;

const showToast = (message) => {
  toast.value = message;
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => {
    toast.value = "";
  }, 2400);
};

const handleDownload = () => {
  showToast("官方 APP 仅支持安卓下载，正在打包中，敬请期待");
};

const handleDownloadExe = () => {
  showToast("Windows 客户端正在打包中，敬请期待");
};

const previewEl = ref(null);
const screensEl = ref(null);
let resizeObserver = null;

const updatePhoneScale = () => {
  const el = screensEl.value;
  if (!el) return;
  const viewport = el.querySelector(".phone-viewport");
  const width = viewport?.clientWidth;
  if (width) el.style.setProperty("--phone-scale", (width / 250).toFixed(4));
};

onMounted(() => {
  updatePhoneScale();
  resizeObserver = new ResizeObserver(updatePhoneScale);
  if (previewEl.value) resizeObserver.observe(previewEl.value);
  startAuto();
});

onBeforeUnmount(() => {
  resizeObserver?.disconnect();
  window.clearTimeout(toastTimer);
  stopAuto();
});
</script>

<template>
  <div class="software-page">
    <div class="app-page-bg" aria-hidden="true">
      <img
        class="app-bg-scene app-bg-scene--light"
        :src="appBgLight"
        alt=""
        decoding="async"
      />
      <img
        class="app-bg-scene app-bg-scene--dark"
        :src="appBgDark"
        alt=""
        decoding="async"
      />
      <span class="app-bg-mist app-bg-mist--a"></span>
      <span class="app-bg-mist app-bg-mist--b"></span>
      <span class="app-bg-mist app-bg-mist--c"></span>
      <span
        v-for="n in 15"
        :key="n"
        class="app-bg-petal"
        :class="`app-bg-petal--${n}`"
      ></span>
    </div>

    <section class="app-page">
      <div class="app-hero">
        <div
          ref="previewEl"
          class="app-preview"
          @mouseenter="pauseAuto"
          @mouseleave="resumeAuto"
        >
          <div ref="screensEl" class="app-device">
            <div class="carousel-stage">
              <div class="phone-carousel">
                <Transition name="phone-swap">
                  <div :key="activeItem.key" class="phone-slide">
                    <div class="phone">
                      <div class="phone-viewport">
                        <div class="app-screen">
                          <header class="app-screen-head">
                            <img
                              class="app-screen-logo"
                              :src="logoImg"
                              alt=""
                            />
                            <span class="app-screen-title">
                              <strong>墨云壁纸</strong>
                              <em>MOYUN WALLPAPER</em>
                            </span>
                          </header>

                          <!-- 横屏壁纸 -->
                          <div
                            v-if="activeItem.key === 'landscape'"
                            class="screen-grid screen-grid--landscape"
                          >
                            <img
                              v-for="(src, index) in landscapeShots"
                              :key="`landscape-${index}`"
                              :src="src"
                              alt=""
                              loading="lazy"
                              decoding="async"
                              draggable="false"
                            />
                          </div>

                          <!-- 竖屏壁纸 -->
                          <div
                            v-else-if="activeItem.key === 'portrait'"
                            class="screen-grid screen-grid--portrait"
                          >
                            <img
                              v-for="(src, index) in portraitShots"
                              :key="`portrait-${index}`"
                              :src="src"
                              alt=""
                              loading="lazy"
                              decoding="async"
                              draggable="false"
                            />
                          </div>

                          <!-- 头像 -->
                          <div
                            v-else-if="activeItem.key === 'avatar'"
                            class="screen-grid screen-grid--avatar"
                          >
                            <img
                              v-for="(src, index) in avatarShots"
                              :key="`avatar-${index}`"
                              :src="src"
                              alt=""
                              loading="lazy"
                              decoding="async"
                              draggable="false"
                            />
                            <span class="avatar-more"
                              >上滑加载更多 · 48 张</span
                            >
                          </div>

                          <!-- 社区 -->
                          <div v-else class="feed">
                            <article class="feed-card">
                              <div class="feed-head">
                                <span
                                  class="feed-avatar"
                                  style="background: #5d7a73"
                                  >山</span
                                >
                                <span class="feed-user">
                                  <strong>山那边</strong>
                                  <em>12 分钟前</em>
                                </span>
                                <span class="feed-chip">壁纸分享</span>
                              </div>
                              <h4>分享一组近期很喜欢的山野晨雾壁纸</h4>
                              <p>
                                最近整理了一组偏冷色调的山野壁纸，适合喜欢安静桌面氛围的朋友。
                              </p>
                              <div class="feed-pics feed-pics--two">
                                <img
                                  :src="wallpaperPool[0]"
                                  alt=""
                                  loading="lazy"
                                />
                                <img
                                  :src="wallpaperPool[3]"
                                  alt=""
                                  loading="lazy"
                                />
                              </div>
                              <div class="feed-tags">
                                <span>#风景</span><span>#冷色调</span
                                ><span>#4K</span>
                              </div>
                              <div class="feed-foot">
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path
                                      d="M12 20s-7-4.35-7-10a4 4 0 0 1 7-2.65A4 4 0 0 1 19 10c0 5.65-7 10-7 10z"
                                    ></path>
                                  </svg>
                                  128
                                </span>
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path d="M4 5h16v11H9l-5 4V5z"></path>
                                  </svg>
                                  18
                                </span>
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path
                                      d="M12 4v11M8 8l4-4 4 4M5 20h14"
                                    ></path>
                                  </svg>
                                  分享
                                </span>
                              </div>
                            </article>

                            <article class="feed-card">
                              <div class="feed-head">
                                <span
                                  class="feed-avatar"
                                  style="background: #4e6483"
                                  >光</span
                                >
                                <span class="feed-user">
                                  <strong>光影诗人</strong>
                                  <em>36 分钟前</em>
                                </span>
                                <span class="feed-chip">桌面搭配</span>
                              </div>
                              <h4>深色桌面终于整理好了，分享一下搭配思路</h4>
                              <p>
                                主要用低饱和壁纸搭配简洁图标，颜色控制在三种以内，桌面看起来会更统一。
                              </p>
                              <div class="feed-pics">
                                <img
                                  :src="wallpaperPool[2]"
                                  alt=""
                                  loading="lazy"
                                />
                              </div>
                              <div class="feed-tags">
                                <span>#桌面</span><span>#深色</span
                                ><span>#极简</span>
                              </div>
                              <div class="feed-foot">
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path
                                      d="M12 20s-7-4.35-7-10a4 4 0 0 1 7-2.65A4 4 0 0 1 19 10c0 5.65-7 10-7 10z"
                                    ></path>
                                  </svg>
                                  96
                                </span>
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path d="M4 5h16v11H9l-5 4V5z"></path>
                                  </svg>
                                  13
                                </span>
                                <span>
                                  <svg viewBox="0 0 24 24" aria-hidden="true">
                                    <path
                                      d="M12 4v11M8 8l4-4 4 4M5 20h14"
                                    ></path>
                                  </svg>
                                  分享
                                </span>
                              </div>
                            </article>

                            <article class="feed-card">
                              <div class="feed-head">
                                <span
                                  class="feed-avatar"
                                  style="background: #a56a54"
                                  >岚</span
                                >
                                <span class="feed-user">
                                  <strong>阿岚</strong>
                                  <em>1 小时前</em>
                                </span>
                                <span class="feed-chip">手机美化</span>
                              </div>
                              <h4>手机锁屏和主屏的壁纸应该怎么选？</h4>
                            </article>

                            <span class="feed-fab" aria-hidden="true">+</span>
                          </div>

                          <nav class="app-tabbar">
                            <button
                              v-for="tab in appTabs"
                              :key="`${activeItem.key}-tab-${tab.key}`"
                              type="button"
                              class="app-tab"
                              :class="{
                                'is-active': tab.key === activeItem.key,
                              }"
                              @click="selectTab(tab)"
                            >
                              <svg viewBox="0 0 24 24" aria-hidden="true">
                                <path :d="tab.icon"></path>
                              </svg>
                              <i>{{ tab.label }}</i>
                            </button>
                          </nav>
                        </div>
                      </div>
                    </div>
                  </div>
                </Transition>
              </div>
            </div>

            <div class="app-indicator">
              <button
                v-for="(item, index) in showcaseItems"
                :key="`dot-${item.key}`"
                type="button"
                class="app-indicator-dot"
                :class="{ 'is-active': index === activeIndex }"
                :aria-label="`查看${item.title}`"
                :aria-current="index === activeIndex ? 'true' : undefined"
                @click="selectFeature(index)"
              ></button>
            </div>
          </div>
        </div>

        <div class="app-intro">
          <span class="app-eyebrow">官方APP · MOYUN WALLPAPER</span>
          <div class="app-title-row">
            <img
              class="app-logo app-logo--light"
              :src="logoLightImg"
              alt=""
              aria-hidden="true"
            />
            <img
              class="app-logo app-logo--dark"
              :src="logoImg"
              alt=""
              aria-hidden="true"
            />
            <h1 class="app-title"><span>墨云</span><em>壁纸</em></h1>
          </div>
          <p class="app-desc">
            为手机与电脑而生的水墨壁纸应用，横屏、竖屏、头像与社区一应俱全，随时随地换一张喜欢的画面。
          </p>

          <div class="app-features" role="tablist" aria-label="APP 功能">
            <button
              v-for="(item, index) in showcaseItems"
              :key="item.key"
              type="button"
              role="tab"
              class="app-feature"
              :class="{ 'is-active': index === activeIndex }"
              :aria-selected="index === activeIndex"
              @click="selectFeature(index)"
            >
              <span class="app-feature-index">
                {{ String(index + 1).padStart(2, "0") }}
              </span>
              <span class="app-feature-text">
                <strong>{{ item.title }}</strong>
                <em>{{ item.desc }}</em>
              </span>
            </button>
          </div>

          <div class="app-actions">
            <div class="app-buttons">
              <button
                type="button"
                class="app-download"
                @click="handleDownload"
              >
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.9"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path d="M12 4v11"></path>
                  <path d="m8 11 4 4 4-4"></path>
                  <path d="M5 20h14"></path>
                </svg>
                <span>下载APP</span>
              </button>
              <button
                type="button"
                class="app-download app-download--ghost"
                @click="handleDownloadExe"
              >
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.9"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path d="M4 5h16v11H4z"></path>
                  <path d="M8 20h8"></path>
                  <path d="M12 16v4"></path>
                </svg>
                <span>下载exe</span>
              </button>
            </div>
            <span class="app-version"
              >仅支持 Android 下载 · Windows exe · v1.0.0</span
            >
          </div>
        </div>
      </div>

      <div v-if="toast" class="app-toast" role="status">{{ toast }}</div>
    </section>
  </div>
</template>

<style scoped>
.software-page {
  position: relative;
  min-height: calc(100vh - 64px);
}

.app-page-bg {
  position: fixed;
  inset: 0;
  z-index: 0;
  overflow: hidden;
  pointer-events: none;
  background:
    radial-gradient(
      60% 50% at 68% 16%,
      rgba(206, 224, 226, 0.12),
      transparent 68%
    ),
    radial-gradient(
      70% 55% at 50% 100%,
      rgba(104, 142, 130, 0.16),
      transparent 72%
    ),
    linear-gradient(160deg, #14191a 0%, #192221 48%, #1d2a27 100%);
}

html[data-theme="light"] .app-page-bg {
  background:
    radial-gradient(
      58% 48% at 74% 12%,
      rgba(255, 252, 240, 0.85),
      transparent 70%
    ),
    linear-gradient(165deg, #f8f5ee 0%, #f3efe4 55%, #eef1e9 100%);
}

.app-bg-scene {
  position: absolute;
  inset: 0;
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  user-select: none;
  will-change: transform;
  transform-origin: 50% 100%;
  animation: app-ink-breathe 24s ease-in-out infinite alternate;
}

.app-bg-scene--light {
  display: none;
}

.app-bg-scene--dark {
  opacity: 0.72;
  filter: brightness(0.74) saturate(0.92);
}

html[data-theme="light"] .app-bg-scene--light {
  display: block;
}

html[data-theme="light"] .app-bg-scene--dark {
  display: none;
}

.app-bg-mist {
  position: absolute;
  border-radius: 50%;
  filter: blur(44px);
  pointer-events: none;
  animation: app-mist-drift 28s ease-in-out infinite alternate;
}

.app-bg-mist--a {
  left: -10%;
  bottom: 2%;
  width: 48vw;
  height: 28vh;
  opacity: 0.18;
  background: radial-gradient(
    closest-side,
    rgba(168, 196, 198, 0.9),
    transparent
  );
}

.app-bg-mist--b {
  right: -8%;
  bottom: 10%;
  width: 44vw;
  height: 26vh;
  opacity: 0.14;
  background: radial-gradient(
    closest-side,
    rgba(150, 178, 182, 0.85),
    transparent
  );
  animation-duration: 36s;
  animation-delay: -11s;
}

.app-bg-mist--c {
  top: 8%;
  left: 22%;
  width: 42vw;
  height: 30vh;
  opacity: 0.1;
  background: radial-gradient(
    closest-side,
    rgba(196, 214, 218, 0.85),
    transparent
  );
  animation-duration: 32s;
  animation-delay: -18s;
}

html[data-theme="light"] .app-bg-mist--a {
  opacity: 0.6;
  background: radial-gradient(
    closest-side,
    rgba(236, 242, 236, 0.95),
    transparent
  );
}

html[data-theme="light"] .app-bg-mist--b {
  opacity: 0.5;
  background: radial-gradient(
    closest-side,
    rgba(226, 235, 228, 0.9),
    transparent
  );
}

html[data-theme="light"] .app-bg-mist--c {
  opacity: 0.4;
  background: radial-gradient(
    closest-side,
    rgba(255, 253, 246, 0.9),
    transparent
  );
}

.app-bg-petal {
  position: absolute;
  top: -6%;
  width: 14px;
  height: 9px;
  border-radius: 80% 20% 70% 30% / 60% 40% 60% 40%;
  background: linear-gradient(
    135deg,
    rgba(255, 254, 250, 0.72),
    rgba(226, 229, 222, 0.46)
  );
  opacity: 0;
  animation: app-petal-fall 20s linear infinite;
  will-change: transform, opacity;
}

.app-bg-petal:nth-child(even) {
  animation-name: app-petal-fall-alt;
}

.app-bg-petal--1 {
  left: 56%;
  animation-delay: -2s;
  animation-duration: 17s;
}

.app-bg-petal--2 {
  left: 68%;
  width: 9px;
  height: 6px;
  animation-delay: -8s;
  animation-duration: 23s;
}

.app-bg-petal--3 {
  left: 80%;
  width: 15px;
  height: 10px;
  animation-delay: -13s;
  animation-duration: 19s;
}

.app-bg-petal--4 {
  left: 45%;
  width: 10px;
  height: 7px;
  animation-delay: -5s;
  animation-duration: 25s;
}

.app-bg-petal--5 {
  left: 92%;
  animation-delay: -16s;
  animation-duration: 21s;
}

.app-bg-petal--6 {
  left: 63%;
  width: 8px;
  height: 5px;
  animation-delay: -10s;
  animation-duration: 27s;
}

.app-bg-petal--7 {
  left: 35%;
  width: 12px;
  height: 8px;
  animation-delay: -19s;
  animation-duration: 29s;
}

.app-bg-petal--8 {
  left: 74%;
  width: 16px;
  height: 10px;
  animation-delay: -14s;
  animation-duration: 22s;
}

.app-bg-petal--9 {
  left: 84%;
  width: 10px;
  height: 7px;
  animation-delay: -4s;
  animation-duration: 26s;
}

.app-bg-petal--10 {
  left: 52%;
  width: 11px;
  height: 7px;
  animation-delay: -22s;
  animation-duration: 24s;
}

.app-bg-petal--11 {
  left: 96%;
  animation-delay: -11s;
  animation-duration: 30s;
}

.app-bg-petal--12 {
  left: 41%;
  width: 9px;
  height: 6px;
  animation-delay: -7s;
  animation-duration: 28s;
}

.app-bg-petal.app-bg-petal--13 {
  top: 72%;
  left: 6%;
  animation-name: app-petal-lift;
  animation-duration: 16s;
  animation-delay: -3s;
}

.app-bg-petal.app-bg-petal--14 {
  top: 78%;
  left: 16%;
  width: 11px;
  height: 7px;
  animation-name: app-petal-lift-alt;
  animation-duration: 19s;
  animation-delay: -9s;
}

.app-bg-petal.app-bg-petal--15 {
  top: 64%;
  left: 24%;
  width: 13px;
  height: 8px;
  animation-name: app-petal-lift;
  animation-duration: 22s;
  animation-delay: -14s;
}

.app-page {
  --app-accent: #5bb49f;
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  justify-content: center;
  width: 100%;
  max-width: 1080px;
  min-height: calc(100vh - 104px);
  margin: 0 auto;
  padding: 30px 28px 54px;
  box-sizing: border-box;
  color: var(--text-main);
}

html[data-theme="light"] .app-page {
  --app-accent: #1f7a68;
}

.app-hero {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: center;
  gap: 40px;
}

.app-intro {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  justify-self: center;
  width: 100%;
  max-width: 440px;
  animation: app-enter 0.72s cubic-bezier(0.22, 0.61, 0.36, 1) both;
}

.app-eyebrow {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  color: var(--text-secondary);
  font-size: 11.5px;
  font-weight: 500;
  letter-spacing: 0.22em;
}

.app-eyebrow::before {
  content: "";
  width: 26px;
  height: 1px;
  background: var(--app-accent);
}

.app-title-row {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-top: 16px;
}

.app-logo {
  display: block;
  width: auto;
  height: 46px;
  max-width: 86px;
  object-fit: contain;
}

.app-logo--dark,
html[data-theme="light"] .app-logo--light {
  display: none;
}

html[data-theme="light"] .app-logo--dark {
  display: block;
}

.app-title {
  margin: 0;
  color: var(--logo-text-color);
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-size: 44px;
  line-height: 1.15;
  letter-spacing: 0.06em;
}

.app-title em {
  color: var(--app-accent);
  font-style: normal;
}

.app-desc {
  margin: 14px 0 0;
  color: var(--text-secondary);
  font-size: 13.5px;
  line-height: 1.9;
}

.app-features {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  width: 100%;
  margin-top: 28px;
  border-top: 1px solid var(--border-soft);
  border-left: 1px solid var(--border-soft);
}

.app-feature {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 8px;
  padding: 15px 16px 17px;
  border: 0;
  border-right: 1px solid var(--border-soft);
  border-bottom: 1px solid var(--border-soft);
  color: inherit;
  background: transparent;
  font-family: inherit;
  text-align: left;
  cursor: pointer;
}

.app-feature::after {
  content: "";
  position: absolute;
  top: 0;
  right: 0;
  left: 0;
  height: 2px;
  background: var(--app-accent);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.app-feature:hover,
.app-feature.is-active {
  background: var(--surface-hover);
}

.app-feature.is-active::after {
  opacity: 1;
}

.app-feature-index {
  color: var(--text-muted);
  font-family: "Times New Roman", Georgia, serif;
  font-size: 11px;
  font-style: italic;
}

.app-feature.is-active .app-feature-index {
  color: var(--app-accent);
}

.app-feature-text {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.app-feature-text strong {
  color: var(--text-secondary);
  font-size: 14px;
  font-weight: 600;
}

.app-feature.is-active .app-feature-text strong {
  color: var(--text-main);
}

.app-feature-text em {
  color: var(--text-muted);
  font-size: 11px;
  font-style: normal;
  line-height: 1.6;
}

.app-actions {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 12px;
  margin-top: 30px;
}

.app-buttons {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

.app-download {
  display: inline-flex;
  align-items: center;
  gap: 9px;
  height: 48px;
  padding: 0 30px;
  border: 1px solid var(--button-bg);
  border-radius: 999px;
  color: var(--button-text);
  background: var(--button-bg);
  font-family: inherit;
  font-size: 14.5px;
  font-weight: 600;
  cursor: pointer;
  transition:
    opacity 0.25s ease,
    transform 0.25s ease;
}

.app-download--ghost {
  border-color: var(--border-strong);
  color: var(--text-main);
  background: transparent;
}

.app-download--ghost:hover {
  background: var(--surface-hover);
}

.app-download:hover {
  opacity: 0.88;
  transform: translateY(-1px);
}

.app-version {
  color: var(--text-muted);
  font-size: 11px;
  letter-spacing: 0.1em;
}

.app-preview {
  display: flex;
  justify-content: center;
  animation: app-enter 0.78s cubic-bezier(0.22, 0.61, 0.36, 1) 0.12s both;
}

.app-device {
  --phone-scale: 1;
  --phone-width: 248px;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
}

.carousel-stage,
.phone-slide {
  display: flex;
  align-items: center;
  justify-content: center;
}

.phone-carousel {
  display: grid;
  place-items: center;
  width: calc(var(--phone-width) + 44px);
  max-width: 100%;
  padding: 22px;
  box-sizing: border-box;
  overflow: hidden;
}

.phone-slide {
  grid-area: 1 / 1;
  width: 100%;
}

.phone-swap-enter-active {
  transition:
    opacity 0.4s ease,
    transform 0.48s cubic-bezier(0.22, 1, 0.36, 1);
}

.phone-swap-leave-active {
  transition:
    opacity 0.28s ease,
    transform 0.35s ease;
}

.phone-swap-enter-from {
  opacity: 0;
  transform: translateX(24px) scale(0.95);
}

.phone-swap-leave-to {
  opacity: 0;
  transform: translateX(-20px) scale(0.96);
}

.phone {
  width: var(--phone-width);
  max-width: 100%;
  padding: 8px;
  box-sizing: border-box;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 38px;
  background: #17191d;
}

.phone-viewport {
  position: relative;
  width: 100%;
  aspect-ratio: 250 / 554;
  overflow: hidden;
  border-radius: 30px;
  background: #f5faf8;
}

.app-indicator {
  display: flex;
  align-items: center;
  gap: 4px;
}

.app-indicator-dot {
  display: grid;
  place-items: center;
  width: 24px;
  height: 20px;
  padding: 0;
  border: 0;
  background: transparent;
  cursor: pointer;
}

.app-indicator-dot::before {
  content: "";
  width: 16px;
  height: 3px;
  border-radius: 999px;
  background: var(--border-strong);
  transition:
    width 0.3s ease,
    background 0.3s ease;
}

.app-indicator-dot.is-active::before {
  width: 28px;
  background: var(--app-accent);
}

.app-screen {
  position: absolute;
  top: 0;
  left: 0;
  display: flex;
  flex-direction: column;
  width: 250px;
  height: 554px;
  overflow: hidden;
  color: #14201d;
  background: linear-gradient(180deg, #fbfdfd, #f2f9f6);
  font-family: "PingFang SC", "Microsoft YaHei", "Segoe UI", sans-serif;
  line-height: 1.4;
  transform: scale(var(--phone-scale, 1));
  transform-origin: top left;
}

.app-screen-head {
  display: flex;
  align-items: center;
  gap: 7px;
  padding: 20px 13px 12px;
}

.app-screen-logo {
  width: auto;
  height: 24px;
  object-fit: contain;
}

.app-screen-title {
  display: flex;
  flex-direction: column;
  gap: 3px;
  line-height: 1;
}

.app-screen-title strong {
  color: #121a18;
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-size: 14px;
}

.app-screen-title em {
  color: #7e8a86;
  font-family: "Times New Roman", Georgia, serif;
  font-size: 6.5px;
  font-style: italic;
}

.screen-grid {
  display: grid;
  align-content: start;
  flex: 1;
  min-height: 0;
  padding: 0 12px;
  overflow: hidden;
}

.screen-grid img {
  display: block;
  width: 100%;
  object-fit: cover;
  background: #e7efec;
}

.screen-grid--landscape,
.screen-grid--portrait {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 9px;
}

.screen-grid--landscape img {
  aspect-ratio: 16 / 11;
  border-radius: 13px;
}

.screen-grid--portrait img {
  aspect-ratio: 10 / 16;
  border-radius: 14px;
}

.screen-grid--avatar {
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 8px;
  padding: 0 11px;
}

.screen-grid--avatar img {
  aspect-ratio: 1 / 1;
  border-radius: 12px;
}

.avatar-more {
  grid-column: 1 / -1;
  color: #9aa6a2;
  font-size: 7.5px;
  text-align: center;
}

.feed {
  position: relative;
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 9px;
  min-height: 0;
  padding: 0 9px;
  overflow: hidden;
}

.feed-card {
  padding: 9px 10px 8px;
  border: 1px solid rgba(17, 24, 39, 0.05);
  border-radius: 13px;
  background: #ffffff;
}

.feed-head {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 7px;
}

.feed-avatar {
  display: grid;
  place-items: center;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  color: #ffffff;
  font-size: 9px;
  font-weight: 600;
}

.feed-user {
  display: flex;
  flex-direction: column;
  flex: 1;
  min-width: 0;
}

.feed-user strong {
  color: #1c2724;
  font-size: 9px;
}

.feed-user em {
  color: #98a39f;
  font-size: 7px;
  font-style: normal;
}

.feed-chip {
  padding: 2px 7px;
  border: 1px solid rgba(91, 180, 159, 0.28);
  border-radius: 999px;
  color: #2f8b76;
  background: rgba(91, 180, 159, 0.1);
  font-size: 7px;
}

.feed-card h4 {
  margin: 0 0 4px;
  color: #16211e;
  font-size: 11px;
}

.feed-card p {
  margin: 0 0 7px;
  color: #6b7672;
  font-size: 8px;
  line-height: 1.65;
}

.feed-pics {
  display: grid;
  gap: 5px;
  margin-bottom: 7px;
}

.feed-pics--two {
  grid-template-columns: repeat(2, minmax(0, 1fr));
}

.feed-pics img {
  width: 100%;
  aspect-ratio: 16 / 7;
  border-radius: 8px;
  object-fit: cover;
}

.feed-pics--two img {
  aspect-ratio: 16 / 11;
}

.feed-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  margin-bottom: 6px;
  color: #2f8b76;
  font-size: 7.5px;
}

.feed-foot {
  display: flex;
  align-items: center;
  gap: 11px;
  padding-top: 6px;
  border-top: 1px solid rgba(17, 24, 39, 0.05);
  color: #8b9692;
  font-size: 7.5px;
}

.feed-foot span {
  display: inline-flex;
  align-items: center;
  gap: 3px;
}

.feed-foot svg {
  width: 10px;
  height: 10px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.7;
}

.feed-fab {
  position: absolute;
  right: 8px;
  bottom: 60px;
  display: grid;
  place-items: center;
  width: 28px;
  height: 28px;
  border-radius: 50%;
  color: #ffffff;
  background: #2f8b76;
  font-size: 17px;
  box-shadow: 0 6px 14px rgba(47, 139, 118, 0.3);
}

.app-tabbar {
  position: absolute;
  right: 10px;
  bottom: 10px;
  left: 10px;
  display: flex;
  align-items: center;
  justify-content: space-around;
  height: 44px;
  border: 1px solid rgba(17, 24, 39, 0.06);
  border-radius: 18px;
  background: rgba(255, 255, 255, 0.82);
}

.app-tab {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 2px;
  height: 34px;
  padding: 0 7px;
  border: 0;
  border-radius: 12px;
  color: #8a9692;
  background: transparent;
  font-family: inherit;
  line-height: 1;
  cursor: pointer;
}

.app-tab svg {
  width: 14px;
  height: 14px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.8;
}

.app-tab i {
  font-size: 7px;
  font-style: normal;
}

.app-tab.is-active {
  color: #2f8b76;
  background: rgba(91, 180, 159, 0.14);
  font-weight: 600;
}

.app-toast {
  position: fixed;
  bottom: 36px;
  left: 50%;
  z-index: 260;
  padding: 10px 18px;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  color: var(--text-main);
  background: var(--surface-color);
  box-shadow: 0 12px 32px var(--shadow-color);
  font-size: 12px;
  white-space: nowrap;
  transform: translateX(-50%);
}

@keyframes app-ink-breathe {
  0% {
    transform: scale(1.002) translate3d(0, 0, 0);
  }
  100% {
    transform: scale(1.018) translate3d(0, -4px, 0);
  }
}

@keyframes app-mist-drift {
  0% {
    transform: translate3d(-4%, 2%, 0) scale(0.96);
  }
  100% {
    transform: translate3d(6%, -4%, 0) scale(1.08);
  }
}

@keyframes app-petal-fall {
  0% {
    opacity: 0;
    transform: translate3d(0, 0, 0) rotate(0deg);
  }
  6% {
    opacity: 0.6;
  }
  20% {
    transform: translate3d(28px, 23vh, 0) rotate(80deg);
  }
  40% {
    transform: translate3d(-22px, 45vh, 0) rotate(165deg);
  }
  60% {
    transform: translate3d(26px, 67vh, 0) rotate(250deg);
  }
  80% {
    opacity: 0.42;
    transform: translate3d(-18px, 89vh, 0) rotate(330deg);
  }
  100% {
    opacity: 0;
    transform: translate3d(-36px, 114vh, 0) rotate(420deg);
  }
}

@keyframes app-petal-fall-alt {
  0% {
    opacity: 0;
    transform: translate3d(0, 0, 0) rotate(20deg);
  }
  6% {
    opacity: 0.6;
  }
  20% {
    transform: translate3d(-26px, 24vh, 0) rotate(-70deg);
  }
  40% {
    transform: translate3d(24px, 46vh, 0) rotate(-160deg);
  }
  60% {
    transform: translate3d(-24px, 68vh, 0) rotate(-245deg);
  }
  80% {
    opacity: 0.42;
    transform: translate3d(20px, 90vh, 0) rotate(-330deg);
  }
  100% {
    opacity: 0;
    transform: translate3d(36px, 114vh, 0) rotate(-420deg);
  }
}

@keyframes app-petal-lift {
  0% {
    opacity: 0;
    transform: translate3d(0, 0, 0) rotate(0deg);
  }
  12% {
    opacity: 0.55;
  }
  50% {
    opacity: 0.45;
    transform: translate3d(46px, -16vh, 0) rotate(120deg);
  }
  100% {
    opacity: 0;
    transform: translate3d(110px, -36vh, 0) rotate(260deg);
  }
}

@keyframes app-petal-lift-alt {
  0% {
    opacity: 0;
    transform: translate3d(0, 0, 0) rotate(-20deg);
  }
  12% {
    opacity: 0.55;
  }
  50% {
    opacity: 0.45;
    transform: translate3d(38px, -20vh, 0) rotate(-140deg);
  }
  100% {
    opacity: 0;
    transform: translate3d(84px, -42vh, 0) rotate(-280deg);
  }
}

@keyframes app-enter {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: none;
  }
}

@media (max-width: 900px) {
  .app-page {
    justify-content: flex-start;
    padding: 24px 22px 44px;
  }

  .app-hero {
    grid-template-columns: 1fr;
    gap: 32px;
  }

  .app-intro {
    order: -1;
    align-items: center;
    max-width: none;
    text-align: center;
  }

  .app-features {
    max-width: 480px;
  }

  .app-actions {
    align-items: center;
  }

  .app-device {
    --phone-width: 236px;
  }
}

@media (max-width: 480px) {
  .app-page {
    padding: 20px 16px 40px;
  }

  .app-title {
    font-size: 31px;
  }

  .app-buttons,
  .app-actions {
    flex-direction: column;
    align-items: center;
  }

  .app-device {
    --phone-width: 220px;
  }

  .app-toast {
    width: calc(100vw - 32px);
    white-space: normal;
    text-align: center;
  }
}

@media (prefers-reduced-motion: reduce) {
  .app-bg-scene,
  .app-bg-mist,
  .app-bg-petal {
    animation: none;
  }

  .app-bg-petal {
    display: none;
  }

  .app-intro,
  .app-preview {
    animation: none;
  }

  .phone-swap-enter-active,
  .phone-swap-leave-active {
    transition: none;
  }
}
</style>
