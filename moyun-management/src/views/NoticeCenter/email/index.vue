<script setup>
import { computed, nextTick, onMounted, ref, watch } from "vue";
import { ElMessage } from "element-plus";
import { currentTheme } from "@/utils/theme";

const siteName = "墨云壁纸";
const users = [
  { name: "星野", email: "xingye@example.com" },
  { name: "山间木", email: "shanjianmu@example.com" },
  { name: "云栖", email: "yunqi@example.com" },
];
const recipientOptions = computed(() =>
  users.map((user) => ({
    value: user.email,
    label: `${user.name}（${user.email}）`,
  })),
);

const recipients = ref([]);
const subject = ref("");
const content = ref("");
const templateId = ref(null);
const sending = ref(false);
const recipientSelectRef = ref(null);
const bodyRef = ref(null);
const previewFrameRef = ref(null);

const onRecipientsChange = () => {
  recipientSelectRef.value?.blur?.();
};

const mailVariables = [
  { key: "{用户名}", desc: "收件人用户名" },
  { key: "{站点名称}", desc: "站点名称" },
  { key: "{壁纸名称}", desc: "相关壁纸标题" },
  { key: "{审核结果}", desc: "审核结论或违规原因" },
  { key: "{到期时间}", desc: "封禁到期或解除时间" },
];
const mailScenes = ["审核通知", "违规处理", "账号安全", "运营通知"];

const mailTemplates = ref([
  {
    id: 1,
    name: "壁纸审核驳回",
    scene: "审核通知",
    subject: "【{站点名称}】审核通知",
    content:
      "您好，{用户名}：\n\n您投稿的壁纸《{壁纸名称}》暂未通过审核，主要原因是：{审核结果}。\n\n调整清晰度与构图后可以重新上传。\n\n——{站点名称} 内容审核组",
    updatedAt: "2026-12-12 10:20",
  },
  {
    id: 2,
    name: "壁纸下架通知",
    scene: "违规处理",
    subject: "【{站点名称}】违规处理通知",
    content:
      "您好，{用户名}：\n\n您上传的壁纸《{壁纸名称}》不符合社区规范，已作下架处理，具体原因：{审核结果}。\n\n——{站点名称} 内容审核组",
    updatedAt: "2026-12-12 10:24",
  },
  {
    id: 3,
    name: "账号封禁通知",
    scene: "账号安全",
    subject: "【{站点名称}】账号安全通知",
    content:
      "您好，{用户名}：\n\n您的账号因违反社区规范，已限制部分功能，解除时间：{到期时间}。\n\n——{站点名称} 安全管理组",
    updatedAt: "2026-12-12 10:28",
  },
]);

const selectedTemplate = computed(
  () =>
    mailTemplates.value.find((item) => item.id === templateId.value) || null,
);

const firstRecipient = computed(() => {
  const email = recipients.value[0];
  if (!email) return null;
  return (
    users.find((user) => user.email === email) || { name: email.split("@")[0] }
  );
});

const previewContext = computed(() => ({
  "{用户名}": firstRecipient.value?.name || "示例用户",
  "{站点名称}": siteName,
  "{壁纸名称}": firstRecipient.value ? "雾隐山岚" : "示例壁纸",
  "{审核结果}": "画面存在明显噪点，未达到收录标准",
  "{到期时间}": "2026-12-31 23:59",
}));

const applyVariables = (text, context) =>
  Object.entries(context).reduce(
    (result, [key, value]) => result.split(key).join(value),
    text || "",
  );

const previewSubject = computed(
  () => applyVariables(subject.value, previewContext.value) || "（未填写主题）",
);

const getPreviewTheme = () => {
  const theme =
    document.documentElement.getAttribute("data-theme") === "light"
      ? "light"
      : "dark";
  const styles = getComputedStyle(document.documentElement);

  return {
    theme,
    background:
      styles.getPropertyValue("--admin-panel-hover").trim() || "#1d222c",
    color: styles.getPropertyValue("--admin-text").trim() || "#e8e6e1",
  };
};

const escapeHtml = (text) =>
  String(text)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;");

