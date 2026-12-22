<script setup>
import { computed, reactive, ref } from "vue";
import { ElMessage } from "element-plus";
import Icon from "@/components/icon/Icon.vue";

const view = ref("month");
const cursor = ref(new Date());
const detailVisible = ref(false);
const selectedActivity = ref(null);

const activityList = ref([
  {
    id: 1,
    action: "圣诞壁纸专题展",
    target: "征集圣诞主题壁纸，优秀作品进入首页专题展示",
    time: "2026-12-25 00:00:00",
    endTime: "2026-12-27 23:59:59",
    noticeStart: "2026-12-24 09:00:00",
    noticeEnd: "2026-12-25 00:00:00",
    specialPeriod: "",
    festival: "圣诞节",
    remark: "投稿审核通过后自动进入专题",
    specialFunctions: [],
    benefits: ["赠送积分 100", "专属徽章：冬日限定"],
    benefitConfig: {
      points: true,
      download: false,
      signInLimit: false,
      badge: true,
      pointsValue: 100,
      signInLimitValue: 100,
      badgeName: "冬日限定",
    },
    specialConfig: {
      noDownload: false,
      grayPage: false,
      stopUpload: false,
      stopComment: false,
      stopRegister: false,
      closeShare: false,
    },
  },
]);

const weekNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"];
const MONTH_MAX_LANES = 3;
const WEEK_MAX_LANES = 10;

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
const normalizeDay = (date) => {
  const value = new Date(date);
  value.setHours(0, 0, 0, 0);
  return value;
};
const getActivityDateKeys = (startTime, endTime) => {
  const start = normalizeDay(parseTime(startTime));
  const end = normalizeDay(parseTime(endTime || startTime));
  const keys = [];
  const day = new Date(start);
  let guard = 0;
  while (day <= end && guard < 366) {
    keys.push(dateKey(day));
    day.setDate(day.getDate() + 1);
    guard += 1;
  }
  return keys;
};
const activityCoversDate = (item, key) => {
  const start = dateKey(parseTime(item.time));
  const end = dateKey(parseTime(item.endTime || item.time));
  return key >= start && key <= end;
};
const findOverlapDate = (startTime, endTime, excludeId) =>
  getActivityDateKeys(startTime, endTime).find(
    (key) =>
      activityList.value.filter(
        (item) => item.id !== excludeId && activityCoversDate(item, key),
      ).length >= MONTH_MAX_LANES,
  );

const allActivities = computed(() =>
  activityList.value.map((item) => {
    const date = parseTime(item.time);
    return { ...item, date, key: dateKey(date) };
  }),
);

const activitiesByDate = computed(() => {
  const result = {};
  allActivities.value.forEach((item) => {
    const start = new Date(item.date);
    start.setHours(0, 0, 0, 0);
    const end = item.endTime ? parseTime(item.endTime) : new Date(start);
    end.setHours(0, 0, 0, 0);
    if (end < start) end.setTime(start.getTime());
    const day = new Date(start);
    let guard = 0;
    while (day <= end && guard < 366) {
      const key = dateKey(day);
      if (!result[key]) result[key] = [];
      result[key].push(item);
      day.setDate(day.getDate() + 1);
      guard += 1;
    }
  });
  Object.values(result).forEach((list) =>
    list.sort((a, b) => a.time.localeCompare(b.time)),
  );
  return result;
});

const activitiesFor = (date) => activitiesByDate.value[dateKey(date)] || [];

const sortedActivities = computed(() =>
  [...allActivities.value].sort((a, b) => {
    const diff = a.time.localeCompare(b.time);
    if (diff !== 0) return diff;
    return (b.endTime || b.time).localeCompare(a.endTime || a.time);
  }),
);

