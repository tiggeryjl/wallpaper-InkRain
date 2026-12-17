<script setup>
import { computed, onMounted, ref } from "vue";
import { ElMessage } from "element-plus";
import { getSunTimes, fmtTime, getDayPhase } from "@/utils/sun";
import { solar2lunar } from "@/utils/lunar";
import Icon from "@/components/icon/Icon.vue";
import MiniChart from "@/components/MiniChart.vue";
import DayTimeline from "@/components/DayTimeline.vue";

const wallpaperStats = [
  {
    key: "total",
    label: "壁纸总数",
    value: 1286,
    icon: "image",
    trend: "36",
    up: true,
    tone: "",
  },
  {
    key: "user",
    label: "注册用户",
    value: 8426,
    icon: "users",
    trend: "128",
    up: true,
    tone: "blue",
  },
  {
    key: "view",
    label: "今日访问",
    value: 3219,
    icon: "chart",
    trend: "12.8%",
    up: true,
    tone: "green",
  },
  {
    key: "pending",
    label: "待审核",
    value: 37,
    icon: "flag",
    trend: "8",
    up: false,
    tone: "red",
  },
];

const weather = ref({
  place: "北京",
  text: "晴",
  temp: 18,
  min: 10,
  max: 22,
});

const todayVisitTrend = {
  labels: [
    "00:00",
    "03:00",
    "06:00",
    "09:00",
    "12:00",
    "15:00",
    "18:00",
    "21:00",
    "24:00",
  ],
  data: [126, 88, 164, 388, 526, 492, 718, 634, 452],
};

const visitTrend = {
  labels: ["12/10", "12/11", "12/12", "12/13", "12/14", "12/15", "12/16"],
  data: [1860, 2240, 2086, 2740, 2635, 3180, 3219],
};

const categoryDistribute = [{ name: "风景", value: 426, percent: 33 }];

const wallpapers = [
  {
    id: 101,
    title: "雾隐山谷",
    category: "风景",
    cover: "https://picsum.photos/seed/admin-wallpaper-01/480/300",
    views: 12860,
  },
];

const comments = [
  {
    id: 201,
    user: "星野",
    content: "这张壁纸的色彩很舒服，锁屏和桌面都很适合。",
    likes: 128,
  },
];

const now = ref(new Date());

const sunTimes = computed(() => getSunTimes(now.value));
const phase = computed(() =>
  getDayPhase(now.value, sunTimes.value.sunrise, sunTimes.value.sunset),
);

const carouselStartedAt = Date.now();
const pinnedSlide = ref("");
const autoSlide = computed(() =>
  Math.floor((now.value.getTime() - carouselStartedAt) / 5000) % 2 === 0
    ? "date"
    : "runtime",
);
const infoSlide = computed(() => pinnedSlide.value || autoSlide.value);
const toggleSlidePin = (slide) => {
  pinnedSlide.value = pinnedSlide.value === slide ? "" : slide;
};

const launchAtRaw = localStorage.getItem("moyun_site_launch_at");
const siteLaunchAt = launchAtRaw ? new Date(launchAtRaw).getTime() : Number.NaN;
const siteRuntime = computed(() => {
  if (!Number.isFinite(siteLaunchAt)) return "—";
  const elapsed = Math.max(0, now.value.getTime() - siteLaunchAt);
  const days = Math.floor(elapsed / 86400000);
  const hours = Math.floor(elapsed / 3600000) % 24;
  const minutes = Math.floor(elapsed / 60000) % 60;
  const seconds = Math.floor(elapsed / 1000) % 60;
  const pad = (value) => String(value).padStart(2, "0");
  return `${days}天 ${pad(hours)}时 ${pad(minutes)}分 ${pad(seconds)}秒`;
});

const currentTime = computed(() => {
  const pad = (value) => String(value).padStart(2, "0");
  return `${pad(now.value.getHours())}:${pad(now.value.getMinutes())}:${pad(now.value.getSeconds())}`;
});

const todayInfo = computed(() => {
  const date = now.value;
  const lunar = solar2lunar(date);
  const week = "日一二三四五六"[date.getDay()];
  return {
    solar: `${date.getFullYear()}年${date.getMonth() + 1}月${date.getDate()}日`,
    lunar: `农历${lunar.monthText}${lunar.dayText}`,
    era: lunar.eraText,
    week: `星期${week}`,
  };
});

const loadDashboardStats = async () => {
  try {
    // const data = await xxx();
    ElMessage.success("统计数据加载成功");
  } catch {
    ElMessage.error("统计数据加载失败");
  }
};

