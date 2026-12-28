<script setup>
import { computed, onMounted, ref } from "vue";
import { useRouter, useRoute } from "vue-router";
import { getTheme, setTheme } from "@/utils/theme";
import SiteFooter from "@/components/SiteFooter.vue";
import ScrollToTop from "@/components/ScrollToTop.vue";
import AiAssistant from "@/components/AiAssistant.vue";
import LoginView from "@/views/login/index.vue";
import { useUserStore } from "@/store/userloginstatus";
import LayoutClock from "@/components/LayoutClock.vue";

const router = useRouter();
const route = useRoute();
const userStore = useUserStore();
const loginModalOpen = ref(false);

const isLoggedIn = computed(() =>
  Boolean(userStore.userInfo.id || userStore.userInfo.nickname),
);
const userInfo = computed(() => userStore.userInfo);
const userInitial = computed(
  () => Array.from(userInfo.value.nickname.trim())[0] || "墨",
);
const currentUser = computed(() => {
  const info = userInfo.value;
  return {
    ...info,
    name: info.nickname || "墨云用户",
    account: info.id || info.email || "",
    avatarImage: info.avatar || "",
    avatar: userInitial.value,
  };
});

const logout = () => {
  userStore.logout();
  if (route.name === "profile") router.push("/landscape");
};

const goto = (path) => {
  router.push(path.startsWith("/") ? path : { name: path });
};

const userLevel = 4;
const userLevelTitle = "溪山墨痕";
const userLevelColor = "#5f83e8";
const userNextLevel = { points: 1800 };
const userLevelProgress = 56;
const userPointsGap = 520;
const userStats = [
  { label: "获赞", value: 128 },
  { label: "关注", value: 24 },
  { label: "粉丝", value: 36 },
];

const likedWorks = ref([]);
const favoriteWorks = ref([]);

const loadMyWorks = () => {
  likedWorks.value = [
    {
      id: "like-01",
      cover: "https://picsum.photos/seed/moyun-like-01/300/300",
    },
    {
      id: "like-02",
      cover: "https://picsum.photos/seed/moyun-like-02/300/300",
    },
    {
      id: "like-03",
      cover: "https://picsum.photos/seed/moyun-like-03/300/300",
    },
  ];

  favoriteWorks.value = [
    {
      id: "favorite-01",
      cover: "https://picsum.photos/seed/moyun-favorite-01/300/300",
    },
    {
      id: "favorite-02",
      cover: "https://picsum.photos/seed/moyun-favorite-02/300/300",
    },
    {
      id: "favorite-03",
      cover: "https://picsum.photos/seed/moyun-favorite-03/300/300",
    },
  ];
};

const isDark = ref(getTheme() === "dark");

const changeTheme = (theme) => {
  setTheme(theme);
  isDark.value = theme === "dark";
};

const navItems = [
  {
    key: "landscape",
    name: "横屏壁纸",
    icon: "M3 6h18v12H3zM9 21h6",
  },
  {
    key: "portrait",
    name: "竖屏壁纸",
    icon: "M7 3h10v18H7zM11 18h2",
  },
  {
    key: "avatar",
    name: "头像制作",
    icon: "M12 3a9 9 0 1 0 0 18a9 9 0 1 0 0-18M15.1 10a3.1 3.1 0 1 1-6.2 0 3.1 3.1 0 0 1 6.2 0M6.4 18.7a6.2 6.2 0 0 1 11.2 0",
  },
  {
    key: "community",
    name: "社区",
    icon: "M21 12a8 8 0 0 1-8 8H7l-4 3v-6.4A8 8 0 1 1 21 12z",
  },
  {
    key: "software",
    name: "应用下载",
    icon: "M12 3v12M7 10l5 5 5-5M5 21h14",
  },
];

const keyword = ref("");
const filterOpen = ref(false);
const filterCategories = ["风景", "城市", "极简", "动漫", "动物", "游戏"];
const selectedCats = ref([]);
const selectedOrient = ref([]);
const selectedTypes = ref([]);
const selectedRes = ref([]);

