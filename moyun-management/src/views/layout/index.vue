<script setup>
import { computed, h, ref, watch } from "vue";
import { useRouter, useRoute } from "vue-router";
import { getTheme, setTheme } from "@/utils/theme";
import SidebarMenu from "@/components/SidebarMenu.vue";

const router = useRouter();
const route = useRoute();

const createIcon = (path) => ({
  name: "SidebarIcon",
  render() {
    return h(
      "svg",
      {
        viewBox: "0 0 24 24",
        fill: "none",
        stroke: "currentColor",
        "stroke-width": "1.8",
        "stroke-linecap": "round",
        "stroke-linejoin": "round",
        "aria-hidden": "true",
      },
      [h("path", { d: path })],
    );
  },
});

const goto = (path) => {
  router.push(path);
  drawerOpen.value = false;
};

const isDark = ref(getTheme() === "dark");

const changeTheme = (theme) => {
  setTheme(theme);
  isDark.value = theme === "dark";
};

const menuGroups = [
  {
    key: "smartInfo",
    title: "智能管理",
    icon: "M4 4h6v6H4zM14 4h6v10h-6zM4 14h6v6H4zM14 18h6v2h-6z",
    children: [
      {
        title: "数据大屏",
        path: "/dashboard",
        icon: "M4 5h16v14H4zM7 15l3-3 3 2 4-5",
      },
      {
        title: "趋势分析",
        path: "/trends",
        icon: "M4 19h16M6 15l4-4 3 2 5-6M16 7h2v2",
      },
    ],
  },
  {
    key: "wallpaper",
    title: "壁纸管理",
    icon: "M4 5h16v14H4zM8 10l3 3 2-2 3 4",
    children: [
      {
        title: "壁纸列表",
        path: "/wallpaper",
        icon: "M4 5h16v14H4zM4 15l4-4 3 3 2-2 3 3",
      },
      { title: "壁纸分类", path: "/category", icon: "M3 6h7l2 2h9v10H3z" },
      { title: "标签管理", path: "/tag", icon: "M4 5h16v5l-8 9-8-9zM8 8h.01" },
      {
        title: "壁纸上传",
        path: "/upload",
        icon: "M12 16V5M8 9l4-4 4 4M4 19h16",
      },
    ],
  },
  {
    key: "user",
    title: "用户管理",
    icon: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM5 20a7 7 0 0 1 14 0",
    children: [
      {
        title: "用户列表",
        path: "/user",
        icon: "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM5 20a7 7 0 0 1 14 0",
      },
    ],
  },
  {
    key: "review",
    title: "内容审核",
    icon: "M21 12a8 8 0 0 1-8 8H7l-4 3v-6.4A8 8 0 1 1 21 12z",
    children: [
      {
        title: "评论审核",
        path: "/comment",
        icon: "M21 12a8 8 0 0 1-8 8H7l-4 3v-6.4A8 8 0 1 1 21 12z",
      },
      {
        title: "举报处理",
        path: "/report",
        icon: "M5 21V4M5 5h10l2 3h2v8h-8l-2-3H5",
      },
    ],
  },
  {
    key: "sysLog",
    title: "系统日志",
    icon: "M6 3h9l3 3v15H6zM9 10h6M9 14h6",
    children: [
      {
        title: "登录日历",
        path: "/calendar",
        icon: "M4 6h16v14H4zM4 10h16M8 3v4M16 3v4",
      },
      {
        title: "操作日志",
        path: "/operlog",
        icon: "M6 3h9l3 3v15H6zM9 10h6M9 14h6",
      },
    ],
  },
  {
    key: "sys",
    title: "系统管理",
    icon: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19 12l2-1-2-4-2 1a8 8 0 0 0-2-1V4h-6v3a8 8 0 0 0-2 1l-2-1-2 4 2 1a8 8 0 0 0 0 2l-2 1 2 4 2-1a8 8 0 0 0 2 1v3h6v-3a8 8 0 0 0 2-1l2 1 2-4-2-1a8 8 0 0 0 0-2z",
    children: [
      {
        title: "角色权限",
        path: "/role",
        icon: "M12 3 5 6v5c0 4 3 8 7 10 4-2 7-6 7-10V6z",
      },
      { title: "菜单管理", path: "/menu", icon: "M5 7h14M5 12h14M5 17h14" },
    ],
  },
  {
    key: "sysSetting",
    title: "系统设置",
    icon: "M4 7h16M4 12h16M4 17h16M8 5v4M16 10v4M10 15v4",
    children: [
      {
        title: "公告管理",
        path: "/notice",
        icon: "M5 10v4h3l5 4V6l-5 4zM17 9a4 4 0 0 1 0 6",
      },
      {
        title: "系统设置",
        path: "/setting",
        icon: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM4 12h2M18 12h2M12 4v2M12 18v2",
      },
    ],
  },
  {
    key: "account",
    title: "账户中心",
    icon: "M3 6h18v12H3zM3 10h18M7 15h3",
    children: [
      {
        title: "支付管理",
        path: "/pay",
        icon: "M3 6h18v12H3zM3 10h18M7 15h3",
      },
    ],
  },
];