const previewHtml = computed(() => {
  const text =
    applyVariables(content.value, previewContext.value) || "（未填写正文）";
  const { theme, background, color } = getPreviewTheme();
  const body = text
    .split("\n")
    .map((line) => `<p>${escapeHtml(line) || "&nbsp;"}</p>`)
    .join("");
  return `<!doctype html><html style="background:${background};color-scheme:${theme}"><body style="margin:0;padding:24px;background:${background};color:${color};font:14px/1.8 -apple-system,BlinkMacSystemFont,'Segoe UI','PingFang SC','Microsoft YaHei',sans-serif;">${body}</body></html>`;
});

const syncPreviewTheme = () => {
  const frame = previewFrameRef.value;
  const root = frame?.contentDocument?.documentElement;
  const body = frame?.contentDocument?.body;
  if (!root || !body) return;

  const { theme, background, color } = getPreviewTheme();
  root.style.background = background;
  root.style.colorScheme = theme;
  body.style.background = background;
  body.style.color = color;
};

watch(currentTheme, syncPreviewTheme, { flush: "sync" });

const isSignatureLine = (line) => /^\s*(——|--)/.test(line);

let bodyRendered = "";

const renderBody = () => {
  if (!bodyRef.value) return;
  bodyRendered = content.value;
  bodyRef.value.innerHTML = content.value
    .split("\n")
    .map(
      (line) =>
        `<div class="body-line${isSignatureLine(line) ? " is-signature" : ""}">${escapeHtml(line) || "<br>"}</div>`,
    )
    .join("");
};

const syncBody = () => {
  if (!bodyRef.value) return;
  const nextContent = bodyRef.value.innerText.replace(/\n$/, "");
  bodyRendered = nextContent;
  content.value = nextContent;
  Array.from(bodyRef.value.children).forEach((line) => {
    line.classList.toggle(
      "is-signature",
      isSignatureLine(line.innerText.trim()),
    );
  });
};

const focusBodyEnd = () => {
  if (!bodyRef.value) return;
  bodyRef.value.focus();
  const range = document.createRange();
  range.selectNodeContents(bodyRef.value);
  range.collapse(false);
  const selection = window.getSelection();
  selection.removeAllRanges();
  selection.addRange(range);
};

watch(content, (value) => {
  if (value !== bodyRendered) nextTick(renderBody);
});

onMounted(renderBody);

const applyTemplate = (id) => {
  const template = mailTemplates.value.find((item) => item.id === id);
  if (!template) return;
  templateId.value = id;
  subject.value = template.subject;
  bodyRendered = template.content;
  content.value = template.content;
  nextTick(renderBody);
  ElMessage.success(`已使用话术「${template.name}」`);
};

const insertVariable = (key) => {
  const editor = bodyRef.value;
  const selection = window.getSelection();
  const inEditor =
    editor &&
    selection &&
    selection.rangeCount > 0 &&
    editor.contains(selection.anchorNode);

  if (editor && inEditor) {
    const range = selection.getRangeAt(0);
    range.deleteContents();
    const node = document.createTextNode(key);
    range.insertNode(node);
    range.setStartAfter(node);
    range.collapse(true);
    selection.removeAllRanges();
    selection.addRange(range);
    syncBody();
    return;
  }

  const nextContent = `${content.value}${key}`;
  bodyRendered = nextContent;
  content.value = nextContent;
  nextTick(() => {
    renderBody();
    focusBodyEnd();
  });
};

const resetCompose = () => {
  recipients.value = [];
  subject.value = "";
  content.value = "";
  templateId.value = null;
};

const nowText = () =>
  new Date().toLocaleString("zh-CN", { hour12: false }).replace(/\//g, "-");

const renderForRecipient = (email, text) => {
  const user = users.find((item) => item.email === email);
  return applyVariables(text, {
    "{用户名}": user?.name || email.split("@")[0],
    "{站点名称}": siteName,
  });
};

const mailRecords = ref([
  {
    id: 1,
    recipients: ["xingye@example.com"],
    subject: "【墨云壁纸】审核通知",
    content: "您好，星野：您的壁纸已通过审核。",
    templateName: "壁纸审核通过",
    operator: "管理员",
    time: "2026-12-20 10:20",
    status: "发送成功",
    failReason: "",
  },
  {
    id: 2,
    recipients: ["linshen@example.com"],
    subject: "【墨云壁纸】账号安全通知",
    content: "您的账号功能限制已解除。",
    templateName: "账号解封通知",
    operator: "管理员",
    time: "2026-12-19 11:08",
    status: "发送失败",
    failReason: "收件邮箱暂时不可用",
  },
]);

const emailValid = (email) => /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email);

