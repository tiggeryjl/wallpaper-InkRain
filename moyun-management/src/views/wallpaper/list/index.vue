<script setup>
import { computed, ref } from "vue";
import { useRoute, useRouter } from "vue-router";
import { ElMessage } from "element-plus";

const route = useRoute();
const router = useRouter();

const keyword = ref(route.query.q || "");
const statusFilter = ref(route.query.status || "");
const categoryFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const statusOptions = ["已发布", "审核中", "未通过", "已下架"];
const categories = [{ name: "风景" }];

const rows = ref([
  {
    id: 103,
    title: "城市霓虹",
    category: "城市",
    tags: ["4K", "夜景"],
    author: "晚风",
    status: "审核中",
    views: 10488,
    likes: 845,
    date: "2026-12-15",
    cover: "https://picsum.photos/seed/admin-wallpaper-list-03/480/300",
  },
]);

const list = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.title.toLowerCase().includes(query) &&
      !item.author.toLowerCase().includes(query)
    ) {
      return false;
    }
    if (statusFilter.value && item.status !== statusFilter.value) return false;
    if (categoryFilter.value && item.category !== categoryFilter.value)
      return false;
    return true;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const statusTag = (status) => {
  if (status === "已发布") return "success";
  if (status === "审核中") return "warning";
  if (status === "未通过") return "danger";
  return "muted";
};

const tableRef = ref(null);
const selectedRows = ref([]);
const onSelectionChange = (selection) => {
  selectedRows.value = selection;
};

const reset = () => {
  keyword.value = "";
  statusFilter.value = "";
  categoryFilter.value = "";
  currentPage.value = 1;
};

const editVisible = ref(false);
const editForm = ref({
  id: null,
  title: "",
  category: "",
  author: "",
  tags: "",
  status: "审核中",
});

const openEdit = (row) => {
  editForm.value = {
    id: row.id,
    title: row.title,
    category: row.category,
    author: row.author,
    tags: (row.tags || []).join(", "),
    status: row.status,
  };
  editVisible.value = true;
};

