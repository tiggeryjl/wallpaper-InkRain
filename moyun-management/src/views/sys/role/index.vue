<script setup>
import { computed, reactive, ref } from "vue";
import { ElMessage } from "element-plus";

const vPerm = {};

const queryParams = reactive({
  page: 1,
  pageSize: 10,
  roleName: "",
  status: undefined,
});
const loading = ref(false);
const total = ref(0);
const roleList = ref([]);

const sourceRoles = ref([
  {
    id: 1,
    roleName: "超级管理员",
    roleKey: "admin",
    sort: 1,
    status: 1,
    remark: "拥有系统全部管理权限",
    createTime: "2026-08-01 09:00:00",
    updateTime: "2026-12-16 10:20:00",
  },
  {
    id: 2,
    roleName: "内容审核员",
    roleKey: "reviewer",
    sort: 2,
    status: 0,
    remark: "负责社区与评论内容审核",
    createTime: "2026-08-18 14:30:00",
    updateTime: "2026-12-15 16:40:00",
  },
]);

const getRoleList = async () => {
  loading.value = true;
  try {
    // const data = await getRoleListApi(queryParams);
    const keyword = queryParams.roleName.trim().toLowerCase();
    const filtered = sourceRoles.value.filter((role) => {
      if (keyword && !role.roleName.toLowerCase().includes(keyword))
        return false;
      if (
        queryParams.status !== undefined &&
        role.status !== queryParams.status
      ) {
        return false;
      }
      return true;
    });
    total.value = filtered.length;
    const start = (queryParams.page - 1) * queryParams.pageSize;
    roleList.value = filtered.slice(start, start + queryParams.pageSize);
  } catch {
    ElMessage.error("角色列表加载失败");
  } finally {
    loading.value = false;
  }
};

const handleSearch = () => {
  queryParams.page = 1;
  getRoleList();
};

const resetQuery = () => {
  queryParams.roleName = "";
  queryParams.status = undefined;
  queryParams.page = 1;
  getRoleList();
};

const dialogVisible = ref(false);
const editingId = ref(null);
const dialogTitle = computed(() =>
  editingId.value === null ? "新增角色" : "编辑角色",
);
const roleRef = ref(null);
const roleForm = reactive({
  roleName: "",
  roleKey: "",
  sort: 1,
  status: 1,
  remark: "",
});
const rules = {
  roleName: [{ required: true, message: "请输入角色名称", trigger: "blur" }],
  roleKey: [{ required: true, message: "请输入角色标识", trigger: "blur" }],
};

const openAdd = () => {
  editingId.value = null;
  Object.assign(roleForm, {
    roleName: "",
    roleKey: "",
    sort: 1,
    status: 1,
    remark: "",
  });
  dialogVisible.value = true;
};

const openEdit = (row) => {
  editingId.value = row.id;
  Object.assign(roleForm, {
    roleName: row.roleName,
    roleKey: row.roleKey,
    sort: row.sort,
    status: row.status,
    remark: row.remark || "",
  });
  dialogVisible.value = true;
};

const closeDialog = () => {
  dialogVisible.value = false;
};

