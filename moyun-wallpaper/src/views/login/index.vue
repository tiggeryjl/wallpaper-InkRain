<script setup>
import { computed, onBeforeUnmount, reactive, ref } from "vue";
import { ElMessage } from "element-plus";
import { policyDocs } from "@/utils/policies";
import { useUserStore } from "@/store/userloginstatus";

const emit = defineEmits(["close"]);

const userStore = useUserStore();

const mode = ref("login");
const loginTab = ref("code");
const loginCodeForm = reactive({ email: "", code: "" });
const loginPasswordForm = reactive({ account: "", password: "" });
const registerForm = reactive({
  username: "",
  email: "",
  password: "",
  confirm: "",
});
const resetPasswordForm = reactive({
  email: "",
  code: "",
  password: "",
  confirm: "",
});
const authFormRef = ref();
const countdown = ref(0);
const forgotCountdown = ref(0);
const rememberMe = ref(true);
const showPassword = ref(false);
const submitting = ref(false);
const qrDataUrl = ref("");
const qrRemaining = ref(120);
const infoTarget = ref("");

const refreshQrCode = async () => {
  ElMessage.success("刷新二维码");
};

const switchLoginMethod = (method) => {
  loginTab.value = method;
  showPassword.value = false;
  authFormRef.value?.clearValidate();
};

const switchAuthMode = (nextMode) => {
  mode.value = nextMode;
  showPassword.value = false;
  registerForm.password = "";
  registerForm.confirm = "";
  resetPasswordForm.code = "";
  resetPasswordForm.password = "";
  resetPasswordForm.confirm = "";
  authFormRef.value?.clearValidate();
};

const submitCodeLogin = () => {
  authFormRef.value?.validate((valid) => {
    if (!valid) return;
    ElMessage.success("验证码登录");
  });
};

const submitPasswordLogin = () => {
  authFormRef.value?.validate((valid) => {
    if (!valid) return;

    const result = {
      token: "mock-user-token",
      user: {
        id: "mock-user-001",
        nickname: "墨云用户",
        avatar: "",
        email: "moyun@example.com",
        phone: "13800138000",
      },
    };
    userStore.loginSuccess(result);
    loginPasswordForm.account = result.user?.email || loginPasswordForm.account;

    closeLoginDialog();
  });
};

const sendCode = (scene) => {
  const isLogin = scene === "login";
  const email = isLogin ? loginCodeForm.email : resetPasswordForm.email;

  authFormRef.value?.validateField("email", (valid) => {
    if (!valid) return;

    const params = {
      email,
      scene: isLogin ? "login" : "reset-password",
    };
    ElMessage.success(`验证码已发送至 ${params.email}`);
  });
};

const submitPasswordReset = () => {
  authFormRef.value?.validate((valid) => {
    if (!valid) return;
    ElMessage.success("忘记密码重置密码");
  });
};

const submitRegistration = () => {
  authFormRef.value?.validate((valid) => {
    if (!valid) return;
    ElMessage.success("用户注册");
  });
};

onBeforeUnmount(() => {
  if (infoTarget.value) closeInfoDialog();
});

const emailRules = [
  { required: true, message: "请输入邮箱", trigger: "blur" },
  {
    type: "email",
    message: "请输入正确的邮箱",
    trigger: ["blur", "change"],
  },
];

const passwordRules = [
  { required: true, message: "请输入密码", trigger: "blur" },
  {
    validator: (_rule, value, callback) => {
      if (!value) {
        callback();
        return;
      }
      if (value.length < 8 || value.length > 16) {
        callback(new Error("密码长度需为 8-16 位"));
        return;
      }

      const categoryCount = [/[a-z]/, /[A-Z]/, /[0-9]/, /[^A-Za-z0-9]/].filter(
        (pattern) => pattern.test(value),
      ).length;

      if (categoryCount < 2) {
        callback(new Error("密码需包含大小写字母、数字、符号中的至少 2 种"));
        return;
      }
      callback();
    },
    trigger: ["blur", "change"],
  },
];