const sidebarRoutes = menuGroups.map((group) => ({
  path: `/${group.key}`,
  meta: {
    title: group.title,
    icon: createIcon(group.icon),
  },
  children: group.children.map((item) => ({
    path: item.path,
    meta: {
      title: item.title,
      icon: createIcon(item.icon),
    },
  })),
}));

const quickItems = [
  { title: "首页", path: "/dashboard", icon: "M3 11l9-8 9 8M5 10v10h14V10" },
  { title: "上传", path: "/upload", icon: "M12 16V5M8 9l4-4 4 4M4 19h16" },
  {
    title: "评论",
    path: "/comment",
    icon: "M21 12a8 8 0 0 1-8 8H7l-4 3v-6.4A8 8 0 1 1 21 12z",
  },
  {
    title: "设置",
    path: "/setting",
    icon: "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM4 12h2M18 12h2M12 4v2M12 18v2",
  },
];

const currentItem = computed(() => {
  for (const group of menuGroups) {
    const item = group.children.find((child) => child.path === route.path);
    if (item) return { ...item, groupKey: group.key, groupTitle: group.title };
  }
  return null;
});

const breadcrumb = computed(() => {
  if (!currentItem.value) return ["首页"];
  return currentItem.value.groupTitle === currentItem.value.title
    ? [currentItem.value.title]
    : [currentItem.value.groupTitle, currentItem.value.title];
});
const drawerOpen = ref(false);

watch(
  () => route.path,
  () => {
    drawerOpen.value = false;
  },
);
</script>