const saveEdit = async () => {
  try {
    // const data = await updateWallpaperApi(editForm.value);
    editVisible.value = false;
    ElMessage.success("壁纸信息已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

const approveWallpaper = async (row) => {
  try {
    // const data = await approveWallpaperApi(row.id);
    ElMessage.success(`《${row.title}》审核通过`);
  } catch {
    ElMessage.error("审核操作失败");
  }
};

const rejectWallpaper = async (row) => {
  try {
    // const data = await rejectWallpaperApi(row.id);
    ElMessage.success(`《${row.title}》已驳回`);
  } catch {
    ElMessage.error("审核操作失败");
  }
};

const offlineWallpaper = async (row) => {
  try {
    // const data = await offlineWallpaperApi(row.id);
    ElMessage.success(`《${row.title}》已下架`);
  } catch {
    ElMessage.error("下架失败");
  }
};

const removeWallpaper = async (row) => {
  try {
    // const data = await deleteWallpaperApi(row.id);
    ElMessage.success(`《${row.title}》已删除`);
  } catch {
    ElMessage.error("删除失败");
  }
};

const batchOffline = async () => {
  try {
    // const data = await batchOfflineWallpaperApi(selectedRows.value.map((row) => row.id));
    ElMessage.success(`已下架 ${selectedRows.value.length} 张壁纸`);
    tableRef.value?.clearSelection();
  } catch {
    ElMessage.error("批量下架失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索标题 / 作者"
          style="width: 220px"
          clearable
        />
        <el-select
          v-model="categoryFilter"
          placeholder="全部分类"
          clearable
          style="width: 140px"
        >
          <el-option
            v-for="category in categories"
            :key="category.name"
            :label="category.name"
            :value="category.name"
          />
        </el-select>
        <el-select
          v-model="statusFilter"
          placeholder="全部状态"
          clearable
          style="width: 140px"
        >
          <el-option
            v-for="status in statusOptions"
            :key="status"
            :label="status"
            :value="status"
          />
        </el-select>
        <el-button @click="reset">重置</el-button>
        <div class="spacer"></div>
        <span class="list-count">共 {{ list.length }} 条</span>
        <el-button :disabled="!selectedRows.length" @click="batchOffline">
          批量下架
        </el-button>
      </div>

      <el-table
        ref="tableRef"
        :data="pagedList"
        stripe
        style="width: 100%"
        @selection-change="onSelectionChange"
      >
        <el-table-column type="selection" width="48" />
        <el-table-column label="封面" width="80">
          <template #default="{ row }">
            <img :src="row.cover" class="hd-thumb" alt="" />
          </template>
        </el-table-column>
        <el-table-column prop="title" label="标题" min-width="140" />
        <el-table-column prop="category" label="分类" width="90" />
        <el-table-column label="标签" min-width="140">
          <template #default="{ row }">
            <span v-for="tag in row.tags" :key="tag" class="hd-tag info">
              {{ tag }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="author" label="作者" width="110" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <span class="hd-tag" :class="statusTag(row.status)">
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="views" label="浏览" width="90" />
        <el-table-column prop="likes" label="点赞" width="80" />
        <el-table-column prop="date" label="日期" width="110" />
        <el-table-column label="操作" width="220">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <template v-if="row.status === '审核中'">
              <a class="hd-link" @click="approveWallpaper(row)">通过</a>
              <a class="hd-link danger" @click="rejectWallpaper(row)">驳回</a>
            </template>
            <a
              v-if="row.status !== '已下架'"
              class="hd-link"
              @click="offlineWallpaper(row)"
            >
              下架
            </a>
            <a class="hd-link danger" @click="removeWallpaper(row)">删除</a>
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

    <el-dialog
      v-model="editVisible"
      title="编辑壁纸"
      width="520px"
      align-center
    >
      <el-form :model="editForm" label-width="72px">
        <el-form-item label="标题">
          <el-input v-model="editForm.title" placeholder="请输入壁纸标题" />
        </el-form-item>
        <el-form-item label="分类">
          <el-select
            v-model="editForm.category"
            filterable
            allow-create
            default-first-option
            placeholder="选择或输入分类"
            style="width: 100%"
          >
            <el-option
              v-for="category in categories"
              :key="category.name"
              :label="category.name"
              :value="category.name"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="作者">
          <el-input v-model="editForm.author" placeholder="请输入作者" />
        </el-form-item>
        <el-form-item label="标签">
          <el-input v-model="editForm.tags" placeholder="多个标签用逗号分隔" />
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="editForm.status" style="width: 100%">
            <el-option
              v-for="status in statusOptions"
              :key="status"
              :label="status"
              :value="status"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="editVisible = false">取消</el-button>
        <el-button type="primary" @click="saveEdit">保存</el-button>
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: hidden;
  background: var(--admin-bg);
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

.table-toolbar .spacer {
  flex: 1;
}

.list-count {
  color: var(--admin-text-muted);
  font-size: 12px;
  white-space: nowrap;
}

.hd-list-card :deep(.el-table) {
  flex: 1;
  min-height: 0;
  --el-table-bg-color: transparent;
  --el-table-tr-bg-color: transparent;
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-header-text-color: var(--admin-text-secondary);
  --el-table-text-color: var(--admin-text-secondary);
  --el-table-border-color: var(--admin-border);
  --el-table-row-hover-bg-color: var(--admin-hover);
  background: transparent;
}

.hd-list-card :deep(.el-table th.el-table__cell) {
  background: var(--admin-panel-hover) !important;
  color: var(--admin-text-secondary) !important;
  font-size: 12px;
  font-weight: 600;
}

.hd-list-card :deep(.el-table td.el-table__cell) {
  border-bottom-color: var(--admin-border);
}

.hd-list-card
  :deep(.el-table__body tr.el-table__row--striped td.el-table__cell) {
  background: var(--admin-panel-hover);
}

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}

.hd-thumb {
  display: block;
  width: 56px;
  height: 36px;
  object-fit: cover;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-hover);
}

.hd-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  margin-right: 4px;
  padding: 2px 9px;
  border: 1px solid transparent;
  font-size: 11px;
  line-height: 18px;
}

.hd-tag .dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: currentColor;
}

.hd-tag.success {
  color: var(--admin-success);
  border-color: rgba(111, 191, 138, 0.3);
  background: rgba(111, 191, 138, 0.12);
}

.hd-tag.warning {
  color: var(--admin-warning);
  border-color: rgba(224, 179, 90, 0.3);
  background: rgba(224, 179, 90, 0.12);
}

.hd-tag.danger {
  color: var(--admin-danger);
  border-color: rgba(224, 122, 117, 0.3);
  background: rgba(224, 122, 117, 0.12);
}

.hd-tag.info {
  color: var(--admin-info);
  border-color: rgba(122, 167, 224, 0.3);
  background: rgba(122, 167, 224, 0.12);
}

.hd-tag.muted {
  color: var(--admin-text-muted);
  border-color: var(--admin-border);
  background: var(--admin-hover);
}

.hd-link {
  margin-right: 12px;
  color: var(--admin-accent);
  font-size: 12px;
  cursor: pointer;
}

.hd-link:hover {
  color: var(--admin-accent-hover);
}

.hd-link.danger {
  color: var(--admin-danger);
}

@media (max-width: 640px) {
  .admin-page {
    padding: 12px;
  }

  .hd-list-card {
    padding: 12px;
  }

  .table-toolbar .spacer {
    display: none;
  }
}
</style>
