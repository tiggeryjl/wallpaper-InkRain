<script setup>
import { computed, h, reactive, ref, watch } from "vue";
import { useRouter, useRoute } from "vue-router";
import { getTheme, setTheme } from "@/utils/theme";
import { useCalculator, useUnitConverter } from "@/utils/calculator";
import SidebarMenu from "@/components/SidebarMenu.vue";
import Icon from "@/components/icon/Icon.vue";
import { ElMessage } from "element-plus";

const router = useRouter();
const route = useRoute();

const goto = (path) => {
  router.push(path);
  drawerOpen.value = false;
};

// 备忘录
const memoVisible = ref(false);
const calculatorVisible = ref(false);
const MEMO_KEY = "moyun_admin_memo";
const memoText = ref(localStorage.getItem(MEMO_KEY) || "");
const saveMemo = () => {
  localStorage.setItem(MEMO_KEY, memoText.value);
  ElMessage.success("备忘录已保存");
};
const clearMemo = () => {
  memoText.value = "";
  localStorage.removeItem(MEMO_KEY);
  ElMessage.success("备忘录已清空");
};
// 计算器
const calculator = reactive(useCalculator());
const unitConverter = reactive(useUnitConverter());

const isDark = ref(getTheme() === "dark");

const changeTheme = (theme, event) => {
  setTheme(theme, {
    origin: event?.currentTarget,
    onApply: () => {
      isDark.value = theme === "dark";
    },
  });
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
        title: "实时动态",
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
      {
        title: "社区管理",
        path: "/community",
        icon: "M12 16V5M8 9l4-4 4 4M4 19h16",
      },
      { title: "壁纸分类", path: "/category", icon: "M3 6h7l2 2h9v10H3z" },
      { title: "标签管理", path: "/tag", icon: "M4 5h16v5l-8 9-8-9zM8 8h.01" },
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
        title: "反馈处理",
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
        title: "打赏管理",
        path: "/pay",
        icon: "M3 6h18v12H3zM3 10h18M7 15h3",
      },
    ],
  },
];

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

        <SidebarMenu :routes="sidebarRoutes" @select="drawerOpen = false" />

        <div class="sidebar-tools">
          <button
            type="button"
            title="备忘录"
            aria-label="备忘录"
            @click="memoVisible = true"
          >
            <Icon name="log" :size="19" />
          </button>
          <button
            type="button"
            title="科学计算"
            aria-label="科学计算"
            @click="calculatorVisible = true"
          >
            <Icon name="calculator" :size="19" />
          </button>
          <button type="button" title="网站数据" aria-label="网站数据">
            <Icon name="chart" :size="19" />
          </button>
          <button type="button" title="首页预览" aria-label="首页预览">
            <Icon name="home" :size="19" />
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
                class="icon-btn"
                type="button"
                :title="isDark ? '切换到白色主题' : '切换到黑色主题'"
                :aria-label="isDark ? '切换到白色主题' : '切换到黑色主题'"
                @click="changeTheme(isDark ? 'light' : 'dark', $event)"
              >
                <Icon :name="isDark ? 'sun' : 'moon'" :size="17" />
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

    <el-dialog
      v-model="memoVisible"
      title="备忘录"
      width="520px"
      align-center
      class="admin-tool-dialog"
    >
      <div class="memo-tool">
        <el-input
          v-model="memoText"
          type="textarea"
          :rows="10"
          maxlength="2000"
          show-word-limit
          resize="none"
          placeholder="请输入备忘内容……"
        />
        <div class="memo-actions">
          <el-button :disabled="!memoText" @click="clearMemo">清空</el-button>
          <el-button type="primary" @click="saveMemo">保存备忘</el-button>
        </div>
      </div>
    </el-dialog>

    <el-dialog
      v-model="calculatorVisible"
      title="科学计算器"
      width="540px"
      align-center
      class="admin-tool-dialog calculator-dialog"
    >
      <div class="calc-mode-switch">
        <button
          type="button"
          :class="{ active: calculator.mode === 'scientific' }"
          @click="calculator.mode = 'scientific'"
        >
          科学计算
        </button>
        <button
          type="button"
          :class="{ active: calculator.mode === 'converter' }"
          @click="calculator.mode = 'converter'"
        >
          单位换算
        </button>
      </div>

      <div v-if="calculator.mode === 'scientific'" class="calculator-tool">
        <div class="calc-screen">
          <div class="calc-screen-top">
            <div class="calc-expression">
              {{ calculator.expression || "科学计算" }}
            </div>
            <button
              type="button"
              class="angle-mode"
              @click="
                calculator.angleMode =
                  calculator.angleMode === 'DEG' ? 'RAD' : 'DEG'
              "
            >
              {{ calculator.angleMode }}
            </button>
          </div>
          <div class="calc-display">{{ calculator.display }}</div>
        </div>
        <div class="scientific-keypad">
          <button
            v-for="key in calculator.scientificKeys"
            :key="key.value"
            type="button"
            class="calc-key is-function"
            @click="calculator.applyScientific(key.value)"
          >
            {{ key.label }}
          </button>
        </div>
        <div class="calc-keypad">
          <button
            v-for="key in calculator.keys"
            :key="key"
            type="button"
            class="calc-key"
            :class="{
              'is-operator': calculator.operatorKeys.includes(key),
              'is-equals': key === '=',
            }"
            @click="calculator.handleKey(key)"
          >
            {{ key }}
          </button>
        </div>
      </div>

      <div v-else class="unit-converter">
        <span class="unit-field-label">换算类型</span>
        <el-select
          v-model="unitConverter.category"
          style="width: 100%"
          @change="unitConverter.changeCategory"
        >
          <el-option
            v-for="(config, key) in unitConverter.definitions"
            :key="key"
            :label="config.label"
            :value="key"
          />
        </el-select>

        <span class="unit-field-label">换算数值</span>
        <el-input
          id="unit-value"
          v-model="unitConverter.value"
          name="unitValue"
          inputmode="decimal"
          clearable
        />

        <div class="unit-select-row">
          <el-select v-model="unitConverter.from" aria-label="原单位">
            <el-option
              v-for="unit in unitConverter.currentUnits"
              :key="unit.key"
              :label="unit.label"
              :value="unit.key"
            />
          </el-select>
          <button
            type="button"
            class="unit-swap"
            title="交换单位"
            @click="unitConverter.swap"
          >
            ⇄
          </button>
          <el-select v-model="unitConverter.to" aria-label="目标单位">
            <el-option
              v-for="unit in unitConverter.currentUnits"
              :key="unit.key"
              :label="unit.label"
              :value="unit.key"
            />
          </el-select>
        </div>

        <div class="unit-result">
          <span>换算结果</span>
          <strong>{{ unitConverter.result }}</strong>
          <small>{{ unitConverter.targetLabel }}</small>
        </div>
        <div class="unit-formula">{{ unitConverter.formula }}</div>
      </div>
    </el-dialog>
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
  gap: 11px;
  padding: 0 20px;
  border-bottom: 1px solid var(--admin-border);
  color: var(--logo-text-color);
  cursor: pointer;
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

