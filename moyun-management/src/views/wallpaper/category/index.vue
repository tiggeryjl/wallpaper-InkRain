<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const currentPage = ref(1);
const pageSize = ref(10);
const dialog = ref(false);
const editingId = ref(null);
const form = ref({
  name: "",
  slug: "",
  desc: "",
  status: "启用",
});

const rows = ref([
  {
    id: 1,
    name: "风景",
    slug: "landscape",
    desc: "自然风光、山川湖海与四季景色",
    count: 426,
    status: "启用",
  },
]);

const list = computed(() => rows.value);
const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const openAdd = () => {
  editingId.value = null;
  form.value = { name: "", slug: "", desc: "", status: "启用" };
  dialog.value = true;
};

const openEdit = (row) => {
  editingId.value = row.id;
  form.value = {
    name: row.name,
    slug: row.slug,
    desc: row.desc,
    status: row.status,
  };
  dialog.value = true;
};

const save = async () => {
  try {
    // const data = await saveCategoryApi({ id: editingId.value, ...form.value });
    dialog.value = false;
    ElMessage.success(editingId.value ? "分类已更新" : "分类已创建");
  } catch {
    ElMessage.error("保存失败");
  }
};

const toggle = async (row) => {
  try {
    // const data = await toggleCategoryApi(row.id);
    ElMessage.success(row.status === "启用" ? "分类已停用" : "分类已启用");
  } catch {
    ElMessage.error("操作失败");
  }
};

const remove = async (row) => {
  try {
    // const data = await deleteCategoryApi(row.id);
    ElMessage.success("分类已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-button type="primary" @click="openAdd">＋ 新增分类</el-button>
        <div class="spacer"></div>
        <span style="color: var(--admin-text-muted); font-size: 12px"
          >共 {{ list.length }} 个分类</span
        >
      </div>

      <el-table
        :data="pagedList"
        stripe
        style="width: 100%"
        empty-text="暂无分类"
      >
        <el-table-column prop="id" label="ID" width="70" />
        <el-table-column prop="name" label="分类名称" width="130">
          <template #default="{ row }">
            <span style="font-weight: 600; color: var(--admin-text)">{{
              row.name
            }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="slug" label="标识" width="130">
          <template #default="{ row }">
            <code style="color: var(--admin-accent); font-size: 12px">{{
              row.slug
            }}</code>
          </template>
        </el-table-column>
        <el-table-column prop="desc" label="描述" min-width="180" />
        <el-table-column prop="count" label="壁纸数" width="100" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <span
              class="hd-tag"
              :class="row.status === '启用' ? 'success' : 'muted'"
            >
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <a class="hd-link" @click="toggle(row)">{{
              row.status === "启用" ? "停用" : "启用"
            }}</a>
            <a class="hd-link danger" @click="remove(row)">删除</a>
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
      v-model="dialog"
      :title="editingId ? '编辑分类' : '新增分类'"
      width="460px"
      align-center
    >
      <el-form :model="form" label-width="80px">
        <el-form-item label="分类名称">
          <el-input v-model="form.name" />
        </el-form-item>
        <el-form-item label="标识">
          <el-input v-model="form.slug" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="form.desc" type="textarea" :rows="2" resize="none" />
        </el-form-item>
        <el-form-item label="状态">
          <el-switch
            v-model="form.status"
            active-value="启用"
            inactive-value="停用"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialog = false">取消</el-button>
        <el-button type="primary" @click="save">确定</el-button>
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
  flex-shrink: 0;
  margin-bottom: 14px;
}

.spacer {
  flex: 1;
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