const loginCodeRules = {
  email: emailRules,
  code: [{ required: true, message: "请输入验证码", trigger: "blur" }],
};
const loginPasswordRules = {
  account: [{ required: true, message: "请输入账号", trigger: "blur" }],
  password: [{ required: true, message: "请输入密码", trigger: "blur" }],
};
const registerRules = {
  username: [{ required: true, message: "请输入用户名", trigger: "blur" }],
  email: emailRules,
  password: passwordRules,
  confirm: [
    { required: true, message: "请再次输入密码", trigger: "blur" },
    {
      validator: (_rule, value, callback) => {
        if (value && value !== registerForm.password) {
          callback(new Error("两次输入的密码不一致"));
          return;
        }
        callback();
      },
      trigger: ["blur", "change"],
    },
  ],
};
const resetPasswordRules = {
  email: emailRules,
  code: [{ required: true, message: "请输入验证码", trigger: "blur" }],
  password: passwordRules,
  confirm: [
    { required: true, message: "请再次输入新密码", trigger: "blur" },
    {
      validator: (_rule, value, callback) => {
        if (value && value !== resetPasswordForm.password) {
          callback(new Error("两次输入的密码不一致"));
          return;
        }
        callback();
      },
      trigger: ["blur", "change"],
    },
  ],
};

let pageOverflow = null;
const isScanHelp = computed(() => infoTarget.value === "scan");
const activePolicy = computed(() => policyDocs[infoTarget.value] || null);
const chineseNumbers = ["一", "二", "三", "四", "五", "六", "七", "八"];

const scanSteps = [
  {
    title: "打开微信",
    description: "在手机中打开微信，进入任意聊天页面或「发现」页。",
  },
  {
    title: "点击右上角「+」",
    description: "点击界面右上角的加号按钮，展开功能菜单。",
  },
  {
    title: "选择「扫一扫」",
    description: "在菜单中选择「扫一扫」，将镜头对准登录二维码进行扫描。",
  },
  {
    title: "手机确认登录",
    description: "扫描成功后，在手机微信中确认登录，页面将自动完成登录。",
  },
];

const closeLoginDialog = () => {
  emit("close");
};

const openInfoDialog = (target) => {
  ElMessage.success("1111111111");

  if (!pageOverflow) {
    pageOverflow = {
      html: document.documentElement.style.overflow,
      body: document.body.style.overflow,
    };
    document.documentElement.style.overflow = "hidden";
    document.body.style.overflow = "hidden";
  }
  infoTarget.value = target;
};

const closeInfoDialog = () => {
  infoTarget.value = "";
  if (!pageOverflow) return;
  document.documentElement.style.overflow = pageOverflow.html;
  document.body.style.overflow = pageOverflow.body;
  pageOverflow = null;
};
</script>