<template>
  <div class="layout" :class="{ 'is-light': !isDark }">
    <el-container class="layout-container">
      <el-aside class="sidebar" width="244px" :class="{ show: drawerOpen }">
        <div class="logo" @click="goto('/dashboard')">
          <span class="logo-mark">墨</span>
          <span class="logo-copy">
            <strong>墨云管理</strong>
            <small>MOYUN ADMIN</small>
          </span>
        </div>

        <SidebarMenu :routes="sidebarRoutes" @select="drawerOpen = false" />

        <div class="sidebar-tools">
          <button
            v-for="item in quickItems"
            :key="item.path"
            type="button"
            :title="item.title"
            :aria-label="item.title"
            @click="goto(item.path)"
          >
            <svg viewBox="0 0 24 24" aria-hidden="true">
              <path :d="item.icon"></path>
            </svg>
          </button>
        </div>
      </el-aside>

      <div
        v-if="drawerOpen"
        class="menu-mask"
        @click="drawerOpen = false"
      ></div>

      <el-container class="content-container">
        <el-header class="header">
          <div class="header-container">
            <button
              class="menu-toggle"
              type="button"
              aria-label="打开菜单"
              @click="drawerOpen = true"
            >
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path d="M4 7h16M4 12h16M4 17h16"></path>
              </svg>
            </button>

            <nav class="breadcrumb" aria-label="当前位置">
              <button type="button" @click="goto('/dashboard')">首页</button>
              <template
                v-for="(item, index) in breadcrumb"
                :key="`${item}-${index}`"
              >
                <span class="sep">/</span>
                <span :class="{ current: index === breadcrumb.length - 1 }">{{
                  item
                }}</span>
              </template>
            </nav>

            <div class="nav-right">
              <button
                class="icon-btn"
                type="button"
                title="搜索"
                aria-label="搜索"
              >
                <svg viewBox="0 0 24 24" aria-hidden="true">
                  <circle cx="11" cy="11" r="7"></circle>
                  <path d="m20 20-3.5-3.5"></path>
                </svg>
              </button>

              <button
                class="icon-btn"
                type="button"
                title="通知"
                aria-label="通知"
              >
                <svg viewBox="0 0 24 24" aria-hidden="true">
                  <path
                    d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"
                  ></path>
                </svg>
                <span class="bell-dot"></span>
              </button>

              <button
                class="icon-btn theme-btn"
                type="button"
                :title="isDark ? '切换到白色主题' : '切换到黑色主题'"
                :aria-label="isDark ? '切换到白色主题' : '切换到黑色主题'"
                @click="changeTheme(isDark ? 'light' : 'dark')"
              >
                <svg v-if="isDark" viewBox="0 0 24 24" aria-hidden="true">
                  <circle cx="12" cy="12" r="4"></circle>
                  <path
                    d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
                  ></path>
                </svg>
                <svg v-else viewBox="0 0 24 24" aria-hidden="true">
                  <path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"></path>
                </svg>
              </button>

              <div class="profile">
                <span class="avatar">管</span>
                <span class="profile-meta">
                  <strong>管理员</strong>
                  <small>超级管理员</small>
                </span>
              </div>
            </div>
          </div>
        </el-header>

        <el-main class="main">
          <router-view />
        </el-main>
      </el-container>
    </el-container>
  </div>
</template>

<style scoped>
.layout {
  width: 100%;
  min-height: 100vh;
  color: var(--admin-text);
  background: var(--admin-bg);
  font-family:
    -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC",
    "Microsoft YaHei", sans-serif;
  font-size: 14px;
}

.layout-container {
  width: 100%;
  min-height: 100vh;
}

.sidebar {
  position: sticky;
  top: 0;
  z-index: 100;
  height: 100vh;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border-right: 1px solid var(--admin-border);
  background: var(--admin-panel);
  transition:
    background-color 0.25s ease,
    border-color 0.25s ease;
}

.logo {
  height: 60px;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 0 20px;
  border-bottom: 1px solid var(--admin-border);
  cursor: pointer;
}