const activityVisible = ref(false);
const activityForm = reactive({
  action: "",
  target: "",
  time: "",
  endTime: "",
  noticeStart: "",
  noticeEnd: "",
  specialPeriod: "",
  festival: "",
  remark: "",
});
const festivalOptions = [
  "元旦",
  "春节",
  "元宵节",
  "清明节",
  "端午节",
  "七夕",
  "中秋节",
  "国庆节",
  "重阳节",
  "圣诞节",
];
const festivalDefs = {
  元旦: { month: 1, day: 1, days: 1 },
  春节: {
    dates: { 2025: "2025-01-29", 2026: "2026-02-17", 2027: "2027-02-06" },
    days: 7,
  },
  元宵节: {
    dates: { 2025: "2025-02-12", 2026: "2026-03-03", 2027: "2027-02-20" },
    days: 1,
  },
  清明节: { month: 4, day: 4, days: 3 },
  端午节: {
    dates: { 2025: "2025-05-31", 2026: "2026-06-19", 2027: "2027-06-09" },
    days: 1,
  },
  七夕: {
    dates: { 2025: "2025-08-29", 2026: "2026-08-19", 2027: "2027-08-08" },
    days: 1,
  },
  中秋节: {
    dates: { 2025: "2025-10-06", 2026: "2026-09-25", 2027: "2027-09-15" },
    days: 1,
  },
  国庆节: { month: 10, day: 1, days: 7 },
  重阳节: {
    dates: { 2025: "2025-10-29", 2026: "2026-10-18", 2027: "2027-10-08" },
    days: 1,
  },
  圣诞节: { month: 12, day: 25, days: 1 },
};
const resolveFestivalDate = (def) => {
  const cursorDay = new Date(cursor.value);
  cursorDay.setHours(0, 0, 0, 0);
  const year = cursorDay.getFullYear();
  if (def.dates) {
    const years = Object.keys(def.dates)
      .map(Number)
      .sort((a, b) => a - b);
    const targetYear = years.find((y) => y >= year) || years[years.length - 1];
    const [y, m, d] = def.dates[targetYear].split("-").map(Number);
    const date = new Date(y, m - 1, d);
    if (date >= cursorDay) return date;
    const next = years.find((item) => item > targetYear);
    if (next) {
      const [ny, nm, nd] = def.dates[next].split("-").map(Number);
      return new Date(ny, nm - 1, nd);
    }
    return date;
  }
  let date = new Date(year, def.month - 1, def.day);
  if (date < cursorDay) date = new Date(year + 1, def.month - 1, def.day);
  return date;
};
const onFestivalChange = (value) => {
  const titleIsPreset =
    !activityForm.action.trim() ||
    festivalOptions.includes(activityForm.action.trim()) ||
    specialPeriods.some(
      (preset) => preset.value === activityForm.action.trim(),
    );
  if (!value) return;
  if (titleIsPreset) activityForm.action = value;
  const def = festivalDefs[value];
  if (!def) return;
  const startDate = resolveFestivalDate(def);
  const endDate = new Date(startDate);
  endDate.setDate(startDate.getDate() + def.days - 1);
  const prev = new Date(startDate);
  prev.setDate(prev.getDate() - 1);
  const startKey = dateKey(startDate);
  const endKey = dateKey(endDate);
  activityForm.time = `${startKey} 00:00:00`;
  activityForm.endTime = `${endKey} 23:59:59`;
  activityForm.noticeStart = `${dateKey(prev)} 00:00:00`;
  activityForm.noticeEnd = `${startKey} 00:00:00`;
};
const specialPeriods = [
  {
    value: "国家公祭日",
    month: 12,
    startDay: 13,
    endDay: 13,
    target: "国家公祭日，全站不开放下载并切换为灰色页面",
    functions: ["noDownload", "grayPage", "stopComment"],
  },
  {
    value: "清明节",
    month: 4,
    startDay: 4,
    endDay: 6,
    target: "清明节期间，全站暂停下载",
    functions: ["noDownload", "stopComment"],
  },
  {
    value: "全国哀悼日",
    month: null,
    startDay: null,
    endDay: null,
    target: "全国哀悼日，全站不开放下载并切换为灰色页面",
    functions: [
      "noDownload",
      "grayPage",
      "stopComment",
      "stopRegister",
      "closeShare",
    ],
  },
];
const specialFunctionOptions = [
  {
    key: "noDownload",
    label: "不开放下载",
    desc: "活动期间关闭站内壁纸下载入口",
  },
  {
    key: "grayPage",
    label: "页面变灰",
    desc: "活动期间站点页面整体切换为灰色",
  },
  {
    key: "stopUpload",
    label: "暂停上传",
    desc: "活动期间暂停用户上传新壁纸",
  },
  {
    key: "stopComment",
    label: "暂停评论",
    desc: "活动期间关闭站内评论功能",
  },
  {
    key: "stopRegister",
    label: "暂停新用户注册",
    desc: "活动期间关闭新用户注册入口",
  },
  {
    key: "closeShare",
    label: "关闭分享与外链访问",
    desc: "活动期间禁用分享功能并限制外链访问",
  },
];
const specialForm = reactive({
  noDownload: false,
  grayPage: false,
  stopUpload: false,
  stopComment: false,
  stopRegister: false,
  closeShare: false,
});

const onSpecialPeriodChange = (value) => {
  const item = specialPeriods.find((preset) => preset.value === value);
  if (!item) {
    specialFunctionOptions.forEach((option) => {
      specialForm[option.key] = false;
    });
    return;
  }
  const year = cursor.value.getFullYear();
  const cursorDay = new Date(cursor.value);
  cursorDay.setHours(0, 0, 0, 0);
  let startDate;
  let endDate;
  if (item.month) {
    startDate = new Date(year, item.month - 1, item.startDay);
    if (startDate < cursorDay) startDate.setFullYear(year + 1);
    endDate = new Date(startDate);
    endDate.setDate(startDate.getDate() + (item.endDay - item.startDay));
  } else {
    startDate = new Date(cursorDay);
    endDate = new Date(cursorDay);
  }
  const startKey = dateKey(startDate);
  const endKey = dateKey(endDate);
  const prev = new Date(startDate);
  prev.setDate(prev.getDate() - 1);
  const titleIsPreset = specialPeriods.some(
    (preset) => preset.value === activityForm.action.trim(),
  );
  if (!activityForm.action.trim() || titleIsPreset) {
    activityForm.action = item.value;
  }
  const contentIsPreset = specialPeriods.some(
    (preset) => preset.target === activityForm.target.trim(),
  );
  if (!activityForm.target.trim() || contentIsPreset) {
    activityForm.target = item.target;
  }
  activityForm.time = `${startKey} 00:00:00`;
  activityForm.endTime = `${endKey} 23:59:59`;
  activityForm.noticeStart = `${dateKey(prev)} 00:00:00`;
  activityForm.noticeEnd = `${startKey} 00:00:00`;
  specialFunctionOptions.forEach((option) => {
    specialForm[option.key] = item.functions.includes(option.key);
  });
};
const benefitOptions = [
  { key: "points", label: "赠送积分", desc: "活动期间向参与用户赠送积分" },
  {
    key: "download",
    label: "下载无上限",
    desc: "活动期间取消每日下载次数限制",
  },
  {
    key: "signInLimit",
    label: "签到积分上限",
    desc: "提升活动期间每日签到可获得的积分上限",
  },
  { key: "badge", label: "专属徽章", desc: "为用户展示活动专属徽章" },
];
const benefitForm = reactive({
  points: false,
  download: false,
  signInLimit: false,
  badge: false,
  pointsValue: 100,
  signInLimitValue: 100,
  badgeName: "",
});

