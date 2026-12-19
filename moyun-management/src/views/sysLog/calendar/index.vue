<script setup>
import { computed, ref } from "vue";
import Icon from "@/components/icon/Icon.vue";

const view = ref("month");
const cursor = ref(new Date());
const moduleFilter = ref("");
const detailVisible = ref(false);
const selectedLog = ref(null);

const weekNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"];
const fixedLogs = [
  {
    id: 1,
    module: "用户管理",
    action: "禁用违规用户",
    target: "用户：云端旅人",
    user: "管理员",
    time: "2026-12-19 09:20:15",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 2,
    module: "壁纸管理",
    action: "通过壁纸审核",
    target: "壁纸：雾隐山谷",
    user: "管理员",
    time: "2026-12-19 10:05:32",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 3,
    module: "评论管理",
    action: "隐藏不当评论",
    target: "评论 #1082",
    user: "审核员",
    time: "2026-12-19 11:16:08",
    ip: "192.168.1.18",
    location: "上海",
  },
  {
    id: 4,
    module: "系统设置",
    action: "更新站点公告",
    target: "公告：维护通知",
    user: "管理员",
    time: "2026-12-19 14:28:44",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 5,
    module: "壁纸管理",
    action: "下架重复壁纸",
    target: "壁纸 #364",
    user: "审核员",
    time: "2026-12-19 16:42:19",
    ip: "192.168.1.18",
    location: "上海",
  },
  {
    id: 6,
    module: "用户管理",
    action: "恢复用户状态",
    target: "用户：山那",
    user: "管理员",
    time: "2026-12-18 09:12:03",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 7,
    module: "评论管理",
    action: "驳回评论审核",
    target: "评论 #976",
    user: "审核员",
    time: "2026-12-18 13:35:27",
    ip: "192.168.1.18",
    location: "上海",
  },
  {
    id: 8,
    module: "系统设置",
    action: "保存基础设置",
    target: "站点配置",
    user: "管理员",
    time: "2026-12-18 15:48:51",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 9,
    module: "壁纸管理",
    action: "上传壁纸",
    target: "壁纸：海岸日落",
    user: "创作者",
    time: "2026-12-17 10:22:14",
    ip: "192.168.1.31",
    location: "杭州",
  },
  {
    id: 10,
    module: "评论管理",
    action: "恢复隐藏评论",
    target: "评论 #846",
    user: "审核员",
    time: "2026-12-17 16:08:36",
    ip: "192.168.1.18",
    location: "上海",
  },
  {
    id: 11,
    module: "用户管理",
    action: "修改用户角色",
    target: "用户：星野",
    user: "管理员",
    time: "2026-12-16 11:14:09",
    ip: "192.168.1.12",
    location: "北京",
  },
  {
    id: 12,
    module: "系统设置",
    action: "清理系统缓存",
    target: "缓存清理",
    user: "系统",
    time: "2026-12-16 18:30:45",
    ip: "127.0.0.1",
    location: "本机",
  },
];

