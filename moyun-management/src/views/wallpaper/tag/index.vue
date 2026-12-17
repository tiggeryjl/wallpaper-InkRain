<script setup>
import { computed, ref } from "vue";
import { ElMessage } from "element-plus";

const input = ref("");
const currentPage = ref(1);
const pageSize = ref(10);
const list = ref([{ id: 1, name: "4K", count: 624, hot: true }]);

const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return list.value.slice(start, start + pageSize.value);
});

const add = async () => {
  try {
    // const data = await addTagApi({ name: input.value });
    input.value = "";
    ElMessage.success("标签已添加");
  } catch {
    ElMessage.error("添加失败");
  }
};

const toggleHot = async (row) => {
  try {
    // const data = await toggleHotTagApi(row.id);
    ElMessage.success(row.hot ? "已取消热门标签" : "已设为热门标签");
  } catch {
    ElMessage.error("操作失败");
  }
};

const remove = async (id) => {
  try {
    // const data = await deleteTagApi(id);
    ElMessage.success("标签已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section class="admin-page">
    <div class="hd-card hd-list-card">
      <div class="table-toolbar">
        <el-input
          v-model="input"
          placeholder="输入新标签后回车添加"
          style="width: 280px"
          @keyup.enter="add"
        >
          <template #append>
            <el-button @click="add">添加</el-button>
          </template>
        </el-input>
        <div class="spacer"></div>
        <span style="color: var(--admin-text-muted); font-size: 12px"
          >共 {{ list.length }} 个标签</span
        >
      </div>

      <div
        class="list-scroll"
        :class="{ 'is-empty': !list.length }"
        style="display: flex; flex-wrap: wrap; gap: 12px"
      >
        <div v-if="!list.length" class="hd-empty">暂无标签</div>
        <div
          v-for="t in pagedList"
          :key="t.id"
          class="tag-chip"
          :class="{ hot: t.hot }"
        >
          <span class="tag-name">{{ t.name }}</span>
          <span class="tag-count">{{ t.count }}</span>
          <a
            class="tag-act"
            @click="toggleHot(t)"
            :title="t.hot ? '取消热门' : '设为热门'"
          >
            {{ t.hot ? "★" : "☆" }}
          </a>
          <a class="tag-act danger" @click="remove(t.id)" title="删除">✕</a>
        </div>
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
  flex-shrink: 0;
  margin-bottom: 14px;
}

.spacer {
  flex: 1;
}

.list-scroll {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  align-content: flex-start;
}

.hd-empty {
  width: 100%;
  padding: 32px 0;
  color: var(--admin-text-muted);
  text-align: center;
}

.tag-chip {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  padding: 6px 12px;
  border: 1px solid var(--admin-border);
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
  font-size: 13px;
}

.tag-chip.hot {
  border-color: var(--admin-accent-line);
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.tag-count {
  padding: 1px 7px;
  color: var(--admin-text-muted);
  background: var(--admin-hover);
  font-size: 11px;
}

.tag-act {
  color: var(--admin-text-muted);
  cursor: pointer;
}

.tag-act:hover {
  color: var(--admin-accent);
}

.tag-act.danger:hover {
  color: var(--admin-danger);
}

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}
</style>