.main {
  display: flex;
  flex-direction: column;
  min-height: 0;
  padding: 0;
  overflow: hidden;
  background: var(--admin-bg);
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
    padding: 0;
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
    padding: 0;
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

<style>
.el-dialog.admin-tool-dialog {
  --el-dialog-bg-color: var(--admin-panel);
  --tool-panel: var(--admin-panel, var(--el-bg-color));
  --tool-panel-2: var(--admin-panel-hover, var(--el-fill-color-light));
  --tool-text: var(--admin-text, var(--el-text-color-primary));
  --tool-text-2: var(--admin-text-secondary, var(--el-text-color-regular));
  --tool-muted: var(--admin-text-muted, var(--el-text-color-secondary));
  --tool-border: var(--admin-border, var(--el-border-color));
  --tool-accent: var(--admin-accent, var(--el-color-primary));
  --tool-accent-soft: var(--admin-accent-soft, var(--el-color-primary-light-9));

  max-width: calc(100vw - 32px);
  overflow: hidden;
  border: 1px solid var(--tool-border);
  border-radius: 0;
  color: var(--tool-text);
  background: var(--tool-panel);
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.35);
}

.admin-tool-dialog .el-dialog__header {
  padding: 18px 20px 14px;
  border-bottom: 1px solid var(--tool-border);
}