<template>
  <div class="login-mask">
    <section
      class="login-dialog"
      role="dialog"
      aria-modal="true"
      aria-label="登录"
    >
      <button
        class="login-close"
        type="button"
        aria-label="关闭"
        @click="closeLoginDialog"
      >
        ×
      </button>

      <h2 class="login-title">
        {{
          mode === "register"
            ? "注册后即可收藏、投稿和管理你的壁纸"
            : mode === "forgot"
              ? "重置你的登录密码"
              : "登录后即可收藏、投稿和管理你的壁纸"
        }}
      </h2>

      <div class="login-body">
        <div class="qr-panel">
          <span class="panel-title">扫码登录</span>
          <div class="qr-box" :class="{ expired: qrRemaining <= 0 }">
            <img
              v-if="qrDataUrl"
              class="qr-image"
              :src="qrDataUrl"
              alt="登录二维码"
            />
            <div v-if="qrRemaining <= 0" class="qr-expired">
              <span>二维码已过期</span>
              <button type="button" @click="refreshQrCode">刷新二维码</button>
            </div>
          </div>
          <p class="qr-tip">
            打开微信 点击右上角
            <span class="qr-scan-icon qr-scan-icon--plus" aria-hidden="true"
              >+</span
            >
            扫一扫
          </p>
          <button class="qr-help" type="button" @click="openInfoDialog('scan')">
            如何扫码
          </button>
        </div>

        <div class="form-panel">
          <template v-if="mode === 'login'">
            <div class="login-tabs">
              <button
                class="login-tab"
                :class="{ active: loginTab === 'code' }"
                type="button"
                @click="switchLoginMethod('code')"
              >
                邮箱登录
              </button>
              <button
                class="login-tab"
                :class="{ active: loginTab === 'password' }"
                type="button"
                @click="switchLoginMethod('password')"
              >
                密码登录
              </button>
            </div>

            <el-form
              v-if="loginTab === 'code'"
              ref="authFormRef"
              :model="loginCodeForm"
              :rules="loginCodeRules"
              class="login-form"
              @submit.prevent="submitCodeLogin"
            >
              <el-form-item prop="email">
                <el-input
                  id="login-email"
                  name="email"
                  v-model.trim="loginCodeForm.email"
                  class="auth-input"
                  type="email"
                  placeholder="请输入邮箱"
                  autocomplete="email"
                />
              </el-form-item>

              <el-form-item prop="code">
                <el-input
                  id="login-sms-code"
                  name="sms-code"
                  v-model.trim="loginCodeForm.code"
                  class="auth-input"
                  type="text"
                  maxlength="6"
                  placeholder="请输入验证码"
                  autocomplete="one-time-code"
                >
                  <template #suffix>
                    <button
                      class="code-btn"
                      type="button"
                      :disabled="countdown > 0"
                      @click="sendCode('login')"
                    >
                      {{
                        countdown > 0 ? `${countdown}s 后重发` : "获取验证码"
                      }}
                    </button>
                  </template>
                </el-input>
              </el-form-item>

              <button class="login-submit" type="submit" :disabled="submitting">
                {{ submitting ? "登录中..." : "登录" }}
              </button>
            </el-form>

            <el-form
              v-else
              ref="authFormRef"
              :model="loginPasswordForm"
              :rules="loginPasswordRules"
              class="login-form"
              @submit.prevent="submitPasswordLogin"
            >
              <el-form-item prop="account">
                <el-input
                  id="login-account"
                  name="username"
                  v-model.trim="loginPasswordForm.account"
                  class="auth-input"
                  type="text"
                  placeholder="请输入用户名或邮箱"
                  autocomplete="username"
                />
              </el-form-item>

              <el-form-item prop="password">
                <el-input
                  id="login-password"
                  name="password"
                  v-model="loginPasswordForm.password"
                  class="auth-input"
                  :type="showPassword ? 'text' : 'password'"
                  placeholder="请输入密码"
                  autocomplete="current-password"
                  @copy.prevent
                  @cut.prevent
                  @paste.prevent
                  @contextmenu.prevent
                >
                  <template #suffix>
                    <button
                      class="password-toggle"
                      type="button"
                      :aria-label="showPassword ? '隐藏密码' : '显示密码'"
                      @click="showPassword = !showPassword"
                    >
                      <svg
                        width="16"
                        height="16"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        stroke-width="1.8"
                        stroke-linecap="round"
                        stroke-linejoin="round"
                        aria-hidden="true"
                      >
                        <path
                          d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6S2 12 2 12z"
                        ></path>
                        <circle cx="12" cy="12" r="2.5"></circle>
                      </svg>
                    </button>
                  </template>
                </el-input>
              </el-form-item>

              <div class="form-options">
                <label class="remember">
                  <input
                    id="login-remember"
                    name="remember"
                    v-model="rememberMe"
                    type="checkbox"
                  />
                  <span>记住我</span>
                </label>
                <button
                  class="forgot"
                  type="button"
                  @click="switchAuthMode('forgot')"
                >
                  忘记密码？
                </button>
              </div>

              <button class="login-submit" type="submit" :disabled="submitting">
                {{ submitting ? "登录中..." : "登录" }}
              </button>
            </el-form>
          </template>

          <el-form
            v-else-if="mode === 'register'"
            ref="authFormRef"
            :model="registerForm"
            :rules="registerRules"
            class="login-form register-form"
            @submit.prevent="submitRegistration"
          >
            <el-form-item prop="username">
              <el-input
                id="register-name"
                name="username"
                v-model.trim="registerForm.username"
                class="auth-input"
                type="text"
                placeholder="请输入用户名"
                autocomplete="username"
              />
            </el-form-item>
            <el-form-item prop="email">
              <el-input
                id="register-email"
                name="email"
                v-model.trim="registerForm.email"
                class="auth-input"
                type="email"
                placeholder="请输入邮箱"
                autocomplete="email"
              />
            </el-form-item>
            <el-form-item prop="password">
              <el-input
                id="register-password"
                name="new-password"
                v-model="registerForm.password"
                class="auth-input"
                :type="showPassword ? 'text' : 'password'"
                placeholder="设置密码（8-16 位，至少 2 种字符）"
                autocomplete="new-password"
                @copy.prevent
                @cut.prevent
                @paste.prevent
                @contextmenu.prevent
              />
            </el-form-item>
            <el-form-item prop="confirm">
              <el-input
                id="register-confirm"
                name="confirm-password"
                v-model="registerForm.confirm"
                class="auth-input"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请再次输入密码"
                autocomplete="new-password"
                @copy.prevent
                @cut.prevent
                @paste.prevent
                @contextmenu.prevent
              />
            </el-form-item>

            <button class="login-submit" type="submit" :disabled="submitting">
              {{ submitting ? "注册中..." : "注册" }}
            </button>
            <p class="mode-note">
              已有账号？
              <button type="button" @click="switchAuthMode('login')">
                返回登录
              </button>
            </p>
          </el-form>

          <el-form
            v-else
            ref="authFormRef"
            :model="resetPasswordForm"
            :rules="resetPasswordRules"
            class="login-form forgot-form"
            @submit.prevent="submitPasswordReset"
          >
            <el-form-item prop="email">
              <el-input
                id="forgot-email"
                name="email"
                v-model.trim="resetPasswordForm.email"
                class="auth-input"
                type="email"
                placeholder="请输入注册邮箱"
                autocomplete="email"
              />
            </el-form-item>

            <el-form-item prop="code">
              <el-input
                id="forgot-code"
                name="sms-code"
                v-model.trim="resetPasswordForm.code"
                class="auth-input"
                type="text"
                maxlength="6"
                placeholder="请输入验证码"
                autocomplete="one-time-code"
              >
                <template #suffix>
                  <button
                    class="code-btn"
                    type="button"
                    :disabled="forgotCountdown > 0"
                    @click="sendCode('reset')"
                  >
                    {{
                      forgotCountdown > 0
                        ? `${forgotCountdown}s 后重发`
                        : "获取验证码"
                    }}
                  </button>
                </template>
              </el-input>
            </el-form-item>

            <el-form-item prop="password">
              <el-input
                id="reset-password"
                name="new-password"
                v-model="resetPasswordForm.password"
                class="auth-input"
                :type="showPassword ? 'text' : 'password'"
                placeholder="设置新密码（8-16 位，至少 2 种字符）"
                autocomplete="new-password"
                @copy.prevent
                @cut.prevent
                @paste.prevent
                @contextmenu.prevent
              />
            </el-form-item>

            <el-form-item prop="confirm">
              <el-input
                id="reset-confirm"
                name="confirm-password"
                v-model="resetPasswordForm.confirm"
                class="auth-input"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请再次输入新密码"
                autocomplete="new-password"
                @copy.prevent
                @cut.prevent
                @paste.prevent
                @contextmenu.prevent
              />
            </el-form-item>

            <button class="login-submit" type="submit" :disabled="submitting">
              {{ submitting ? "重置中..." : "重置密码" }}
            </button>
            <p class="mode-note">
              想起密码了？
              <button type="button" @click="switchAuthMode('login')">
                返回登录
              </button>
            </p>
          </el-form>

          <template v-if="mode === 'login'">
            <p class="agreement">
              登录即代表同意
              <button type="button" @click="openInfoDialog('用户协议')">
                用户协议
              </button>
              和
              <button type="button" @click="openInfoDialog('隐私政策')">
                隐私政策
              </button>
            </p>
            <p class="mode-note">
              还没有账号？
              <button type="button" @click="switchAuthMode('register')">
                点击注册
              </button>
            </p>
          </template>
        </div>
      </div>
    </section>
  </div>

  <div v-if="infoTarget" class="info-mask" @click.self="closeInfoDialog">
    <section
      class="info-dialog"
      role="dialog"
      aria-modal="true"
      :aria-label="isScanHelp ? '如何扫码登录' : infoTarget"
    >
      <header class="info-head">
        <div class="info-title">
          <h2>{{ isScanHelp ? "如何扫码登录" : infoTarget }}</h2>
          <span v-if="isScanHelp">
            使用微信扫一扫，快速安全地登录墨云壁纸
          </span>
          <span v-else-if="activePolicy">
            版本 {{ activePolicy.version }} · 生效日期
            {{ activePolicy.effective }}
          </span>
        </div>
        <button
          class="info-close"
          type="button"
          aria-label="关闭"
          @click="closeInfoDialog"
        >
          <svg
            width="16"
            height="16"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            aria-hidden="true"
          >
            <path d="M6 6l12 12M18 6 6 18"></path>
          </svg>
        </button>
      </header>

      <div v-if="isScanHelp" class="info-body">
        <ol class="scan-steps">
          <li v-for="(step, index) in scanSteps" :key="step.title">
            <span class="scan-step-no">{{ index + 1 }}</span>
            <div>
              <h3>{{ step.title }}</h3>
              <p>{{ step.description }}</p>
            </div>
          </li>
        </ol>
        <p class="scan-help-note">
          二维码有效期为 2
          分钟，过期后请点击「刷新二维码」重新获取。登录即表示同意《用户协议》与《隐私政策》。
        </p>
      </div>

      <div v-else-if="activePolicy" class="info-body policy-body">
        <section
          v-for="(chapter, chapterIndex) in activePolicy.chapters"
          :key="chapterIndex"
          class="policy-chapter"
        >
          <h3>{{ chapter.title }}</h3>
          <article
            v-for="(article, articleIndex) in chapter.articles"
            :key="articleIndex"
            class="policy-article"
          >
            <h4>{{ article.title }}</h4>
            <p
              v-for="(paragraph, paragraphIndex) in article.paragraphs"
              :key="paragraphIndex"
            >
              {{ paragraph }}
            </p>
            <ul
              v-if="article.items && article.items.length"
              class="policy-items"
            >
              <li v-for="(item, itemIndex) in article.items" :key="itemIndex">
                （{{ chineseNumbers[itemIndex] }}）{{ item }}
              </li>
            </ul>
          </article>
        </section>
      </div>
    </section>
  </div>