const editingId = ref(null);
const editingActivity = computed(
  () =>
    activityList.value.find((item) => item.id === editingId.value) || null,
);
const openActivityDialog = () => {
  editingId.value = null;
  const day = dateKey(cursor.value);
  const prev = new Date(cursor.value);
  prev.setDate(prev.getDate() - 1);
  activityForm.action = "";
  activityForm.target = "";
  activityForm.noticeStart = `${dateKey(prev)} 09:00:00`;
  activityForm.noticeEnd = `${day} 09:00:00`;
  activityForm.time = `${day} 09:00:00`;
  activityForm.endTime = `${day} 18:00:00`;
  activityForm.specialPeriod = "";
  activityForm.festival = "";
  activityForm.remark = "";
  specialForm.noDownload = false;
  specialForm.grayPage = false;
  specialForm.stopUpload = false;
  specialForm.stopComment = false;
  specialForm.stopRegister = false;
  specialForm.closeShare = false;
  benefitForm.points = false;
  benefitForm.download = false;
  benefitForm.signInLimit = false;
  benefitForm.badge = false;
  benefitForm.pointsValue = 100;
  benefitForm.signInLimitValue = 100;
  benefitForm.badgeName = "";
  activityVisible.value = true;
};

const openEditDialog = (item) => {
  editingId.value = item.id;
  const startTime = item.time || "";
  activityForm.action = item.action || "";
  activityForm.target = item.target || "";
  activityForm.time = startTime;
  activityForm.endTime = item.endTime || startTime;
  activityForm.noticeEnd = item.noticeEnd || startTime;
  if (item.noticeStart) {
    activityForm.noticeStart = item.noticeStart;
  } else if (startTime) {
    const startDate = parseTime(startTime);
    const prev = new Date(startDate);
    prev.setDate(prev.getDate() - 1);
    activityForm.noticeStart = `${dateKey(prev)} ${startTime.slice(11)}`;
  } else {
    activityForm.noticeStart = "";
  }
  activityForm.specialPeriod = item.specialPeriod || "";
  activityForm.festival = item.festival || "";
  activityForm.remark = item.remark || "";
  const bc = item.benefitConfig || {};
  benefitForm.points = !!bc.points;
  benefitForm.download = !!bc.download;
  benefitForm.signInLimit = !!bc.signInLimit;
  benefitForm.badge = !!bc.badge;
  benefitForm.pointsValue = bc.pointsValue ?? 100;
  benefitForm.signInLimitValue = bc.signInLimitValue ?? 100;
  benefitForm.badgeName = bc.badgeName ?? "";
  const sc = item.specialConfig || {};
  specialFunctionOptions.forEach((option) => {
    specialForm[option.key] = !!sc[option.key];
  });
  detailVisible.value = false;
  activityVisible.value = true;
};