const activeFilterCount = computed(
  () =>
    selectedCats.value.length +
    selectedOrient.value.length +
    selectedTypes.value.length +
    selectedRes.value.length,
);

const filtered = computed(() => {
  let count = 144;
  if (selectedOrient.value.length === 1) count = 72;
  if (selectedCats.value.length) {
    count = Math.max(1, Math.round((count / 6) * selectedCats.value.length));
  }
  return Array.from({ length: count });
});

const toggleIn = (list, value) => {
  const index = list.value.indexOf(value);
  if (index >= 0) list.value.splice(index, 1);
  else list.value.push(value);
};

const toggleCat = (value) => toggleIn(selectedCats, value);
const toggleOrient = (value) => toggleIn(selectedOrient, value);
const toggleType = (value) => toggleIn(selectedTypes, value);
const toggleRes = (value) => toggleIn(selectedRes, value);
const toggleFilterPanel = () => {
  filterOpen.value = !filterOpen.value;
};
const closeFilter = () => {
  filterOpen.value = false;
};
const resetFilters = () => {
  selectedCats.value = [];
  selectedOrient.value = [];
  selectedTypes.value = [];
  selectedRes.value = [];
};

onMounted(() => {
  loadMyWorks();
});
</script>

<template>
  <div class="layout">
    <el-container>
      <el-header class="header">
        <div class="nav-container">
          <div class="logo">
            <img
              class="logo-mark logo-mark--light"
              src="@/assets/moyun-logo-light.png"
              alt="墨云壁纸"
            />
            <img
              class="logo-mark logo-mark--dark"
              src="@/assets/moyun-logo.png"
              alt="墨云壁纸"
            />
            <span class="logo-text">
              <span class="logo-cn"><strong>墨云</strong><em>壁纸</em></span>
              <small>MOYUN WALLPAPER</small>
            </span>
          </div>

          <ul class="nav-menu">
            <li
              v-for="item in navItems"
              :class="{ active: route.name === item.key }"
              @click="goto(item.key)"
            >
              <svg
                width="15"
                height="15"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <path :d="item.icon"></path>
              </svg>
              <span class="nav-text">{{ item.name }}</span>
            </li>
          </ul>

          <div class="nav-right">
            <LayoutClock />
            <label class="search">
              <svg
                width="15"
                height="15"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
                aria-hidden="true"
              >
                <circle cx="11" cy="11" r="7"></circle>
                <path d="m20 20-3.5-3.5"></path>
              </svg>
              <input
                v-model="keyword"
                type="search"
                placeholder="搜索壁纸、标签"
              />
              <button
                class="search-filter"
                :class="{ active: activeFilterCount > 0 }"
                type="button"
                aria-label="高级筛选"
                title="高级筛选"
                @click.stop.prevent="toggleFilterPanel"
              >
                <svg
                  width="15"
                  height="15"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path d="M4 6h16M7 12h10M10 18h4"></path>
                </svg>
                <span
                  v-if="activeFilterCount > 0"
                  class="search-filter-dot"
                ></span>
              </button>
            </label>

            <button
              class="nav-announcement"
              type="button"
              @click="loginModalOpen = true"
            >
              消息
            </button>

            <button
              v-if="!isLoggedIn"
              class="nav-login"
              type="button"
              @click="loginModalOpen = true"
            >
              登录
            </button>

            <div v-else class="user-wrap">
              <button
                class="nav-user"
                type="button"
                :aria-label="`${currentUser.name}的账号信息`"
                :title="currentUser.name"
              >
                <span class="nav-user-avatar">
                  <img
                    v-if="currentUser.avatarImage"
                    :src="currentUser.avatarImage"
                    alt=""
                  />
                  <template v-else>{{ currentUser.avatar }}</template>
                </span>
              </button>

              <div class="user-menu" role="dialog" aria-label="账号信息">
                <div class="user-menu-head">
                  <span class="user-menu-avatar">
                    <img
                      v-if="currentUser.avatarImage"
                      :src="currentUser.avatarImage"
                      alt=""
                    />
                    <template v-else>{{ currentUser.avatar }}</template>
                  </span>
                  <span class="user-menu-id">
                    <b class="user-menu-name">{{ currentUser.name }}</b>
                    <span class="user-menu-level">
                      Lv.{{ userLevel }} · {{ userLevelTitle }}
                    </span>
                    <span class="user-menu-track">
                      <i
                        :style="{
                          width: userLevelProgress + '%',
                          background: userLevelColor,
                        }"
                      ></i>
                    </span>
                    <span class="user-menu-tip">
                      <template v-if="userNextLevel">
                        再获 {{ userPointsGap }} 积分升级
                      </template>
                      <template v-else>已达最高等级</template>
                    </span>
                  </span>
                </div>

                <div class="user-menu-stats">
                  <div v-for="item in userStats" :key="item.label">
                    <b>{{ item.value }}</b>
                    <span>{{ item.label }}</span>
                  </div>
                </div>

                <div v-if="likedWorks.length" class="user-menu-works">
                  <div class="user-menu-works-head">
                    <span>我的喜欢</span>
                    <button
                      type="button"
                      class="user-menu-works-all"
                      @click="goto('/profile')"
                    >
                      查看全部
                    </button>
                  </div>
                  <div class="user-menu-works-grid">
                    <img
                      v-for="work in likedWorks"
                      :key="work.id"
                      :src="work.cover"
                      alt="作品封面"
                      loading="lazy"
                    />
                  </div>
                </div>

                <div v-if="favoriteWorks.length" class="user-menu-works">
                  <div class="user-menu-works-head">
                    <span>我的收藏</span>
                    <button
                      type="button"
                      class="user-menu-works-all"
                      @click="goto('/profile')"
                    >
                      查看全部
                    </button>
                  </div>
                  <div class="user-menu-works-grid">
                    <img
                      v-for="work in favoriteWorks"
                      :key="work.id"
                      :src="work.cover"
                      alt="作品封面"
                      loading="lazy"
                    />
                  </div>
                </div>

                <div class="user-menu-actions">
                  <button
                    class="user-menu-btn"
                    type="button"
                    @click="goto('/profile')"
                  >
                    个人中心
                  </button>
                  <button
                    class="user-menu-btn is-ghost"
                    type="button"
                    @click="logout"
                  >
                    退出
                  </button>
                </div>
              </div>
            </div>

            <button class="nav-submit" type="button">投稿</button>

            <button
              class="theme-switch"
              :class="{ 'is-light': !isDark }"
              type="button"
              role="switch"
              :aria-checked="isDark"
              :aria-label="isDark ? '切换到浅色模式' : '切换到深色模式'"
              :title="isDark ? '切换到浅色模式' : '切换到深色模式'"
              @click="changeTheme(isDark ? 'light' : 'dark')"
            >
              <span class="theme-switch-thumb">
                <svg
                  v-if="!isDark"
                  width="13"
                  height="13"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.9"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <circle cx="12" cy="12" r="4"></circle>
                  <path
                    d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
                  ></path>
                </svg>
                <svg
                  v-if="isDark"
                  width="13"
                  height="13"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.9"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"></path>
                </svg>
              </span>
            </button>
          </div>
        </div>
      </el-header>

      <el-main>
        <router-view />
      </el-main>
    </el-container>

    <div v-if="filterOpen" class="filter-mask" @click.self="closeFilter"></div>
    <transition name="filter-pop">
      <div
        v-if="filterOpen"
        class="filter-panel"
        role="dialog"
        aria-label="高级筛选"
      >
        <div class="filter-group">
          <div class="filter-group-title">分类</div>
          <div class="filter-chips">
            <button
              v-for="c in filterCategories"
              :key="c"
              class="filter-chip"
              :class="{ on: selectedCats.includes(c) }"
              @click="toggleCat(c)"
            >
              {{ c }}
            </button>
          </div>
        </div>
        <div class="filter-group">
          <div class="filter-group-title">方向</div>
          <div class="filter-chips">
            <button
              v-for="o in ['横屏', '竖屏']"
              :key="o"
              class="filter-chip"
              :class="{ on: selectedOrient.includes(o) }"
              @click="toggleOrient(o)"
            >
              {{ o }}
            </button>
          </div>
        </div>
        <div class="filter-group">
          <div class="filter-group-title">类型</div>
          <div class="filter-chips">
            <button
              class="filter-chip"
              :class="{ on: selectedTypes.includes('动态') }"
              @click="toggleType('动态')"
            >
              动态
            </button>
            <button
              class="filter-chip"
              :class="{ on: selectedTypes.includes('静态') }"
              @click="toggleType('静态')"
            >
              静态
            </button>
          </div>
        </div>
        <div class="filter-group">
          <div class="filter-group-title">分辨率</div>
          <div class="filter-chips">
            <button
              v-for="r in ['4K', '2K', '1080P']"
              :key="r"
              class="filter-chip"
              :class="{ on: selectedRes.includes(r) }"
              @click="toggleRes(r)"
            >
              {{ r }}
            </button>
          </div>
        </div>
        <div class="filter-foot">
          <span class="filter-result">共 {{ filtered.length }} 张</span>
          <button class="filter-reset" @click="resetFilters">重置</button>
          <button class="filter-confirm" @click="closeFilter">完成</button>
        </div>
      </div>
    </transition>

    <ScrollToTop />

    <LoginView v-if="loginModalOpen" @close="loginModalOpen = false" />

    <AiAssistant />

    <SiteFooter />
  </div>
