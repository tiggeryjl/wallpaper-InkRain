<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const keyword = ref("");
const typeFilter = ref("");
const statusFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const typeTone = {
  公告: "info",
  活动: "warning",
  维护: "danger",
  更新: "success",
};

const rows = ref([
  {
    id: 1,
    title: "社区内容规范更新",
    content: "请文明发布内容，禁止广告与不当言论。",
    type: "公告",
    status: "已发布",
    views: 1286,
    publishTime: "2026-12-19 09:30",
    pinned: true,
  },
]);

const filtered = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (query && !item.title.toLowerCase().includes(query)) return false;
    if (typeFilter.value && item.type !== typeFilter.value) return false;
    if (statusFilter.value && item.status !== statusFilter.value) return false;
    return true;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return filtered.value.slice(start, start + pageSize.value);
});

const dialog = ref(false);
const editing = ref(false);
const form = ref({
  title: "",
  type: "公告",
  content: "",
  status: "已发布",
  pinned: false,
});

const resetForm = () => {
  form.value = {
    title: "",
    type: "公告",
    content: "",
    status: "已发布",
    pinned: false,
  };
};

const openAdd = () => {
  editing.value = false;
  resetForm();
  dialog.value = true;
};

const openEdit = (row) => {
  editing.value = true;
  form.value = { ...row };
  dialog.value = true;
};

const save = async () => {
  try {
    // const data = await saveNoticeApi(form.value);
    dialog.value = false;
    ElMessage.success(editing.value ? "公告已更新" : "公告已发布");
  } catch {
    ElMessage.error("保存失败");
  }
};

const togglePublish = async (row) => {
  try {
    // const data = await toggleNoticePublishApi(row.id);
    ElMessage.success(row.status === "已发布" ? "公告已下架" : "公告已发布");
  } catch {
    ElMessage.error("操作失败");
  }
};

const togglePinned = async (row) => {
  try {
    // const data = await toggleNoticePinnedApi(row.id);
    ElMessage.success(row.pinned ? "已取消置顶" : "已置顶");
  } catch {
    ElMessage.error("操作失败");
  }
};

const remove = async (row) => {
  try {
    // const data = await deleteNoticeApi(row.id);
    ElMessage.success("公告已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索公告标题"
          clearable
          style="width: 240px"
        />
        <el-select
          v-model="typeFilter"
          placeholder="全部类型"
          clearable
          style="width: 140px"
        >
          <el-option
            v-for="t in ['公告', '活动', '维护', '更新']"
            :key="t"
            :label="t"
            :value="t"
          />
        </el-select>
        <el-select
          v-model="statusFilter"
          placeholder="全部状态"
          clearable
          style="width: 140px"
        >
          <el-option label="已发布" value="已发布" />
          <el-option label="草稿" value="草稿" />
        </el-select>
        <div class="spacer"></div>
        <el-button type="primary" @click="openAdd">＋ 发布公告</el-button>
        <span class="toolbar-count">共 {{ filtered.length }} 条</span>
      </div>

      <el-table :data="pagedList" stripe style="width: 100%">
        <el-table-column label="公告标题" min-width="240">
          <template #default="{ row }">
            <div class="nt-title">
              <span v-if="row.pinned" class="pinned-badge">置顶</span>
              <span class="nt-text" :class="{ muted: row.status === '草稿' }">{{
                row.title
              }}</span>
            </div>
            <div class="nt-content">{{ row.content }}</div>
          </template>
        </el-table-column>
        <el-table-column label="类型" width="100">
          <template #default="{ row }">
            <span class="hd-tag" :class="typeTone[row.type] || 'muted'">{{
              row.type
            }}</span>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="110">
          <template #default="{ row }">
            <span
              class="hd-tag"
              :class="row.status === '已发布' ? 'success' : 'muted'"
            >
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="views" label="浏览量" width="100" />
        <el-table-column prop="publishTime" label="发布时间" width="170" />
        <el-table-column label="操作" width="230">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <a class="hd-link" @click="togglePublish(row)">
              {{ row.status === "已发布" ? "下架" : "发布" }}
            </a>
            <a class="hd-link" @click="togglePinned(row)">
              {{ row.pinned ? "取消置顶" : "置顶" }}
            </a>
            <a class="hd-link danger" @click="remove(row)">删除</a>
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
      v-model="dialog"
      :title="editing ? '编辑公告' : '发布公告'"
      width="520px"
      align-center
    >
      <el-form :model="form" label-width="80px">
        <el-form-item label="标题">
          <el-input
            v-model="form.title"
            maxlength="50"
            show-word-limit
            placeholder="请输入公告标题"
          />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="form.type" style="width: 100%">
            <el-option
              v-for="t in ['公告', '活动', '维护', '更新']"
              :key="t"
              :label="t"
              :value="t"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="内容">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="4"
            resize="none"
            maxlength="300"
            show-word-limit
            placeholder="请输入公告内容"
          />
        </el-form-item>
        <el-form-item label="立即发布">
          <el-switch
            v-model="form.status"
            active-value="已发布"
            inactive-value="草稿"
          />
        </el-form-item>
        <el-form-item label="置顶">
          <el-switch v-model="form.pinned" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialog = false">取消</el-button>
        <el-button type="primary" @click="save">{{
          editing ? "保存" : "发布"
        }}</el-button>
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

.toolbar-count {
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

.nt-title {
  display: flex;
  align-items: center;
  gap: 8px;
}

.nt-text {
  color: var(--admin-text);
  font-weight: 600;
}

.nt-text.muted {
  color: var(--admin-text-muted);
  font-weight: 500;
}

.nt-content {
  margin-top: 4px;
  overflow: hidden;
  color: var(--admin-text-muted);
  font-size: 12px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.pinned-badge {
  padding: 0 6px;
  border: 1px solid var(--admin-accent-line);
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
  font-size: 11px;
  line-height: 18px;
  white-space: nowrap;
}

.hd-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  font-size: 11px;
}

.hd-tag .dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: currentColor;
}

.hd-tag.info {
  color: var(--admin-info);
}

.hd-tag.warning {
  color: var(--admin-warning);
}

.hd-tag.danger {
  color: var(--admin-danger);
}

.hd-tag.success {
  color: var(--admin-success);
}

.hd-tag.muted {
  color: var(--admin-text-muted);
}

.hd-link {
  margin-right: 12px;
  color: var(--admin-accent);
  font-size: 12px;
  cursor: pointer;
}

.hd-link.danger {
  color: var(--admin-danger);
}
</style>
