<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const palette = [
  "#c9a96a",
  "#7aa7e0",
  "#6fbf8a",
  "#e0b35a",
  "#e07a75",
  "#b087d6",
];
const avatarBg = (ch) => {
  const index = (ch?.charCodeAt(0) || 0) % palette.length;
  return `linear-gradient(135deg, ${palette[index]}, ${palette[(index + 2) % palette.length]})`;
};

const keyword = ref("");
const statusFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const roleOptions = ["普通用户", "创作者"];
const statusOptions = ["正常", "已禁用"];

const rows = ref([
  {
    id: 1,
    name: "星野",
    email: "xingye@example.com",
    avatar: "星",
    role: "创作者",
    uploads: 28,
    reg: "2026-10-08",
    status: "正常",
  },
]);

const list = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.name.toLowerCase().includes(query) &&
      !item.email.toLowerCase().includes(query)
    ) {
      return false;
    }
    return !statusFilter.value || item.status === statusFilter.value;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const editVisible = ref(false);
const editingId = ref(null);
const editForm = ref({
  name: "",
  email: "",
  role: "普通用户",
  status: "正常",
});

const openEdit = (row) => {
  editingId.value = row.id;
  editForm.value = {
    name: row.name,
    email: row.email,
    role: row.role,
    status: row.status,
  };
  editVisible.value = true;
};

const saveEdit = async () => {
  try {
    // const data = await updateUserApi(editingId.value, editForm.value);
    editVisible.value = false;
    ElMessage.success("用户信息已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

const toggleStatus = async (row) => {
  try {
    // const data = await toggleUserStatusApi(row.id);
    ElMessage.success(row.status === "正常" ? "用户已禁用" : "用户已启用");
  } catch {
    ElMessage.error("操作失败");
  }
};

const removeUser = async (row) => {
  try {
    // const data = await deleteUserApi(row.id);
    ElMessage.success("用户已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const exportUsers = async () => {
  try {
    // const blob = await exportUsersApi({ keyword: keyword.value, status: statusFilter.value });
    ElMessage.success("用户列表已导出");
  } catch {
    ElMessage.error("导出失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索用户名 / 邮箱"
          style="width: 240px"
          clearable
        />
        <el-select
          v-model="statusFilter"
          placeholder="全部状态"
          clearable
          style="width: 140px"
        >
          <el-option label="正常" value="正常" />
          <el-option label="已禁用" value="已禁用" />
        </el-select>
        <div class="spacer"></div>
        <span class="list-count">共 {{ list.length }} 人</span>
        <el-button type="primary" @click="exportUsers">导出用户</el-button>
      </div>

      <el-table :data="pagedList" stripe style="width: 100%">
        <el-table-column label="用户" min-width="180">
          <template #default="{ row }">
            <div class="user-cell">
              <div
                class="u-avatar"
                :style="{ background: avatarBg(row.avatar) }"
              >
                {{ row.avatar }}
              </div>
              <div>
                <div class="user-name">{{ row.name }}</div>
                <div class="user-email">{{ row.email }}</div>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="角色" width="120">
          <template #default="{ row }">
            <span
              class="hd-tag"
              :class="row.role === '创作者' ? 'info' : 'muted'"
            >
              {{ row.role }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="uploads" label="上传数" width="90" />
        <el-table-column prop="reg" label="注册时间" width="120" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <span
              class="hd-tag"
              :class="row.status === '正常' ? 'success' : 'danger'"
            >
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="200">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <a class="hd-link" @click="toggleStatus(row)">
              {{ row.status === "正常" ? "禁用" : "启用" }}
            </a>
            <a class="hd-link danger" @click="removeUser(row)">删除</a>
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
      title="编辑用户"
      width="480px"
      align-center
    >
      <el-form :model="editForm" label-width="72px">
        <el-form-item label="用户名">
          <el-input v-model="editForm.name" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="editForm.email" placeholder="请输入邮箱" />
        </el-form-item>
        <el-form-item label="角色">
          <el-select v-model="editForm.role" style="width: 100%">
            <el-option
              v-for="role in roleOptions"
              :key="role"
              :label="role"
              :value="role"
            />
          </el-select>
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

.user-cell {
  display: flex;
  align-items: center;
  gap: 10px;
}

.u-avatar {
  width: 36px;
  height: 36px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  color: #fff;
  font-size: 14px;
  font-weight: 700;
}

.user-name {
  color: var(--admin-text);
  font-weight: 600;
}

.user-email {
  color: var(--admin-text-muted);
  font-size: 11px;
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

.hd-tag.danger {
  color: var(--admin-danger);
}

.hd-tag.info {
  color: var(--admin-info);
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
