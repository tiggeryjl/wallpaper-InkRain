<script setup>
import { computed, reactive, ref } from "vue";
import { ElMessage } from "element-plus";
import Icon from "@/components/icon/Icon.vue";

const protections = ref([
  {
    key: "loginLimit",
    title: "登录失败限制",
    description: "连续登录失败后暂时锁定账号",
    enabled: true,
  },
  {
    key: "rateLimit",
    title: "接口频率限制",
    description: "限制单个 IP 每分钟的请求次数",
    enabled: true,
  },
  {
    key: "botCheck",
    title: "异常访问检测",
    description: "识别并拦截高频异常访问",
    enabled: true,
  },
  {
    key: "uploadCheck",
    title: "上传内容检测",
    description: "拦截疑似违规或恶意文件",
    enabled: false,
  },
]);

const options = reactive({
  loginAttempts: 5,
  lockMinutes: 30,
  rateLimit: 120,
});

const enabledCount = computed(
  () => protections.value.filter((item) => item.enabled).length,
);
const ipBanCount = ref(3);
const deviceBanCount = ref(2);
const todayLogCount = ref(6);

const toggleProtection = async (item) => {
  try {
    // const data = await toggleProtectionApi(item.key, item.enabled);
    ElMessage.success(item.enabled ? "防护已启用" : "防护已关闭");
  } catch {
    ElMessage.error("操作失败");
  }
};

const saveOptions = async () => {
  try {
    // const data = await saveProtectionOptionsApi({ ...options });
    ElMessage.success("防护策略已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};
</script>

<template>
  <section class="security-page">
    <div class="security-summary">
      <div class="summary-item hd-card">
        <span class="summary-icon"><Icon name="shield" :size="20" /></span>
        <div>
          <strong class="summary-ratio"
            >{{ enabledCount }}<small>/{{ protections.length }}</small></strong
          ><span>已启用防护</span>
        </div>
      </div>
      <div class="summary-item hd-card">
        <span class="summary-icon danger"><Icon name="flag" :size="20" /></span>
        <div>
          <strong>{{ ipBanCount }}</strong
          ><span>IP 封禁中</span>
        </div>
      </div>
      <div class="summary-item hd-card">
        <span class="summary-icon danger"><Icon name="user" :size="20" /></span>
        <div>
          <strong>{{ deviceBanCount }}</strong
          ><span>设备封禁中</span>
        </div>
      </div>
      <div class="summary-item hd-card">
        <span class="summary-icon"><Icon name="log" :size="20" /></span>
        <div>
          <strong>{{ todayLogCount }}</strong
          ><span>今日安全操作</span>
        </div>
      </div>
    </div>

    <div class="hd-card protection-card">
      <div class="card-title">
        网站安全防护<span class="extra">启用或关闭对应防护策略</span>
      </div>
      <div class="protection-list">
        <div v-for="item in protections" :key="item.key" class="protection-row">
          <div class="protection-copy">
            <strong>{{ item.title }}</strong>
            <span>{{ item.description }}</span>
          </div>
          <el-switch v-model="item.enabled" @change="toggleProtection(item)" />
        </div>
      </div>
    </div>

    <div class="hd-card access-card">
      <div class="card-title">
        访问限制<span class="extra">配置登录锁定与接口请求频率</span>
      </div>
      <div class="access-options">
        <div class="access-option">
          <label for="login-attempts">登录失败锁定次数</label>
          <el-input-number
            id="login-attempts"
            v-model="options.loginAttempts"
            :min="3"
            :max="20"
            controls-position="right"
          />
          <span>次</span>
        </div>
        <div class="access-option">
          <label for="lock-minutes">账号锁定时长</label>
          <el-input-number
            id="lock-minutes"
            v-model="options.lockMinutes"
            :min="1"
            :max="1440"
            controls-position="right"
          />
          <span>分钟</span>
        </div>
        <div class="access-option">
          <label for="rate-limit">单 IP 每分钟请求上限</label>
          <el-input-number
            id="rate-limit"
            v-model="options.rateLimit"
            :min="10"
            :max="10000"
            controls-position="right"
          />
          <span>次</span>
        </div>
      </div>
      <div class="access-actions">
        <el-button type="primary" @click="saveOptions">保存防护策略</el-button>
      </div>
    </div>
  </section>
</template>

<style scoped>
.security-page {
  min-height: 100%;
  padding: 18px;
  box-sizing: border-box;
  background: var(--admin-panel-soft);
}

.security-summary {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
  margin-bottom: 14px;
}

.hd-card {
  padding: 18px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.summary-item {
  display: flex;
  align-items: center;
  gap: 12px;
}

.summary-icon {
  width: 40px;
  height: 40px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  border: 1px solid var(--admin-border);
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.summary-icon.danger {
  color: var(--admin-danger);
  background: var(--admin-panel);
}

.summary-item strong {
  display: block;
  color: var(--admin-text);
  font-size: 26px;
  font-weight: 700;
  line-height: 1.1;
}

.summary-ratio small {
  font-size: 16px;
  font-weight: 400;
}

.summary-item span:last-child {
  color: var(--admin-text-muted);
  font-size: 12px;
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

.protection-card,
.access-card {
  margin-bottom: 14px;
}

.protection-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 14px 0;
  border-bottom: 1px solid var(--admin-border);
}

.protection-row:last-child {
  border-bottom: none;
}

.access-options {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  border: 1px solid var(--admin-border);
}

.access-option {
  min-width: 0;
  display: grid;
  grid-template-columns: minmax(0, 1fr) 130px auto;
  align-items: center;
  gap: 10px;
  padding: 16px;
  border-right: 1px solid var(--admin-border);
}

.access-option:last-child {
  border-right: 0;
}

.access-option :deep(.el-input-number) {
  width: 130px;
}

.protection-copy {
  display: flex;
  flex-direction: column;
  gap: 3px;
}

.protection-copy strong,
.access-option label {
  color: var(--admin-text);
  font-size: 13px;
  font-weight: 600;
}

.protection-copy span,
.access-option span {
  color: var(--admin-text-muted);
  font-size: 11px;
}

.access-actions {
  display: flex;
  justify-content: flex-end;
  padding-top: 14px;
}

@media (max-width: 900px) {
  .security-summary {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