</template>

<style scoped>
.login-mask {
  position: fixed;
  inset: 0;
  z-index: 220;
  display: grid;
  place-items: center;
  padding: 20px;
  overflow: hidden;
  background: rgba(0, 0, 0, 0.52);
  overscroll-behavior: contain;
}

.login-dialog {
  position: relative;
  width: min(100%, 860px);
  max-height: calc(100vh - 40px);
  overflow-y: auto;
  overscroll-behavior: contain;
  padding: 34px 40px 30px;
  border: 1px solid var(--border-soft);
  border-radius: 24px;
  color: var(--text-main);
  background: #27292f;
  box-shadow: 0 24px 60px var(--shadow-color);
}

html[data-theme="light"] .login-dialog {
  background: rgba(255, 255, 255, 0.95);
}

.login-close {
  position: absolute;
  top: 16px;
  right: 16px;
  display: grid;
  place-items: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 0;
  border-radius: 8px;
  color: var(--text-muted);
  background: transparent;
  font-size: 21px;
  line-height: 1;
  cursor: pointer;
}

.login-close:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.login-title {
  margin: 0 0 30px;
  color: var(--text-main);
  font-size: 22px;
  font-weight: 700;
  text-align: center;
  letter-spacing: 0.01em;
}

.login-body {
  display: grid;
  grid-template-columns: 0.92fr 1.08fr;
  min-height: 360px;
}

