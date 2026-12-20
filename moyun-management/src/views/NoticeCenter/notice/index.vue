<script setup>
import { computed, ref } from "vue";
import Icon from "@/components/icon/Icon.vue";

const keyword = ref("");
const activeCategory = ref("all");
const categories = [
  { key: "all", label: "全部通知", icon: "bell" },
  { key: "unread", label: "未读消息", icon: "log" },
  { key: "announcement", label: "系统公告", icon: "flag" },
  { key: "review", label: "审核提醒", icon: "comment" },
  { key: "security", label: "安全提醒", icon: "shield" },
  { key: "account", label: "账户消息", icon: "user" },
];

const notifications = ref([
  {
    id: 1,
    type: "announcement",
    typeLabel: "系统公告",
    title: "社区内容规范更新",
    content:
      "请文明发布内容，禁止广告、搬运和不当言论，共同维护良好的社区氛围。",
    source: "系统公告",
    time: "2026-12-20 09:30",
    icon: "flag",
    tone: "info",
    pinned: true,
    read: false,
  },
  {
    id: 2,
    type: "review",
    typeLabel: "审核提醒",
    title: "有 3 条评论等待审核",
    content: "最新评论中包含敏感词提示，请及时进入评论审核页面进行处理。",
    source: "评论审核",
    time: "2026-12-20 09:12",
    icon: "comment",
    tone: "warning",
    pinned: false,
    read: false,
  },
  {
    id: 3,
    type: "security",
    typeLabel: "安全提醒",
    title: "检测到异常登录尝试",
    content:
      "管理端刚刚拦截了 1 次高频登录失败请求，请留意账户和访问限制设置。",
    source: "安全管理",
    time: "2026-12-20 08:46",
    icon: "shield",
    tone: "danger",
    pinned: false,
    read: false,
  },
]);

const categoryCount = computed(() => {
  const unread = notifications.value.filter((item) => !item.read).length;
  const countByType = (type) =>
    notifications.value.filter((item) => item.type === type).length;
  return {
    all: notifications.value.length,
    unread,
    announcement: countByType("announcement"),
    review: countByType("review"),
    security: countByType("security"),
    account: countByType("account"),
  };
});
const unreadCount = computed(() => categoryCount.value.unread);
const currentCategory = computed(
  () =>
    categories.find((item) => item.key === activeCategory.value) ||
    categories[0],
);
const filteredNotifications = computed(() => {
  const query = keyword.value.trim().toLowerCase();
  return notifications.value.filter((item) => {
    if (activeCategory.value === "unread" && item.read) return false;
    if (
      activeCategory.value !== "all" &&
      activeCategory.value !== "unread" &&
      item.type !== activeCategory.value
    ) {
      return false;
    }
    if (
      query &&
      !`${item.title} ${item.content} ${item.source}`
        .toLowerCase()
        .includes(query)
    ) {
      return false;
    }
    return true;
  });
});

const markRead = (item) => {
  item.read = true;
};

const markAllRead = () => {
  notifications.value.forEach((item) => {
    item.read = true;
  });
};
</script>

