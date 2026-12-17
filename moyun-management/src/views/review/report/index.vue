<script setup>
import { computed, ref } from "vue";
import { useRoute } from "vue-router";
import { ElMessage } from "element-plus";

const route = useRoute();
const statusFilter = ref(route.query.status || "");
const currentPage = ref(1);
const pageSize = ref(10);
const statusOptions = ["待处理", "处理中", "已处理"];
const statusTag = (status) => {
  if (status === "待处理") return "danger";
  if (status === "处理中") return "warning";
  return "success";
};

const rows = ref([
  {
    id: 301,
    reporter: "星野",
    type: "评论举报",
    target: "评论 #1082",
    reason: "包含不当言论",
    time: "2026-12-16 10:20",
    status: "待处理",
  },
]);

const filtered = computed(() =>
  statusFilter.value
    ? rows.value.filter((item) => item.status === statusFilter.value)
    : rows.value,
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return filtered.value.slice(start, start + pageSize.value);
});

const detailVisible = ref(false);
const detailRow = ref(null);

const openDetail = (row) => {
  detailRow.value = row;
  detailVisible.value = true;
};

const markProcessing = async (row) => {
  try {
    // const data = await markReportProcessingApi(row.id);
    ElMessage.success("已标记为处理中");
  } catch {
    ElMessage.error("操作失败");
  }
};

const handleReport = async (row) => {
  try {
    // const data = await handleReportApi(row.id);
    ElMessage.success("举报已处理");
  } catch {
    ElMessage.error("处理失败");
  }
};

const removeReport = async (row) => {
  try {
    // const data = await deleteReportApi(row.id);
    detailVisible.value = false;
    ElMessage.success("举报记录已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-list-card">
      <div class="table-toolbar">
        <el-button
          :type="statusFilter === '' ? 'primary' : ''"
          @click="statusFilter = ''"
        >
          全部
        </el-button>
        <el-button
          v-for="status in statusOptions"
          :key="status"
          :type="statusFilter === status ? 'primary' : ''"
          @click="statusFilter = status"
        >
          {{ status }}
        </el-button>
        <div class="spacer"></div>
        <span class="list-count">共 {{ filtered.length }} 条</span>
      </div>

      <el-table :data="pagedList" stripe style="width: 100%">
        <el-table-column prop="id" label="编号" width="90" />
        <el-table-column prop="reporter" label="举报人" width="110" />
        <el-table-column label="类型" width="110">
          <template #default="{ row }">
            <span class="type-tag">{{ row.type }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="target" label="举报对象" min-width="150" />
        <el-table-column prop="reason" label="举报理由" min-width="160" />
        <el-table-column prop="time" label="举报时间" width="170" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <span class="status-tag" :class="statusTag(row.status)">
              <i></i>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="210">
          <template #default="{ row }">
            <a
              v-if="row.status === '待处理'"
              class="action-link"
              @click="markProcessing(row)"
            >
              处理中
            </a>
            <a
              v-if="row.status !== '已处理'"
              class="action-link"
              @click="handleReport(row)"
            >
              处理
            </a>
            <a class="action-link" @click="openDetail(row)">详情</a>
            <a class="action-link danger" @click="removeReport(row)">删除</a>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        layout="sizes, prev, pager, next, jumper, total"
        :total="filtered.length"
        :page-sizes="[10, 20, 50, 100]"
      />
    </div>

    <el-dialog
      v-model="detailVisible"
      title="举报详情"
      width="520px"
      align-center
    >
      <el-form v-if="detailRow" label-width="84px">
        <el-form-item label="编号">{{ detailRow.id }}</el-form-item>
        <el-form-item label="举报人">{{ detailRow.reporter }}</el-form-item>
        <el-form-item label="类型">{{ detailRow.type }}</el-form-item>
        <el-form-item label="举报对象">{{ detailRow.target }}</el-form-item>
        <el-form-item label="举报理由">{{ detailRow.reason }}</el-form-item>
        <el-form-item label="举报时间">{{ detailRow.time }}</el-form-item>
        <el-form-item label="状态">{{ detailRow.status }}</el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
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

.type-tag {
  padding: 2px 8px;
  color: var(--admin-warning);
  background: rgba(224, 179, 90, 0.12);
  font-size: 11px;
}

.status-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  font-size: 11px;
}

.status-tag i {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: currentColor;
}

.status-tag.danger {
  color: var(--admin-danger);
}

.status-tag.warning {
  color: var(--admin-warning);
}

.status-tag.success {
  color: var(--admin-success);
}

.action-link {
  margin-right: 12px;
  color: var(--admin-accent);
  font-size: 12px;
  cursor: pointer;
}

.action-link.danger {
  color: var(--admin-danger);
}
</style>
