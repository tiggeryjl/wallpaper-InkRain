<script setup>
import { computed, ref } from "vue";
import { useRouter } from "vue-router";
import { ElMessage } from "element-plus";

const router = useRouter();
const keyword = ref("");
const sourceFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const detailVisible = ref(false);
const detailItem = ref(null);

const sourceOptions = [
  { value: "wallpaper", label: "壁纸管理" },
  { value: "community", label: "社区管理" },
  { value: "user", label: "用户管理" },
  { value: "comment", label: "评论审核" },
  { value: "notice", label: "公告管理" },
];

const recycleItems = ref([
  {
    id: 1,
    title: "旧版海岸日落壁纸",
    description: "已下架的壁纸投稿记录",
    source: "wallpaper",
    sourceLabel: "壁纸管理",
    sourcePath: "/wallpaper",
    deletedAt: "2026-12-19T09:20:00",
    content: "用户投稿的海岸日落壁纸，因重复上传被删除。",
    images: ["https://picsum.photos/seed/recycle-01/480/300"],
  },
]);

const filtered = computed(() =>
  recycleItems.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.title.toLowerCase().includes(query) &&
      !item.description.toLowerCase().includes(query) &&
      !item.sourceLabel.toLowerCase().includes(query)
    ) {
      return false;
    }
    return !sourceFilter.value || item.source === sourceFilter.value;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return filtered.value.slice(start, start + pageSize.value);
});

const detailFields = computed(() => {
  if (!detailItem.value) return [];
  return [
    { key: "title", label: "标题", value: detailItem.value.title, images: [] },
    {
      key: "content",
      label: "内容",
      value: detailItem.value.content,
      images: [],
    },
    {
      key: "images",
      label: "图片",
      value: "",
      images: detailItem.value.images || [],
    },
  ];
});

const formatTime = (value) => value.replace("T", " ").slice(0, 16);

const openDetail = (row) => {
  detailItem.value = row;
  detailVisible.value = true;
};

const restore = async (row) => {
  try {
    // const data = await restoreRecycleItemApi(row.id);
    ElMessage.success("内容已还原");
  } catch {
    ElMessage.error("还原失败");
  }
};

const remove = async (row) => {
  try {
    // const data = await deleteRecycleItemApi(row.id);
    ElMessage.success("内容已彻底删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const clearAll = async () => {
  try {
    // const data = await clearRecycleBinApi();
    ElMessage.success("回收站已清空");
  } catch {
    ElMessage.error("清空失败");
  }
};
</script>

<template>
  <section class="admin-page recycle-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索内容、来源或描述"
          clearable
          class="recycle-search"
        />
        <el-select
          v-model="sourceFilter"
          placeholder="全部来源"
          clearable
          style="width: 160px"
        >
          <el-option
            v-for="item in sourceOptions"
            :key="item.value"
            :label="item.label"
            :value="item.value"
          />
        </el-select>
        <div class="spacer"></div>
        <span class="recycle-total"
          >共 {{ recycleItems.length }} 条已删除内容</span
        >
        <el-button :disabled="!recycleItems.length" @click="clearAll"
          >清空回收站</el-button
        >
      </div>

      <el-table
        :data="pagedList"
        stripe
        style="width: 100%"
        empty-text="回收站暂无内容"
      >
        <el-table-column label="已删除内容" min-width="240">
          <template #default="{ row }">
            <div class="recycle-item-title">{{ row.title }}</div>
            <div v-if="row.description" class="recycle-item-desc">
              {{ row.description }}
            </div>
          </template>
        </el-table-column>
        <el-table-column label="原来源" width="150">
          <template #default="{ row }">
            <a class="hd-link" @click="router.push(row.sourcePath)">{{
              row.sourceLabel
            }}</a>
          </template>
        </el-table-column>
        <el-table-column label="删除时间" width="180">
          <template #default="{ row }">{{
            formatTime(row.deletedAt)
          }}</template>
        </el-table-column>
        <el-table-column label="操作" width="250" fixed="right">
          <template #default="{ row }">
            <a class="hd-link" @click="restore(row)">还原</a>
            <a class="hd-link" @click="openDetail(row)">查看详情</a>
            <a class="hd-link danger" @click="remove(row)">彻底删除</a>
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

    <el-dialog
      v-model="detailVisible"
      title="已删除内容详情"
      width="720px"
      align-center
      class="recycle-detail-dialog"
    >
      <div v-if="detailItem" class="recycle-detail">
        <div class="recycle-detail-meta">
          <span>来源：{{ detailItem.sourceLabel }}</span>
          <span>删除时间：{{ formatTime(detailItem.deletedAt) }}</span>
        </div>
        <dl class="recycle-detail-list">
          <div
            v-for="field in detailFields"
            :key="field.key"
            class="recycle-detail-row"
          >
            <dt>{{ field.label }}</dt>
            <dd>
              <div
                v-if="field.images.length"
                class="recycle-detail-images"
                :class="{ compact: field.images.length > 3 }"
              >
                <el-image
                  v-for="(image, index) in field.images"
                  :key="`${field.key}-${index}`"
                  :src="image"
                  :alt="`${detailItem.title} ${index + 1}`"
                  :preview-src-list="field.images"
                  :initial-index="index"
                  fit="contain"
                  preview-teleported
                >
                  <template #error
                    ><div class="recycle-image-error">
                      图片加载失败
                    </div></template
                  >
                </el-image>
              </div>
              <span v-else>{{ field.value || "—" }}</span>
            </dd>
          </div>
        </dl>
      </div>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
        <el-button
          v-if="detailItem"
          type="primary"
          @click="
            restore(detailItem);
            detailVisible = false;
          "
          >还原内容</el-button
        >
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  overflow: hidden;
  background: var(--admin-panel-soft);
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

.recycle-search {
  width: 280px;
}

.recycle-total {
  color: var(--admin-text-muted);
  font-size: 12px;
}

.recycle-page :deep(.el-table) {
  flex: 1;
  min-height: 0;
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.recycle-page :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}

.recycle-item-title {
  color: var(--admin-text);
  font-weight: 600;
}

.recycle-item-desc {
  margin-top: 3px;
  color: var(--admin-text-muted);
  font-size: 11px;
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

.recycle-detail-meta {
  display: flex;
  gap: 18px;
  padding-bottom: 12px;
  color: var(--admin-text-muted);
  font-size: 12px;
  border-bottom: 1px solid var(--admin-border);
}

.recycle-detail-row {
  display: grid;
  grid-template-columns: 70px minmax(0, 1fr);
  gap: 12px;
  padding: 12px 0;
}

.recycle-detail-row dt {
  color: var(--admin-text-muted);
}

.recycle-detail-row dd {
  margin: 0;
  color: var(--admin-text-secondary);
}

.recycle-detail-images {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px;
}

.recycle-detail-images :deep(.el-image) {
  width: 100%;
  height: 140px;
}

.recycle-image-error {
  display: grid;
  place-items: center;
  width: 100%;
  height: 100%;
  color: var(--admin-text-muted);
  background: var(--admin-panel-hover);
  font-size: 12px;
}
</style>