.qr-panel {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding-right: 36px;
}

.panel-title {
  margin-bottom: 20px;
  color: var(--text-main);
  font-size: 15px;
  font-weight: 500;
}

.qr-box {
  position: relative;
  display: grid;
  place-items: center;
  width: 200px;
  height: 200px;
  overflow: hidden;
  border: 1px solid var(--border-soft);
  border-radius: 14px;
  background: #ffffff;
}

.qr-image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
  transition: filter 0.2s ease;
}

.qr-box.expired .qr-image {
  filter: blur(3px);
  opacity: 0.35;
}

.qr-expired {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 9px;
  color: #111827;
  font-size: 12px;
}

.qr-expired button {
  height: 28px;
  padding: 0 12px;
  border: 0;
  border-radius: 8px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
}

.qr-expired button:hover {
  opacity: 0.88;
}

.qr-tip {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  justify-content: center;
  gap: 4px;
  margin: 14px 0;
  color: var(--text-muted);
  font-size: 12.5px;
  line-height: 1.6;
  text-align: center;
}

.qr-scan-icon {
  display: inline-grid;
  place-items: center;
  width: 20px;
  height: 20px;
  border: 1px solid var(--border-soft);
  border-radius: 5px;
  color: var(--text-secondary);
}

.qr-scan-icon--plus {
  font-size: 15px;
  font-weight: 600;
  line-height: 1;
}