const sendMail = async () => {
  if (!recipients.value.length) {
    ElMessage.warning("请选择用户或填写收件人邮箱");
    return;
  }
  const invalid = recipients.value.filter((email) => !emailValid(email));
  if (invalid.length) {
    ElMessage.warning(`邮箱格式有误：${invalid.join("、")}`);
    return;
  }
  if (!subject.value.trim()) {
    ElMessage.warning("请填写邮件主题");
    return;
  }
  if (!content.value.trim()) {
    ElMessage.warning("请填写邮件正文");
    return;
  }

  sending.value = true;
  const payload = {
    recipients: [...recipients.value],
    subject: subject.value.trim(),
    content: content.value,
    messages: recipients.value.map((email) => ({
      to: email,
      subject: renderForRecipient(email, subject.value.trim()),
      content: renderForRecipient(email, content.value),
    })),
  };

  try {
    // const data = await sendEmailNotificationApi(payload);
    mailRecords.value.unshift({
      id: `mail-${Date.now()}`,
      ...payload,
      templateName: selectedTemplate.value?.name || "自定义",
      operator: "管理员",
      time: nowText(),
      status: "发送成功",
      failReason: "",
    });
    currentPage.value = 1;
    ElMessage.success(`已发送给 ${recipients.value.length} 位用户`);
    resetCompose();
  } catch {
    ElMessage.error("邮件发送失败");
  } finally {
    sending.value = false;
  }
};

const templateDialog = ref(false);
const editingTemplate = ref(false);
const templateForm = ref({
  id: null,
  name: "",
  scene: mailScenes[0],
  subject: "",
  content: "",
});

const openTemplateDialog = (row) => {
  editingTemplate.value = Boolean(row);
  templateForm.value = row
    ? { ...row }
    : { id: null, name: "", scene: mailScenes[0], subject: "", content: "" };
  templateDialog.value = true;
};

const saveAsTemplate = () => {
  if (!subject.value.trim() || !content.value.trim()) {
    ElMessage.warning("请先填写主题和正文");
    return;
  }
  editingTemplate.value = false;
  templateForm.value = {
    id: null,
    name: "",
    scene: mailScenes[0],
    subject: subject.value,
    content: content.value,
  };
  templateDialog.value = true;
};

const saveTemplate = async () => {
  const form = templateForm.value;
  if (!form.name.trim() || !form.subject.trim() || !form.content.trim()) {
    ElMessage.warning("请填写完整的话术信息");
    return;
  }
  try {
    // const data = await saveEmailTemplateApi({ ...form });
    const payload = {
      ...form,
      name: form.name.trim(),
      subject: form.subject.trim(),
      updatedAt: nowText().slice(0, 16),
    };
    if (editingTemplate.value) {
      const target = mailTemplates.value.find((item) => item.id === form.id);
      if (target) Object.assign(target, payload);
      ElMessage.success("话术已更新");
    } else {
      mailTemplates.value.unshift({ ...payload, id: Date.now() });
      ElMessage.success("话术已创建");
    }
    templateDialog.value = false;
  } catch {
    ElMessage.error("保存失败");
  }
};