.admin-tool-dialog .el-dialog__title {
  color: var(--tool-text);
  font-size: 16px;
  font-weight: 600;
}

.admin-tool-dialog .el-dialog__headerbtn {
  top: 12px;
  right: 12px;
  width: 34px;
  height: 34px;
  border-radius: 0;
  color: var(--tool-muted);
}

.admin-tool-dialog .el-dialog__headerbtn:hover {
  color: var(--tool-text);
  background: var(--admin-hover);
}

.admin-tool-dialog .el-dialog__body {
  padding: 18px 20px 20px;
  color: var(--tool-text);
}

.admin-tool-dialog .el-button {
  height: 36px;
  border-radius: 0;
  border-color: var(--tool-border);
  color: var(--tool-text-2);
  background: var(--tool-panel-2);
}

.admin-tool-dialog .el-button:hover {
  border-color: var(--admin-accent-line);
  color: var(--tool-text);
  background: var(--admin-hover);
}

.admin-tool-dialog .el-button--primary {
  border-color: var(--tool-accent);
  color: #1a1408;
  background: var(--tool-accent);
  font-weight: 600;
}

.admin-tool-dialog .el-button--primary:hover {
  border-color: var(--admin-accent-hover);
  color: #1a1408;
  background: var(--admin-accent-hover);
}

[data-theme="light"] .admin-tool-dialog .el-button--primary,
[data-theme="light"] .admin-tool-dialog .el-button--primary:hover {
  color: #ffffff;
}

.memo-tool .el-textarea__inner {
  border-radius: 0;
  color: var(--tool-text);
  background: var(--tool-panel-2);
  box-shadow: 0 0 0 1px var(--tool-border) inset;
  line-height: 1.7;
}

.memo-tool .el-textarea__inner:focus {
  box-shadow: 0 0 0 1px var(--tool-accent) inset;
}

.memo-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  margin-top: 16px;
}

.calculator-dialog {
  display: flex;
  flex-direction: column;
  max-height: calc(100vh - 40px);
}

.calculator-dialog .el-dialog__header {
  flex-shrink: 0;
  padding: 14px 20px 12px;
}

.calculator-dialog .el-dialog__body {
  padding: 14px 20px 16px;
  overflow-y: auto;
}

.calc-mode-switch {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  margin-bottom: 10px;
  border: 1px solid var(--tool-border);
}

.calc-mode-switch button {
  height: 32px;
  border: 0;
  color: var(--tool-text-2);
  background: transparent;
  font: inherit;
  font-size: 13px;
  cursor: pointer;
  transition:
    color 0.15s ease,
    background 0.15s ease;
}

.calc-mode-switch button + button {
  border-left: 1px solid var(--tool-border);
}

.calc-mode-switch button:hover {
  color: var(--tool-text);
  background: var(--admin-hover);
}

.calc-mode-switch button.active {
  color: var(--tool-accent);
  background: var(--tool-accent-soft);
  font-weight: 600;
}

.calc-screen {
  min-width: 0;
  padding: 12px 14px;
  border: 1px solid var(--tool-border);
  background: var(--tool-panel-2);
  text-align: right;
}

.calc-screen-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.angle-mode {
  flex-shrink: 0;
  padding: 2px 7px;
  border: 1px solid var(--tool-border);
  color: var(--tool-accent);
  background: transparent;
  font-size: 10px;
  cursor: pointer;
}

.angle-mode:hover {
  border-color: var(--admin-accent-line);
  background: var(--tool-accent-soft);
}