.qr-help {
  height: 32px;
  padding: 0 16px;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  color: var(--text-secondary);
  background: transparent;
  font-size: 12.5px;
  cursor: pointer;
}

.qr-help:hover {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.form-panel {
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding-left: 40px;
  border-left: 1px solid var(--border-soft);
}

.login-tabs {
  display: flex;
  justify-content: center;
  gap: 28px;
  margin-bottom: 26px;
}

.login-tab {
  padding: 0 0 6px;
  border: 0;
  border-bottom: 2px solid transparent;
  color: var(--text-muted);
  background: transparent;
  font-size: 15px;
  font-weight: 500;
  cursor: pointer;
  transition: color 0.16s ease;
}

.login-tab:hover {
  color: var(--text-main);
}

.login-tab.active {
  border-bottom-color: var(--text-main);
  color: var(--text-main);
  font-weight: 700;
}

.login-form {
  display: flex;
  flex-direction: column;
  gap: 0;
}

.login-form :deep(.el-form-item) {
  margin-bottom: 16px;
}

.login-form :deep(.el-form-item__content) {
  display: block;
  line-height: normal;
}

.register-form {
  margin-top: 4px;
}

.auth-input {
  width: 100%;
}

.auth-input :deep(.el-input__wrapper) {
  min-height: 50px;
  padding: 0 15px;
  border-radius: 10px;
  background: var(--surface-soft);
  box-shadow: 0 0 0 1px var(--border-soft) inset;
  transition:
    background 0.16s ease,
    box-shadow 0.16s ease;
}

html[data-theme="light"] .auth-input :deep(.el-input__wrapper) {
  background: rgba(255, 255, 255, 0.52);
}

.auth-input :deep(.el-input__wrapper:hover),
.auth-input :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px var(--border-hover-color) inset;
}

.login-form :deep(.el-form-item.is-error .el-input__wrapper) {
  box-shadow: 0 0 0 1px var(--el-color-danger) inset;
}

.auth-input :deep(.el-input__inner) {
  height: 48px;
  color: var(--text-main);
  font-size: 13px;
}

.auth-input :deep(.el-input__inner::placeholder) {
  color: var(--text-muted);
}

.code-btn {
  flex: 0 0 auto;
  padding: 0;
  border: 0;
  color: var(--text-secondary);
  background: transparent;
  font-size: 12px;
  white-space: nowrap;
  cursor: pointer;
}

.code-btn:hover:not(:disabled) {
  color: var(--text-main);
}

.code-btn:disabled {
  color: var(--text-muted);
  cursor: not-allowed;
}

.password-toggle {
  display: grid;
  place-items: center;
  padding: 0;
  border: 0;
  color: var(--text-muted);
  background: transparent;
  cursor: pointer;
}

.password-toggle:hover {
  color: var(--text-main);
}

.form-options {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 18px;
  color: var(--text-muted);
  font-size: 12px;
}

.remember {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
}

.remember input {
  accent-color: var(--button-bg);
}

.forgot {
  padding: 0;
  border: 0;
  color: var(--text-muted);
  background: transparent;
  font: inherit;
  cursor: pointer;
}

.forgot:hover {
  color: var(--text-main);
}

.login-submit {
  height: 50px;
  border: 0;
  border-radius: 10px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 14.5px;
  font-weight: 600;
  cursor: pointer;
  transition: opacity 0.16s ease;
}

.login-submit:hover:not(:disabled) {
  opacity: 0.88;
}

.login-submit:disabled {
  cursor: not-allowed;
  opacity: 0.6;
}

.agreement {
  margin: 20px 0 0;
  color: var(--text-muted);
  font-size: 12px;
  text-align: center;
}

.agreement button,
.mode-note button {
  padding: 0;
  border: 0;
  color: var(--text-main);
  background: transparent;
  font: inherit;
  font-weight: 600;
  cursor: pointer;
}

.agreement button:hover,
.mode-note button:hover {
  opacity: 0.75;
}

