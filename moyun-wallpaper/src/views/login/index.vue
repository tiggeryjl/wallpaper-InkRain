<script setup>
import { ref } from "vue";
import { useRouter } from "vue-router";

const router = useRouter();
const mode = ref("login");
const account = ref("");
const password = ref("");
const registerName = ref("");
const registerEmail = ref("");
const registerPassword = ref("");
const registerConfirm = ref("");
const rememberMe = ref(true);
const showPassword = ref(false);
const submitting = ref(false);
const message = ref("");
const messageKind = ref("error");

const goHome = () => {
  router.push("/landscape");
};

const switchMode = (nextMode) => {
  mode.value = nextMode;
  message.value = "";
  messageKind.value = "error";
  showPassword.value = false;
};

const submitLogin = () => {
  message.value = "";

  if (!account.value) {
    message.value = "请输入账号";
    return;
  }

  if (!password.value) {
    message.value = "请输入密码";
    return;
  }

  if (password.value.length < 6) {
    message.value = "密码至少需要 6 位";
    return;
  }

  submitting.value = true;
  window.setTimeout(() => {
    submitting.value = false;
    router.replace("/landscape");
  }, 500);
};

const submitRegister = () => {
  message.value = "";

  if (!registerName.value) {
    message.value = "请输入用户名";
    return;
  }

  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(registerEmail.value)) {
    message.value = "请输入正确的邮箱";
    return;
  }

  if (registerPassword.value.length < 6) {
    message.value = "密码至少需要 6 位";
    return;
  }

  if (registerPassword.value !== registerConfirm.value) {
    message.value = "两次输入的密码不一致";
    return;
  }

  submitting.value = true;
  window.setTimeout(() => {
    submitting.value = false;
    account.value = registerEmail.value;
    password.value = "";
    registerName.value = "";
    registerEmail.value = "";
    registerPassword.value = "";
    registerConfirm.value = "";
    mode.value = "login";
    message.value = "注册成功，请使用新账号登录";
    messageKind.value = "success";
  }, 500);
};
</script>

<template>
  <div class="login-page">
    <div class="login-glow login-glow-left" aria-hidden="true"></div>
    <div class="login-glow login-glow-right" aria-hidden="true"></div>

    <main class="login-card">
      <button class="back-home" type="button" @click="goHome">
        <svg
          width="15"
          height="15"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          stroke-linecap="round"
          stroke-linejoin="round"
          aria-hidden="true"
        >
          <path d="m15 18-6-6 6-6"></path>
        </svg>
        <span>返回首页</span>
      </button>

      <div class="brand">
        <span class="brand-mark">壁</span>
        <span class="brand-name">壁屿</span>
      </div>

      <header class="login-head">
        <h1>{{ mode === "login" ? "欢迎回来" : "创建账号" }}</h1>
        <p>
          {{
            mode === "login"
              ? "登录后即可收藏、投稿和管理你的壁纸。"
              : "注册后即可收藏、投稿和管理你的壁纸。"
          }}
        </p>
      </header>

      <form
        class="login-form"
        @submit.prevent="mode === 'login' ? submitLogin() : submitRegister()"
      >
        <label v-show="mode === 'login'" class="field">
          <span>账号</span>
          <div class="input-wrap">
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
              <circle cx="12" cy="8" r="4"></circle>
              <path d="M4.5 21a7.5 7.5 0 0 1 15 0"></path>
            </svg>
            <input
              v-model.trim="account"
              type="text"
              placeholder="请输入用户名或邮箱"
              autocomplete="username"
            />
          </div>
        </label>

        <label v-show="mode === 'login'" class="field">
          <span>密码</span>
          <div class="input-wrap">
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
              <rect x="5" y="10" width="14" height="10" rx="2"></rect>
              <path d="M8 10V7a4 4 0 0 1 8 0v3"></path>
            </svg>
            <input
              v-model="password"
              :type="showPassword ? 'text' : 'password'"
              placeholder="请输入密码"
              autocomplete="current-password"
            />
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
                <path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6S2 12 2 12z"></path>
                <circle cx="12" cy="12" r="2.5"></circle>
              </svg>
            </button>
          </div>
        </label>

        <div v-show="mode === 'login'" class="form-options">
          <label class="remember">
            <input v-model="rememberMe" type="checkbox" />
            <span>记住我</span>
          </label>
          <span class="forgot">忘记密码？</span>
        </div>

        <template v-if="mode === 'register'">
          <label class="field">
            <span>用户名</span>
            <div class="input-wrap">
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
                <circle cx="12" cy="8" r="4"></circle>
                <path d="M4.5 21a7.5 7.5 0 0 1 15 0"></path>
              </svg>
              <input
                v-model.trim="registerName"
                type="text"
                placeholder="请输入用户名"
                autocomplete="username"
              />
            </div>
          </label>

          <label class="field">
            <span>邮箱</span>
            <div class="input-wrap">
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
                <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                <path d="m3 7 9 6 9-6"></path>
              </svg>
              <input
                v-model.trim="registerEmail"
                type="email"
                placeholder="请输入邮箱"
                autocomplete="email"
              />
            </div>
          </label>

          <label class="field">
            <span>设置密码</span>
            <div class="input-wrap">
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
                <rect x="5" y="10" width="14" height="10" rx="2"></rect>
                <path d="M8 10V7a4 4 0 0 1 8 0v3"></path>
              </svg>
              <input
                v-model="registerPassword"
                :type="showPassword ? 'text' : 'password'"
                placeholder="至少 6 位密码"
                autocomplete="new-password"
              />
            </div>
          </label>

          <label class="field">
            <span>确认密码</span>
            <div class="input-wrap">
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
                <rect x="5" y="10" width="14" height="10" rx="2"></rect>
                <path d="M8 10V7a4 4 0 0 1 8 0v3"></path>
              </svg>
              <input
                v-model="registerConfirm"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请再次输入密码"
                autocomplete="new-password"
              />
            </div>
          </label>
        </template>

        <p
          v-if="message"
          class="login-message"
          :class="messageKind"
          aria-live="polite"
        >
          {{ message }}
        </p>

        <button class="login-submit" type="submit" :disabled="submitting">
          {{
            submitting
              ? mode === "login"
                ? "登录中..."
                : "注册中..."
              : mode === "login"
                ? "登录"
                : "注册"
          }}
        </button>
      </form>

      <p class="login-note">
        <template v-if="mode === 'login'">
          还没有账号？
          <button
            class="mode-switch"
            type="button"
            @click="switchMode('register')"
          >
            点击注册
          </button>
        </template>
        <template v-else>
          已有账号？
          <button class="mode-switch" type="button" @click="switchMode('login')">
            返回登录
          </button>
        </template>
      </p>
    </main>
  </div>