<template>
  <section class="admin-page notice-center-page">
    <div class="notice-shell">
      <header class="notice-head">
        <div>
          <h1>通知中心</h1>
          <p>集中查看系统公告、审核提醒、安全通知和账户消息</p>
        </div>
        <div class="head-actions">
          <span class="unread-summary">
            <i></i>
            未读 {{ unreadCount }}
          </span>
          <el-button :disabled="!unreadCount" @click="markAllRead">
            全部已读
          </el-button>
        </div>
      </header>

      <div class="notice-layout">
        <aside class="notice-sidebar">
          <div class="sidebar-title">消息分类</div>
          <button
            v-for="item in categories"
            :key="item.key"
            type="button"
            class="category-item"
            :class="{ active: activeCategory === item.key }"
            @click="activeCategory = item.key"
          >
            <span class="category-icon">
              <Icon :name="item.icon" :size="16" />
            </span>
            <span>{{ item.label }}</span>
            <em>{{ categoryCount[item.key] }}</em>
          </button>
        </aside>

        <main class="notice-main">
          <div class="notice-toolbar">
            <div>
              <h2>{{ currentCategory.label }}</h2>
              <p>共 {{ filteredNotifications.length }} 条通知</p>
            </div>
            <el-input
              v-model="keyword"
              class="notice-search"
              placeholder="搜索通知标题或内容"
              clearable
            >
              <template #prefix>
                <Icon name="search" :size="15" />
              </template>
            </el-input>
          </div>

          <div v-if="filteredNotifications.length" class="notice-list">
            <article
              v-for="item in filteredNotifications"
              :key="item.id"
              class="notice-item"
              :class="{ unread: !item.read }"
              @click="markRead(item)"
            >
              <span class="notice-icon" :class="item.tone">
                <Icon :name="item.icon" :size="18" />
              </span>
              <div class="notice-content">
                <div class="notice-title-row">
                  <h3>{{ item.title }}</h3>
                  <span v-if="item.pinned" class="pinned-tag">置顶</span>
                  <span class="type-tag" :class="item.tone">
                    {{ item.typeLabel }}
                  </span>
                </div>
                <p>{{ item.content }}</p>
                <div class="notice-meta">
                  <span>{{ item.source }}</span>
                  <span>{{ item.time }}</span>
                </div>
              </div>
              <span v-if="!item.read" class="unread-dot"></span>
              <button
                v-if="!item.read"
                type="button"
                class="read-btn"
                @click.stop="markRead(item)"
              >
                标为已读
              </button>
              <span v-else class="read-state">已读</span>
            </article>
          </div>

          <div v-else class="notice-empty">
            <span class="empty-icon"><Icon name="bell" :size="30" /></span>
            <strong>暂无通知</strong>
            <p>当前分类或搜索条件下没有匹配内容</p>
          </div>
        </main>
      </div>
    </div>
  </section>
</template>

<style scoped>
.notice-center-page {
  flex: 1;
  min-height: 0;
  padding: 18px;
  overflow-y: auto;
  background: var(--admin-panel-soft);
}

.notice-shell {
  min-height: 100%;
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.notice-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  padding: 20px 22px;
  border: 1px solid var(--admin-border);
  border-left: 3px solid var(--admin-accent);
  background: var(--admin-panel-soft);
}

.notice-head h1 {
  color: var(--admin-text);
  font-size: 20px;
  font-weight: 600;
}

