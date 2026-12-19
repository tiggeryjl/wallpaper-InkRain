<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const keyword = ref("");
const moduleFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);

const rows = ref([
  { id: 1, time: "2026-12-19 09:20:15", user: "管理员", module: "壁纸管理", action: "审核通过", target: "壁纸：雾隐山谷", ip: "192.168.1.12", location: "北京" },
  { id: 2, time: "2026-12-19 09:42:08", user: "审核员", module: "评论审核", action: "隐藏评论", target: "评论 #1082", ip: "192.168.1.18", location: "上海" },
  { id: 3, time: "2026-12-19 10:05:32", user: "管理员", module: "用户管理", action: "禁用用户", target: "用户：云端旅人", ip: "192.168.1.12", location: "北京" },
  { id: 4, time: "2026-12-19 11:16:18", user: "管理员", module: "系统设置", action: "更新公告", target: "站点维护通知", ip: "192.168.1.12", location: "北京" },
  { id: 5, time: "2026-12-19 14:28:44", user: "审核员", module: "反馈处理", action: "处理举报", target: "举报 #301", ip: "192.168.1.18", location: "上海" },
  { id: 6, time: "2026-12-18 09:12:03", user: "管理员", module: "壁纸管理", action: "下架壁纸", target: "壁纸 #364", ip: "192.168.1.12", location: "北京" },
  { id: 7, time: "2026-12-18 13:35:27", user: "审核员", module: "社区管理", action: "删除内容", target: "社区内容 #28", ip: "192.168.1.18", location: "上海" },
  { id: 8, time: "2026-12-18 15:48:51", user: "管理员", module: "系统设置", action: "保存配置", target: "基础设置", ip: "192.168.1.12", location: "北京" },
  { id: 9, time: "2026-12-17 10:22:14", user: "管理员", module: "壁纸分类", action: "新增分类", target: "分类：节日", ip: "192.168.1.12", location: "北京" },
  { id: 10, time: "2026-12-17 16:08:36", user: "审核员", module: "评论审核", action: "审核通过", target: "评论 #976", ip: "192.168.1.18", location: "上海" },
  { id: 11, time: "2026-12-16 11:14:09", user: "管理员", module: "用户管理", action: "恢复用户", target: "用户：山那", ip: "192.168.1.12", location: "北京" },
  { id: 12, time: "2026-12-16 18:30:45", user: "系统", module: "系统设置", action: "清理缓存", target: "系统缓存", ip: "127.0.0.1", location: "本机" },
]);

const list = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.user.toLowerCase().includes(query) &&
      !item.action.toLowerCase().includes(query) &&
      !item.target.toLowerCase().includes(query)
    ) {
      return false;
    }
    return !moduleFilter.value || item.module === moduleFilter.value;
  }),
);

const modules = computed(() => [...new Set(rows.value.map((item) => item.module))]);
const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const exportLogs = async () => {
  try {
    // const blob = await exportOperationLogsApi({ keyword: keyword.value, module: moduleFilter.value });
    ElMessage.success("操作日志已导出");
  } catch {
    ElMessage.error("导出失败");
  }
};

const clearOldLogs = async () => {
  try {
    // const data = await clearOldOperationLogsApi();
    ElMessage.success("30 天前的日志已清理");
  } catch {
    ElMessage.error("清理失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索操作人 / 动作 / 对象"
          style="width: 260px"
          clearable
        />
        <el-select
          v-model="moduleFilter"
          placeholder="全部模块"
          clearable
          style="width: 150px"
        >
          <el-option
            v-for="module in modules"
            :key="module"
            :label="module"
            :value="module"
          />
        </el-select>
        <div class="spacer"></div>
        <span class="list-count">共 {{ list.length }} 条</span>
        <el-button @click="exportLogs">导出日志</el-button>
        <el-button @click="clearOldLogs">清理 30 天前</el-button>
      </div>

      <el-table :data="pagedList" stripe style="width: 100%">
        <el-table-column prop="time" label="时间" width="170" />
        <el-table-column prop="user" label="操作人" width="120" />
        <el-table-column label="模块" width="110">
          <template #default="{ row }">
            <span class="module-tag">{{ row.module }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="action" label="动作" width="100" />
        <el-table-column prop="target" label="操作对象" min-width="200" />
        <el-table-column label="IP / 归属地" width="210">
          <template #default="{ row }">
            <div class="ip-cell">
              <div class="ip-addr">{{ row.ip }}</div>
              <div class="ip-loc">{{ row.location }}</div>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        layout="sizes, prev, pager, next, jumper, total"
        :total="list.length"
        :page-sizes="[10, 20, 50, 100]"
      />
    </div>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: hidden;
  background: var(--admin-panel-soft);
}

.hd-list-card {
  height: 100%;
  display: flex;
  flex-direction: column;
  min-height: 0;
  padding: 18px;
  overflow: hidden;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.table-toolbar {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  flex-shrink: 0;
  margin-bottom: 14px;
}

.spacer {
  flex: 1;
}

.list-count {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.hd-list-card :deep(.el-table) {
  flex: 1;
  min-height: 0;
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}

.module-tag {
  color: var(--admin-info);
  font-size: 12px;
}

.ip-cell {
  line-height: 1.5;
}

.ip-addr {
  color: var(--admin-text);
  font-size: 13px;
  font-variant-numeric: tabular-nums;
}

.ip-loc {
  margin-top: 2px;
  color: var(--admin-text-muted);
  font-size: 11px;
}
</style>