</template>

<style scoped>
.layout {
  width: 100%;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  background-color: var(--bg-color);
}

.layout > .el-container {
  width: 100%;
  flex: 1 0 auto;
  padding-top: 64px;
  box-sizing: border-box;
}

.header {
  position: fixed;
  top: 0;
  right: 0;
  left: 0;
  z-index: 50;
  height: 64px;
  width: 100%;
  margin: 0 auto;
  background-color: var(--header-color);
}

.nav-container {
  display: flex;
  align-items: center;
  gap: 32px;
  width: 100%;
  height: 100%;
}

.logo {
  display: flex;
  align-items: center;
  flex-shrink: 0;
  gap: 11px;
  padding: 0;
  border: 0;
  border-radius: 0;
  color: var(--logo-text-color);
  background: transparent;
}

.logo-text {
  display: inline-flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
  line-height: 1;
}

.logo-cn {
  display: inline-flex;
  align-items: baseline;
  gap: 2px;
}

.logo-text small {
  display: block;
  color: var(--text-secondary);
  font-family: "Times New Roman", Georgia, "Noto Serif", serif;
  font-size: 9.5px;
  font-weight: 600;
  font-style: italic;
  letter-spacing: 0;
  line-height: 1;
  white-space: nowrap;
}

.logo-text strong {
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: 0.08em;
}

