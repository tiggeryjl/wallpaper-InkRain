<script setup>
import { defineComponent, h, reactive, ref } from "vue";
import { ElMessage } from "element-plus";
import Icon from "@/components/icon/Icon.vue";

const PermissionViewTip = defineComponent({
  name: "PermissionViewTip",
  props: {
    perms: {
      type: Array,
      default: () => [],
    },
  },
  setup(props) {
    return () =>
      h("div", { class: "permission-tip" }, `权限：${props.perms.join(" / ")}`);
  },
});

const MobileMenuTree = defineComponent({
  name: "MobileMenuTree",
  props: {
    items: {
      type: Array,
      default: () => [],
    },
  },
  emits: ["edit", "add-child", "delete"],
  setup() {
    return () => null;
  },
});

const vPerm = {};

const isExpandAll = ref(true);
const tableRef = ref(null);
const dialogVisible = ref(false);
const menuFormRef = ref(null);

const tableData = ref([
  {
    id: 1,
    menuName: "系统管理",
    icon: "shield",
    path: "/system",
    component: "Layout",
    perms: "",
    menuType: 0,
    sort: 1,
    status: 1,
    children: [
      {
        id: 11,
        menuName: "角色管理",
        icon: "shield",
        path: "/role",
        component: "sys/role/index",
        perms: "sys:role:list",
        menuType: 1,
        sort: 1,
        status: 1,
        children: [
          {
            id: 111,
            menuName: "新增角色",
            icon: "",
            path: "",
            component: "",
            perms: "sys:role:add",
            menuType: 2,
            sort: 1,
            status: 1,
          },
          {
            id: 112,
            menuName: "修改角色",
            icon: "",
            path: "",
            component: "",
            perms: "sys:role:edit",
            menuType: 2,
            sort: 2,
            status: 1,
          },
          {
            id: 113,
            menuName: "删除角色",
            icon: "",
            path: "",
            component: "",
            perms: "sys:role:delete",
            menuType: 2,
            sort: 3,
            status: 1,
          },
        ],
      },
      {
        id: 12,
        menuName: "菜单管理",
        icon: "log",
        path: "/menu",
        component: "sys/menu/index",
        perms: "sys:menu:list",
        menuType: 1,
        sort: 2,
        status: 1,
        children: [
          {
            id: 121,
            menuName: "新增菜单",
            icon: "",
            path: "",
            component: "",
            perms: "sys:menu:add",
            menuType: 2,
            sort: 1,
            status: 1,
          },
          {
            id: 122,
            menuName: "修改菜单",
            icon: "",
            path: "",
            component: "",
            perms: "sys:menu:edit",
            menuType: 2,
            sort: 2,
            status: 1,
          },
          {
            id: 123,
            menuName: "删除菜单",
            icon: "",
            path: "",
            component: "",
            perms: "sys:menu:delete",
            menuType: 2,
            sort: 3,
            status: 1,
          },
        ],
      },
    ],
  },
  {
    id: 2,
    menuName: "壁纸管理",
    icon: "image",
    path: "/wallpaper",
    component: "Layout",
    perms: "",
    menuType: 0,
    sort: 2,
    status: 1,
    children: [
      {
        id: 21,
        menuName: "壁纸列表",
        icon: "image",
        path: "/wallpaper",
        component: "wallpaper/list/index",
        perms: "wallpaper:list",
        menuType: 1,
        sort: 1,
        status: 1,
      },
      {
        id: 22,
        menuName: "分类管理",
        icon: "folder",
        path: "/category",
        component: "wallpaper/category/index",
        perms: "category:list",
        menuType: 1,
        sort: 2,
        status: 1,
      },
      {
        id: 23,
        menuName: "标签管理",
        icon: "tag",
        path: "/tag",
        component: "wallpaper/tag/index",
        perms: "tag:list",
        menuType: 1,
        sort: 3,
        status: 1,
      },
      {
        id: 24,
        menuName: "社区管理",
        icon: "comment",
        path: "/community",
        component: "wallpaper/community/index",
        perms: "community:list",
        menuType: 1,
        sort: 4,
        status: 1,
      },
    ],
  },
  {
    id: 3,
    menuName: "内容审核",
    icon: "comment",
    path: "/review",
    component: "Layout",
    perms: "",
    menuType: 0,
    sort: 3,
    status: 1,
    children: [
      {
        id: 31,
        menuName: "评论审核",
        icon: "comment",
        path: "/comment",
        component: "review/comment/index",
        perms: "comment:list",
        menuType: 1,
        sort: 1,
        status: 1,
      },
      {
        id: 32,
        menuName: "反馈处理",
        icon: "flag",
        path: "/report",
        component: "review/report/index",
        perms: "report:list",
        menuType: 1,
        sort: 2,
        status: 1,
      },
    ],
  },
  {
    id: 4,
    menuName: "系统日志",
    icon: "calendar",
    path: "/logs",
    component: "Layout",
    perms: "",
    menuType: 0,
    sort: 4,
    status: 1,
    children: [
      {
        id: 41,
        menuName: "登录日历",
        icon: "calendar",
        path: "/calendar",
        component: "sysLog/calendar/index",
        perms: "log:calendar",
        menuType: 1,
        sort: 1,
        status: 1,
      },
      {
        id: 42,
        menuName: "操作日志",
        icon: "log",
        path: "/operlog",
        component: "sysLog/operlog/index",
        perms: "log:list",
        menuType: 1,
        sort: 2,
        status: 1,
      },
    ],
  },
]);