</template>

<style scoped>
.login-page {
  position: relative;
  min-height: 100vh;
  min-height: 100dvh;
  display: grid;
  place-items: center;
  overflow-x: hidden;
  overflow-y: auto;
  padding: 24px;
  color: #f2f3f5;
  background:
    radial-gradient(circle at 18% 18%, rgba(69, 113, 185, 0.2), transparent 34%),
    radial-gradient(circle at 82% 78%, rgba(31, 126, 132, 0.16), transparent 32%),
    #0c0d10;
}

.login-page::before {
  content: "";
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(255, 255, 255, 0.025) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.025) 1px, transparent 1px);
  background-size: 54px 54px;
  -webkit-mask-image: radial-gradient(circle at center, #000, transparent 76%);
  mask-image: radial-gradient(circle at center, #000, transparent 76%);
  pointer-events: none;
}

.login-glow {
  position: absolute;
  width: 260px;
  height: 260px;
  border-radius: 50%;
  filter: blur(80px);
  opacity: 0.24;
  pointer-events: none;
}

.login-glow-left {
  top: 10%;
  left: 14%;
  background: #5f88d8;
}

.login-glow-right {
  right: 12%;
  bottom: 8%;
  background: #48a69f;
}

.login-card {
  position: relative;
  z-index: 1;
  width: min(100%, 420px);
  padding: 32px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 24px;
  background: linear-gradient(
    160deg,
    rgba(28, 31, 38, 0.92),
    rgba(12, 14, 18, 0.94)
  );
  -webkit-backdrop-filter: blur(28px) saturate(140%);
  backdrop-filter: blur(28px) saturate(140%);
  box-shadow:
    0 30px 80px rgba(0, 0, 0, 0.48),
    inset 0 1px 0 rgba(255, 255, 255, 0.08);
}

.back-home {
  position: absolute;
  top: 18px;
  left: 18px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  padding: 5px 8px;
  border: 0;
  color: #8b93a0;
  background: transparent;
  font-size: 12px;
  cursor: pointer;
}

.back-home:hover {
  color: #ffffff;
}

.brand {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  margin-top: 8px;
  margin-bottom: 26px;
}

.brand-mark {
  display: grid;
  place-items: center;
  width: 38px;
  height: 38px;
  border-radius: 12px;
  color: #0c0d10;
  background: linear-gradient(145deg, #ffffff, #dce5f1);
  box-shadow:
    0 8px 22px rgba(0, 0, 0, 0.28),
    inset 0 1px 0 #ffffff;
  font-size: 18px;
  font-weight: 800;
}

.brand-name {
  font-size: 20px;
  font-weight: 700;
  letter-spacing: 1px;
}

.login-head {
  margin-bottom: 26px;
  text-align: center;
}

.login-head h1 {
  margin: 0 0 8px;
  color: #ffffff;
  font-size: 25px;
  font-weight: 700;
  letter-spacing: 0.02em;
}

.login-head p {
  margin: 0;
  color: #8b93a0;
  font-size: 12px;
  line-height: 1.7;
}

.login-form {
  display: flex;
  flex-direction: column;
  gap: 17px;
}

.field {
  display: flex;
  flex-direction: column;
  gap: 8px;
  color: #b8bec8;
  font-size: 12px;
}

.input-wrap {
  display: flex;
  align-items: center;
  gap: 10px;
  height: 48px;
  padding: 0 13px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 12px;
  color: #737b87;
  background: rgba(255, 255, 255, 0.045);
  transition:
    border-color 0.18s ease,
    background 0.18s ease,
    box-shadow 0.18s ease;
}

.input-wrap:focus-within {
  border-color: rgba(120, 165, 255, 0.55);
  background: rgba(255, 255, 255, 0.065);
  box-shadow: 0 0 0 3px rgba(120, 165, 255, 0.1);
}

.input-wrap svg {
  flex: 0 0 auto;
}

.input-wrap input {
  min-width: 0;
  flex: 1;
  height: 100%;
  padding: 0;
  border: 0;
  outline: none;
  color: #f2f3f5;
  background: transparent;
  font: inherit;
  font-size: 14px;
}

.input-wrap input::placeholder {
  color: #626a76;
}

.password-toggle {
  display: grid;
  place-items: center;
  width: 26px;
  height: 26px;
  padding: 0;
  border: 0;
  color: #737b87;
  background: transparent;
  cursor: pointer;
}

.password-toggle:hover {
  color: #ffffff;
}

.form-options {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  color: #858d99;
  font-size: 12px;
}

.remember {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  cursor: pointer;
}

.remember input {
  width: 14px;
  height: 14px;
  margin: 0;
  accent-color: #78a5ff;
}

.forgot {
  color: #8fa8cf;
}

.login-message {
  margin: -4px 0 0;
  color: #ff9b9b;
  font-size: 12px;
}

.login-message.success {
  color: #7dffc4;
}

.login-submit {
  height: 48px;
  border: 0;
  border-radius: 12px;
  color: #0c0d10;
  background: linear-gradient(135deg, #ffffff, #dce5f1);
  font-size: 14px;
  font-weight: 700;
  cursor: pointer;
  transition:
    transform 0.18s ease,
    box-shadow 0.18s ease,
    opacity 0.18s ease;
}

.login-submit:hover:not(:disabled) {
  box-shadow: 0 10px 28px rgba(150, 190, 255, 0.22);
  transform: translateY(-1px);
}

.login-submit:disabled {
  cursor: wait;
  opacity: 0.65;
}

.login-note {
  margin: 22px 0 0;
  color: #737b87;
  font-size: 11px;
  text-align: center;
}

.mode-switch {
  padding: 0;
  border: 0;
  color: #a8c3eb;
  background: transparent;
  font: inherit;
  cursor: pointer;
}

.mode-switch:hover {
  color: #ffffff;
}

:global(html[data-theme="light"]) .login-page {
  color: #14181f;
  background:
    radial-gradient(circle at 18% 18%, rgba(86, 132, 255, 0.16), transparent 34%),
    radial-gradient(circle at 82% 78%, rgba(70, 180, 170, 0.12), transparent 32%),
    #edf0f4;
}

:global(html[data-theme="light"]) .login-page::before {
  background-image:
    linear-gradient(rgba(17, 24, 39, 0.045) 1px, transparent 1px),
    linear-gradient(90deg, rgba(17, 24, 39, 0.045) 1px, transparent 1px);
}

:global(html[data-theme="light"]) .login-card {
  border-color: rgba(17, 24, 39, 0.1);
  background: linear-gradient(
    160deg,
    rgba(255, 255, 255, 0.95),
    rgba(244, 247, 251, 0.96)
  );
  box-shadow:
    0 30px 80px rgba(15, 23, 42, 0.16),
    inset 0 1px 0 #ffffff;
}

:global(html[data-theme="light"]) .back-home,
:global(html[data-theme="light"]) .login-head p,
:global(html[data-theme="light"]) .login-note {
  color: #6b7280;
}

:global(html[data-theme="light"]) .brand-mark {
  color: #ffffff;
  background: #14181f;
}

:global(html[data-theme="light"]) .brand-name,
:global(html[data-theme="light"]) .login-head h1 {
  color: #111827;
}

:global(html[data-theme="light"]) .field {
  color: #4b5563;
}

:global(html[data-theme="light"]) .input-wrap {
  border-color: rgba(17, 24, 39, 0.12);
  color: #8a919c;
  background: #ffffff;
}

:global(html[data-theme="light"]) .input-wrap:focus-within {
  border-color: rgba(43, 98, 216, 0.5);
  background: #ffffff;
  box-shadow: 0 0 0 3px rgba(43, 98, 216, 0.08);
}

:global(html[data-theme="light"]) .input-wrap input {
  color: #14181f;
}

:global(html[data-theme="light"]) .input-wrap input::placeholder,
:global(html[data-theme="light"]) .password-toggle {
  color: #9aa1ac;
}

:global(html[data-theme="light"]) .mode-switch {
  color: #2b62d8;
}

:global(html[data-theme="light"]) .mode-switch:hover {
  color: #111827;
}

:global(html[data-theme="light"]) .login-message.success {
  color: #059669;
}

:global(html[data-theme="light"]) .login-submit {
  color: #ffffff;
  background: #14181f;
}

@media (max-width: 480px) {
  .login-page {
    padding: 16px;
  }

  .login-card {
    padding: 28px 20px 24px;
    border-radius: 20px;
  }
}
</style>