.logo-mark {
  width: 30px;
  height: 30px;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  border-radius: 8px;
  color: #1a1408;
  background: linear-gradient(135deg, var(--admin-accent), #8a6d3b);
  font-size: 16px;
  font-weight: 700;
}

.is-light .logo-mark {
  color: #ffffff;
}

.logo-copy {
  display: flex;
  flex-direction: column;
  line-height: 1.25;
}

.logo-copy strong {
  color: var(--admin-text);
  font-size: 16px;
  font-weight: 600;
  letter-spacing: 1px;
}

.logo-copy small {
  margin-top: 2px;
  color: var(--admin-text-muted);
  font-size: 10px;
  letter-spacing: 2px;
}

.sidebar-menu {
  flex: 1;
  min-height: 0;
  width: 100%;
  padding: 12px 10px 24px;
  overflow-y: auto;
  border-right: 0;
  background: transparent;
  scrollbar-width: none;
  --el-menu-bg-color: transparent;
  --el-menu-text-color: var(--admin-text-muted);
  --el-menu-hover-bg-color: var(--admin-hover);
  --el-menu-active-color: var(--admin-accent);
  --el-menu-item-height: 38px;
  --el-menu-sub-item-height: 38px;
}

.sidebar-menu::-webkit-scrollbar {
  display: none;
}

.sidebar-menu :deep(.el-sub-menu__title) {
  height: auto;
  margin-bottom: 4px;
  padding: 10px 12px;
  border-radius: 8px;
  color: var(--admin-text-secondary);
  font-size: 13px;
  font-weight: 600;
  line-height: 1.4;
}

.sidebar-menu :deep(.el-sub-menu__title:hover) {
  color: var(--admin-text);
  background: var(--admin-hover);
}

.sidebar-menu :deep(.el-sub-menu__title .el-icon:first-child) {
  color: var(--admin-text-muted);
  font-size: 17px;
}

.sidebar-menu :deep(.el-sub-menu__title:hover .el-icon:first-child),
.sidebar-menu
  :deep(.el-sub-menu.is-opened > .el-sub-menu__title .el-icon:first-child) {
  color: var(--admin-accent);
}

.sidebar-menu :deep(.el-sub-menu__icon-arrow) {
  color: var(--admin-text-muted);
  font-size: 14px;
}

.sidebar-menu :deep(.el-menu--inline) {
  background: transparent;
  padding-left: 8px;
}

.sidebar-menu :deep(.el-menu-item) {
  position: relative;
  height: 38px;
  margin: 2px 0;
  padding-left: 34px !important;
  border-radius: 8px;
  color: var(--admin-text-muted);
  font-size: 13px;
  line-height: 38px;
  transition:
    color 0.15s ease,
    background 0.15s ease;
}

.sidebar-menu :deep(.el-menu-item:hover) {
  color: var(--admin-text);
  background: var(--admin-hover);
}

.sidebar-menu :deep(.el-menu-item.is-active) {
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
  font-weight: 600;
}

.sidebar-menu :deep(.el-menu-item.is-active::before) {
  content: "";
  position: absolute;
  top: 50%;
  left: 10px;
  width: 3px;
  height: 16px;
  border-radius: 2px;
  background: var(--admin-accent);
  transform: translateY(-50%);
}

.sidebar-menu :deep(.el-icon) {
  color: inherit;
}

.sidebar-tools svg,
.menu-toggle svg,
.icon-btn svg {
  fill: none;
  stroke: currentColor;
  stroke-width: 1.8;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.sidebar-tools {
  height: 69px;
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  align-items: center;
  gap: 8px;
  padding: 12px 16px;
  border-top: 1px solid var(--admin-border);
}

.sidebar-tools button {
  height: 44px;
  min-width: 0;
  display: grid;
  place-items: center;
  padding: 0;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  color: var(--admin-accent);
  background: var(--admin-panel-hover);
  cursor: pointer;
  transition:
    border-color 0.15s ease,
    background 0.15s ease;
}

.sidebar-tools svg {
  width: 19px;
  height: 19px;
}

.sidebar-tools button:hover {
  border-color: var(--admin-accent-line);
  background: var(--admin-accent-soft);
}

.content-container {
  min-width: 0;
  height: 100vh;
  overflow: hidden;
}

.header {
  height: 60px;
  padding: 0 24px;
  border-bottom: 1px solid var(--admin-border);
  background: var(--admin-header-bg);
  backdrop-filter: blur(8px);
  transition:
    background-color 0.25s ease,
    border-color 0.25s ease;
}

.header-container {
  height: 100%;
  display: flex;
  align-items: center;
  gap: 16px;
}

.menu-toggle {
  display: none;
  padding: 6px;
  border: 0;
  border-radius: 6px;
  color: var(--admin-text-secondary);
  background: transparent;
  cursor: pointer;
}

.menu-toggle:hover {
  color: var(--admin-text);
  background: var(--admin-hover);
}

.menu-toggle svg,
.icon-btn svg {
  width: 18px;
  height: 18px;
}

.breadcrumb {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--admin-text-muted);
  font-size: 13px;
}

.breadcrumb button {
  padding: 0;
  border: 0;
  color: inherit;
  background: transparent;
  font: inherit;
  cursor: pointer;
}

.breadcrumb button:hover {
  color: var(--admin-text);
}

.breadcrumb .current {
  color: var(--admin-text);
  font-weight: 600;
}

.breadcrumb .sep {
  opacity: 0.6;
}

.nav-right {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-left: auto;
}

.icon-btn {
  position: relative;
  width: 36px;
  height: 36px;
  display: grid;
  place-items: center;
  padding: 0;
  border: 1px solid transparent;
  border-radius: 8px;
  color: var(--admin-text-secondary);
  background: transparent;
  cursor: pointer;
  transition:
    color 0.15s ease,
    border-color 0.15s ease,
    background 0.15s ease;
}

.icon-btn:hover {
  border-color: var(--admin-border);
  color: var(--admin-text);
  background: var(--admin-hover);
}

.bell-dot {
  position: absolute;
  top: 7px;
  right: 8px;
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: var(--admin-danger);
}

.profile {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 4px 12px 4px 4px;
  border-radius: 20px;
}

.avatar {
  width: 32px;
  height: 32px;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  border-radius: 50%;
  color: #1a1408;
  background: linear-gradient(135deg, var(--admin-accent), #8a6d3b);
  font-size: 13px;
  font-weight: 700;
}

.is-light .avatar {
  color: #ffffff;
}

.profile-meta {
  display: flex;
  flex-direction: column;
  line-height: 1.2;
}

.profile-meta strong {
  color: var(--admin-text);
  font-size: 13px;
  font-weight: 600;
}

.profile-meta small {
  margin-top: 2px;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.menu-mask {
  display: none;
}

@media (max-width: 960px) {
  .sidebar {
    position: fixed;
    inset: 0 auto 0 0;
    z-index: 100;
    height: 100vh;
    transform: translateX(-100%);
    box-shadow: 4px 0 24px rgba(0, 0, 0, 0.36);
    transition:
      transform 0.28s ease,
      background-color 0.25s ease,
      border-color 0.25s ease;
  }

  .sidebar.show {
    transform: translateX(0);
  }

  .menu-mask {
    position: fixed;
    inset: 0;
    z-index: 99;
    display: block;
    background: rgba(0, 0, 0, 0.5);
    backdrop-filter: blur(2px);
  }

  .content-container {
    width: 100%;
    min-width: 0;
  }

  .header {
    padding: 0 16px;
  }

  .header-container {
    gap: 10px;
  }

  .menu-toggle {
    display: grid;
    place-items: center;
    flex: 0 0 auto;
  }

  .breadcrumb {
    min-width: 0;
    overflow: hidden;
    white-space: nowrap;
  }

  .breadcrumb button,
  .breadcrumb span {
    flex-shrink: 0;
  }

  .nav-right {
    gap: 6px;
  }

  .profile {
    padding-right: 4px;
  }

  .profile-meta {
    display: none;
  }

  .main {
    padding: 16px;
  }
}

@media (max-width: 520px) {
  .header {
    padding: 0 12px;
  }

  .header-container {
    gap: 6px;
  }

  .breadcrumb > button,
  .breadcrumb .sep,
  .breadcrumb > span:not(.current) {
    display: none;
  }

  .breadcrumb {
    flex: 1;
    font-size: 13px;
  }

  .breadcrumb .current {
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .nav-right {
    gap: 2px;
    flex: 0 0 auto;
  }

  .icon-btn {
    width: 34px;
    height: 34px;
  }

  .profile {
    padding: 2px;
  }

  .main {
    padding: 14px 12px;
  }

  .sidebar-tools {
    gap: 6px;
    padding: 10px 12px;
  }
}

@media (max-height: 560px) {
  .sidebar-menu {
    padding-top: 8px;
    padding-bottom: 12px;
  }

  .sidebar-tools {
    height: 58px;
    padding-top: 8px;
    padding-bottom: 8px;
  }

  .sidebar-tools button {
    height: 38px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .sidebar,
  .sidebar-tools button {
    transition: none;
  }
}
</style>