const removeTemplate = async (row) => {
  try {
    // const data = await deleteEmailTemplateApi(row.id);
    mailTemplates.value = mailTemplates.value.filter(
      (item) => item.id !== row.id,
    );
    if (templateId.value === row.id) templateId.value = null;
    ElMessage.success("话术已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};

const currentPage = ref(1);
const pageSize = ref(10);
const pagedList = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value;
  return mailRecords.value.slice(start, start + pageSize.value);
});
const showRecords = ref(false);
const handlePageScroll = ({ currentTarget }) => {
  if (currentTarget.scrollTop > 0) showRecords.value = true;
};
const handlePageWheel = ({ deltaY }) => {
  if (deltaY > 0) showRecords.value = true;
};

const recordStats = computed(() => {
  const total = mailRecords.value.length;
  const failed = mailRecords.value.filter(
    (item) => item.status === "发送失败",
  ).length;
  const pending = mailRecords.value.filter(
    (item) => item.status === "发送中",
  ).length;
  return { total, failed, pending, ok: total - failed - pending };
});

const statusTone = (status) =>
  status === "发送成功"
    ? "success"
    : status === "发送失败"
      ? "danger"
      : "warning";
const recipientText = (list) =>
  list.length === 1 ? list[0] : `${list[0]} 等 ${list.length} 人`;

const detailVisible = ref(false);
const detailRow = ref(null);
const openDetail = (row) => {
  detailRow.value = row;
  detailVisible.value = true;
};

const retry = async (row) => {
  row.status = "发送中";
  row.failReason = "";
  try {
    // const data = await retryEmailNotificationApi(row.id);
    row.status = "发送成功";
    ElMessage.success("邮件已重新发送");
  } catch {
    row.status = "发送失败";
    row.failReason = "邮件服务暂时不可用";
    ElMessage.error("重试失败");
  }
};

const removeRecord = async (row) => {
  try {
    // const data = await deleteEmailRecordApi(row.id);
    mailRecords.value = mailRecords.value.filter((item) => item.id !== row.id);
    ElMessage.success("记录已删除");
  } catch {
    ElMessage.error("删除失败");
  }
};
</script>

<template>
  <section
    class="admin-page"
    @scroll="handlePageScroll"
    @wheel="handlePageWheel"
  >
    <!-- 写邮件 -->
    <div class="hd-card">
      <div class="card-title">
        写邮件
        <span class="extra"
          >支持一键使用话术，变量在发送时按收件人信息替换</span
        >
      </div>

      <div class="compose-grid">
        <div>
          <el-form label-width="72px">
            <el-form-item label="收件人">
              <el-select
                ref="recipientSelectRef"
                v-model="recipients"
                multiple
                :multiple-limit="3"
                filterable
                allow-create
                default-first-option
                collapse-tags
                collapse-tags-tooltip
                placeholder="选择用户邮箱，或输入邮箱后按回车添加"
                style="width: 100%"
                @change="onRecipientsChange"
              >
                <el-option
                  v-for="option in recipientOptions"
                  :key="option.value"
                  :label="option.label"
                  :value="option.value"
                />
              </el-select>
              <div class="field-tip">
                已选 {{ recipients.length }} 位 · 单次最多可选 3
                位，可从用户列表选择，也可直接输入邮箱后回车
              </div>
            </el-form-item>

            <el-form-item label="话术">
              <el-select
                v-model="templateId"
                clearable
                placeholder="选择话术模板（可选）"
                style="width: 100%"
                @change="applyTemplate"
              >
                <el-option
                  v-for="tpl in mailTemplates"
                  :key="tpl.id"
                  :label="tpl.name + ' · ' + tpl.scene"
                  :value="tpl.id"
                />
              </el-select>
            </el-form-item>

            <el-form-item label="主题">
              <el-input
                v-model="subject"
                maxlength="80"
                show-word-limit
                placeholder="请输入邮件主题"
              />
            </el-form-item>

            <el-form-item label="正文">
              <div
                ref="bodyRef"
                class="body-editor"
                :class="{ 'is-empty': !content }"
                contenteditable="true"
                spellcheck="false"
                data-placeholder="请输入邮件正文，可插入变量占位符"
                @input="syncBody"
              ></div>
              <div class="var-row">
                <span class="var-label">插入变量</span>
                <el-button
                  v-for="variable in mailVariables"
                  :key="variable.key"
                  size="small"
                  text
                  @click="insertVariable(variable.key)"
                >
                  {{ variable.key }}
                </el-button>
              </div>
            </el-form-item>
          </el-form>

          <div class="compose-actions">
            <span class="compose-hint">
              {{
                recipientOptions.length
                  ? `已加载 ${recipientOptions.length} 位用户邮箱`
                  : "用户列表为空，可直接输入邮箱发送"
              }}
            </span>
            <el-button @click="resetCompose">清空</el-button>
            <el-button @click="saveAsTemplate">存为话术</el-button>
            <el-button type="primary" :loading="sending" @click="sendMail"
              >立即发送</el-button
            >
          </div>
        </div>

        <div class="preview-box">
          <div class="preview-head">
            发送预览
            <span class="extra">与收件邮箱实际显示一致</span>
          </div>
          <div class="preview-subject">{{ previewSubject }}</div>
          <iframe
            ref="previewFrameRef"
            class="preview-frame"
            title="邮件效果预览"
            :srcdoc="previewHtml"
            @load="syncPreviewTheme"
          ></iframe>
        </div>
      </div>
    </div>

    <!-- 话术模板 -->
    <div class="hd-card">
      <div class="card-title">
        话术模板
        <span class="extra">共 {{ mailTemplates.length }} 条</span>
        <div class="card-actions">
          <el-button type="primary" size="small" @click="openTemplateDialog()"
            >＋ 新建话术</el-button
          >
        </div>
      </div>

      <div v-if="mailTemplates.length" class="tpl-grid">
        <div v-for="tpl in mailTemplates" :key="tpl.id" class="tpl-item">
          <div class="tpl-head">
            <span class="tpl-name">{{ tpl.name }}</span>
            <span class="hd-tag info">{{ tpl.scene }}</span>
          </div>
          <div class="tpl-subject">{{ tpl.subject }}</div>
          <div class="tpl-foot">
            <span class="tpl-time">{{ tpl.updatedAt }}</span>
            <span class="tpl-links">
              <a class="hd-link" @click="applyTemplate(tpl.id)">使用</a>
              <a class="hd-link" @click="openTemplateDialog(tpl)">编辑</a>
              <a class="hd-link danger" @click="removeTemplate(tpl)">删除</a>
            </span>
          </div>
        </div>
      </div>
      <div v-else class="hd-empty">暂无话术模板，点击右上角新建</div>
    </div>

    <!-- 发送记录 -->
    <div v-if="showRecords" class="hd-card hd-list-card">
      <div class="card-title">
        发送记录
        <span class="extra">
          共 {{ recordStats.total }} 条 · 成功 {{ recordStats.ok }} · 失败
          {{ recordStats.failed }}
        </span>
      </div>

      <el-table
        :data="pagedList"
        stripe
        style="width: 100%"
        empty-text="暂无发送记录，发送后会在这里留下记录"
      >
        <el-table-column label="收件人" min-width="220">
          <template #default="{ row }">
            <span class="cell-text">{{ recipientText(row.recipients) }}</span>
          </template>
        </el-table-column>
        <el-table-column label="主题" min-width="240">
          <template #default="{ row }">
            <span class="cell-text">{{ row.subject }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="templateName" label="话术" width="140" />
        <el-table-column prop="time" label="发送时间" width="170" />
        <el-table-column label="状态" width="110">
          <template #default="{ row }">
            <span class="hd-tag" :class="statusTone(row.status)">
              <span class="dot"></span>{{ row.status }}
            </span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="160">
          <template #default="{ row }">
            <a class="hd-link" @click="openDetail(row)">详情</a>
            <a
              v-if="row.status === '发送失败'"
              class="hd-link"
              @click="retry(row)"
              >重试</a
            >
            <a class="hd-link danger" @click="removeRecord(row)">删除</a>
          </template>
        </el-table-column>
      </el-table>

      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        layout="sizes, prev, pager, next, jumper, total"
        :total="mailRecords.length"
        :page-sizes="[10, 20, 50, 100]"
      />
    </div>

    <!-- 新建 / 编辑话术 -->
    <el-dialog
      v-model="templateDialog"
      :title="editingTemplate ? '编辑话术' : '新建话术'"
      width="560px"
      align-center
    >
      <el-form :model="templateForm" label-width="80px">
        <el-form-item label="话术名称">
          <el-input
            v-model="templateForm.name"
            maxlength="20"
            placeholder="例如：壁纸审核驳回"
          />
        </el-form-item>
        <el-form-item label="使用场景">
          <el-select v-model="templateForm.scene" style="width: 100%">
            <el-option
              v-for="scene in mailScenes"
              :key="scene"
              :label="scene"
              :value="scene"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="邮件主题">
          <el-input
            v-model="templateForm.subject"
            maxlength="80"
            placeholder="支持变量占位符，如 {站点名称}"
          />
        </el-form-item>
        <el-form-item label="邮件正文">
          <el-input
            v-model="templateForm.content"
            type="textarea"
            :rows="8"
            maxlength="2000"
            resize="none"
            placeholder="支持变量占位符，发送时按收件人信息替换"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="templateDialog = false">取消</el-button>
        <el-button type="primary" @click="saveTemplate">{{
          editingTemplate ? "保存" : "创建"
        }}</el-button>
      </template>
    </el-dialog>

    <!-- 发送详情 -->
    <el-dialog
      v-model="detailVisible"
      title="发送详情"
      width="560px"
      align-center
    >
      <el-form v-if="detailRow" label-width="80px">
        <el-form-item label="收件人">
          <span class="detail-value">{{
            detailRow.recipients.join("、")
          }}</span>
        </el-form-item>
        <el-form-item label="主题">
          <span class="detail-value">{{ detailRow.subject }}</span>
        </el-form-item>
        <el-form-item label="话术">
          <span class="detail-value">{{ detailRow.templateName }}</span>
        </el-form-item>
        <el-form-item label="发送时间">
          <span class="detail-value">{{ detailRow.time }}</span>
        </el-form-item>
        <el-form-item label="状态">
          <span class="hd-tag" :class="statusTone(detailRow.status)">
            <span class="dot"></span>{{ detailRow.status }}
          </span>
        </el-form-item>
        <el-form-item v-if="detailRow.failReason" label="失败原因">
          <span class="detail-value">{{ detailRow.failReason }}</span>
        </el-form-item>
        <el-form-item label="正文">
          <div class="detail-body">{{ detailRow.content }}</div>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </section>
</template>

<style scoped>
.admin-page {
  flex: 1;
  min-height: 0;
  display: flex;
  flex-direction: column;
  overflow-x: hidden;
  overflow-y: auto;
  background: var(--admin-panel-soft);
  scrollbar-width: none;
}

.admin-page::-webkit-scrollbar {
  display: none;
  width: 0;
  height: 0;
}

.hd-card {
  flex: 0 0 auto;
  padding: 18px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel-soft);
}

.hd-card + .hd-card {
  margin-top: -1px;
}

.hd-list-card {
  flex: 1 0 320px;
  min-height: 320px;
  display: flex;
  flex-direction: column;
}

.card-title {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 14px;
  color: var(--admin-text);
  font-size: 14px;
  font-weight: 600;
}

.card-title .extra {
  margin-left: auto;
  color: var(--admin-text-muted);
  font-size: 12px;
  font-weight: 400;
}

.card-actions {
  display: flex;
  align-items: center;
  gap: 8px;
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

.hd-list-card :deep(.el-pagination) {
  flex-shrink: 0;
  justify-content: flex-end;
  margin-top: 12px;
}

.compose-grid {
  display: grid;
  grid-template-columns: 1.7fr 1fr;
  gap: 18px;
  align-items: stretch;
}

.body-editor {
  position: relative;
  width: 100%;
  min-height: 208px;
  padding: 8px 12px;
  border: 1px solid var(--admin-border);
  color: var(--admin-text);
  background: var(--admin-panel-hover);
  font-size: 13px;
  line-height: 1.9;
  outline: none;
  word-break: break-word;
  white-space: pre-wrap;
  transition: border-color 0.2s ease;
}

.body-editor:focus {
  border-color: var(--admin-accent);
}

.body-editor.is-empty::before {
  content: attr(data-placeholder);
  position: absolute;
  top: 8px;
  left: 12px;
  color: var(--admin-text-muted);
  pointer-events: none;
}

.body-editor :deep(.body-line) {
  min-height: 1.9em;
}

.body-editor :deep(.body-line.is-signature) {
  text-align: right;
}

.var-row {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 2px;
  margin-top: 6px;
}

.var-label {
  margin-right: 4px;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.var-row :deep(.el-button) {
  height: 22px;
  padding: 0 8px;
  border: 1px dashed var(--admin-border-strong);
  color: var(--admin-accent);
  background: var(--admin-panel-hover);
  font-size: 12px;
}

.var-row :deep(.el-button:hover) {
  border-color: var(--admin-accent-line);
  color: var(--admin-accent);
  background: var(--admin-accent-soft);
}

.compose-actions {
  display: flex;
  align-items: center;
  gap: 10px;
  padding-top: 4px;
  padding-left: 72px;
}

.compose-hint {
  margin-right: auto;
  color: var(--admin-text-muted);
  font-size: 12px;
}

.field-tip {
  margin-top: 4px;
  color: var(--admin-text-muted);
  font-size: 12px;
  line-height: 1.6;
}

.preview-box {
  min-height: 440px;
  display: flex;
  flex-direction: column;
  background: var(--admin-panel-hover);
}

.preview-head {
  display: flex;
  align-items: center;
  padding-bottom: 10px;
  border-bottom: 1px solid var(--admin-border);
  color: var(--admin-text-secondary);
  font-size: 12px;
  font-weight: 600;
}

.preview-head .extra {
  margin-left: auto;
  color: var(--admin-text-muted);
  font-weight: 400;
}

.preview-subject {
  margin: 12px 0 10px;
  color: var(--admin-text);
  font-size: 13px;
  font-weight: 600;
  word-break: break-all;
}

.preview-frame {
  flex: 1 1 auto;
  display: block;
  width: 100%;
  min-height: 340px;
  border: 1px solid var(--admin-border);
  color-scheme: inherit;
  background: transparent;
}

.tpl-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 12px;
}

.tpl-item {
  display: flex;
  flex-direction: column;
  gap: 8px;
  padding: 12px;
  border: 1px solid var(--admin-border);
  background: var(--admin-panel);
  transition: border-color 0.2s ease;
}

.tpl-item:hover {
  border-color: var(--admin-accent-line);
}

.tpl-head {
  display: flex;
  align-items: center;
  gap: 8px;
}

.tpl-name {
  color: var(--admin-text);
  font-size: 13px;
  font-weight: 600;
}

.tpl-subject {
  display: -webkit-box;
  overflow: hidden;
  color: var(--admin-text-muted);
  font-size: 12px;
  line-height: 1.6;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.tpl-foot {
  display: flex;
  align-items: center;
  gap: 8px;
  padding-top: 8px;
  margin-top: auto;
  border-top: 1px solid var(--admin-border);
}

.tpl-time {
  color: var(--admin-text-muted);
  font-size: 11px;
}

.tpl-links {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-left: auto;
}

.cell-text {
  color: var(--admin-text-secondary);
  font-size: 13px;
}

.detail-value {
  color: var(--admin-text-secondary);
  font-size: 13px;
  word-break: break-all;
}

.detail-body {
  width: 100%;
  max-height: 240px;
  padding: 10px 12px;
  overflow-y: auto;
  border: 1px solid var(--admin-border);
  color: var(--admin-text-secondary);
  background: var(--admin-panel-hover);
  font-size: 13px;
  line-height: 1.8;
  white-space: pre-wrap;
  word-break: break-word;
}

.hd-empty {
  padding: 40px 0;
  color: var(--admin-text-muted);
  font-size: 13px;
  text-align: center;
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

.hd-tag.info {
  color: var(--admin-info);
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

.hd-link {
  margin-right: 12px;
  color: var(--admin-accent);
  font-size: 12px;
  cursor: pointer;
}

.hd-link:hover {
  color: var(--admin-accent-hover);
}

.hd-link.danger {
  color: var(--admin-danger);
}

@media (max-width: 1100px) {
  .compose-grid {
    grid-template-columns: 1fr;
  }

  .compose-actions {
    flex-wrap: wrap;
    padding-left: 0;
  }

  .compose-hint {
    width: 100%;
    margin-left: 0;
  }
}
</style>
