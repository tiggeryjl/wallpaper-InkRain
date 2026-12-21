<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";
import EditorView from "@/components/MyEditor.vue";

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
      width="960px"
      align-center
      class="announcement-dialog"
    >
      <el-form
        class="announcement-form"
        :model="form"
        label-position="top"
      >
        <el-form-item class="field-title" label="标题">
          <el-input
            v-model="form.title"
            maxlength="50"
            show-word-limit
            placeholder="请输入公告标题"
          />
        </el-form-item>
        <el-form-item class="field-type" label="类型">
          <el-select v-model="form.type" style="width: 100%">
            <el-option
              v-for="t in ['公告', '活动', '维护', '更新']"
              :key="t"
              :label="t"
              :value="t"
            />
          </el-select>
        </el-form-item>
        <el-form-item class="field-content" label="内容">
          <EditorView class="announcement-editor" v-model="form.content" />
        </el-form-item>
        <div class="announcement-options">
          <span class="option-item">
            <span>立即发布</span>
            <el-switch
              v-model="form.status"
              active-value="已发布"
              inactive-value="草稿"
            />
          </span>
          <span class="option-item">
            <span>置顶</span>
            <el-switch v-model="form.pinned" />
          </span>
        </div>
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

<style>
.announcement-dialog {
  max-width: calc(100vw - 40px);
  overflow: hidden;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel);
}

.announcement-dialog .el-dialog__header {
  padding: 18px 24px;
  margin: 0;
  border-bottom: 1px solid var(--admin-border);
}

.announcement-dialog .el-dialog__title {
  color: var(--admin-text);
  font-size: 17px;
  font-weight: 600;
}

.announcement-dialog .el-dialog__headerbtn {
  top: 12px;
  right: 14px;
  width: 34px;
  height: 34px;
  color: var(--admin-text-muted);
}

.announcement-dialog .el-dialog__headerbtn:hover {
  color: var(--admin-text);
  background: var(--admin-hover);
}

.announcement-dialog .el-dialog__body {
  max-height: calc(100vh - 150px);
  padding: 20px 24px;
  overflow-y: auto;
  color: var(--admin-text);
}

.announcement-dialog .el-dialog__footer {
  padding: 14px 24px;
  border-top: 1px solid var(--admin-border);
}

.announcement-form {
  display: grid;
  grid-template-columns: minmax(0, 1.8fr) minmax(180px, 0.7fr);
  gap: 16px 20px;
}

.announcement-form .el-form-item {
  margin: 0;
}

.announcement-form .el-form-item__label {
  margin-bottom: 8px;
  color: var(--admin-text-secondary);
  font-size: 13px;
  font-weight: 600;
}

.announcement-form .field-title,
.announcement-form .field-type,
.announcement-form .field-content {
  grid-column: 1 / -1;
}

.announcement-options {
  grid-column: 1 / -1;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: center;
  gap: 20px;
}

.option-item {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 10px;
  color: var(--admin-text-secondary);
  font-size: 13px;
  font-weight: 600;
}

.announcement-form .el-input__wrapper,
.announcement-form .el-select__wrapper {
  background: var(--admin-panel-hover) !important;
  box-shadow: 0 0 0 1px var(--admin-border) inset;
}

.announcement-dialog .announcement-editor {
  max-width: 100%;
  margin: 0;
  overflow: hidden;
  border: 1px solid var(--admin-border);
  border-radius: 0;
  background: var(--admin-panel-soft);
  box-shadow: none;
}

.announcement-dialog .announcement-editor:hover,
.announcement-dialog .announcement-editor:focus-within {
  border-color: var(--admin-accent);
  box-shadow: 0 0 0 2px var(--admin-accent-soft);
}

.announcement-dialog .announcement-editor .editor-toolbar {
  border-bottom: 1px solid var(--admin-border) !important;
  background: var(--admin-panel-hover);
}

.announcement-dialog .announcement-editor .editor-content {
  height: clamp(210px, 29vh, 300px) !important;
  min-height: 180px;
  overflow-y: auto !important;
  background: var(--admin-panel-soft);
}

.announcement-dialog .announcement-editor .editor-content,
.announcement-dialog .announcement-editor .w-e-text-container,
.announcement-dialog .announcement-editor .w-e-scroll {
  scrollbar-width: none;
  -ms-overflow-style: none;
}

.announcement-dialog .announcement-editor .editor-content::-webkit-scrollbar,
.announcement-dialog
  .announcement-editor
  .w-e-text-container::-webkit-scrollbar,
.announcement-dialog .announcement-editor .w-e-scroll::-webkit-scrollbar {
  display: none;
  width: 0;
  height: 0;
}

.announcement-dialog .announcement-editor .w-e-text-container {
  color: var(--admin-text);
  background: var(--admin-panel-soft) !important;
}

.announcement-dialog .announcement-editor .w-e-bar {
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
}

.announcement-dialog .announcement-editor .w-e-bar-item button {
  color: var(--admin-text-secondary);
}

.announcement-dialog .el-button {
  height: 36px;
  border-radius: 0;
  border-color: var(--admin-border);
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
}

.announcement-dialog .el-button:hover {
  border-color: var(--admin-border-strong);
  color: var(--admin-text);
  background: var(--admin-hover);
}

.announcement-dialog .el-button--primary {
  border-color: var(--admin-accent);
  color: #1a1408;
  background: var(--admin-accent);
  font-weight: 600;
}

.announcement-dialog .el-button--primary:hover {
  border-color: var(--admin-accent-hover);
  color: #1a1408;
  background: var(--admin-accent-hover);
}

[data-theme="light"] .announcement-dialog .el-button--primary,
[data-theme="light"] .announcement-dialog .el-button--primary:hover {
  color: #ffffff;
}

@media (max-width: 760px) {
  .announcement-dialog {
    max-width: calc(100vw - 24px);
  }

  .announcement-dialog .el-dialog__header {
    padding: 16px 18px;
  }

  .announcement-dialog .el-dialog__body {
    max-height: calc(100vh - 132px);
    padding: 16px 18px;
  }

  .announcement-dialog .el-dialog__footer {
    padding: 12px 18px;
  }

  .announcement-form {
    grid-template-columns: 1fr;
  }

  .announcement-form .field-content {
    grid-column: auto;
  }

  .announcement-options {
    gap: 16px;
  }
}
</style>