const submitActivity = () => {
  const action = activityForm.action.trim();
  if (!action) {
    ElMessage.warning("请输入活动标题");
    return;
  }
  const target = activityForm.target.trim();
  if (!target) {
    ElMessage.warning("请输入活动内容");
    return;
  }
  if (!activityForm.time) {
    ElMessage.warning("请选择活动起始时间");
    return;
  }
  if (!activityForm.endTime) {
    ElMessage.warning("请选择活动结束时间");
    return;
  }
  if (parseTime(activityForm.endTime) <= parseTime(activityForm.time)) {
    ElMessage.warning("结束时间需晚于起始时间");
    return;
  }
  if (!activityForm.noticeStart) {
    ElMessage.warning("请选择透知开始时间");
    return;
  }
  if (!activityForm.noticeEnd) {
    ElMessage.warning("请选择透知结束时间");
    return;
  }
  if (
    parseTime(activityForm.noticeEnd) <= parseTime(activityForm.noticeStart)
  ) {
    ElMessage.warning("透知结束时间需晚于开始时间");
    return;
  }
  if (parseTime(activityForm.noticeEnd) > parseTime(activityForm.time)) {
    ElMessage.warning("透知结束时间不能晚于活动起始时间");
    return;
  }
  const overlapDate = findOverlapDate(
    activityForm.time,
    activityForm.endTime,
    editingId.value,
  );
  if (overlapDate) {
    ElMessage.warning(`${overlapDate} 已有 3 个重叠活动，请调整活动时间`);
    return;
  }
  const benefits = [];
  if (!activityForm.specialPeriod) {
    if (benefitForm.points)
      benefits.push(`赠送积分 ${benefitForm.pointsValue || 0}`);
    if (benefitForm.download) benefits.push("下载无上限");
    if (benefitForm.signInLimit)
      benefits.push(`签到积分上限 ${benefitForm.signInLimitValue || 0}`);
    if (benefitForm.badge)
      benefits.push(
        benefitForm.badgeName.trim()
          ? `专属徽章：${benefitForm.badgeName.trim()}`
          : "专属徽章",
      );
  }
  const specialFunctions = activityForm.specialPeriod
    ? specialFunctionOptions
        .filter((option) => specialForm[option.key])
        .map((option) => option.label)
    : [];
  const nextId = Math.max(0, ...activityList.value.map((item) => item.id)) + 1;
  const activity = {
    id: editingId.value ?? nextId,
    action,
    target,
    time: activityForm.time,
    endTime: activityForm.endTime,
    noticeStart: activityForm.noticeStart,
    noticeEnd: activityForm.noticeEnd,
    specialPeriod: activityForm.specialPeriod || "",
    festival: activityForm.festival || "",
    remark: activityForm.remark.trim(),
    specialFunctions,
    benefits,
    benefitConfig: { ...benefitForm },
    specialConfig: { ...specialForm },
  };
  if (editingId.value !== null) {
    const index = activityList.value.findIndex(
      (item) => item.id === editingId.value,
    );
    if (index !== -1) activityList.value[index] = activity;
    else activityList.value.unshift(activity);
    ElMessage.success("日程已更新");
  } else {
    activityList.value.unshift(activity);
    ElMessage.success("日程已添加");
  }
  cursor.value = parseTime(activity.time);
  activityVisible.value = false;
};

const removeActivity = async (item) => {
  if (!item) return;
  try {
    // const data = await deleteActivityApi(item.id);
    activityList.value = activityList.value.filter(
      (activity) => activity.id !== item.id,
    );
    selectedActivity.value = null;
    detailVisible.value = false;
    activityVisible.value = false;
    ElMessage.success("日程已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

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
      activities: activitiesFor(date),
    };
  });
});

const monthWeeks = computed(() => {
  const weeks = [];
  for (let i = 0; i < 6; i += 1) {
    weeks.push(monthCells.value.slice(i * 7, i * 7 + 7));
  }
  return weeks;
});

const buildWeekSegments = (week, maxLanes, rowIndex = null) => {
  const rowStart = normalizeDay(week[0].date);
  const rowEnd = normalizeDay(week[6].date);
  const lanes = [];
  const segments = [];

  sortedActivities.value.forEach((item) => {
    const start = normalizeDay(item.date);
    const end = item.endTime
      ? normalizeDay(parseTime(item.endTime))
      : new Date(start);
    if (end < start) end.setTime(start.getTime());

    const from = start > rowStart ? start : rowStart;
    const to = end < rowEnd ? end : rowEnd;
    if (from > to) return;

    const startCol = week.findIndex((cell) => cell.key === dateKey(from));
    const endCol = week.findIndex((cell) => cell.key === dateKey(to));
    if (startCol === -1 || endCol === -1) return;

    let laneIndex = 0;
    while (true) {
      const lane = lanes[laneIndex];
      if (!lane) {
        lanes[laneIndex] = [{ startCol, endCol }];
        break;
      }
      const conflict = lane.some(
        (segment) =>
          startCol <= segment.endCol && endCol >= segment.startCol,
      );
      if (!conflict) {
        lane.push({ startCol, endCol });
        break;
      }
      laneIndex += 1;
    }

    if (laneIndex >= maxLanes) return;
    segments.push({
      key: rowIndex === null ? item.id : `${item.id}-${rowIndex}`,
      item,
      rowIndex,
      startCol,
      endCol,
      lane: laneIndex,
    });
  });

  return segments;
};

const monthSegments = computed(() =>
  monthWeeks.value.flatMap((week, rowIndex) =>
    buildWeekSegments(week, MONTH_MAX_LANES, rowIndex),
  ),
);

const statusOf = (item) => {
  const now = new Date();
  const start = parseTime(item.time);
  const end = item.endTime ? parseTime(item.endTime) : start;
  if (now < start) return { key: "pending", text: "待开始活动" };
  if (now <= end) return { key: "ongoing", text: "活动进行中" };
  return { key: "ended", text: "活动已结束" };
};

const rangeOf = (item) =>
  item.endTime
    ? `${item.time.slice(5, 16)} 至 ${item.endTime.slice(5, 16)}`
    : item.time.slice(5, 16);

const fullTimeOf = (item) =>
  item.endTime ? `${item.time} 至 ${item.endTime}` : item.time;

const monthBarStyle = (seg) => ({
  gridColumn: `${seg.startCol + 1} / ${seg.endCol + 2}`,
  gridRow: `${seg.rowIndex + 1}`,
  marginTop: `${36 + seg.lane * 24}px`,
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
      activities: activitiesFor(date),
    };
  });
});

const weekSegments = computed(() =>
  buildWeekSegments(weekCells.value, WEEK_MAX_LANES),
);

