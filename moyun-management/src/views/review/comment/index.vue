<script setup>
import { computed, ref } from "vue";
import { useRoute } from "vue-router";
import { ElMessage } from "element-plus";

const route = useRoute();
const keyword = ref(route.query.q || "");
const statusFilter = ref(route.query.status || "");
const currentPage = ref(1);
const pageSize = ref(10);
const statusOptions = ["待审核", "正常", "未通过", "已隐藏"];
const statusTag = (status) => {
  if (status === "正常") return "success";
  if (status === "待审核") return "warning";
  return "danger";
};

const rows = ref([
  {
    id: 201,
    user: "星野",
    target: "雾隐山谷",
    content: "这张壁纸的色彩很舒服，锁屏和桌面都很适合。",
    status: "待审核",
    likes: 128,
    time: "2 分钟前",
  },
]);

const list = computed(() =>
  rows.value.filter((item) => {
    const query = keyword.value.trim().toLowerCase();
    if (
      query &&
      !item.content.toLowerCase().includes(query) &&
      !item.user.toLowerCase().includes(query)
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

const approveComment = async (row) => {
  try {
    // const data = await approveCommentApi(row.id);
    ElMessage.success("评论审核通过");
  } catch {
    ElMessage.error("审核失败");
  }
};

const rejectComment = async (row) => {
  try {
    // const data = await rejectCommentApi(row.id);
    ElMessage.success("评论已驳回");
  } catch {
    ElMessage.error("审核失败");
  }
};

const toggleHide = async (row) => {
  try {
    // const data = await toggleCommentHideApi(row.id);
    ElMessage.success(row.status === "正常" ? "评论已隐藏" : "评论已恢复");
  } catch {
    ElMessage.error("操作失败");
  }
};

const removeComment = async (row) => {
  try {
    // const data = await deleteCommentApi(row.id);
    ElMessage.success("评论已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="keyword"
          placeholder="搜索评论内容 / 用户"
          style="width: 260px"
          clearable
        />
        <el-select
          v-model="statusFilter"
          placeholder="全部状态"
          clearable
          style="width: 140px"
        >
          <el-option
            v-for="status in statusOptions"
            :key="status"
            :label="status"
            :value="status"
          />
        </el-select>
        <div class="spacer"></div>
        <span class="list-count">共 {{ list.length }} 条</span>
      </div>

      <div class="comment-list">
        <div
          v-for="item in pagedList"
          :key="item.id"
          class="comment-item"
          :class="{
            hidden: item.status === '已隐藏' || item.status === '未通过',
          }"
        >
          <div class="avatar">{{ item.user.slice(0, 1) }}</div>
          <div class="comment-body">
            <div class="comment-meta">
              <strong>{{ item.user }}</strong>
              <span class="target">评论于 {{ item.target }}</span>
              <span>{{ item.time }}</span>
              <span class="status-tag" :class="statusTag(item.status)">
                <i></i>{{ item.status }}
              </span>
            </div>
            <p>{{ item.content }}</p>
            <div class="comment-foot">
              <span>赞 {{ item.likes }}</span>
              <div>
                <template v-if="item.status === '待审核'">
                  <a class="action-link" @click="approveComment(item)">通过</a>
                  <a class="action-link danger" @click="rejectComment(item)"
                    >驳回</a
                  >
                </template>
                <a v-else class="action-link" @click="toggleHide(item)">
                  {{ item.status === "正常" ? "隐藏" : "恢复" }}
                </a>
                <a class="action-link danger" @click="removeComment(item)"
                  >删除</a
                >
              </div>
            </div>
          </div>
        </div>
        <div v-if="!list.length" class="empty">暂无评论</div>
      </div>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        layout="sizes, prev, pager, next, jumper, total"
        :total="list.length"
        :page-sizes="[10, 20, 50, 100]"
      />
    </div>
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

.comment-list {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
}

.comment-item {
  display: flex;
  gap: 12px;
  padding: 14px 0;
  border-bottom: 1px solid var(--admin-border);
}

.comment-item:last-child {
  border-bottom: none;
}

.avatar {
  width: 38px;
  height: 38px;
  display: grid;
  place-items: center;
  flex-shrink: 0;
  color: #1a1408;
  background: linear-gradient(135deg, var(--admin-accent), #8a6d3b);
  font-weight: 700;
}

.comment-body {
  flex: 1;
  min-width: 0;
}

.comment-meta {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  font-size: 12px;
}

.comment-meta strong {
  color: var(--admin-text);
}

.comment-meta span {
  color: var(--admin-text-muted);
}

.comment-meta .target {
  color: var(--admin-accent);
}

.comment-meta .status-tag {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  margin-left: auto;
}

.status-tag i {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: currentColor;
}

.status-tag.success {
  color: var(--admin-success);
}

.status-tag.warning {
  color: var(--admin-warning);
}

.status-tag.danger {
  color: var(--admin-danger);
}

.comment-body p {
  margin: 6px 0;
  color: var(--admin-text-secondary);
  font-size: 13px;
  line-height: 1.6;
}

.comment-item.hidden .comment-body p {
  opacity: 0.6;
}

.comment-foot {
  display: flex;
  align-items: center;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.comment-foot > div {
  margin-left: auto;
}

.action-link {
  margin-left: 12px;
  color: var(--admin-accent);
  cursor: pointer;
}

.action-link.danger {
  color: var(--admin-danger);
}

.empty {
  padding: 40px 0;
  color: var(--admin-text-muted);
  font-size: 13px;
  text-align: center;
}

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}
</style>