.notice-head p {
  margin-top: 6px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.head-actions {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-shrink: 0;
}

.unread-summary {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  color: var(--admin-text-secondary);
  font-size: 12px;
}

.unread-summary i {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: var(--admin-danger);
}

.notice-layout {
  flex: 1;
  min-height: 0;
  display: grid;
  grid-template-columns: 220px minmax(0, 1fr);
  gap: 18px;
}

.notice-sidebar,
.notice-main {
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.notice-sidebar {
  align-self: start;
  padding: 12px;
}

.sidebar-title {
  padding: 6px 10px 12px;
  color: var(--admin-text-muted);
  font-size: 12px;
  font-weight: 600;
}

.category-item {
  width: 100%;
  height: 42px;
  display: flex;
  align-items: center;
  gap: 9px;
  padding: 0 10px;
  border: 0;
  border-radius: 4px;
  color: var(--admin-text-secondary);
  background: transparent;
  font: inherit;
  font-size: 13px;
  text-align: left;
  cursor: pointer;
  transition:
    color 0.15s ease,
    background-color 0.15s ease;
}

.category-item:hover {
  color: var(--admin-text);
  background: var(--admin-hover);
}

.category-item.active {
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
  font-weight: 600;
}

.category-icon {
  display: grid;
  place-items: center;
}

.category-item em {
  min-width: 20px;
  margin-left: auto;
  color: var(--admin-text-muted);
  font-size: 11px;
  font-style: normal;
  text-align: right;
}

.category-item.active em {
  color: var(--admin-accent);
}

.notice-main {
  min-width: 0;
  display: flex;
  flex-direction: column;
}

.notice-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 16px 18px;
  border-bottom: 1px solid var(--admin-border);
}

.notice-toolbar h2 {
  color: var(--admin-text);
  font-size: 15px;
  font-weight: 600;
}

.notice-toolbar p {
  margin-top: 3px;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.notice-search {
  width: 240px;
}

.notice-list {
  padding: 4px 18px;
}

.notice-item {
  position: relative;
  display: flex;
  align-items: flex-start;
  gap: 13px;
  padding: 16px 2px;
  border-bottom: 1px solid var(--admin-border);
  cursor: pointer;
  transition: background-color 0.15s ease;
}

.notice-item:last-child {
  border-bottom: 0;
}

.notice-item:hover {
  background: var(--admin-hover);
}

.notice-item.unread {
  background: linear-gradient(90deg, var(--admin-accent-soft), transparent 62%);
}

.notice-icon {
  width: 38px;
  height: 38px;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  border: 1px solid var(--admin-border);
  color: var(--admin-info);
  background: var(--admin-panel-hover);
}

.notice-icon.warning {
  color: var(--admin-warning);
}

.notice-icon.danger {
  color: var(--admin-danger);
}

.notice-icon.success {
  color: var(--admin-success);
}

.notice-icon.muted {
  color: var(--admin-text-muted);
}

.notice-content {
  flex: 1;
  min-width: 0;
}

.notice-title-row {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
}

.notice-title-row h3 {
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
}

.pinned-tag,
.type-tag {
  padding: 1px 7px;
  border: 1px solid var(--admin-border);
  font-size: 10px;
  line-height: 18px;
}

.pinned-tag {
  color: var(--admin-accent);
  border-color: var(--admin-accent-line);
  background: var(--admin-accent-soft);
}

.type-tag {
  color: var(--admin-info);
}

.type-tag.warning {
  color: var(--admin-warning);
}

.type-tag.danger {
  color: var(--admin-danger);
}

.type-tag.success {
  color: var(--admin-success);
}

.type-tag.muted {
  color: var(--admin-text-muted);
}

.notice-content > p {
  margin-top: 6px;
  color: var(--admin-text-secondary);
  font-size: 12px;
  line-height: 1.7;
}

.notice-meta {
  display: flex;
  gap: 14px;
  margin-top: 7px;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.unread-dot {
  width: 7px;
  height: 7px;
  margin-top: 8px;
  flex: 0 0 auto;
  border-radius: 50%;
  background: var(--admin-danger);
}

.read-btn {
  flex-shrink: 0;
  padding: 4px 8px;
  border: 1px solid var(--admin-border);
  color: var(--admin-accent);
  background: transparent;
  font: inherit;
  font-size: 11px;
  cursor: pointer;
}

.read-btn:hover {
  border-color: var(--admin-accent-line);
  background: var(--admin-accent-soft);
}

.read-state {
  flex-shrink: 0;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.notice-empty {
  flex: 1;
  min-height: 280px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: var(--admin-text-muted);
}

.empty-icon {
  width: 58px;
  height: 58px;
  display: grid;
  place-items: center;
  margin-bottom: 12px;
  border: 1px solid var(--admin-border);
  color: var(--admin-accent);
  background: var(--admin-panel-hover);
}

.notice-empty strong {
  color: var(--admin-text-secondary);
  font-size: 14px;
}

.notice-empty p {
  margin-top: 5px;
  font-size: 12px;
}

@media (max-width: 860px) {
  .notice-layout {
    grid-template-columns: 1fr;
  }

  .notice-sidebar {
    display: flex;
    gap: 6px;
    overflow-x: auto;
  }

  .sidebar-title {
    display: none;
  }

  .category-item {
    width: auto;
    flex: 0 0 auto;
    white-space: nowrap;
  }
}

@media (max-width: 640px) {
  .notice-center-page {
    padding: 12px;
  }

  .notice-head,
  .notice-toolbar {
    align-items: flex-start;
    flex-direction: column;
  }

  .notice-search {
    width: 100%;
  }

  .notice-item {
    flex-wrap: wrap;
  }

  .read-btn,
  .read-state {
    margin-left: 51px;
  }
}
</style>