const pad = (value) => String(value).padStart(2, "0");
const dateKey = (date) =>
  `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
const todayKey = dateKey(new Date());
const parseTime = (value) => {
  const [date, time] = value.split(" ");
  const [year, month, day] = date.split("-").map(Number);
  const [hour, minute, second] = time.split(":").map(Number);
  return new Date(year, month - 1, day, hour, minute, second);
};

const allLogs = fixedLogs.map((item) => {
  const date = parseTime(item.time);
  return { ...item, date, key: dateKey(date) };
});
const modules = [...new Set(fixedLogs.map((item) => item.module))];

const filteredLogs = computed(() =>
  moduleFilter.value
    ? allLogs.filter((item) => item.module === moduleFilter.value)
    : allLogs,
);

const logsByDate = computed(() => {
  const result = {};
  filteredLogs.value.forEach((item) => {
    if (!result[item.key]) result[item.key] = [];
    result[item.key].push(item);
  });
  return result;
});

const logsFor = (date) => logsByDate.value[dateKey(date)] || [];

const monthCells = computed(() => {
  const year = cursor.value.getFullYear();
  const month = cursor.value.getMonth();
  const first = new Date(year, month, 1);
  const offset = (first.getDay() + 6) % 7;
  const start = new Date(year, month, 1 - offset);
  return Array.from({ length: 42 }, (_, index) => {
    const date = new Date(start);
    date.setDate(start.getDate() + index);
    return {
      date,
      key: dateKey(date),
      day: date.getDate(),
      inMonth: date.getMonth() === month,
      isToday: dateKey(date) === todayKey,
      isSelected: dateKey(date) === dateKey(cursor.value),
      logs: logsFor(date),
    };
  });
});

const weekCells = computed(() => {
  const start = new Date(cursor.value);
  start.setDate(start.getDate() - ((start.getDay() + 6) % 7));
  return Array.from({ length: 7 }, (_, index) => {
    const date = new Date(start);
    date.setDate(start.getDate() + index);
    return {
      date,
      key: dateKey(date),
      day: date.getDate(),
      isToday: dateKey(date) === todayKey,
      logs: logsFor(date),
    };
  });
});

const dayLogs = computed(() => logsFor(cursor.value));
const selectedWeekday = computed(
  () => weekNames[(cursor.value.getDay() + 6) % 7],
);
const periodTitle = computed(() => {
  const year = cursor.value.getFullYear();
  const month = cursor.value.getMonth() + 1;
  if (view.value === "month") return `${year}年 ${month}月`;
  if (view.value === "day") {
    return `${year}年${month}月${cursor.value.getDate()}日 · ${selectedWeekday.value}`;
  }
  const first = weekCells.value[0].date;
  const last = weekCells.value[6].date;
  return `${first.getMonth() + 1}月${first.getDate()}日 — ${last.getMonth() + 1}月${last.getDate()}日`;
});

const movePeriod = (step) => {
  const next = new Date(cursor.value);
  if (view.value === "month") next.setMonth(next.getMonth() + step);
  else if (view.value === "week") next.setDate(next.getDate() + step * 7);
  else next.setDate(next.getDate() + step);
  cursor.value = next;
};

const goToday = () => {
  cursor.value = new Date();
};

const openDay = (date) => {
  cursor.value = new Date(date);
  view.value = "day";
};

const showLog = (item) => {
  selectedLog.value = item;
  detailVisible.value = true;
};

const toneOf = (module) => {
  if (module === "用户管理") return "danger";
  if (module === "评论管理") return "info";
  if (module === "系统设置") return "success";
  return "accent";
};
</script>

<template>
  <section class="admin-page log-calendar-page">
    <section class="hd-card calendar-card">
      <div class="calendar-toolbar">
        <div class="period-controls">
          <button
            type="button"
            class="nav-btn"
            title="上一时段"
            @click="movePeriod(-1)"
          >
            <Icon name="collapse" :size="16" />
          </button>
          <button type="button" class="today-btn" @click="goToday">今天</button>
          <button
            type="button"
            class="nav-btn"
            title="下一时段"
            @click="movePeriod(1)"
          >
            <Icon name="expand" :size="16" />
          </button>
          <strong class="period-title">{{ periodTitle }}</strong>
          <el-radio-group
            v-model="view"
            class="view-switch"
            aria-label="日历视图"
          >
            <el-radio-button value="month">月视图</el-radio-button>
            <el-radio-button value="week">周视图</el-radio-button>
            <el-radio-button value="day">日视图</el-radio-button>
          </el-radio-group>
        </div>
        <div class="calendar-filters">
          <span class="result-count">{{ filteredLogs.length }} 条记录</span>
          <el-select
            v-model="moduleFilter"
            placeholder="全部模块"
            clearable
            style="width: 150px"
          >
            <el-option
              v-for="item in modules"
              :key="item"
              :label="item"
              :value="item"
            />
          </el-select>
        </div>
      </div>

      <div class="calendar-stage">
        <div v-if="view === 'month'" class="calendar-scroll">
          <div class="month-view">
            <div class="weekday-row">
              <span v-for="name in weekNames" :key="name">{{ name }}</span>
            </div>
            <div class="month-grid">
              <div
                v-for="cell in monthCells"
                :key="cell.key"
                class="day-cell"
                :class="{
                  outside: !cell.inMonth,
                  today: cell.isToday,
                  selected: cell.isSelected,
                }"
                @click="openDay(cell.date)"
              >
                <div class="day-cell-head">
                  <span class="day-number">{{ cell.day }}</span>
                  <span v-if="cell.isToday" class="today-label">今天</span>
                  <span v-else-if="cell.logs.length" class="day-count"
                    >{{ cell.logs.length }} 条</span
                  >
                </div>
                <div class="day-events">
                  <button
                    v-for="item in cell.logs.slice(0, 2)"
                    :key="item.id"
                    type="button"
                    class="event-chip"
                    :class="toneOf(item.module)"
                    @click.stop="showLog(item)"
                  >
                    <span class="event-dot"></span>
                    <span class="event-time">{{
                      item.time.slice(11, 16)
                    }}</span>
                    <span class="event-action">{{ item.action }}</span>
                  </button>
                  <button
                    v-if="cell.logs.length > 2"
                    type="button"
                    class="more-events"
                    @click.stop="openDay(cell.date)"
                  >
                    查看其余 {{ cell.logs.length - 2 }} 条
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div v-else-if="view === 'week'" class="calendar-scroll">
          <div class="week-view">
            <section
              v-for="cell in weekCells"
              :key="cell.key"
              class="week-column"
            >
              <button
                type="button"
                class="week-day-head"
                :class="{ today: cell.isToday }"
                @click="openDay(cell.date)"
              >
                <span>{{ weekNames[(cell.date.getDay() + 6) % 7] }}</span>
                <strong>{{ cell.day }}</strong>
                <small>{{ cell.logs.length }} 条记录</small>
              </button>
              <div class="week-events">
                <button
                  v-for="item in cell.logs"
                  :key="item.id"
                  type="button"
                  class="week-event"
                  :class="toneOf(item.module)"
                  @click="showLog(item)"
                >
                  <span class="week-event-time"
                    >{{ item.time.slice(11, 16) }} · {{ item.module }}</span
                  >
                  <strong>{{ item.action }}</strong>
                  <span class="week-event-target">{{ item.target }}</span>
                  <small>{{ item.user }}</small>
                </button>
                <div v-if="!cell.logs.length" class="week-empty">暂无记录</div>
              </div>
            </section>
          </div>
        </div>

        <div v-else class="day-view">
          <div class="day-summary">
            <span class="summary-eyebrow">当日操作记录</span>
            <span class="summary-count">{{ dayLogs.length }} 条</span>
          </div>
          <div v-if="dayLogs.length" class="day-timeline">
            <button
              v-for="item in dayLogs"
              :key="item.id"
              type="button"
              class="day-log"
              :class="toneOf(item.module)"
              @click="showLog(item)"
            >
              <span class="day-log-time">
                <strong>{{ item.time.slice(11, 16) }}</strong>
                <small>{{ item.time.slice(17) }} 秒</small>
              </span>
              <span class="timeline-mark"><span></span></span>
              <span class="day-log-body">
                <span class="day-log-title">
                  <strong>{{ item.action }}</strong>
                  <span class="module-label">{{ item.module }}</span>
                </span>
                <span class="day-log-target">{{ item.target }}</span>
                <span class="day-log-meta"
                  >{{ item.user }} · {{ item.ip }} · {{ item.location }}</span
                >
              </span>
              <Icon name="expand" :size="15" class="detail-arrow" />
            </button>
          </div>
          <div v-else class="day-empty">
            <Icon name="calendar" :size="34" />
            <strong>当日暂无日志</strong>
            <span>可以切换日期或调整模块筛选条件</span>
          </div>
        </div>
      </div>
    </section>

    <el-dialog v-model="detailVisible" title="日志详情" width="520px">
      <div v-if="selectedLog" class="log-detail">
        <div class="detail-main">
          <span class="detail-module">{{ selectedLog.module }}</span>
          <h3>{{ selectedLog.action }}</h3>
          <p>{{ selectedLog.target }}</p>
        </div>
        <dl class="detail-grid">
          <div>
            <dt>操作人</dt>
            <dd>{{ selectedLog.user }}</dd>
          </div>
          <div>
            <dt>操作时间</dt>
            <dd>{{ selectedLog.time }}</dd>
          </div>
          <div>
            <dt>IP 地址</dt>
            <dd>{{ selectedLog.ip }}</dd>
          </div>
          <div>
            <dt>归属地</dt>
            <dd>{{ selectedLog.location }}</dd>
          </div>
        </dl>
      </div>
      <template #footer>
        <el-button type="primary" @click="detailVisible = false"
          >关闭</el-button
        >
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: hidden;
}

.log-calendar-page > .calendar-card {
  flex: 1 1 0;
  min-height: 560px;
}

.calendar-card {
  height: 100%;
  display: flex;
  flex-direction: column;
  min-height: 0;
  padding: 0;
  overflow: hidden;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.calendar-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  padding: 12px 22px;
  flex-shrink: 0;
  background: var(--admin-panel-soft);
  border-bottom: 1px solid var(--admin-border);
}

.period-controls,
.calendar-filters {
  display: flex;
  align-items: center;
  gap: 8px;
}

.nav-btn,
.today-btn {
  height: 32px;
  border: 1px solid var(--admin-border);
  color: var(--admin-text-secondary);
  background: var(--admin-panel-soft);
  cursor: pointer;
}

.nav-btn {
  width: 32px;
  display: grid;
  place-items: center;
}

.today-btn {
  padding: 0 13px;
}

.period-title {
  width: 260px;
  margin-left: 10px;
  flex-shrink: 0;
  color: var(--admin-text);
  font-size: 16px;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
  white-space: nowrap;
}

.period-controls .view-switch {
  margin-left: 12px;
  flex-shrink: 0;
}

.result-count {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.calendar-stage {
  flex: 1 1 0;
  min-height: 0;
  display: flex;
  flex-direction: column;
}

.calendar-scroll {
  flex: 1;
  min-height: 0;
  overflow: auto;
}

.month-view {
  min-width: 720px;
  min-height: 720px;
  height: 100%;
  display: flex;
  flex-direction: column;
}

.weekday-row,
.month-grid {
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
}

.weekday-row {
  flex-shrink: 0;
  background: var(--admin-panel-soft);
  border-bottom: 1px solid var(--admin-border);
}

.weekday-row span {
  padding: 11px 8px;
  border-right: 1px solid var(--admin-border);
  color: var(--admin-text-muted);
  font-size: 11px;
  text-align: center;
}

.month-grid {
  flex: 1;
  grid-template-rows: repeat(6, minmax(112px, 1fr));
}

.day-cell {
  min-width: 0;
  padding: 8px;
  overflow: hidden;
  border-right: 1px solid var(--admin-border);
  border-bottom: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
  cursor: pointer;
}

.day-cell:hover {
  background: var(--admin-hover);
}

.day-cell:nth-child(7n) {
  border-right: 0;
}

.day-cell:nth-last-child(-n + 7) {
  border-bottom: 0;
}

.day-cell.outside {
  background: var(--admin-panel);
}

.day-cell.outside .day-number,
.day-cell.outside .day-events {
  opacity: 0.48;
}

.day-cell.selected {
  outline: 1px solid var(--admin-accent-line);
  outline-offset: -1px;
}

.day-cell-head {
  display: flex;
  align-items: center;
  min-height: 24px;
  gap: 6px;
}

.day-number {
  width: 24px;
  height: 24px;
  display: grid;
  place-items: center;
  color: var(--admin-text-secondary);
  font-size: 12px;
  font-variant-numeric: tabular-nums;
}

.day-cell.today .day-number {
  color: var(--admin-accent);
  border: 1px solid var(--admin-accent);
  font-weight: 700;
}

.today-label {
  color: var(--admin-accent);
  font-size: 10px;
}

.day-count {
  margin-left: auto;
  color: var(--admin-text-muted);
  font-size: 10px;
}

.day-events {
  margin-top: 4px;
}

.event-chip,
.week-event,
.day-log {
  --event-color: var(--admin-accent);
}

.event-chip.info,
.week-event.info,
.day-log.info {
  --event-color: var(--admin-info);
}

.event-chip.success,
.week-event.success,
.day-log.success {
  --event-color: var(--admin-success);
}

.event-chip.danger,
.week-event.danger,
.day-log.danger {
  --event-color: var(--admin-danger);
}

.event-chip {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 5px;
  margin-bottom: 4px;
  padding: 4px 5px;
  border: 0;
  border-left: 2px solid var(--event-color);
  overflow: hidden;
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
  font-size: 10px;
  text-align: left;
  cursor: pointer;
}

.event-dot {
  width: 4px;
  height: 4px;
  flex-shrink: 0;
  border-radius: 50%;
  background: var(--event-color);
}

.event-time,
.event-action {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.event-time {
  flex-shrink: 0;
}

.more-events {
  padding: 0;
  border: 0;
  color: var(--admin-accent);
  background: transparent;
  font-size: 10px;
  cursor: pointer;
}

.week-view {
  min-width: 900px;
  height: 100%;
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
}

.week-column {
  min-width: 0;
  display: flex;
  flex-direction: column;
  border-right: 1px solid var(--admin-border);
}

.week-column:last-child {
  border-right: 0;
}

.week-day-head {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  padding: 16px 10px 14px;
  border: 0;
  border-bottom: 1px solid var(--admin-border);
  color: var(--admin-text-muted);
  background: var(--admin-panel-soft);
  cursor: pointer;
}

.week-day-head strong {
  color: var(--admin-text);
  font-size: 23px;
  font-weight: 500;
}

.week-day-head.today strong,
.week-day-head.today span {
  color: var(--admin-accent);
}

.week-events {
  flex: 1;
  min-height: 0;
  padding: 10px 8px;
  overflow-y: auto;
}

.week-event {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
  margin-bottom: 8px;
  padding: 10px;
  border: 1px solid var(--admin-border);
  border-left: 2px solid var(--event-color);
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
  text-align: left;
  cursor: pointer;
}

.week-event small,
.week-event-time {
  color: var(--admin-text-muted);
  font-size: 10px;
}

.week-empty {
  padding-top: 40px;
  color: var(--admin-text-muted);
  font-size: 11px;
  text-align: center;
}

.day-view {
  width: 100%;
  height: 100%;
  padding: 24px 30px 30px;
  overflow-y: auto;
}

.day-summary {
  min-height: 48px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding-bottom: 14px;
  border-bottom: 1px solid var(--admin-border);
}

.summary-eyebrow {
  color: var(--admin-text);
  font-size: 17px;
  font-weight: 600;
  line-height: 28px;
  letter-spacing: 2px;
}

.summary-count {
  padding: 5px 12px;
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
  border: 1px solid var(--admin-accent-line);
  font-size: 12px;
}

.day-log {
  width: 100%;
  display: grid;
  grid-template-columns: 64px 24px minmax(0, 1fr) 20px;
  gap: 12px;
  align-items: center;
  padding: 18px 0;
  border: 0;
  border-bottom: 1px solid var(--admin-border);
  color: var(--admin-text-secondary);
  background: transparent;
  text-align: left;
  cursor: pointer;
}

.day-log-time,
.day-log-body {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.day-log-time {
  align-items: flex-end;
}

.day-log-time strong,
.day-log-title strong {
  color: var(--admin-text);
}

.day-log-time strong {
  font-size: 15px;
  font-variant-numeric: tabular-nums;
}

.day-log-time small,
.day-log-meta {
  color: var(--admin-text-muted);
  font-size: 10px;
}

.day-log-time small {
  margin-top: 3px;
}

.timeline-mark {
  position: relative;
  align-self: stretch;
  display: grid;
  place-items: center;
}

.timeline-mark::before {
  content: "";
  position: absolute;
  top: -18px;
  bottom: -18px;
  left: 50%;
  width: 1px;
  background: var(--admin-border);
}

.timeline-mark span {
  position: relative;
  width: 9px;
  height: 9px;
  border: 2px solid var(--event-color);
  border-radius: 50%;
  background: var(--admin-panel-soft);
}

.day-log-title {
  display: flex;
  align-items: center;
  gap: 8px;
}

.day-log-title strong {
  font-size: 14px;
}

.module-label {
  color: var(--event-color);
  font-size: 11px;
}

.day-log-target {
  overflow: hidden;
  color: var(--admin-text-secondary);
  font-size: 13px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.detail-arrow {
  color: var(--admin-text-muted);
}

.day-empty {
  min-height: 320px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: var(--admin-text-muted);
}

.detail-main {
  padding: 4px 0 18px;
  border-bottom: 1px solid var(--admin-border);
}

.detail-module {
  color: var(--admin-accent);
  font-size: 12px;
}

.detail-main h3 {
  margin: 8px 0 6px;
  font-size: 20px;
}

.detail-main p {
  margin: 0;
  color: var(--admin-text-secondary);
}

.detail-grid {
  margin: 12px 0 0;
}

.detail-grid > div {
  display: grid;
  grid-template-columns: 90px 1fr;
  padding: 9px 0;
}

.detail-grid dt {
  color: var(--admin-text-muted);
}

.detail-grid dd {
  margin: 0;
  color: var(--admin-text-secondary);
}

@media (max-width: 1100px) {
  .calendar-toolbar {
    align-items: flex-start;
    flex-direction: column;
  }

  .calendar-filters {
    width: 100%;
    justify-content: space-between;
  }
}

@media (max-width: 640px) {
  .calendar-toolbar {
    padding-left: 14px;
    padding-right: 14px;
  }

  .period-controls {
    flex-wrap: wrap;
  }

  .period-title {
    width: 100%;
    margin: 6px 0 0;
  }

  .period-controls .view-switch {
    margin-left: 0;
  }

  .day-view {
    padding: 18px 14px;
  }

  .day-log {
    grid-template-columns: 50px 16px minmax(0, 1fr);
    gap: 8px;
  }

  .detail-arrow,
  .day-log-meta {
    display: none;
  }
}
</style>