.logo-text em {
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-style: normal;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: 0.08em;
  color: #5bb49f;
}

html[data-theme="light"] .logo-text em {
  color: #1f7a68;
}

.logo-mark {
  display: block;
  width: auto;
  height: 40px;
  max-width: 72px;
  flex: 0 0 auto;
  padding: 0;
  border-radius: 0;
  background: transparent;
  object-fit: contain;
}

.logo-mark--dark {
  display: none;
}

html[data-theme="light"] .logo-mark--light {
  display: none;
}

html[data-theme="light"] .logo-mark--dark {
  display: block;
}

.nav-menu {
  list-style: none;
  display: flex;
  align-items: center;
  gap: 2px;
  margin: 0 auto 0 0;
  padding: 0;
}

.nav-menu li {
  position: relative;
  display: inline-flex;
  align-items: center;
  overflow: hidden;
  gap: 6px;
  padding: 8px 13px;
  border: none;
  border-radius: 8px;
  color: var(--text-color);
  background: transparent;
  font-size: 13px;
  cursor: pointer;
  white-space: nowrap;
  isolation: isolate;
}

.nav-menu li::after {
  content: "";
  position: absolute;
  top: -80%;
  bottom: -80%;
  left: -90%;
  width: 50%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.3),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.42s ease;
  pointer-events: none;
}