.mode-note {
  margin: 12px 0 0;
  color: var(--text-muted);
  font-size: 12.5px;
  text-align: center;
}

.info-mask {
  position: fixed;
  inset: 0;
  z-index: 2000;
  display: grid;
  place-items: center;
  padding: 24px;
  background: rgba(8, 10, 14, 0.58);
  -webkit-backdrop-filter: blur(8px);
  backdrop-filter: blur(8px);
  overscroll-behavior: contain;
}

.info-dialog {
  display: flex;
  flex-direction: column;
  width: min(640px, 100%);
  max-height: min(78vh, 720px);
  overflow: hidden;
  border: 1px solid var(--border-soft);
  border-radius: 20px;
  background: var(--panel-solid);
  box-shadow: 0 28px 70px rgba(0, 0, 0, 0.35);
}

.info-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding: 22px 26px 18px;
  border-bottom: 1px solid var(--border-soft);
}

.info-title {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.info-title h2 {
  margin: 0;
  color: var(--text-main);
  font-size: 18px;
  font-weight: 700;
  letter-spacing: 0.04em;
}

.info-title span {
  color: var(--text-muted);
  font-size: 11px;
  letter-spacing: 0.04em;
}

.info-close {
  display: grid;
  place-items: center;
  width: 32px;
  height: 32px;
  flex: 0 0 auto;
  padding: 0;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  color: var(--text-secondary);
  background: transparent;
  cursor: pointer;
}

.info-close:hover {
  border-color: var(--border-strong);
  color: var(--text-main);
  background: var(--surface-soft);
}

.info-body {
  min-height: 0;
  overflow-y: auto;
  padding: 8px 26px 24px;
  scrollbar-width: none;
}

.info-body::-webkit-scrollbar {
  display: none;
}

.scan-steps {
  margin: 0;
  padding: 0;
  list-style: none;
}

.scan-steps li {
  display: grid;
  grid-template-columns: 22px 1fr;
  gap: 12px;
  padding: 16px 0;
  border-top: 1px solid var(--border-soft);
}

.scan-steps li:first-child {
  padding-top: 12px;
  border-top: 0;
}

.scan-step-no {
  display: grid;
  place-items: center;
  width: 22px;
  height: 22px;
  margin-top: 1px;
  border: 1px solid var(--border-soft);
  border-radius: 50%;
  color: var(--text-secondary);
  font-size: 11px;
  font-weight: 600;
}

.scan-steps h3 {
  margin: 0;
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.scan-steps p {
  margin: 4px 0 0;
  color: var(--text-secondary);
  font-size: 13px;
  line-height: 1.85;
}

.scan-help-note {
  margin: 4px 0 0;
  padding-top: 16px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-muted);
  font-size: 12px;
  line-height: 1.85;
}

.policy-chapter {
  padding: 18px 0 6px;
}

.policy-chapter + .policy-chapter {
  margin-top: 4px;
  border-top: 1px solid var(--border-soft);
}

.policy-chapter > h3 {
  margin: 0 0 12px;
  color: var(--text-main);
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.04em;
}

.policy-article {
  margin-bottom: 12px;
}

.policy-article:last-child {
  margin-bottom: 0;
}

.policy-article h4 {
  margin: 0 0 4px;
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
  letter-spacing: 0.02em;
}

.policy-article p {
  margin: 0 0 4px;
  color: var(--text-secondary);
  font-size: 13px;
  line-height: 1.85;
}

.policy-article p:last-child {
  margin-bottom: 0;
}

.policy-items {
  display: flex;
  flex-direction: column;
  gap: 4px;
  margin: 6px 0 0;
  padding: 0;
  list-style: none;
}

.policy-items li {
  color: var(--text-secondary);
  font-size: 13px;
  line-height: 1.8;
}

@media (max-width: 720px) {
  .login-dialog {
    width: min(100%, 440px);
    padding: 28px 24px 24px;
  }

  .login-body {
    grid-template-columns: 1fr;
  }

  .qr-panel {
    display: none;
  }

  .form-panel {
    padding-left: 0;
    border-left: 0;
  }

  .info-mask {
    padding: 14px;
  }

  .info-head {
    padding: 18px 18px 14px;
  }

  .info-body {
    padding: 6px 18px 20px;
  }
}
</style>
