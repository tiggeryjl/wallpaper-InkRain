<script setup>
import { computed, ref } from "vue";
import { useRouter } from "vue-router";
import { ElMessage } from "element-plus";

const router = useRouter();
const keyword = ref("");
const categoryFilter = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const categories = [{ name: "风景" }];

const imageSet = (seed) =>
  Array.from(
    { length: 12 },
    (_, index) => `https://picsum.photos/seed/${seed}-${index + 1}/480/300`,
  );

const rows = ref([
  {
    id: 1,
    title: "山野清晨",
    category: "风景",
    content: "分享一组很喜欢的山野晨雾壁纸，适合安静的桌面。",
    author: "山间月",
    status: "已发布",
    images: imageSet("community-mountain"),
    time: "2026-12-16 10:20",
  },
]);

const list = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.title.toLowerCase().includes(query) &&
      !item.content.toLowerCase().includes(query)
    ) {
      return false;
    }
    return !categoryFilter.value || item.category === categoryFilter.value;
  }),
);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const detailVisible = ref(false);
const detail = ref(null);
const editVisible = ref(false);
const editingId = ref(null);
const tableRef = ref(null);
const selectedRows = ref([]);
const editForm = ref({
  title: "",
  category: "",
  content: "",
});

const reset = () => {
  keyword.value = "";
  categoryFilter.value = "";
  currentPage.value = 1;
};

const goUpload = () => {
  // router.push("/upload");
  ElMessage.success("需跳转上传页");
};

const openDetail = (row) => {
  detail.value = row;
  detailVisible.value = true;
};

const scrollImages = (event, direction) => {
  const strip = event.currentTarget
    .closest(".cm-image-box")
    ?.querySelector(".cm-strip");
  if (!strip) return;
  strip.scrollBy({
    left: direction * Math.max(160, strip.clientWidth * 0.8),
    behavior: "smooth",
  });
};

const openEdit = (row) => {
  editingId.value = row.id;
  editForm.value = {
    title: row.title,
    category: row.category,
    content: row.content,
  };
  editVisible.value = true;
};

const saveEdit = async () => {
  try {
    // const data = await updateCommunityPostApi(editingId.value, editForm.value);
    editVisible.value = false;
    ElMessage.success("社区内容已保存");
  } catch {
    ElMessage.error("保存失败");
  }
};

