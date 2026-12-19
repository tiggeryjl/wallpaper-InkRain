<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const banKeyword = ref("");
const banTypeFilter = ref("");
const banStatus = ref("");
const banPage = ref(1);
const banPageSize = ref(10);

const bans = ref([
  {
    id: 1,
    type: "ip",
    target: "192.168.1.24",
    reason: "频繁异常请求",
    createdAt: "2026-12-19T09:20:00",
    expiresAt: "2026-12-20T09:20:00",
    operator: "管理员",
    revoked: false,
  },
]);

const getBanStatus = (row) => {
  if (row.revoked) return "已解除";
  if (row.expiresAt && new Date(row.expiresAt).getTime() <= Date.now()) {
    return "已过期";
  }
  return "封禁中";
};
const statusClass = (status) => {
  if (status === "封禁中") return "danger";
  if (status === "已解除") return "success";
  return "muted";
};
const isActiveBan = (row) => getBanStatus(row) === "封禁中";
const formatTime = (value) =>
  value ? value.replace("T", " ").slice(0, 16) : "永久";

const filteredBans = computed(() =>
  bans.value.filter((row) => {
    const query = banKeyword.value.trim().toLowerCase();
    if (
      query &&
      !row.target.toLowerCase().includes(query) &&
      !row.reason.toLowerCase().includes(query)
    ) {
      return false;
    }
    if (banTypeFilter.value && row.type !== banTypeFilter.value) return false;
    if (banStatus.value && getBanStatus(row) !== banStatus.value) return false;
    return true;
  }),
);

const pagedBans = computed(() => {
  const start = (banPage.value - 1) * banPageSize.value;
  return filteredBans.value.slice(start, start + banPageSize.value);
});

const banVisible = ref(false);
const banForm = ref({
  ip: "",
  device: "",
  reason: "",
  duration: "permanent",
});

const openBanDialog = () => {
  banForm.value = { ip: "", device: "", reason: "", duration: "permanent" };
  banVisible.value = true;
};

const submitBan = async () => {
  try {
    // const data = await createBanApi(banForm.value);
    banVisible.value = false;
    ElMessage.success("封禁已提交");
  } catch {
    ElMessage.error("封禁失败");
  }
};

const unban = async (row) => {
  try {
    // const data = await unbanApi(row.id);
    ElMessage.success("封禁已解除");
  } catch {
    ElMessage.error("操作失败");
  }
};

const removeBan = async (row) => {
  try {
    // const data = await deleteBanApi(row.id);
    ElMessage.success("封禁记录已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="security-page">
    <div class="card-title">
      封禁管理
      <span class="extra"
        >统一管理 IP 地址和设备号，支持手动封禁、到期自动失效和解除封禁</span
      >
    </div>
    <div class="table-toolbar">
      <el-input
        v-model="banKeyword"
        placeholder="搜索 IP、设备号或封禁原因"
        clearable
        class="ban-search"
      />
      <el-select
        v-model="banTypeFilter"
        placeholder="全部类型"
        clearable
        style="width: 140px"
      >
        <el-option label="IP 地址" value="ip" />
        <el-option label="设备号" value="device" />
      </el-select>
      <el-select
        v-model="banStatus"
        placeholder="全部状态"
        clearable
        style="width: 140px"
      >
        <el-option label="封禁中" value="封禁中" />
        <el-option label="已过期" value="已过期" />
        <el-option label="已解除" value="已解除" />
      </el-select>
      <div class="spacer"></div>
      <span class="toolbar-count">共 {{ filteredBans.length }} 条记录</span>
      <el-button type="primary" @click="openBanDialog">＋ 新增封禁</el-button>
    </div>
    <el-table
      :data="pagedBans"
      stripe
      style="width: 100%"
      empty-text="暂无封禁记录"
    >
      <el-table-column label="封禁类型" width="100">
        <template #default="{ row }">{{
          row.type === "ip" ? "IP 地址" : "设备号"
        }}</template>
      </el-table-column>
      <el-table-column label="封禁对象" min-width="190">
        <template #default="{ row }"
          ><code class="target-value">{{ row.target }}</code></template
        >
      </el-table-column>
      <el-table-column
        prop="reason"
        label="封禁原因"
        min-width="170"
        show-overflow-tooltip
      />
      <el-table-column label="封禁时间" width="170">
        <template #default="{ row }">{{ formatTime(row.createdAt) }}</template>
      </el-table-column>
      <el-table-column label="到期时间" width="170">
        <template #default="{ row }">{{
          row.expiresAt ? formatTime(row.expiresAt) : "永久"
        }}</template>
      </el-table-column>
      <el-table-column label="状态" width="100">
        <template #default="{ row }">
          <span class="hd-tag" :class="statusClass(getBanStatus(row))"
            ><span class="dot"></span>{{ getBanStatus(row) }}</span
          >
        </template>
      </el-table-column>
      <el-table-column prop="operator" label="操作人" width="100" />
      <el-table-column label="操作" width="110" fixed="right">
        <template #default="{ row }">
          <a v-if="isActiveBan(row)" class="hd-link" @click="unban(row)"
            >解除封禁</a
          >
          <a v-else class="hd-link danger" @click="removeBan(row)">删除记录</a>
        </template>
      </el-table-column>
    </el-table>
    <el-pagination
      v-model:current-page="banPage"
      v-model:page-size="banPageSize"
      layout="sizes, prev, pager, next, jumper, total"
      :total="filteredBans.length"
      :page-sizes="[10, 20, 50, 100]"
    />

    <el-dialog
      v-model="banVisible"
      title="新增封禁"
      width="520px"
      align-center
      class="security-ban-dialog"
    >
      <el-form :model="banForm" label-width="88px">
        <el-form-item label="IP 地址">
          <el-input
            id="ban-ip"
            name="ban-ip"
            v-model="banForm.ip"
            placeholder="请输入 IPv4 或 IPv6 地址"
            maxlength="45"
          />
        </el-form-item>
        <el-form-item label="设备号">
          <el-input
            id="ban-device"
            name="ban-device"
            v-model="banForm.device"
            placeholder="请输入需要封禁的设备号"
            maxlength="128"
          />
        </el-form-item>
        <div class="ban-form-tip">
          IP 地址和设备号至少填写一项；两项同时填写时，将一并封禁。
        </div>
        <el-form-item label="封禁原因" required>
          <el-input
            v-model="banForm.reason"
            type="textarea"
            :rows="3"
            maxlength="200"
            show-word-limit
            placeholder="请填写封禁原因"
          />
        </el-form-item>
        <el-form-item label="封禁时长">
          <el-select v-model="banForm.duration" style="width: 100%">
            <el-option label="永久封禁" value="permanent" />
            <el-option label="1 小时" value="hour" />
            <el-option label="1 天" value="day" />
            <el-option label="7 天" value="week" />
            <el-option label="30 天" value="month" />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="banVisible = false">取消</el-button>
        <el-button type="danger" @click="submitBan">确认封禁</el-button>
      </template>
    </el-dialog>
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

.ban-search {
  width: 280px;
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

.target-value {
  color: var(--admin-accent);
  font-size: 12px;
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
  color: var(--admin-accent);
  font-size: 12px;
  cursor: pointer;
}

.hd-link.danger {
  color: var(--admin-danger);
}

.ban-form-tip {
  margin: -4px 0 14px 88px;
  color: var(--admin-text-muted);
  font-size: 11px;
}
</style>