const activeRange = ref("today");
const visitRangeData = computed(() =>
  activeRange.value === "today" ? todayVisitTrend : visitTrend,
);
const rangeText = computed(() =>
  activeRange.value === "today" ? "今日" : "近7天",
);
const loadVisitTrend = async (range = activeRange.value) => {
  try {
    // const data = await xxx();
    ElMessage.success("访问趋势加载成功");
  } catch {
    ElMessage.error("访问趋势加载失败");
  }
};

const loadCategoryDistribute = async () => {
  try {
    // const data = await xxx();
    ElMessage.success("分类数据加载成功");
  } catch {
    ElMessage.error("分类数据加载失败");
  }
};

const loadHotWallpapers = async () => {
  try {
    // const data = await xxx({ limit: 10 });
    ElMessage.success("热门壁纸加载成功");
  } catch {
    ElMessage.error("热门壁纸加载失败");
  }
};

const loadHotComments = async () => {
  try {
    // const data = await xxx({ limit: 10 });
    ElMessage.success("热门帖子加载成功");
  } catch {
    ElMessage.error("热门帖子加载失败");
  }
};

const loadWeather = async () => {
  try {
    // const data = await xxx();
    ElMessage.success("天气信息加载成功");
  } catch {
    ElMessage.error("天气信息加载失败");
  }
};

const exportVisitReport = async () => {
  try {
    // const blob = await xxx();
    ElMessage.success("报表已导出");
  } catch {
    ElMessage.error("报表导出失败");
  }
};

const toggleWallpaperFeatured = async (id) => {
  try {
    // await toggleWallpaperFeaturedApi(id);
    ElMessage.success("设置精选");
  } catch {
    ElMessage.error("精选状态修改失败");
  }
};

const toggleCommentFeatured = async (id) => {
  try {
    // await toggleCommentFeaturedApi(id);
    ElMessage.success("设置精选");
  } catch {
    ElMessage.error("精选状态修改失败");
  }
};

onMounted(() => {
  loadDashboardStats();
  loadVisitTrend();
  loadCategoryDistribute();
  loadHotWallpapers();
  loadHotComments();
  loadWeather();
});
</script>