.nav-menu li:hover::after {
  left: 140%;
}

.nav-menu li svg {
  opacity: 0.65;
}

.nav-menu li:hover {
  color: var(--text-primary-color);
  background: var(--active-hover-color);
}

.nav-menu li.active {
  color: var(--active-text-color);
  background: var(--active-bg-color);
  font-weight: 600;
}

.nav-menu li.active svg {
  opacity: 1;
}

.nav-right {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-shrink: 0;
}

@media (max-width: 1400px) {
  .nav-container {
    gap: 20px;
  }

  .nav-menu li {
    padding: 8px 10px;
    font-size: 12.5px;
  }

  .nav-right {
    gap: 8px;
  }

  .nav-right .search {
    width: 190px;
  }
}

@media (max-width: 1240px) {
  .nav-menu li {
    padding: 8px 5px;
  }

  .nav-right {
    gap: 4px;
  }

  .nav-right .search {
    width: 188px;
  }
}

@media (max-width: 1100px) {
  .nav-container {
    gap: 7px;
  }

  .nav-menu li {
    padding: 8px 3px;
  }

  .nav-right {
    gap: 2px;
  }

  .nav-right .search {
    width: 180px;
    padding: 0 10px;
  }

  .nav-right .search input {
    font-size: 12px;
  }

  .nav-right .search-filter {
    width: 20px;
  }

  .nav-right .nav-announcement,
  .nav-right .nav-submit {
    padding: 0 8px;
  }
}

.search {
  display: flex;
  align-items: center;
  gap: 8px;
  width: 230px;
  height: 38px;
  padding: 0 12px;
  border: 1px solid var(--border-color);
  border-radius: 9px;
  background: var(--input-bg-color);
}

.search svg {
  flex: 0 0 auto;
  color: var(--text-color);
}

.search input {
  min-width: 0;
  flex: 1;
  width: 100%;
  color: var(--input-color);
  background: transparent;
  border: none;
  outline: none;
  font-size: 13px;
}

.search input::placeholder {
  color: var(--text-color);
}

.search-filter {
  position: relative;
  z-index: 2;
  width: 26px;
  height: 26px;
  flex: 0 0 auto;
  display: grid;
  place-items: center;
  padding: 0;
  border: 0;
  border-radius: 7px;
  color: var(--text-color);
  background: transparent;
  cursor: pointer;
  transition:
    color 0.16s ease,
    background 0.16s ease;
}

.search-filter:hover {
  color: var(--text-primary-color);
  background: rgba(255, 255, 255, 0.08);
}

.search-filter.active {
  color: #78a5ff;
}

.search-filter-dot {
  position: absolute;
  top: 3px;
  right: 3px;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: #78a5ff;
  box-shadow: 0 0 6px rgba(120, 165, 255, 0.8);
}

.search-filter svg {
  color: inherit;
}

.filter-mask {
  position: fixed;
  inset: 64px 0 0;
  z-index: 40;
}

.filter-panel {
  position: fixed;
  top: 72px;
  right: 24px;
  z-index: 45;
  width: 300px;
  padding: 16px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 16px;
  color: #e6e8ec;
  background: linear-gradient(
    180deg,
    rgba(30, 34, 41, 0.98),
    rgba(16, 18, 23, 0.98)
  );
  box-shadow: 0 24px 60px rgba(0, 0, 0, 0.42);
  -webkit-backdrop-filter: blur(22px) saturate(145%);
  backdrop-filter: blur(22px) saturate(145%);
}

