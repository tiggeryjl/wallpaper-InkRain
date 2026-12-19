<script setup>
import { reactive } from "vue";
import { ElMessage } from "element-plus";

const defaultForm = {
  registerOpen: true,
  uploadAudit: true,
  commentOpen: true,
  watermark: false,
  maxImageSize: 20,
  maxDynamicSize: 100,
};
const form = reactive({ ...defaultForm });

const save = async () => {
  try {
    // const data = await saveSiteSettingsApi({ ...form });
    ElMessage.success("基础设置已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

const reset = () => {
  Object.assign(form, defaultForm);
  ElMessage.success("已恢复默认设置");
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card">
      <div class="card-title">功能开关</div>
      <div class="switch-list">
        <div class="switch-row">
          <div>
            <div class="sw-title">开放注册</div>
            <div class="sw-desc">允许新用户注册账号</div>
          </div>
          <el-switch v-model="form.registerOpen" />
        </div>
        <div class="switch-row">
          <div>
            <div class="sw-title">上传审核</div>
            <div class="sw-desc">用户上传壁纸需审核后发布</div>
          </div>
          <el-switch v-model="form.uploadAudit" />
        </div>
        <div class="switch-row">
          <div>
            <div class="sw-title">开放评论</div>
            <div class="sw-desc">允许用户对壁纸发表评论</div>
          </div>
          <el-switch v-model="form.commentOpen" />
        </div>
        <div class="switch-row">
          <div>
            <div class="sw-title">图片水印</div>
            <div class="sw-desc">上传的壁纸自动添加站点水印</div>
          </div>
          <el-switch v-model="form.watermark" />
        </div>
      </div>

      <div class="card-title section-gap">上传限制</div>
      <div class="limit-list">
        <div class="limit-row">
          <div class="limit-copy">
            <span class="limit-label">图片</span>
            <span class="limit-desc">静态壁纸（JPG / PNG / WebP 等）</span>
          </div>
          <div class="limit-control">
            <el-input-number
              v-model="form.maxImageSize"
              :min="1"
              :max="100"
              controls-position="right"
            />
            <span class="limit-unit">MB</span>
          </div>
        </div>
        <div class="limit-row">
          <div class="limit-copy">
            <span class="limit-label">动态壁纸</span>
            <span class="limit-desc">视频 / 动态壁纸（MP4 / WebM 等）</span>
          </div>
          <div class="limit-control">
            <el-input-number
              v-model="form.maxDynamicSize"
              :min="1"
              :max="500"
              controls-position="right"
            />
            <span class="limit-unit">MB</span>
          </div>
        </div>
      </div>
      <div class="limit-actions">
        <el-button type="primary" @click="save">保存设置</el-button>
        <el-button @click="reset">恢复默认</el-button>
      </div>
    </div>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: auto;
  background: var(--admin-panel-soft);
}

.hd-card {
  padding: 18px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.card-title {
  margin-bottom: 14px;
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
}

.section-gap {
  margin-top: 24px;
}

.switch-list,
.limit-list {
  display: flex;
  flex-direction: column;
}

.switch-row,
.limit-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 14px 0;
  border-bottom: 1px solid var(--admin-border);
}

.switch-row:last-child,
.limit-row:last-child {
  border-bottom: none;
}

.sw-title,
.limit-label {
  color: var(--admin-text);
  font-size: 13px;
  font-weight: 600;
}

.sw-desc,
.limit-desc,
.limit-unit {
  color: var(--admin-text-muted);
  font-size: 11px;
}

.sw-desc {
  margin-top: 2px;
}

.limit-copy {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.limit-control {
  display: flex;
  align-items: center;
  gap: 10px;
}

.limit-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding-top: 14px;
}
</style>