<template>
  <section class="page">
    <div class="stat-grid">
      <div v-for="stat in wallpaperStats" :key="stat.key" class="stat-card">
        <div class="stat-icon" :class="stat.tone">
          <Icon :name="stat.icon" :size="22" />
        </div>
        <div class="stat-info">
          <div class="label">{{ stat.label }}</div>
          <div class="value">{{ stat.value.toLocaleString() }}</div>
          <div v-if="stat.trend" class="trend" :class="stat.up ? 'up' : 'down'">
            {{ stat.up ? "▲" : "▼" }} {{ stat.trend }} 较昨日
          </div>
        </div>
      </div>
    </div>

    <div class="welcome-banner">
      <div class="welcome-top">
        <div class="welcome-main">
          <div class="welcome-title">
            {{ phase.greeting }}，<span class="welcome-user"> 管理员 </span>
            <span v-if="weather" class="welcome-weather-inline">
              <strong class="welcome-weather-place">{{ weather.place }}</strong>
              <span>{{ weather.text }}</span>
              <strong class="welcome-weather-temp">{{ weather.temp }}°C</strong>
              <span class="welcome-weather-range">
                {{ weather.min }}°C / {{ weather.max }}°C
              </span>
            </span>
            <span class="welcome-date">
              <span
                class="welcome-date-slide"
                :class="{ active: infoSlide === 'date' }"
                :aria-hidden="infoSlide !== 'date'"
              >
                <button
                  type="button"
                  class="welcome-icon-btn"
                  :class="{ pinned: pinnedSlide === 'date' }"
                  :title="
                    pinnedSlide === 'date'
                      ? '取消固定并恢复轮播'
                      : '固定显示日期信息'
                  "
                  :aria-pressed="pinnedSlide === 'date'"
                  @click.stop="toggleSlidePin('date')"
                >
                  <Icon name="calendar" :size="15" />
                </button>
                <span class="welcome-date-label">今天是</span>
                <strong class="welcome-date-solar">{{
                  todayInfo.solar
                }}</strong>
                <strong class="welcome-current-time">{{ currentTime }}</strong>
                <span class="welcome-date-lunar">{{ todayInfo.lunar }}</span>
                <span class="welcome-date-era">{{ todayInfo.era }}</span>
                <span class="welcome-date-week">{{ todayInfo.week }}</span>
              </span>
              <span
                class="welcome-date-slide welcome-runtime-slide"
                :class="{ active: infoSlide === 'runtime' }"
                :aria-hidden="infoSlide !== 'runtime'"
              >
                <button
                  type="button"
                  class="welcome-icon-btn"
                  :class="{ pinned: pinnedSlide === 'runtime' }"
                  :title="
                    pinnedSlide === 'runtime'
                      ? '取消固定并恢复轮播'
                      : '固定显示运行时间'
                  "
                  :aria-pressed="pinnedSlide === 'runtime'"
                  @click.stop="toggleSlidePin('runtime')"
                >
                  <Icon name="chart" :size="15" />
                </button>
                <span class="welcome-date-label">网站已运行</span>
                <strong class="welcome-date-solar welcome-runtime-value">
                  {{ siteRuntime }}
                </strong>
              </span>
            </span>
          </div>
          <div class="welcome-sub">
            <span class="phase-tag" :class="phase.key">{{ phase.label }}</span>
            <span class="phase-desc">{{
              phase.isDay ? "日照时段" : "天黑时段"
            }}</span>
          </div>
        </div>
        <div class="welcome-sun">
          <div class="sun-item sunrise">
            <Icon name="sun" :size="18" />
            <span class="sun-label">日出</span>
            <span class="sun-time">{{ fmtTime(sunTimes.sunrise) }}</span>
          </div>
          <div class="sun-divider"></div>
          <div class="sun-item sunset">
            <Icon name="moon" :size="18" />
            <span class="sun-label">日落</span>
            <span class="sun-time">{{ fmtTime(sunTimes.sunset) }}</span>
          </div>
        </div>
      </div>
      <DayTimeline
        :sunrise="sunTimes.sunrise"
        :sunset="sunTimes.sunset"
        :now="now"
      />
    </div>

    <div class="two-col">
      <div class="hd-card">
        <div class="card-title">
          访问趋势
          <div class="card-actions">
            <el-button
              size="small"
              :type="activeRange === 'today' ? 'primary' : ''"
              @click="loadVisitTrend('today')"
            >
              今日
            </el-button>
            <el-button
              size="small"
              :type="activeRange === 'week' ? 'primary' : ''"
              @click="loadVisitTrend('week')"
            >
              近 7 天
            </el-button>
            <el-button size="small" type="primary" @click="exportVisitReport">
              导出报表
            </el-button>
          </div>
        </div>
        <MiniChart
          v-if="visitRangeData.data.length"
          :data="visitRangeData.data"
          :labels="visitRangeData.labels"
          :height="200"
        />
        <div v-else class="hd-empty">暂无访问数据</div>
      </div>

      <div class="hd-card">
        <div class="card-title">分类分布</div>
        <div v-if="categoryDistribute.length" class="category-list">
          <div
            v-for="category in categoryDistribute"
            :key="category.name"
            class="category-item"
          >
            <div class="category-row">
              <span class="category-name">{{ category.name }}</span>
              <span class="category-value">
                {{ category.value.toLocaleString() }} · {{ category.percent }}%
              </span>
            </div>
            <el-progress
              :percentage="category.percent"
              :show-text="false"
              :stroke-width="8"
            />
          </div>
        </div>
        <div v-else class="hd-empty">暂无分类数据</div>
      </div>
    </div>

    <div class="two-col hot-row">
      <div class="hd-card">
        <div class="card-title">
          热门壁纸
          <span class="extra">浏览量 Top 10</span>
        </div>
        <div v-if="wallpapers.length" class="hot-list">
          <div
            v-for="(item, index) in wallpapers"
            :key="item.id"
            class="hot-item"
          >
            <span class="hot-rank" :class="{ top: index < 3 }">
              {{ index + 1 }}
            </span>
            <img class="hot-cover" :src="item.cover" :alt="item.title" />
            <div class="hot-body">
              <div class="hot-title">{{ item.title }}</div>
              <div class="hot-meta">
                <span>{{ item.category || "未分类" }}</span>
                <span>{{ (item.views || 0).toLocaleString() }} 次浏览</span>
              </div>
            </div>
            <el-button
              size="small"
              type="primary"
              class="hot-btn"
              @click="toggleWallpaperFeatured(item.id)"
            >
              精选
            </el-button>
          </div>
        </div>
        <div v-else class="hd-empty">暂无壁纸数据</div>
      </div>

      <div class="hd-card">
        <div class="card-title">
          热门帖子
          <span class="extra">点赞量 Top 10</span>
        </div>
        <div v-if="comments.length" class="hot-list">
          <div
            v-for="(item, index) in comments"
            :key="item.id"
            class="hot-item"
          >
            <span class="hot-rank" :class="{ top: index < 3 }">
              {{ index + 1 }}
            </span>
            <div class="hot-body">
              <div class="hot-title hot-comment">{{ item.content }}</div>
              <div class="hot-meta">
                <span>{{ item.user }}</span>
                <span>{{ (item.likes || 0).toLocaleString() }} 次点赞</span>
              </div>
            </div>
            <el-button
              size="small"
              type="primary"
              class="hot-btn"
              @click="toggleCommentFeatured(item.id)"
            >
              精选
            </el-button>
          </div>
        </div>
        <div v-else class="hd-empty">暂无帖子数据</div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.page {
  flex: 1;
  min-height: 0;
  display: flex;
  flex-direction: column;
  overflow-y: auto;
  overflow-x: hidden;
  background: var(--admin-bg);
  scrollbar-width: none;
}