const menuTree = [
  {
    id: 1,
    menuName: "系统管理",
    children: [
      { id: 11, menuName: "角色管理" },
      { id: 12, menuName: "菜单管理" },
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
    menuName: "内容审核",
    children: [
      { id: 31, menuName: "评论审核" },
      { id: 32, menuName: "反馈处理" },
    ],
  },
  {
    id: 4,
    menuName: "系统日志",
    children: [
      { id: 41, menuName: "登录日历" },
      { id: 42, menuName: "操作日志" },
    ],
  },
];

const menuForm = reactive({
  parentId: 0,
  menuName: "",
  menuType: 1,
  icon: "",
  path: "",
  component: "",
  perms: "",
  sort: 1,
  status: 1,
  hidden: false,
});

const rules = {
  menuName: [{ required: true, message: "请输入菜单名称", trigger: "blur" }],
  menuType: [{ required: true, message: "请选择菜单类型", trigger: "change" }],
};

const resetForm = () => {
  menuFormRef.value?.resetFields();
  Object.assign(menuForm, {
    parentId: 0,
    menuName: "",
    menuType: 1,
    icon: "",
    path: "",
    component: "",
    perms: "",
    sort: 1,
    status: 1,
    hidden: false,
  });
};

const openAddDialog = () => {
  resetForm();
  dialogVisible.value = true;
};

const openEditDialog = (row) => {
  Object.assign(menuForm, {
    parentId: 0,
    menuName: row.menuName,
    menuType: row.menuType,
    icon: row.icon,
    path: row.path,
    component: row.component,
    perms: row.perms,
    sort: row.sort,
    status: row.status,
    hidden: false,
  });
  dialogVisible.value = true;
};

const openAddChild = (row) => {
  resetForm();
  menuForm.parentId = row.id;
  dialogVisible.value = true;
};

const toggleExpand = () => {
  isExpandAll.value = !isExpandAll.value;
  tableRef.value?.toggleAllExpansion?.(isExpandAll.value);
};

const handleDelete = async (row) => {
  try {
    // const data = await deleteMenuApi(row.id);
    ElMessage.success("菜单已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const submitMenu = async () => {
  try {
    // const data = await saveMenuApi({ ...menuForm });
    dialogVisible.value = false;
    ElMessage.success("菜单已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};
</script>

<template>
  <div class="menu-page">
    <div class="mb-3">
      <el-form-item>
        <el-button type="primary" v-perm="'sys:menu:add'" @click="openAddDialog"
          >新增菜单</el-button
        >
        <el-button @click="toggleExpand">{{
          isExpandAll ? "折叠全部" : "展开全部"
        }}</el-button>
      </el-form-item>
    </div>

    <el-table
      class="desktop-menu-table"
      ref="tableRef"
      :data="tableData"
      border
      stripe
      row-key="id"
      :tree-props="{ children: 'children' }"
    >
      <el-table-column label="菜单名称" prop="menuName" align="center" />
      <el-table-column label="图标" align="center">
        <template #default="{ row }">
          <template v-if="row.icon">
            <Icon :name="row.icon" :size="16" />
            【{{ row.icon }}】
          </template>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column label="路由地址" prop="path" align="center" />
      <el-table-column label="组件路径" prop="component" align="center" />
      <el-table-column label="权限标识" prop="perms" align="center" />
      <el-table-column label="菜单类型" width="100" align="center">
        <template #default="{ row }">
          <span v-if="row.menuType === 0">目录</span>
          <span v-else-if="row.menuType === 1">菜单</span>
          <span v-else>按钮(B)</span>
        </template>
      </el-table-column>
      <el-table-column label="排序" prop="sort" width="55" align="center" />
      <el-table-column label="状态" width="80" align="center">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'">
            {{ row.status === 1 ? "启用" : "禁用" }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="240" align="center">
        <template #default="{ row }">
          <a
            class="hd-link"
            v-perm="'sys:menu:edit'"
            @click="openEditDialog(row)"
            >编辑</a
          >
          <a
            class="hd-link"
            v-perm="'sys:menu:add'"
            @click="openAddChild(row)"
            >新增下级</a
          >
          <a
            class="hd-link danger"
            v-perm="'sys:menu:delete'"
            @click="handleDelete(row)"
            >删除</a
          >
        </template>
      </el-table-column>
    </el-table>

    <MobileMenuTree
      v-if="tableData.length"
      class="mobile-menu-tree-view"
      :items="tableData"
      @edit="openEditDialog"
      @add-child="openAddChild"
      @delete="handleDelete"
    />
    <el-empty v-else description="暂无菜单数据" />
  </div>

  <!-- 菜单弹窗 -->
  <el-dialog
    v-model="dialogVisible"
    title="菜单编辑"
    width="650px"
    @close="resetForm"
  >
    <el-form
      ref="menuFormRef"
      :model="menuForm"
      label-width="110px"
      :rules="rules"
    >
      <el-form-item label="上级菜单">
        <el-tree-select
          v-model="menuForm.parentId"
          :data="menuTree"
          placeholder="顶级菜单"
          check-strictly
          node-key="id"
          :props="{ label: 'menuName', children: 'children' }"
          value-format="number"
        />
      </el-form-item>
      <el-form-item label="菜单名称" prop="menuName">
        <el-input v-model="menuForm.menuName" placeholder="请输入菜单名称" />
      </el-form-item>
      <el-form-item label="菜单类型" prop="menuType">
        <el-radio-group v-model="menuForm.menuType">
          <el-radio :label="0">目录</el-radio>
          <el-radio :label="1">菜单</el-radio>
          <el-radio :label="2">按钮</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item v-if="menuForm.menuType !== 2" label="图标" prop="icon">
        <el-input
          v-model="menuForm.icon"
          placeholder="请输入ElementPlus图标名称，如Home"
        />
      </el-form-item>
      <el-form-item v-if="menuForm.menuType !== 2" label="路由地址" prop="path">
        <el-input v-model="menuForm.path" placeholder="例：/system/menu" />
      </el-form-item>
      <el-form-item
        v-if="menuForm.menuType === 1"
        label="组件路径"
        prop="component"
      >
        <el-input
          v-model="menuForm.component"
          placeholder="例：system/menu/index"
        />
      </el-form-item>
      <el-form-item label="权限标识" prop="perms">
        <el-input
          v-model="menuForm.perms"
          placeholder="按钮必填：sys:user:add"
        />
      </el-form-item>
      <el-form-item label="排序" prop="sort">
        <el-input-number v-model="menuForm.sort" :min="0" />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-radio-group v-model="menuForm.status">
          <el-radio :label="1">启用</el-radio>
          <el-radio :label="0">禁用</el-radio>
        </el-radio-group>
      </el-form-item>
      <el-form-item label="是否隐藏">
        <el-switch
          v-model="menuForm.hidden"
          active-text="隐藏"
          inactive-text="显示"
        />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button @click="dialogVisible = false">取消</el-button>
      <el-button type="primary" @click="submitMenu">确定</el-button>
    </template>
  </el-dialog>
</template>

<style scoped>
.menu-page {
  min-height: 100%;
  padding: 20px;
  box-sizing: border-box;
  background: var(--admin-panel-soft);
}

.permission-tip {
  margin: 0 10px 10px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.mb-3 {
  padding: 12px 16px 0;
}

.mb-3 :deep(.el-form-item) {
  margin-bottom: 12px;
}

.desktop-menu-table {
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.mobile-menu-tree-view {
  display: none;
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
