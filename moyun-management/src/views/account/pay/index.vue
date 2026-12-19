<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";
import Icon from "@/components/icon/Icon.vue";

const keyword = ref("");
const statusFilter = ref("");
const payFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);

const rewards = ref([
  {
    id: "RW202612190001",
    fromUser: "星野",
    toUser: "山间月",
    target: "雾隐山谷",
    targetType: "壁纸",
    amount: 20,
    platformFee: 2,
    creatorIncome: 18,
    payMethod: "微信支付",
    status: "已到账",
    time: "2026-12-19 10:20",
  },
]);

const filtered = computed(() =>
  rewards.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.id.toLowerCase().includes(query) &&
      !item.fromUser.toLowerCase().includes(query) &&
      !item.toUser.toLowerCase().includes(query) &&
      !item.target.toLowerCase().includes(query)
    ) {
      return false;
    }
    if (statusFilter.value && item.status !== statusFilter.value) return false;
    if (payFilter.value && item.payMethod !== payFilter.value) return false;
    return true;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return filtered.value.slice(start, start + pageSize.value);
});

const totalAmount = computed(() =>
  rewards.value
    .filter((item) => item.status !== "已退款")
    .reduce((sum, item) => sum + item.amount, 0),
);
const totalFee = computed(() =>
  rewards.value
    .filter((item) => item.status !== "已退款")
    .reduce((sum, item) => sum + item.platformFee, 0),
);
const totalCreatorIncome = computed(() =>
  rewards.value
    .filter((item) => item.status !== "已退款")
    .reduce((sum, item) => sum + item.creatorIncome, 0),
);
const statCards = computed(() => [
  {
    key: "amount",
    label: "累计打赏总额",
    value: `¥ ${totalAmount.value.toFixed(2)}`,
    tone: "gold",
    icon: "coin",
  },
  {
    key: "count",
    label: "累计打赏笔数",
    value: `${rewards.value.length} 笔`,
    tone: "blue",
    icon: "gift",
  },
  {
    key: "month",
    label: "本月打赏金额",
    value: `¥ ${totalAmount.value.toFixed(2)}`,
    tone: "green",
    icon: "chart",
  },
  {
    key: "fee",
    label: "平台累计抽成",
    value: `¥ ${totalFee.value.toFixed(2)}`,
    tone: "purple",
    icon: "wallet",
  },
]);

const fmtMoney = (value) => `¥ ${Number(value || 0).toFixed(2)}`;
const statusTag = (status) => {
  if (status === "已到账") return "success";
  if (status === "退款中") return "warning";
  if (status === "已退款") return "danger";
  return "muted";
};

const entryVisible = ref(false);
const editingIndex = ref(-1);
const entryForm = ref({
  id: "",
  fromUser: "",
  toUser: "",
  target: "",
  targetType: "",
  amount: null,
  payMethod: "微信支付",
  status: "已到账",
  time: "",
});

const openEntry = () => {
  editingIndex.value = -1;
  entryForm.value = {
    id: "",
    fromUser: "",
    toUser: "",
    target: "",
    targetType: "",
    amount: null,
    payMethod: "微信支付",
    status: "已到账",
    time: "",
  };
  entryVisible.value = true;
};

const openEdit = (row) => {
  editingIndex.value = rewards.value.indexOf(row);
  entryForm.value = { ...row };
  entryVisible.value = true;
};

const submitEntry = async () => {
  try {
    // const data = await saveRewardApi(entryForm.value);
    entryVisible.value = false;
    ElMessage.success(
      editingIndex.value >= 0 ? "打赏记录已更新" : "打赏记录已录入",
    );
  } catch {
    ElMessage.error("保存失败");
  }
};

