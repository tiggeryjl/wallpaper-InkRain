<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const logKeyword = ref("");
const logPage = ref(1);
const logPageSize = ref(10);

const logs = ref([
  {
    id: 1,
    time: "2026-12-19T09:20:00",
    action: "新增封禁",
    target: "IP 192.168.1.24",
    detail: "因频繁异常请求封禁 1 天",
    operator: "管理员",
  },
]);

const filteredLogs = computed(() => {
  const query = logKeyword.value.trim().toLowerCase();
  if (!query) return logs.value;
  return logs.value.filter(
    (item) =>
      item.action.toLowerCase().includes(query) ||
      item.target.toLowerCase().includes(query) ||
      item.detail.toLowerCase().includes(query),
  );
});

const pagedLogs = computed(() => {
  const start = (logPage.value - 1) * logPageSize.value;
  return filteredLogs.value.slice(start, start + logPageSize.value);
});

const formatTime = (value) => value.replace("T", " ").slice(0, 16);

const clearLogs = async () => {
  try {
    // const data = await clearSecurityLogsApi();
    ElMessage.success("安全日志已清空");
  } catch {
    ElMessage.error("清空失败");
  }
};
</script>

<template>
  <section class="security-page">
    <div class="card-title">
      安全操作日志<span class="extra">记录防护配置、封禁和解封操作</span>
    </div>
    <div class="table-toolbar">
      <el-input
        v-model="logKeyword"
        placeholder="搜索操作类型、对象或详情"
        clearable
        class="log-search"
      />
      <div class="spacer"></div>
      <span class="toolbar-count">共 {{ filteredLogs.length }} 条日志</span>
      <el-button :disabled="!logs.length" @click="clearLogs"
        >清空日志</el-button
      >
    </div>
    <el-table
      :data="pagedLogs"
      stripe
      style="width: 100%"
      empty-text="暂无安全操作日志"
    >
      <el-table-column label="操作时间" width="180">
        <template #default="{ row }">{{ formatTime(row.time) }}</template>
      </el-table-column>
      <el-table-column prop="action" label="操作类型" width="140" />
      <el-table-column
        prop="target"
        label="操作对象"
        min-width="180"
        show-overflow-tooltip
      />
      <el-table-column
        prop="detail"
        label="操作详情"
        min-width="260"
        show-overflow-tooltip
      />
      <el-table-column prop="operator" label="操作人" width="110" />
    </el-table>
    <el-pagination
      v-model:current-page="logPage"
      v-model:page-size="logPageSize"
      layout="sizes, prev, pager, next, jumper, total"
      :total="filteredLogs.length"
      :page-sizes="[10, 20, 50, 100]"
    />
  </section>
</template>

<style scoped>
.security-page {
  min-height: 100%;
  padding: 18px;
  box-sizing: border-box;
  background: var(--admin-panel-soft);
}

.card-title {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 14px;
  color: var(--admin-text);
  font-size: 15px;
  font-weight: 600;
}

.card-title .extra {
  color: var(--admin-text-muted);
  font-size: 12px;
  font-weight: 400;
}

.table-toolbar {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  margin-bottom: 14px;
}

.spacer {
  flex: 1;
}

.toolbar-count {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.log-search {
  width: 300px;
}

.security-page :deep(.el-table) {
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.security-page :deep(.el-pagination) {
  justify-content: flex-end;
  margin-top: 12px;
}
</style>