.filter-group {
  margin-bottom: 14px;
}

.filter-group:last-of-type {
  margin-bottom: 0;
}

.filter-group-title {
  margin-bottom: 8px;
  color: #8b919b;
  font-size: 11px;
  letter-spacing: 0.04em;
}

.filter-chips {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.filter-chip {
  padding: 5px 11px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  border-radius: 999px;
  color: #cfd3da;
  background: rgba(255, 255, 255, 0.045);
  font-size: 11px;
  cursor: pointer;
}

.filter-chip:hover {
  border-color: rgba(255, 255, 255, 0.3);
  color: #ffffff;
}

.filter-chip.on {
  border-color: rgba(120, 165, 255, 0.62);
  color: #a9c8ff;
  background: rgba(120, 165, 255, 0.18);
}

.filter-foot {
  display: flex;
  align-items: center;
  gap: 9px;
  margin-top: 16px;
  padding-top: 12px;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
}

.filter-result {
  flex: 1;
  color: #8b919b;
  font-size: 11px;
}

.filter-reset,
.filter-confirm {
  height: 31px;
  padding: 0 12px;
  border-radius: 9px;
  font-size: 11px;
  cursor: pointer;
}

.filter-reset {
  border: 1px solid rgba(255, 255, 255, 0.14);
  color: #cfd3da;
  background: transparent;
}

.filter-reset:hover {
  background: rgba(255, 255, 255, 0.07);
}

.filter-confirm {
  border: 0;
  color: #0b0e12;
  background: #9cc2ff;
  font-weight: 600;
}

.filter-confirm:hover {
  background: #b7d3ff;
}

.filter-pop-enter-active,
.filter-pop-leave-active {
  transition:
    opacity 0.18s ease,
    transform 0.18s ease;
}

.filter-pop-enter-from,
.filter-pop-leave-to {
  opacity: 0;
  transform: translateY(-8px) scale(0.98);
}

@media (max-width: 480px) {
  .filter-panel {
    right: 12px;
    left: 12px;
    width: auto;
  }
}

:global(html[data-theme="light"]) .filter-panel {
  border-color: rgba(15, 23, 42, 0.1);
  color: #1f2329;
  background: linear-gradient(
    180deg,
    rgba(255, 255, 255, 0.98),
    rgba(247, 249, 252, 0.98)
  );
  box-shadow: 0 24px 60px rgba(15, 23, 42, 0.18);
}

:global(html[data-theme="light"]) .filter-group-title,
:global(html[data-theme="light"]) .filter-result {
  color: #6b7280;
}

:global(html[data-theme="light"]) .filter-chip {
  border-color: rgba(15, 23, 42, 0.12);
  color: #4b5563;
  background: rgba(15, 23, 42, 0.03);
}

:global(html[data-theme="light"]) .filter-chip.on {
  border-color: rgba(43, 98, 216, 0.5);
  color: #2b62d8;
  background: rgba(43, 98, 216, 0.08);
}

:global(html[data-theme="light"]) .filter-foot {
  border-top-color: rgba(15, 23, 42, 0.08);
}

:global(html[data-theme="light"]) .filter-reset {
  border-color: rgba(15, 23, 42, 0.14);
  color: #4b5563;
}

:global(html[data-theme="light"]) .search-filter:hover {
  color: #111827;
  background: rgba(17, 24, 39, 0.06);
}

.nav-login {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  height: 38px;
  padding: 0 16px;
  border: 1px solid transparent;
  border-radius: 9px;
  color: var(--active-text-color);
  background: var(--active-bg-color);
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.nav-login:hover {
  background: var(--login-color);
}

.user-wrap {
  position: relative;
  display: inline-flex;
  align-items: center;
}

.nav-user {
  display: inline-grid;
  place-items: center;
  padding: 0;
  border: 0;
  border-radius: 50%;
  background: transparent;
  cursor: pointer;
}

.nav-user-avatar {
  display: grid;
  place-items: center;
  width: 36px;
  height: 36px;
  overflow: hidden;
  border: 1px solid var(--border-color);
  border-radius: 50%;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 14px;
  font-weight: 700;
  transition:
    border-color 0.18s ease,
    opacity 0.18s ease;
}

.nav-user:hover .nav-user-avatar,
.user-wrap:focus-within .nav-user-avatar {
  border-color: var(--border-hover-color);
  opacity: 0.86;
}

.nav-user-avatar img,
.user-menu-avatar img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.user-menu {
  position: absolute;
  top: calc(100% + 12px);
  right: 0;
  z-index: 80;
  width: min(364px, calc(100vw - 24px));
  padding: 17px 17px 15px;
  border: 1px solid var(--border-color);
  border-radius: 14px;
  color: var(--text-main);
  background: var(--panel-solid);
  box-shadow: 0 18px 46px var(--shadow-color);
  opacity: 0;
  visibility: hidden;
  pointer-events: none;
  transform: translateY(-6px) scale(0.98);
  transform-origin: top right;
  transition:
    opacity 0.18s ease,
    transform 0.18s ease,
    visibility 0.18s ease;
}

.user-menu::before {
  content: "";
  position: absolute;
  top: -13px;
  right: 0;
  left: 0;
  height: 13px;
}

.user-wrap:hover .user-menu,
.user-wrap:focus-within .user-menu {
  opacity: 1;
  visibility: visible;
  pointer-events: auto;
  transform: translateY(0) scale(1);
}

html[data-theme="light"] .user-menu {
  background: #ffffff;
}

.user-menu-head {
  display: flex;
  align-items: center;
  gap: 12px;
  min-width: 0;
}

.user-menu-avatar {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 60px;
  height: 60px;
  overflow: hidden;
  border-radius: 50%;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 20px;
  font-weight: 700;
}

.user-menu-id {
  display: flex;
  flex: 1 1 auto;
  flex-direction: column;
  gap: 5px;
  min-width: 0;
}

.user-menu-name {
  overflow: hidden;
  color: var(--text-main);
  font-size: 14px;
  font-weight: 600;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.user-menu-level {
  color: var(--text-muted);
  font-size: 11px;
  letter-spacing: 0.04em;
}

.user-menu-track {
  display: block;
  height: 6px;
  margin-top: 2px;
  overflow: hidden;
  border-radius: 999px;
  background: var(--surface-hover);
}

.user-menu-track i {
  display: block;
  height: 100%;
  border-radius: inherit;
  transition: width 0.45s ease;
}

.user-menu-tip {
  color: var(--text-muted);
  font-size: 11px;
}

.user-menu-stats {
  display: flex;
  margin-top: 13px;
  padding: 11px 0;
  border-top: 1px solid var(--border-soft);
  border-bottom: 1px solid var(--border-soft);
}

.user-menu-stats > div {
  display: flex;
  flex: 1 1 0;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}

.user-menu-stats b {
  color: var(--text-main);
  font-size: 14px;
  font-weight: 600;
}

.user-menu-stats span {
  color: var(--text-muted);
  font-size: 11px;
}

.user-menu-works {
  margin-top: 12px;
}

.user-menu-works-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  color: var(--text-muted);
  font-size: 11px;
}

.user-menu-works-all {
  padding: 0;
  border: 0;
  color: var(--text-muted);
  background: transparent;
  font-size: 11px;
  cursor: pointer;
}

.user-menu-works-all:hover {
  color: var(--text-main);
}

.user-menu-works-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 6px;
  margin-top: 8px;
}

.user-menu-works-grid img {
  display: block;
  width: 100%;
  aspect-ratio: 1 / 1;
  border-radius: 8px;
  object-fit: cover;
}

.user-menu-actions {
  display: flex;
  gap: 8px;
  margin-top: 12px;
}

.user-menu-btn {
  flex: 1 1 0;
  height: 32px;
  border: 1px solid var(--border-soft);
  border-radius: 8px;
  color: var(--text-main);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
  transition:
    border-color 0.16s ease,
    background 0.16s ease;
}

.user-menu-btn:hover {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.user-menu-btn.is-ghost {
  border-color: rgba(224, 106, 103, 0.45);
  color: #e06a67;
  background: rgba(224, 106, 103, 0.08);
}

.user-menu-btn.is-ghost:hover {
  border-color: rgba(253, 84, 81, 0.74);
  color: #ffffff;
  font-weight: 500;
  background: rgb(253, 67, 64);
}

.nav-announcement,
.nav-submit {
  display: inline-flex;
  align-items: center;
  height: 34px;
  padding: 0 12px;
  border: 1px solid var(--border-color);
  border-radius: 999px;
  color: var(--text-color);
  background: var(--header-color);
  font-size: 12px;
  white-space: nowrap;
  cursor: pointer;
}

.nav-announcement:hover,
.nav-submit:hover {
  border-color: var(--border-hover-color);
}

.search {
  position: relative;
  overflow: hidden;
  isolation: isolate;
}

.search::after {
  content: "";
  position: absolute;
  top: -80%;
  bottom: -80%;
  left: -85%;
  width: 45%;
  background: linear-gradient(
    100deg,
    transparent,
    rgba(255, 255, 255, 0.32),
    transparent
  );
  transform: skewX(-18deg);
  transition: left 0.55s ease;
  pointer-events: none;
}

.search:hover::after,
.search:focus-within::after {
  left: 135%;
}

.theme-switch {
  position: relative;
  width: 50px;
  height: 28px;
  flex: 0 0 auto;
  padding: 0;
  border: 1px solid var(--border-color);
  border-radius: 999px;
  background:
    linear-gradient(
      135deg,
      rgba(255, 255, 255, 0.1),
      rgba(255, 255, 255, 0.03)
    ),
    rgba(12, 13, 17, 0.5);
  -webkit-backdrop-filter: blur(12px);
  backdrop-filter: blur(12px);
  cursor: pointer;
  transition:
    background 0.25s ease,
    border-color 0.25s ease,
    box-shadow 0.25s ease;
}

.theme-switch:hover {
  border-color: #d3d3d3;
  box-shadow: 0 0 20px rgba(150, 200, 255, 0.14);
}

.theme-switch-thumb {
  position: absolute;
  top: 3px;
  left: 3px;
  width: 22px;
  height: 22px;
  display: grid;
  place-items: center;
  border-radius: 50%;
  background: linear-gradient(180deg, #ffffff, #dfe6ef);
  color: #1f2937;
  box-shadow:
    0 2px 8px rgba(0, 0, 0, 0.35),
    inset 0 1px 0 #ffffff;
  transition:
    transform 0.28s cubic-bezier(0.22, 0.8, 0.3, 1),
    background 0.25s ease;
}

.theme-switch:not(.is-light) .theme-switch-thumb {
  transform: translateX(22px);
}

.theme-switch svg {
  display: block;
}

.theme-switch.is-light {
  border-color: rgba(17, 24, 39, 0.12);
  background: rgba(255, 255, 255, 0.72);
  box-shadow: inset 0 1px 0 #ffffff;
}

.theme-switch.is-light:hover {
  border-color: rgba(17, 24, 39, 0.24);
  box-shadow: 0 0 20px rgba(120, 160, 210, 0.16);
}

.theme-switch.is-light .theme-switch-thumb {
  background: linear-gradient(180deg, #ffffff, #eef1f5);
  color: #b45309;
  box-shadow:
    0 2px 8px rgba(15, 23, 42, 0.18),
    inset 0 1px 0 #ffffff;
}
</style>