const removeReward = async (row) => {
  try {
    // const data = await deleteRewardApi(row.id);
    ElMessage.success("打赏记录已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <!-- 统计卡片 -->
    <div class="stat-grid">
      <div v-for="s in statCards" :key="s.key" class="stat-card">
        <div class="stat-icon" :class="s.tone">
          <Icon :name="s.icon" :size="22" />
        </div>
        <div class="stat-info">
          <div class="label">{{ s.label }}</div>
          <div class="value">{{ s.value }}</div>
        </div>
      </div>
    </div>

    <!-- 打赏列表 -->
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索打赏单号 / 打赏者 / 创作者 / 作品"
          style="width: 320px"
          clearable
        >
          <template #prefix>
            <Icon name="search" :size="14" />
          </template>
        </el-input>
        <el-select
          v-model="statusFilter"
          placeholder="全部状态"
          clearable
          style="width: 140px"
        >
          <el-option label="已到账" value="已到账" />
          <el-option label="退款中" value="退款中" />
          <el-option label="已退款" value="已退款" />
        </el-select>
        <el-select
          v-model="payFilter"
          placeholder="全部支付方式"
          clearable
          style="width: 160px"
        >
          <el-option label="微信支付" value="微信支付" />
          <el-option label="支付宝" value="支付宝" />
        </el-select>
        <div class="spacer"></div>
        <span class="toolbar-count">
          共 {{ filtered.length }} 条 · 创作者累计到账 ¥
          {{ totalCreatorIncome.toFixed(2) }}
        </span>
        <el-button type="primary" @click="openEntry">手动录入</el-button>
      </div>

      <el-table
        :data="pagedList"
        stripe
        style="width: 100%"
        empty-text="暂无打赏记录"
      >
        <el-table-column prop="id" label="打赏单号" width="170" />
        <el-table-column label="打赏者" width="130">
          <template #default="{ row }">
            <span class="payer">{{ row.fromUser }}</span>
          </template>
        </el-table-column>
        <el-table-column label="创作者" width="130">
          <template #default="{ row }">
            <span class="creator">{{ row.toUser }}</span>
          </template>
        </el-table-column>
        <el-table-column label="打赏对象" min-width="170">
          <template #default="{ row }">
            <span v-if="row.target" class="target">{{ row.target }}</span>
            <span v-else class="target-empty">通用打赏</span>
            <span
              v-if="row.targetType === '壁纸'"
              class="hd-tag info target-tag"
              >壁纸</span
            >
          </template>
        </el-table-column>
        <el-table-column label="金额" width="180" align="right">
          <template #default="{ row }">
            <div class="amount-cell">
              <div class="amount">{{ fmtMoney(row.amount) }}</div>
              <div class="amount-split">
                平台 {{ fmtMoney(row.platformFee) }} · 创作者
                {{ fmtMoney(row.creatorIncome) }}
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="支付方式" width="120">
          <template #default="{ row }">
            <span class="hd-tag muted">{{ row.payMethod }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="time" label="打赏时间" width="150" />
        <el-table-column label="状态" width="100">
          <template #default="{ row }">
            <span class="hd-tag" :class="statusTag(row.status)">
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="110">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <el-button link type="danger" @click="removeReward(row)"
              >删除</el-button
            >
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

    <!-- 手动录入打赏 -->
    <el-dialog
      v-model="entryVisible"
      :title="editingIndex >= 0 ? '编辑打赏记录' : '手动录入打赏'"
      width="560px"
      align-center
      class="entry-dialog"
    >
      <el-form :model="entryForm" label-width="84px" class="entry-form">
        <div class="entry-grid">
          <el-form-item label="打赏单号">
            <el-input v-model="entryForm.id" />
          </el-form-item>
          <el-form-item label="打赏时间">
            <el-input v-model="entryForm.time" />
          </el-form-item>
          <el-form-item label="打赏者">
            <el-input v-model="entryForm.fromUser" />
          </el-form-item>
          <el-form-item label="创作者">
            <el-input v-model="entryForm.toUser" />
          </el-form-item>
          <el-form-item label="打赏对象">
            <el-input v-model="entryForm.target" />
          </el-form-item>
          <el-form-item label="对象类型">
            <el-select v-model="entryForm.targetType" style="width: 100%">
              <el-option label="通用打赏" value="" />
              <el-option label="壁纸" value="壁纸" />
            </el-select>
          </el-form-item>
          <el-form-item label="金额">
            <el-input-number
              v-model="entryForm.amount"
              :min="0.01"
              :precision="2"
              :step="1"
              controls-position="right"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="支付方式">
            <el-select v-model="entryForm.payMethod" style="width: 100%">
              <el-option label="微信支付" value="微信支付" />
              <el-option label="支付宝" value="支付宝" />
            </el-select>
          </el-form-item>
          <el-form-item label="状态" class="entry-span-2">
            <el-radio-group v-model="entryForm.status">
              <el-radio value="已到账">已到账</el-radio>
              <el-radio value="退款中">退款中</el-radio>
              <el-radio value="已退款">已退款</el-radio>
            </el-radio-group>
          </el-form-item>
        </div>
      </el-form>
      <template #footer>
        <el-button @click="entryVisible = false">取消</el-button>
        <el-button type="primary" @click="submitEntry">保存</el-button>
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: auto;
  background: var(--admin-panel-soft);
}

.stat-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
}

.stat-card {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 18px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.stat-icon {
  width: 44px;
  height: 44px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.stat-icon.blue {
  color: var(--admin-info);
}

.stat-icon.green {
  color: var(--admin-success);
}

.stat-icon.purple {
  color: #b087d6;
}

.stat-info .label {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.stat-info .value {
  margin-top: 2px;
  color: var(--admin-text);
  font-size: 22px;
  font-weight: 700;
}

.hd-list-card {
  padding: 18px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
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

.admin-page :deep(.el-table) {
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.admin-page :deep(.el-pagination) {
  justify-content: flex-end;
  margin-top: 12px;
}

.payer,
.amount {
  color: var(--admin-text);
  font-weight: 600;
}

.creator,
.target {
  color: var(--admin-accent);
}

.target-empty,
.amount-split {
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

.hd-tag.warning {
  color: var(--admin-warning);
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

.entry-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  column-gap: 18px;
}

.entry-span-2 {
  grid-column: 1 / -1;
}

@media (max-width: 640px) {
  .entry-grid {
    grid-template-columns: 1fr;
  }
}
</style>