.calc-expression {
  min-height: 18px;
  overflow: hidden;
  color: var(--tool-muted);
  font-size: 12px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.calc-display {
  margin-top: 4px;
  overflow: hidden;
  color: var(--tool-text);
  font-size: 28px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
  line-height: 1.25;
  text-overflow: ellipsis;
  white-space: nowrap;
  user-select: none;
  pointer-events: none;
}

.scientific-keypad,
.calc-keypad {
  display: grid;
  gap: 6px;
  margin-top: 10px;
}

.scientific-keypad {
  grid-template-columns: repeat(5, minmax(0, 1fr));
}

.calc-keypad {
  grid-template-columns: repeat(4, minmax(0, 1fr));
}

.calc-key {
  height: 40px;
  border: 1px solid var(--tool-border);
  border-radius: 0;
  color: var(--tool-text);
  background: var(--tool-panel-2);
  font: inherit;
  font-size: 15px;
  cursor: pointer;
  transition:
    border-color 0.15s ease,
    color 0.15s ease,
    background 0.15s ease;
}

.scientific-keypad .calc-key {
  height: 32px;
  font-size: 12px;
}

.calc-key:hover {
  border-color: var(--admin-accent-line);
  background: var(--tool-accent-soft);
}

.calc-key:focus-visible,
.calc-mode-switch button:focus-visible,
.unit-swap:focus-visible {
  outline: 2px solid var(--tool-accent);
  outline-offset: 1px;
}

.calc-key.is-function {
  color: var(--tool-text-2);
}

.calc-key.is-operator {
  color: var(--tool-accent);
  font-weight: 600;
}

.calc-key.is-equals {
  border-color: var(--tool-accent);
  color: #1a1408;
  background: var(--tool-accent);
  font-weight: 700;
}

[data-theme="light"] .calc-key.is-equals {
  color: #ffffff;
}

.calc-key.is-equals:hover {
  background: var(--tool-accent);
  filter: brightness(1.08);
}

.unit-field-label {
  display: block;
  margin: 14px 0 7px;
  color: var(--tool-muted);
  font-size: 12px;
}

.unit-select-row {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 36px minmax(0, 1fr);
  align-items: center;
  gap: 10px;
  margin-top: 14px;
}

.unit-select-row .el-select {
  min-width: 0;
}

.unit-swap {
  width: 36px;
  height: 36px;
  border: 1px solid var(--tool-border);
  color: var(--tool-accent);
  background: var(--tool-panel-2);
  font-size: 18px;
  cursor: pointer;
}

.unit-swap:hover {
  border-color: var(--admin-accent-line);
  background: var(--tool-accent-soft);
}

.unit-result {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  gap: 8px 12px;
  margin-top: 18px;
  padding: 16px;
  border: 1px solid var(--tool-border);
  background: var(--tool-panel-2);
}

.unit-result > span {
  grid-column: 1 / -1;
  color: var(--tool-muted);
  font-size: 12px;
}

.unit-result strong {
  overflow-wrap: anywhere;
  color: var(--tool-text);
  font-size: 26px;
  font-variant-numeric: tabular-nums;
  line-height: 1.3;
}

.unit-result small {
  align-self: end;
  padding-bottom: 3px;
  color: var(--tool-accent);
  font-size: 13px;
}

.unit-formula {
  margin-top: 10px;
  color: var(--tool-muted);
  font-size: 12px;
  text-align: center;
}

@media (max-width: 640px) {
  .admin-tool-dialog .el-dialog__header {
    padding: 16px 16px 12px;
  }

  .admin-tool-dialog .el-dialog__body {
    padding: 16px;
  }

  .scientific-keypad,
  .calc-keypad {
    gap: 5px;
  }

  .scientific-keypad .calc-key {
    height: 30px;
    font-size: 11px;
  }

  .calc-key {
    height: 38px;
  }

  .unit-result strong {
    font-size: 22px;
  }
}
</style>