const removePost = async (row) => {
  try {
    // const data = await deleteCommunityPostApi(row.id);
    ElMessage.success("社区内容已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const onSelectionChange = (rows) => {
  selectedRows.value = rows;
};

const batchRemove = async () => {
  try {
    // const data = await batchDeleteCommunityPostApi(selectedRows.value.map((row) => row.id));
    ElMessage.success(`已删除 ${selectedRows.value.length} 条社区内容`);
    tableRef.value?.clearSelection();
  } catch {
    ElMessage.error("批量删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索标题 / 内容"
          style="width: 240px"
          clearable
        />
        <el-select
          v-model="categoryFilter"
          placeholder="全部分类"
          clearable
          style="width: 140px"
        >
          <el-option
            v-for="c in categories"
            :key="c.name"
            :label="c.name"
            :value="c.name"
          />
        </el-select>
        <el-button @click="reset">重置</el-button>
        <div class="spacer"></div>
        <span style="color: var(--admin-text-muted); font-size: 12px"
          >共 {{ list.length }} 条</span
        >
        <el-button :disabled="!selectedRows.length" @click="batchRemove">
          批量删除
        </el-button>
        <el-button type="primary" @click="goUpload">＋ 上传壁纸</el-button>
      </div>

      <el-table
        ref="tableRef"
        :data="pagedList"
        stripe
        style="width: 100%"
        @selection-change="onSelectionChange"
      >
        <el-table-column type="selection" width="48" />
        <el-table-column prop="title" label="标题" width="140" align="center" />
        <el-table-column
          prop="category"
          label="分类"
          width="80"
          align="center"
        />
        <el-table-column
          prop="author"
          label="作者"
          width="110"
          align="center"
        />

        <el-table-column label="内容" min-width="100" align="center">
          <template #default="{ row }">
            <div class="cm-content">{{ row.content }}</div>
          </template>
        </el-table-column>
        <el-table-column label="壁纸" min-width="140" align="center">
          <template #default="{ row }">
            <div v-if="row.images && row.images.length" class="cm-image-box">
              <button
                class="cm-scroll-btn"
                type="button"
                aria-label="向前滚动"
                @click.stop="scrollImages($event, -1)"
              >
                ‹
              </button>
              <div class="cm-strip">
                <div
                  v-for="(img, index) in row.images"
                  :key="index"
                  class="cm-strip-item"
                >
                  <el-image
                    :src="img"
                    :preview-src-list="row.images"
                    :initial-index="index"
                    fit="cover"
                    preview-teleported
                    hide-on-click-modal
                  />
                </div>
              </div>
              <button
                class="cm-scroll-btn"
                type="button"
                aria-label="向后滚动"
                @click.stop="scrollImages($event, 1)"
              >
                ›
              </button>
            </div>
            <span v-else class="cm-none">—</span>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="100" align="center">
          <template #default="{ row }">
            <span class="cm-status">{{ row.status }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="time" label="时间" width="165" align="center" />
        <el-table-column label="操作" width="160" align="center">
          <template #default="{ row }">
            <a class="hd-link" @click="openEdit(row)">编辑</a>
            <a class="hd-link" @click="openDetail(row)">查看</a>
            <a class="hd-link danger" @click="removePost(row)">删除</a>
          </template>
        </el-table-column>
        <template v-if="pagedList.length == 0">
          <div class="hd-empty">暂无社区发布内容</div>
        </template>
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
      v-model="detailVisible"
      title="社区内容详情"
      width="640px"
      align-center
    >
      <template v-if="detail">
        <el-form label-width="72px">
          <el-form-item label="标题">
            <span class="cm-detail-text">{{ detail.title }}</span>
          </el-form-item>
          <el-form-item label="分类">
            <span class="cm-detail-text">{{ detail.category || "—" }}</span>
          </el-form-item>
          <el-form-item label="时间">
            <span class="cm-detail-text">{{ detail.time }}</span>
          </el-form-item>
          <el-form-item label="内容">
            <div class="cm-detail-content">{{ detail.content || "—" }}</div>
          </el-form-item>
          <el-form-item label="壁纸">
            <div
              v-if="detail.images && detail.images.length"
              class="cm-detail-grid"
            >
              <el-image
                v-for="(img, index) in detail.images.slice(0, 9)"
                :key="index"
                class="cm-detail-item"
                :src="img"
                :preview-src-list="detail.images"
                :initial-index="index"
                fit="cover"
                preview-teleported
                hide-on-click-modal
              />
            </div>
            <span v-else class="cm-none">—</span>
          </el-form-item>
        </el-form>
      </template>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>

    <el-dialog
      v-model="editVisible"
      title="编辑社区内容"
      width="620px"
      align-center
      class="cm-publish-dialog"
    >
      <div class="cm-publish">
        <div class="cm-field">
          <label class="cm-label">标题</label>
          <el-input v-model="editForm.title" maxlength="60" show-word-limit />
        </div>
        <div class="cm-field">
          <label class="cm-label">分类</label>
          <el-select v-model="editForm.category" style="width: 100%">
            <el-option
              v-for="c in categories"
              :key="c.name"
              :label="c.name"
              :value="c.name"
            />
          </el-select>
        </div>
        <div class="cm-field">
          <label class="cm-label">内容</label>
          <el-input
            v-model="editForm.content"
            type="textarea"
            :rows="3"
            maxlength="500"
            show-word-limit
            resize="none"
          />
        </div>
      </div>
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

.hd-list-card :deep(.el-table) {
  flex: 1;
  min-height: 0;
  --el-table-bg-color: var(--admin-panel-soft);
  --el-table-tr-bg-color: var(--admin-panel-soft);
  --el-table-header-bg-color: var(--admin-panel-hover);
  --el-table-row-hover-bg-color: var(--admin-hover);
  --el-fill-color-lighter: var(--admin-panel-hover);
}

.hd-list-card :deep(.el-table td.el-table__cell) {
  padding: 18px 0;
}

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}

.cm-content {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.cm-status {
  color: var(--admin-success);
  font-size: 12px;
}

.cm-image-box {
  position: relative;
  display: flex;
  align-items: center;
}

.cm-scroll-btn {
  position: absolute;
  top: 0;
  z-index: 2;
  width: 40px;
  height: 56px;
  display: grid;
  place-items: center;
  padding: 0;
  border: 0;
  color: #fff;
  background: rgba(0, 0, 0, 0.42);
  cursor: pointer;
  opacity: 0;
  transition: opacity 0.18s ease;
}

.cm-scroll-btn:first-child {
  left: 0;
}

.cm-scroll-btn:last-child {
  right: 0;
}

.cm-image-box:hover .cm-scroll-btn,
.cm-image-box:focus-within .cm-scroll-btn {
  opacity: 1;
}

.cm-strip {
  display: flex;
  gap: 4px;
  width: 100%;
  overflow-x: auto;
  scroll-behavior: smooth;
  scrollbar-width: none;
}

.cm-strip::-webkit-scrollbar {
  display: none;
}

.cm-strip-item {
  position: relative;
  flex: 0 0 80px;
  width: 80px;
  height: 56px;
}

.cm-strip-item :deep(.el-image) {
  width: 100%;
  height: 100%;
}

.cm-none {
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

.hd-empty {
  padding: 32px 0;
  color: var(--admin-text-muted);
  text-align: center;
}

.cm-detail-text,
.cm-detail-content {
  color: var(--admin-text-secondary);
  line-height: 1.7;
  white-space: pre-wrap;
}

.cm-detail-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 8px;
  width: 100%;
}

.cm-detail-item {
  width: 100%;
  aspect-ratio: 4 / 3;
}

.cm-publish {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.cm-field {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.cm-label {
  color: var(--admin-text-secondary);
  font-size: 13px;
}
</style>