const weekBarStyle = (seg) => ({
  gridColumn: `${seg.startCol + 1} / ${seg.endCol + 2}`,
  gridRow: "1",
  marginTop: `${104 + seg.lane * 26}px`,
});

const dayActivities = computed(() => activitiesFor(cursor.value));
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

const showActivity = (item) => {
  selectedActivity.value = item;
  detailVisible.value = true;
};

const toneOf = (item) =>
  ["accent", "info", "success", "danger"][Math.abs(Number(item.id) || 0) % 4];
</script>

<template>
  <section class="admin-page calendar-page">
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
          <el-button type="primary" @click="openActivityDialog"
            >添加日程</el-button
          >
          <span class="result-count">{{ activityList.length }} 项活动</span>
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
                v-for="(cell, index) in monthCells"
                :key="cell.key"
                class="day-cell"
                :class="{
                  outside: !cell.inMonth,
                  today: cell.isToday,
                  selected: cell.isSelected,
                }"
                :style="{
                  gridColumn: (index % 7) + 1,
                  gridRow: Math.floor(index / 7) + 1,
                }"
                @click="openDay(cell.date)"
              >
                <div class="day-cell-head">
                  <span class="day-number">{{ cell.day }}</span>
                  <span v-if="cell.isToday" class="today-label">今天</span>
                  <span v-else-if="cell.activities.length" class="day-count"
                    >{{ cell.activities.length }} 项</span
                  >
                </div>
              </div>
              <el-popover
                v-for="seg in monthSegments"
                :key="seg.key"
                trigger="hover"
                placement="top-start"
                :width="380"
                :show-after="120"
              >
                <template #reference>
                  <button
                    type="button"
                    class="month-event-bar"
                    :class="[
                      toneOf(seg.item),
                      { compact: seg.endCol === seg.startCol },
                    ]"
                    :style="monthBarStyle(seg)"
                  >
                    <span class="event-time">{{
                      seg.item.time.slice(11, 16)
                    }}</span>
                    <span class="event-action">{{ seg.item.action }}</span>
                    <span
                      class="event-status"
                      :class="statusOf(seg.item).key"
                      >{{ statusOf(seg.item).text }}</span
                    >
                    <span class="event-range">{{ rangeOf(seg.item) }}</span>
                  </button>
                </template>
                <div class="popover-detail">
                  <div class="popover-head">
                    <strong>{{ seg.item.action }}</strong>
                    <span
                      class="event-status"
                      :class="statusOf(seg.item).key"
                      >{{ statusOf(seg.item).text }}</span
                    >
                  </div>
                  <p class="popover-content">{{ seg.item.target }}</p>
                  <dl class="detail-grid">
                    <div v-if="seg.item.noticeStart">
                      <dt>透知时间</dt>
                      <dd>
                        {{ seg.item.noticeStart }} 至
                        {{ seg.item.noticeEnd }}
                      </dd>
                    </div>
                    <div>
                      <dt>活动时间</dt>
                      <dd>{{ fullTimeOf(seg.item) }}</dd>
                    </div>
                    <div v-if="seg.item.benefits?.length">
                      <dt>活动福利</dt>
                      <dd>{{ seg.item.benefits.join("、") }}</dd>
                    </div>
                    <div v-if="seg.item.specialPeriod">
                      <dt>特殊时段</dt>
                      <dd>{{ seg.item.specialPeriod }}</dd>
                    </div>
                    <div v-if="seg.item.specialFunctions?.length">
                      <dt>特殊功能</dt>
                      <dd>{{ seg.item.specialFunctions.join("、") }}</dd>
                    </div>
                    <div v-if="seg.item.festival">
                      <dt>节日</dt>
                      <dd>{{ seg.item.festival }}</dd>
                    </div>
                    <div v-if="seg.item.remark">
                      <dt>备注</dt>
                      <dd>{{ seg.item.remark }}</dd>
                    </div>
                  </dl>
                  <div class="popover-actions">
                    <el-button size="small" @click="openEditDialog(seg.item)"
                      >编辑</el-button
                    >
                    <el-button
                      size="small"
                      type="danger"
                      @click="removeActivity(seg.item)"
                      >删除</el-button
                    >
                  </div>
                </div>
              </el-popover>
            </div>
          </div>
        </div>

        <div v-else-if="view === 'week'" class="calendar-scroll">
          <div class="week-view">
            <section
              v-for="(cell, index) in weekCells"
              :key="cell.key"
              class="week-column"
              :style="{ gridColumn: index + 1, gridRow: 1 }"
            >
              <button
                type="button"
                class="week-day-head"
                :class="{ today: cell.isToday }"
                @click="openDay(cell.date)"
              >
                <span>{{ weekNames[(cell.date.getDay() + 6) % 7] }}</span>
                <strong>{{ cell.day }}</strong>
                <small>{{ cell.activities.length }} 项活动</small>
              </button>
              <div class="week-events">
                <div v-if="!cell.activities.length" class="week-empty">
                  暂无活动
                </div>
              </div>
            </section>
            <el-popover
              v-for="seg in weekSegments"
              :key="seg.key"
              trigger="hover"
              placement="top-start"
              :width="380"
              :show-after="120"
            >
              <template #reference>
                <button
                  type="button"
                  class="month-event-bar week-event-bar"
                  :class="[
                    toneOf(seg.item),
                    { compact: seg.endCol === seg.startCol },
                  ]"
                  :style="weekBarStyle(seg)"
                >
                  <span class="event-time">{{
                    seg.item.time.slice(11, 16)
                  }}</span>
                  <span class="event-action">{{ seg.item.action }}</span>
                  <span class="event-status" :class="statusOf(seg.item).key">{{
                    statusOf(seg.item).text
                  }}</span>
                  <span class="event-range">{{ rangeOf(seg.item) }}</span>
                </button>
              </template>
              <div class="popover-detail">
                <div class="popover-head">
                  <strong>{{ seg.item.action }}</strong>
                  <span class="event-status" :class="statusOf(seg.item).key">{{
                    statusOf(seg.item).text
                  }}</span>
                </div>
                <p class="popover-content">{{ seg.item.target }}</p>
                <dl class="detail-grid">
                  <div>
                    <dt>活动时间</dt>
                    <dd>{{ fullTimeOf(seg.item) }}</dd>
                  </div>
                  <div v-if="seg.item.noticeStart">
                    <dt>透知时间</dt>
                    <dd>
                      {{ seg.item.noticeStart }} 至 {{ seg.item.noticeEnd }}
                    </dd>
                  </div>
                  <div v-if="seg.item.benefits?.length">
                    <dt>活动福利</dt>
                    <dd>{{ seg.item.benefits.join("、") }}</dd>
                  </div>
                  <div v-if="seg.item.specialPeriod">
                    <dt>特殊时段</dt>
                    <dd>{{ seg.item.specialPeriod }}</dd>
                  </div>
                  <div v-if="seg.item.specialFunctions?.length">
                    <dt>特殊功能</dt>
                    <dd>{{ seg.item.specialFunctions.join("、") }}</dd>
                  </div>
                  <div v-if="seg.item.festival">
                    <dt>节日</dt>
                    <dd>{{ seg.item.festival }}</dd>
                  </div>
                  <div v-if="seg.item.remark">
                    <dt>备注</dt>
                    <dd>{{ seg.item.remark }}</dd>
                  </div>
                </dl>
                <div class="popover-actions">
                  <el-button size="small" @click="openEditDialog(seg.item)"
                    >编辑</el-button
                  >
                  <el-button
                    size="small"
                    type="danger"
                    @click="removeActivity(seg.item)"
                    >删除</el-button
                  >
                </div>
              </div>
            </el-popover>
          </div>
        </div>

        <div v-else class="day-view">
          <div class="day-summary">
            <span class="summary-eyebrow">当日活动安排</span>
            <span class="summary-count">{{ dayActivities.length }} 项</span>
          </div>
          <div v-if="dayActivities.length" class="day-timeline">
            <button
              v-for="item in dayActivities"
              :key="item.id"
              type="button"
              class="day-activity"
              :class="toneOf(item)"
              @click="showActivity(item)"
            >
              <span class="day-activity-time">
                <strong>{{ item.time.slice(11, 16) }}</strong>
                <small>{{ item.time.slice(17) }} 秒</small>
              </span>
              <span class="timeline-mark"><span></span></span>
              <span class="day-activity-body">
                <span class="day-activity-title">
                  <strong>{{ item.action }}</strong>
                </span>
                <span class="day-activity-target">{{ item.target }}</span>
              </span>
              <Icon name="expand" :size="15" class="detail-arrow" />
            </button>
          </div>
          <div v-else class="day-empty">
            <Icon name="calendar" :size="34" />
            <strong>当日暂无活动</strong>
            <span>可以切换日期查看其他活动安排</span>
          </div>
        </div>
      </div>
    </section>

    <el-dialog v-model="detailVisible" title="日程详情" width="520px">
      <div v-if="selectedActivity" class="activity-detail">
        <div class="detail-main">
          <h3>{{ selectedActivity.action }}</h3>
          <p>{{ selectedActivity.target }}</p>
        </div>
        <dl class="detail-grid">
          <div>
            <dt>活动状态</dt>
            <dd>{{ statusOf(selectedActivity).text }}</dd>
          </div>
          <div>
            <dt>活动时间</dt>
            <dd>
              {{
                selectedActivity.endTime
                  ? `${selectedActivity.time} 至 ${selectedActivity.endTime}`
                  : selectedActivity.time
              }}
            </dd>
          </div>
          <div v-if="selectedActivity.noticeStart">
            <dt>透知时间</dt>
            <dd>
              {{ selectedActivity.noticeStart }} 至
              {{ selectedActivity.noticeEnd }}
            </dd>
          </div>
          <div v-if="selectedActivity.benefits?.length">
            <dt>活动福利</dt>
            <dd>{{ selectedActivity.benefits.join("、") }}</dd>
          </div>
          <div v-if="selectedActivity.specialPeriod">
            <dt>特殊时段</dt>
            <dd>{{ selectedActivity.specialPeriod }}</dd>
          </div>
          <div v-if="selectedActivity.specialFunctions?.length">
            <dt>特殊功能</dt>
            <dd>{{ selectedActivity.specialFunctions.join("、") }}</dd>
          </div>
          <div v-if="selectedActivity.festival">
            <dt>节日</dt>
            <dd>{{ selectedActivity.festival }}</dd>
          </div>
          <div v-if="selectedActivity.remark">
            <dt>备注</dt>
            <dd>{{ selectedActivity.remark }}</dd>
          </div>
        </dl>
      </div>
      <template #footer>
        <el-button
          v-if="selectedActivity"
          type="danger"
          @click="removeActivity(selectedActivity)"
          >删除日程</el-button
        >
        <el-button @click="openEditDialog(selectedActivity)">编辑</el-button>
        <el-button type="primary" @click="detailVisible = false"
          >关闭</el-button
        >
      </template>
    </el-dialog>

    <el-dialog
      v-model="activityVisible"
      :title="editingId !== null ? '编辑日程' : '添加日程'"
      width="760px"
    >
      <div class="activity-dialog-body">
        <el-form
          class="activity-form-side"
          :model="activityForm"
          label-width="100px"
        >
          <el-form-item label="活动标题">
            <el-input v-model="activityForm.action" maxlength="30" />
          </el-form-item>
          <el-form-item label="活动内容">
            <el-input v-model="activityForm.target" maxlength="200" />
          </el-form-item>
          <el-form-item label="透知开始">
            <el-date-picker
              v-model="activityForm.noticeStart"
              type="datetime"
              value-format="YYYY-MM-DD HH:mm:ss"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="透知结束">
            <el-date-picker
              v-model="activityForm.noticeEnd"
              type="datetime"
              value-format="YYYY-MM-DD HH:mm:ss"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="起始时间">
            <el-date-picker
              v-model="activityForm.time"
              type="datetime"
              value-format="YYYY-MM-DD HH:mm:ss"
              placement="right-start"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="结束时间">
            <el-date-picker
              v-model="activityForm.endTime"
              type="datetime"
              value-format="YYYY-MM-DD HH:mm:ss"
              placement="right-start"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="特殊时段">
            <el-select
              v-model="activityForm.specialPeriod"
              clearable
              style="width: 100%"
              @change="onSpecialPeriodChange"
            >
              <el-option
                v-for="item in specialPeriods"
                :key="item.value"
                :label="item.value"
                :value="item.value"
              />
            </el-select>
          </el-form-item>
          <el-form-item label="节日">
            <el-select
              v-model="activityForm.festival"
              clearable
              popper-class="festival-select-popper"
              style="width: 100%"
              @change="onFestivalChange"
            >
              <el-option
                v-for="item in festivalOptions"
                :key="item"
                :label="item"
                :value="item"
              />
            </el-select>
          </el-form-item>
          <el-form-item label="备注">
            <el-input v-model="activityForm.remark" maxlength="100" />
          </el-form-item>
        </el-form>
        <div class="benefit-side">
          <div
            class="benefit-panel"
            :class="{ 'panel-hidden': activityForm.specialPeriod }"
          >
            <div class="benefit-title">活动福利</div>
            <div
              v-for="item in benefitOptions"
              :key="item.key"
              class="benefit-item"
              :class="{ active: benefitForm[item.key] }"
            >
              <label class="benefit-head">
                <input v-model="benefitForm[item.key]" type="checkbox" />
                <span>{{ item.label }}</span>
              </label>
              <p class="benefit-desc">{{ item.desc }}</p>
              <div
                class="benefit-config"
                :class="{ inactive: !benefitForm[item.key] }"
              >
                <el-input-number
                  v-if="item.key === 'points'"
                  v-model="benefitForm.pointsValue"
                  :min="1"
                  :max="100000"
                  controls-position="right"
                  style="width: 100%"
                />
                <span v-else-if="item.key === 'download'" class="benefit-tip"
                  >活动期间每日下载次数不受限制</span
                >
                <el-input-number
                  v-else-if="item.key === 'signInLimit'"
                  v-model="benefitForm.signInLimitValue"
                  :min="1"
                  :max="10000"
                  controls-position="right"
                  style="width: 100%"
                />
                <el-input
                  v-else
                  v-model="benefitForm.badgeName"
                  maxlength="10"
                />
              </div>
            </div>
          </div>
          <div
            class="benefit-panel"
            :class="{ 'panel-hidden': !activityForm.specialPeriod }"
          >
            <div class="benefit-title">特殊功能</div>
            <div
              v-for="item in specialFunctionOptions"
              :key="item.key"
              class="benefit-item"
              :class="{ active: specialForm[item.key] }"
            >
              <label class="benefit-head">
                <input v-model="specialForm[item.key]" type="checkbox" />
                <span>{{ item.label }}</span>
              </label>
              <p class="benefit-desc">{{ item.desc }}</p>
            </div>
          </div>
        </div>
      </div>
      <template #footer>
        <el-button
          v-if="editingActivity"
          type="danger"
          @click="removeActivity(editingActivity)"
          >删除日程</el-button
        >
        <el-button @click="activityVisible = false">取消</el-button>
        <el-button type="primary" @click="submitActivity">确定</el-button>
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

