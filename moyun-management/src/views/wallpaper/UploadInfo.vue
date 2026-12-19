<script setup>
import { reactive, ref } from "vue";
import { useRouter } from "vue-router";
import { ElMessage } from "element-plus";

const router = useRouter();
const categories = [{ name: "风景" }];
const form = reactive({
  title: "",
  category: "",
  content: "",
});
const fileList = ref([]);
const submitting = ref(false);

const backCommunity = () => {
  router.push("/community");
};

const handleExceed = () => {
  ElMessage.warning("最多上传 9 张壁纸");
};

const submit = async () => {
  if (!form.title.trim()) {
    ElMessage.warning("请输入帖子标题");
    return;
  }
  if (!form.category) {
    ElMessage.warning("请选择帖子分类");
    return;
  }
  if (!form.content.trim()) {
    ElMessage.warning("请输入帖子内容");
    return;
  }
  if (!fileList.value.length) {
    ElMessage.warning("请至少上传一张壁纸");
    return;
  }

  submitting.value = true;
  try {
    // const data = await publishCommunityPostApi(payload);
    ElMessage.success("帖子发布成功");
    router.push("/community");
  } catch {
    ElMessage.error("帖子发布失败");
  } finally {
    submitting.value = false;
  }
};
</script>

<template>
  <section class="admin-page upload-info-page">
    <div>
      <div class="page-head">
        <div>
          <h1>发布帖子</h1>
          <p>填写社区帖子信息并上传对应壁纸</p>
        </div>
        <el-button @click="backCommunity">返回社区</el-button>
      </div>

      <el-form :model="form" label-position="top">
        <div class="form-grid">
          <span>标题</span>
          <el-input
            class="title-input"
            v-model="form.title"
            maxlength="60"
            show-word-limit
            placeholder="请输入帖子标题"
          />

          <span>分类</span>
          <el-select
            class="category-select"
            v-model="form.category"
            placeholder="请选择分类"
          >
            <el-option
              v-for="item in categories"
              :key="item.name"
              :label="item.name"
              :value="item.name"
            />
          </el-select>

          <span>内容</span>
          <el-input
            class="content-input"
            v-model="form.content"
            type="textarea"
            :rows="6"
            maxlength="500"
            show-word-limit
            resize="none"
            placeholder="请输入帖子内容"
          />

          <span>壁纸</span>
          <div class="upload-wrap">
            <el-upload
              v-model:file-list="fileList"
              action="#"
              accept="image/*"
              list-type="picture-card"
              multiple
              :auto-upload="false"
              :limit="9"
              :on-exceed="handleExceed"
            >
              <div class="upload-trigger">
                <strong>＋</strong>
                <span>上传壁纸</span>
              </div>
            </el-upload>
            <p class="upload-tip">最多上传 9 张壁纸，支持常见图片格式</p>
          </div>
        </div>
      </el-form>

      <div class="form-actions">
        <el-button @click="backCommunity">取消</el-button>
        <el-button type="primary" :loading="submitting" @click="submit">
          发布帖子
        </el-button>
      </div>
    </div>
  </section>
</template>

<style scoped>
.upload-info-page {
  flex: 1;
  min-height: 0;
  padding: 18px;
  overflow-y: auto;
  background: var(--admin-panel-soft);
}

.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding-bottom: 18px;
  margin-bottom: 20px;
  border-bottom: 1px solid var(--admin-border);
}

.page-head h1 {
  color: var(--admin-text);
  font-size: 18px;
  font-weight: 600;
}

.page-head p {
  margin-top: 5px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.form-grid {
  display: grid;
  grid-template-columns: 84px minmax(0, 1fr);
  align-items: start;
  gap: 18px 14px;
}

.form-grid > span {
  color: var(--admin-text-secondary);
  font-size: 13px;
  font-weight: 600;
  line-height: 40px;
}

.form-grid > .el-input,
.form-grid > .el-select {
  min-width: 0;
}

.title-input {
  max-width: 680px;
}

.category-select {
  max-width: 260px;
}

.title-input :deep(.el-input__wrapper),
.category-select :deep(.el-select__wrapper) {
  min-height: 40px;
  padding: 0 13px;
  box-shadow: 0 0 0 1px var(--admin-border) inset;
  transition: box-shadow 0.18s ease;
}

.title-input :deep(.el-input__wrapper:hover),
.category-select :deep(.el-select__wrapper:hover) {
  box-shadow: 0 0 0 1px var(--admin-border-strong) inset;
}

.title-input :deep(.el-input__wrapper.is-focus),
.category-select :deep(.el-select__wrapper.is-focused) {
  box-shadow:
    0 0 0 1px var(--admin-accent) inset,
    0 0 0 3px var(--admin-accent-soft);
}

.title-input :deep(.el-input__inner) {
  color: var(--admin-text);
}

.category-select :deep(.el-select__selected-item) {
  color: var(--admin-text);
}

.content-input :deep(.el-textarea__inner) {
  min-height: 160px !important;
  line-height: 1.8;
}

.upload-wrap {
  min-height: 150px;
  padding: 14px;
  border: 1px dashed var(--admin-border-strong);
  background: var(--admin-panel-hover);
}

.upload-trigger {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 4px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.upload-trigger strong {
  color: var(--admin-accent);
  font-size: 22px;
  line-height: 1;
}

.upload-wrap :deep(.el-upload-list--picture-card) {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.upload-wrap :deep(.el-upload--picture-card),
.upload-wrap :deep(.el-upload-list--picture-card .el-upload-list__item) {
  width: 100px;
  height: 100px;
  margin: 0;
  border-color: var(--admin-border-strong);
  border-radius: 0;
  background: var(--admin-panel-soft);
}

.upload-wrap :deep(.el-upload--picture-card:hover) {
  border-color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.upload-wrap :deep(.el-upload-list__item-thumbnail) {
  object-fit: cover;
}

.upload-tip {
  margin-top: 12px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.form-actions {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  padding-top: 18px;
  border-top: 1px solid var(--admin-border);
}

@media (max-width: 640px) {
  .upload-info-page {
    padding: 12px;
  }

  .form-grid {
    grid-template-columns: 1fr;
    gap: 10px;
  }

  .form-grid > span {
    line-height: 1.4;
  }

  .title-input,
  .category-select {
    max-width: none;
  }

  .upload-wrap {
    min-height: 140px;
  }
}
</style>
