<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";
import Icon from "@/components/icon/Icon.vue";

const activityList = [
  { id: 1, type: "upload", user: "林间风", action: "上传了壁纸", target: "《雾隐山谷》", time: "2 分钟前" },
  { id: 2, type: "report", user: "星野", action: "提交了一条举报", target: "评论 #1082", time: "8 分钟前" },
  { id: 3, type: "user", user: "山那", action: "完成了账号注册", target: "新用户", time: "12 分钟前" },
  { id: 4, type: "system", user: "系统", action: "完成内容自动巡检", target: "共检查 128 条", time: "20 分钟前" },
  { id: 5, type: "upload", user: "光影诗人", action: "上传了壁纸", target: "《海岸日落》", time: "28 分钟前" },
  { id: 6, type: "danger", user: "安全中心", action: "拦截了一次异常访问", target: "IP 192.168.1.24", time: "45 分钟前" },
  { id: 7, type: "user", user: "阿屿", action: "更新了个人资料", target: "", time: "1 小时前" },
  { id: 8, type: "system", user: "系统", action: "已清理过期缓存", target: "共释放 128 MB", time: "2 小时前" },
  { id: 9, type: "report", user: "像素猎人", action: "提交了一条举报", target: "壁纸 #364", time: "2 小时前" },
  { id: 10, type: "upload", user: "晚风", action: "上传了壁纸", target: "《城市霓虹》", time: "3 小时前" },
  { id: 11, type: "system", user: "系统", action: "自动备份已完成", target: "数据库备份", time: "4 小时前" },
  { id: 12, type: "report", user: "云端旅人", action: "补充了举报说明", target: "举报 #921", time: "5 小时前" },
];

const filter = ref("all");

const filters = [
  { key: "all", label: "全部" },
  { key: "upload", label: "上传" },
  { key: "report", label: "反馈" },
  { key: "user", label: "用户" },
  { key: "system", label: "系统" },
];

const filtered = computed(() =>
  filter.value === "all"
    ? activityList
    : activityList.filter((item) => item.type === filter.value),
);

const applyFilter = async (type) => {
  try {
    // const data = await getActivityListApi({ type });
    filter.value = type;
    ElMessage.success("实时动态加载成功");
  } catch {
    ElMessage.error("实时动态加载失败");
  }
};

const iconOf = (type) => {
  if (type === "upload") return "upload";
  if (type === "report" || type === "danger") return "flag";
  if (type === "user") return "users";
  return "log";
};

const iconClass = (type) => {
  if (type === "danger") return "ic-danger";
  if (type === "report") return "ic-report";
  return "ic-info";
};
</script>

<template>
  <section class="page">
    <div class="hd-card">
      <div class="act-toolbar">
        <div class="act-filters">
          <el-button
            v-for="item in filters"
            :key="item.key"
            :type="filter === item.key ? 'primary' : ''"
            @click="applyFilter(item.key)"
          >
            {{ item.label }}
          </el-button>
        </div>
        <span class="act-count">共 {{ filtered.length }} 条</span>
      </div>

      <div class="act-timeline">
        <div v-if="filtered.length" class="act-line"></div>
        <div v-for="item in filtered" :key="item.id" class="act-item">
          <div class="act-dot">
            <Icon
              :name="iconOf(item.type)"
              :size="15"
              :class="iconClass(item.type)"
            />
          </div>
          <div class="act-body">
            <div class="act-text">
              <span class="act-user">{{ item.user }}</span>
              {{ item.action }}
              <span v-if="item.target" class="act-target">
                {{ item.target }}
              </span>
            </div>
            <div class="act-time">{{ item.time }}</div>
          </div>
        </div>
        <div v-if="!filtered.length" class="hd-empty">暂无相关动态</div>
      </div>
    </div>
  </section>
</template>

<style scoped>
.page {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  overflow-x: hidden;
  background: var(--admin-bg);
  scrollbar-width: none;
}

.page::-webkit-scrollbar {
  display: none;
}

.hd-card {
  min-height: 100%;
  padding: 18px;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel-soft);
}

.act-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  flex-wrap: wrap;
  row-gap: 8px;
  margin-bottom: 16px;
}

.act-filters {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.act-count {
  color: var(--admin-text-muted);
  font-size: 12px;
  white-space: nowrap;
}

.act-timeline {
  position: relative;
  padding-left: 42px;
}

.act-line {
  position: absolute;
  top: 6px;
  bottom: 6px;
  left: 14px;
  z-index: 0;
  width: 2px;
  background: var(--admin-border);
}

.act-item {
  position: relative;
  z-index: 1;
  padding: 13px 0;
}

.act-dot {
  position: absolute;
  top: 11px;
  left: -42px;
  z-index: 2;
  width: 30px;
  height: 30px;
  display: flex;
  align-items: center;
  justify-content: center;
  border: 2px solid var(--admin-border-strong);
  border-radius: 50%;
  background: var(--admin-panel-soft);
}

.act-dot .ic-danger {
  color: var(--admin-danger);
}

.act-dot .ic-report {
  color: var(--admin-accent);
}

.act-dot .ic-info {
  color: var(--admin-info);
}

.act-body {
  min-width: 0;
}

.act-text {
  color: var(--admin-text-secondary);
  font-size: 13px;
  line-height: 1.6;
  word-break: break-word;
}

.act-user {
  color: var(--admin-text);
  font-weight: 600;
}

.act-target {
  color: var(--admin-accent);
}

.act-time {
  margin-top: 4px;
  color: var(--admin-text-muted);
  font-size: 11px;
}

.hd-empty {
  padding: 40px 0;
  color: var(--admin-text-muted);
  font-size: 13px;
  text-align: center;
}

@media (max-width: 520px) {
  .hd-card {
    padding: 14px;
  }

  .act-timeline {
    padding-left: 34px;
  }

  .act-line {
    left: 11px;
  }

  .act-dot {
    left: -34px;
    width: 24px;
    height: 24px;
  }
}
</style>