const submitForm = async () => {
  try {
    // const data = await saveRoleApi({ id: editingId.value, ...roleForm });
    dialogVisible.value = false;
    ElMessage.success(editingId.value === null ? "角色已新增" : "角色已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

const handleDelete = async (id) => {
  try {
    // const data = await deleteRoleApi(id);
    ElMessage.success("角色已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const authVisible = ref(false);
const currentRoleKey = ref("");
const treeRef = ref(null);
const checkedKeys = ref([1, 2, 3]);
const menuTree = [
  {
    id: 1,
    menuName: "数据管理",
    children: [
      { id: 11, menuName: "数据大屏" },
      { id: 12, menuName: "实时动态" },
    ],
  },
  {
    id: 2,
    menuName: "壁纸管理",
    children: [
      { id: 21, menuName: "壁纸列表" },
      { id: 22, menuName: "分类管理" },
      { id: 23, menuName: "标签管理" },
      { id: 24, menuName: "社区管理" },
    ],
  },
  {
    id: 3,
    menuName: "内容与系统",
    children: [
      { id: 31, menuName: "用户管理" },
      { id: 32, menuName: "评论审核" },
      { id: 33, menuName: "反馈处理" },
      { id: 34, menuName: "系统设置" },
    ],
  },
];

const openAuth = (row) => {
  currentRoleKey.value = row.roleKey;
  authVisible.value = true;
};

const saveAuth = async () => {
  try {
    // const data = await saveRoleAuthApi(currentRoleKey.value, treeRef.value?.getCheckedKeys());
    authVisible.value = false;
    ElMessage.success("角色权限已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

getRoleList();
</script>

<template>
  <section class="role-container">
    <div class="search-bar">
      <el-form-item>
        <el-input
          v-model="queryParams.roleName"
          placeholder="角色名称"
          clearable
          style="width: 240px"
        />
      </el-form-item>

      <el-form-item label="状态">
        <el-select
          v-model="queryParams.status"
          placeholder="全部"
          style="width: 150px"
          clearable
        >
          <el-option label="启用" :value="1" />
          <el-option label="禁用" :value="0" />
        </el-select>
      </el-form-item>

      <el-form-item>
        <el-button type="primary" @click="handleSearch">查询</el-button>
        <el-button @click="resetQuery">重置</el-button>
        <el-button type="primary" @click="openAdd" v-perm="'sys:role:add'"
          >新增角色</el-button
        >
      </el-form-item>
    </div>

    <el-table :data="roleList" border stripe v-loading="loading">
      <el-table-column label="角色编号" prop="id" width="90" align="center" />
      <el-table-column label="角色名称" prop="roleName" align="center" />
      <el-table-column label="角色标识" prop="roleKey" align="center" />
      <el-table-column
        label="描述"
        prop="remark"
        min-width="180"
        align="center"
        show-overflow-tooltip
      />
      <el-table-column label="状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
            {{ scope.row.status === 1 ? "正常" : "禁用" }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="创建时间" prop="createTime" align="center" />
      <el-table-column label="修改时间" prop="updateTime" align="center" />
      <el-table-column label="操作" width="320" align="center">
        <template #default="scope">
          <span
            v-if="scope.row.roleKey === 'admin'"
            style="
              color: #606266;
              padding: 4px 8px;
              border-radius: 4px;
              font-size: 13px;
            "
            >系统超级管理员，禁止操作</span
          >
          <template v-else>
            <a
              class="hd-link"
              @click="openEdit(scope.row)"
              v-perm="'sys:role:edit'"
            >
              编辑
            </a>
            <a
              class="hd-link"
              @click="openAuth(scope.row)"
              v-perm="'sys:role:assign'"
            >
              分配权限
            </a>
            <a
              class="hd-link danger"
              @click="handleDelete(scope.row.id)"
              v-perm="'sys:role:delete'"
            >
              删除
            </a>
          </template>
        </template>
      </el-table-column>
    </el-table>

    <el-pagination
      v-model:current-page="queryParams.page"
      v-model:page-size="queryParams.pageSize"
      :total="total"
      layout="total, sizes, prev, pager, next, jumper"
      @size-change="getRoleList"
      @current-change="getRoleList"
    />

    <!-- 新增/编辑角色弹窗 -->
    <el-dialog v-model="dialogVisible" :title="dialogTitle" width="600px">
      <el-form
        ref="roleRef"
        :model="roleForm"
        label-width="100px"
        :rules="rules"
      >
        <el-form-item label="角色名称" prop="roleName">
          <el-input v-model="roleForm.roleName" />
        </el-form-item>
        <el-form-item label="角色标识" prop="roleKey">
          <el-input v-model="roleForm.roleKey" placeholder="ROLE_XXX" />
        </el-form-item>
        <el-form-item label="排序" prop="sort">
          <el-input-number v-model="roleForm.sort" :min="1" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-radio-group v-model="roleForm.status">
            <el-radio :label="1">正常</el-radio>
            <el-radio :label="0">禁用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="roleForm.remark" type="textarea" resize="none" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="closeDialog">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>

    <!-- 分配权限弹窗 -->
    <el-dialog v-model="authVisible" title="角色权限分配" width="500px">
      <el-alert
        v-if="currentRoleKey === 'admin'"
        type="warning"
        title="超级管理员角色权限禁止修改"
        style="margin-bottom: 10px"
      />
      <el-tree
        :data="menuTree"
        show-checkbox
        node-key="id"
        :default-checked-keys="checkedKeys"
        ref="treeRef"
        :props="{ label: 'menuName', children: 'children' }"
        :check-strictly="false"
        check-on-click-node
        default-expand-all
        :disabled="currentRoleKey === 'admin'"
      />
      <template #footer>
        <el-button @click="authVisible = false">取消</el-button>
        <el-button
          type="primary"
          @click="saveAuth"
          :disabled="currentRoleKey === 'admin'"
          >保存授权</el-button
        >
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.role-container {
  flex: 1;
  min-height: 0;
  display: flex;
  flex-direction: column;
  padding: 16px;
  overflow: hidden;
  background: var(--admin-panel-soft);
}

.permission-tip {
  margin: 0 10px 10px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.search-bar {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
  flex-shrink: 0;
}

.search-bar :deep(.el-form-item) {
  margin-bottom: 12px;
}

.role-container :deep(.el-table) {
  flex: 1;
  min-height: 0;
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.role-container :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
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