.page::-webkit-scrollbar {
  display: none;
}

.page > * {
  flex: 0 0 auto;
}

.page > * + * {
  margin-top: -1px;
}

.page > :last-child {
  flex: 1 0 auto;
  min-height: 0;
}

.stat-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 0;
}

.stat-card {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 18px;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel-soft);
}

.stat-card:hover {
  z-index: 1;
  border-color: var(--admin-accent-line);
}

.stat-icon {
  width: 44px;
  height: 44px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  border-radius: 10px;
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.stat-icon.blue {
  color: var(--admin-info);
  background: rgba(122, 167, 224, 0.15);
}

.stat-icon.green {
  color: var(--admin-success);
  background: rgba(111, 191, 138, 0.15);
}

.stat-icon.red {
  color: var(--admin-danger);
  background: rgba(224, 122, 117, 0.15);
}

.stat-info .label {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.stat-info .value {
  margin-top: 2px;
  color: var(--admin-text);
  font-size: 24px;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
}

.stat-info .trend {
  margin-top: 2px;
  font-size: 11px;
}

.stat-info .trend.up {
  color: var(--admin-success);
}

.stat-info .trend.down {
  color: var(--admin-danger);
}

.welcome-banner {
  display: flex;
  flex-direction: column;
  gap: 14px;
  padding: 18px 24px 16px;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel-soft);
}

.welcome-top {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}

.welcome-main {
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.welcome-title {
  color: var(--admin-text);
  font-size: 26px;
  font-weight: 700;
  line-height: 1.25;
}

.welcome-user {
  color: var(--admin-accent);
}

.welcome-weather-inline {
  display: inline-flex;
  align-items: baseline;
  gap: 6px;
  margin-left: 16px;
  color: var(--admin-text-secondary);
  font-size: 13px;
  font-weight: 400;
  vertical-align: middle;
}

.welcome-weather-temp {
  color: var(--admin-accent);
  font-size: 14px;
  font-weight: 600;
}

.welcome-weather-range {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.welcome-date {
  display: grid;
  align-items: center;
  width: fit-content;
  margin: 14px 0 0;
  padding: 7px 12px;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  color: var(--admin-text-secondary);
  background: transparent;
  font-size: 12px;
  font-weight: 400;
  line-height: 1.4;
  vertical-align: middle;
}

.welcome-date-slide {
  grid-area: 1 / 1;
  display: inline-flex;
  align-items: center;
  gap: 6px;
  opacity: 0;
  visibility: hidden;
  transform: translateY(6px);
  transition:
    opacity 0.4s ease,
    transform 0.4s ease,
    visibility 0.4s;
  pointer-events: none;
  white-space: nowrap;
}

.welcome-date-slide.active {
  opacity: 1;
  visibility: visible;
  transform: translateY(0);
  pointer-events: auto;
}

.welcome-icon-btn {
  width: 22px;
  height: 22px;
  margin: -3px;
  padding: 3px;
  display: inline-grid;
  place-items: center;
  flex-shrink: 0;
  border: 1px solid transparent;
  border-radius: 0;
  color: var(--admin-accent);
  background: transparent;
  cursor: pointer;
}

.welcome-icon-btn.pinned {
  border-color: var(--admin-accent-line);
  background: var(--admin-accent-soft);
}

.welcome-date-label {
  color: var(--admin-text-muted);
}

.welcome-date-solar {
  color: var(--admin-text);
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.welcome-current-time {
  color: var(--admin-accent);
  font-size: 14px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.welcome-date-lunar {
  color: var(--admin-text-secondary);
}

.welcome-date-era {
  padding: 1px 6px;
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
  font-size: 11px;
}

.welcome-date-week {
  color: var(--admin-text);
  font-weight: 500;
}

.welcome-sub {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 12px;
}

.phase-tag {
  display: inline-block;
  padding: 2px 10px;
  border: 1px solid var(--admin-border-strong);
  color: var(--admin-text-secondary);
  font-size: 12px;
}

.phase-tag.morning {
  color: var(--admin-info);
  border-color: rgba(122, 167, 224, 0.4);
}

.phase-tag.noon,
.phase-tag.sunrise {
  color: var(--admin-warning);
  border-color: rgba(224, 179, 90, 0.4);
}

.phase-tag.afternoon,
.phase-tag.sunset {
  color: var(--admin-accent);
  border-color: var(--admin-accent-line);
}

.phase-tag.night {
  color: var(--admin-text-muted);
}

.phase-desc {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.welcome-sun {
  display: flex;
  align-items: center;
  gap: 14px;
  flex-shrink: 0;
}

.sun-item {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--admin-text-secondary);
}

.sun-item.sunrise svg {
  color: var(--admin-warning);
}

.sun-item.sunset svg {
  color: var(--admin-text-muted);
}

.sun-label {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.sun-time {
  color: var(--admin-text);
  font-size: 18px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.sun-divider {
  width: 1px;
  height: 28px;
  background: var(--admin-border);
}

.hd-card {
  padding: 18px;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel-soft);
}

.hd-card .card-title {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 14px;
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
}

.hd-card .card-title::before {
  content: "";
  width: 3px;
  height: 14px;
  border-radius: 2px;
  background: var(--admin-accent);
}

.hd-card .card-title .extra,
.card-actions {
  margin-left: auto;
}

.card-title .extra {
  color: var(--admin-text-muted);
  font-size: 12px;
  font-weight: 400;
}

.card-actions {
  display: flex;
  align-items: center;
  gap: 8px;
}

.hd-empty {
  padding: 40px 0;
  color: var(--admin-text-muted);
  font-size: 13px;
  text-align: center;
}

.two-col {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 0;
  align-content: stretch;
  min-height: 0;
}

.category-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.category-row {
  display: flex;
  justify-content: space-between;
  margin-bottom: 5px;
  font-size: 12px;
}

.category-name {
  color: var(--admin-text-secondary);
}

.category-value {
  color: var(--admin-text-muted);
}

.hot-row {
  grid-template-columns: 1fr 1fr;
}

.hot-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 0;
  border-bottom: 1px solid var(--admin-border);
}

.hot-item:last-child {
  border-bottom: none;
}

.hot-rank {
  width: 18px;
  flex-shrink: 0;
  color: var(--admin-text-muted);
  font-size: 12px;
  font-weight: 600;
  text-align: center;
  font-variant-numeric: tabular-nums;
}

.hot-rank.top {
  color: var(--admin-accent);
}

.hot-cover {
  width: 48px;
  height: 32px;
  flex-shrink: 0;
  object-fit: cover;
  background: var(--admin-panel-hover);
}

.hot-body {
  flex: 1;
  min-width: 0;
}

.hot-title {
  overflow: hidden;
  color: var(--admin-text);
  font-size: 13px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.hot-comment {
  display: -webkit-box;
  overflow: hidden;
  color: var(--admin-text-secondary);
  line-height: 1.5;
  white-space: normal;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.hot-meta {
  display: flex;
  gap: 12px;
  margin-top: 3px;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.hot-btn {
  flex-shrink: 0;
}

@media (max-width: 960px) {
  .two-col {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 640px) {
  .welcome-top {
    flex-direction: column;
    align-items: flex-start;
  }

  .welcome-title {
    font-size: 22px;
  }

  .welcome-weather-inline {
    display: flex;
    margin: 6px 0 0;
  }

  .welcome-date {
    max-width: 100%;
    margin: 10px 0 0;
    padding: 7px 10px;
    font-size: 11px;
  }

  .welcome-date-slide:not(.welcome-runtime-slide) {
    flex-wrap: wrap;
    gap: 5px;
    white-space: normal;
  }

  .welcome-sun {
    flex-wrap: wrap;
  }

  .card-actions {
    flex-wrap: wrap;
    justify-content: flex-end;
  }
}

@media (max-width: 520px) {
  .stat-grid {
    grid-template-columns: 1fr 1fr;
  }

  .stat-card {
    padding: 14px 12px;
  }

  .stat-icon {
    width: 36px;
    height: 36px;
  }

  .stat-info .value {
    font-size: 20px;
  }

  .welcome-banner,
  .hd-card {
    padding: 14px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .welcome-date-slide {
    transition: none;
    transform: none;
  }
}
</style>