.calendar-page > .calendar-card {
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

.day-cell.outside .day-number {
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

.month-event-bar,
.day-activity {
  --event-color: var(--admin-accent);
}

.month-event-bar.info,
.day-activity.info {
  --event-color: var(--admin-info);
}

.month-event-bar.success,
.day-activity.success {
  --event-color: var(--admin-success);
}

.month-event-bar.danger,
.day-activity.danger {
  --event-color: var(--admin-danger);
}

.month-event-bar {
  z-index: 2;
  align-self: start;
  height: 22px;
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 0 10px;
  border: 1px solid color-mix(in srgb, var(--event-color) 34%, transparent);
  overflow: hidden;
  color: var(--admin-text);
  background: color-mix(
    in srgb,
    var(--event-color) 24%,
    var(--admin-panel-soft)
  );
  font-size: 11px;
  line-height: 20px;
  text-align: left;
  cursor: pointer;
  transition: background-color 0.2s ease;
}

.month-event-bar:hover {
  background: color-mix(
    in srgb,
    var(--event-color) 34%,
    var(--admin-panel-soft)
  );
}

.month-event-bar .event-time {
  color: var(--event-color);
  font-weight: 600;
}

.month-event-bar.compact .event-time,
.month-event-bar.compact .event-range {
  display: none;
}

.month-event-bar.compact .event-action {
  flex: 1;
}

.event-status {
  flex-shrink: 0;
  font-size: 10px;
}

.event-status.pending,
.event-status.ended {
  color: var(--admin-text-muted);
}

.event-status.ongoing {
  color: var(--admin-success);
  font-weight: 600;
}

.event-range {
  flex-shrink: 0;
  margin-left: auto;
  color: var(--admin-text-muted);
  font-size: 10px;
}

.popover-detail {
  padding: 2px 2px 0;
}

.popover-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.popover-head strong {
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
}

.popover-content {
  margin: 6px 0 10px;
  color: var(--admin-text-secondary);
  font-size: 12px;
  line-height: 1.6;
}

.popover-detail .detail-grid {
  margin-top: 0;
  padding-top: 8px;
  border-top: 1px solid var(--admin-border);
}

.popover-detail .detail-grid > div {
  padding: 7px 0;
  grid-template-columns: 80px 1fr;
  font-size: 12px;
}

.popover-actions {
  display: flex;
  justify-content: flex-end;
  margin-top: 8px;
  padding-top: 10px;
  border-top: 1px solid var(--admin-border);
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

.week-view {
  min-width: 900px;
  height: 100%;
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  grid-template-rows: minmax(0, 1fr);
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

.day-activity {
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

.day-activity-time,
.day-activity-body {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.day-activity-time {
  align-items: flex-end;
}

.day-activity-time strong,
.day-activity-title strong {
  color: var(--admin-text);
}

.day-activity-time strong {
  font-size: 15px;
  font-variant-numeric: tabular-nums;
}

.day-activity-time small {
  margin-top: 3px;
  color: var(--admin-text-muted);
  font-size: 10px;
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

.day-activity-title {
  display: flex;
  align-items: center;
  gap: 8px;
}

.day-activity-title strong {
  font-size: 14px;
}

.day-activity-target {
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

.activity-dialog-body {
  display: grid;
  grid-template-columns: minmax(0, 1.1fr) minmax(0, 0.9fr);
  gap: 20px;
}

.activity-form-side :deep(.el-form-item) {
  margin-bottom: 14px;
}

.benefit-side {
  min-width: 0;
  display: grid;
  padding-left: 18px;
  border-left: 1px solid var(--admin-border);
}

:global(.festival-select-popper .el-scrollbar__bar) {
  display: none;
}

:global(.festival-select-popper .el-scrollbar__wrap) {
  scrollbar-width: none;
}

:global(.festival-select-popper .el-scrollbar__wrap::-webkit-scrollbar) {
  display: none;
}

.benefit-panel {
  grid-area: 1 / 1;
  min-width: 0;
}

.benefit-panel.panel-hidden {
  visibility: hidden;
  pointer-events: none;
}

.benefit-title {
  margin-bottom: 12px;
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
  line-height: 22px;
}

.benefit-item {
  margin-bottom: 8px;
  padding: 8px 10px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.benefit-item.active {
  border-color: var(--admin-accent);
}

.benefit-head {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--admin-text-secondary);
  font-size: 13px;
  cursor: pointer;
}

.benefit-head input {
  width: 14px;
  height: 14px;
  margin: 0;
  accent-color: var(--admin-accent);
  cursor: pointer;
}

.benefit-desc {
  margin: 4px 0 0;
  color: var(--admin-text-muted);
  font-size: 11px;
  line-height: 1.5;
}

.benefit-config {
  height: 32px;
  display: flex;
  align-items: center;
  margin-top: 6px;
}

.benefit-config.inactive {
  visibility: hidden;
  pointer-events: none;
}

.benefit-tip {
  display: block;
  color: var(--admin-text-muted);
  font-size: 12px;
  line-height: 1.6;
}

@media (max-width: 760px) {
  .activity-dialog-body {
    grid-template-columns: 1fr;
    gap: 16px;
  }

  .benefit-side {
    padding-left: 0;
    padding-top: 16px;
    border-left: 0;
    border-top: 1px solid var(--admin-border);
  }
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

  .day-activity {
    grid-template-columns: 50px 16px minmax(0, 1fr);
    gap: 8px;
  }

  .detail-arrow {
    display: none;
  }
}
</style>
