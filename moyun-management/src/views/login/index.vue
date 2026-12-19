<script setup>
import { computed, onMounted, reactive, ref } from "vue";
import { useRoute, useRouter } from "vue-router";
import AdminIcon from "@/components/icon/Icon.vue";
import logoImg from "@/assets/moyun-logo.png";
import inkImg from "@/assets/login-ink.jpg";

const route = useRoute();
const router = useRouter();

const scanning = computed(() => route.query.qr === "1");
const redirectTarget = computed(() => {
  const target = route.query.redirect;
  if (
    typeof target === "string" &&
    target.startsWith("/") &&
    !target.startsWith("/login")
  ) {
    return target;
  }
  return "/dashboard";
});

const form = reactive({
  username: "",
  password: "",
});
const showPassword = ref(false);
const remember = ref(true);
const submitting = ref(false);
const errorText = ref("");
const showQr = ref(false);
const hasSwitched = ref(false);
const qrDataUrl = ref("https://picsum.photos/64/65");

const clearError = () => {
  if (errorText.value) errorText.value = "";
};

const toggleQr = () => {
  hasSwitched.value = true;
  showQr.value = !showQr.value;
  if (showQr.value) errorText.value = "";
};

const submit = async () => {
  // router.push("/dashboard");
  if (submitting.value || scanning.value) return;
  errorText.value = "";

  const username = form.username.trim();
  if (!username) {
    errorText.value = "请输入管理员账号";
    return;
  }
  if (!form.password) {
    errorText.value = "请输入登录密码";
    return;
  }

  submitting.value = true;
  try {
    // const result = await loginApi(username, form.password, remember.value);
    router.replace(redirectTarget.value);
  } catch {
    errorText.value = "登录失败，请检查账号和密码";
  } finally {
    submitting.value = false;
  }
};

onMounted(() => {
  if (scanning.value) router.replace(redirectTarget.value);
});
</script>

<template>
  <div class="login-page">
    <section class="login-visual" aria-hidden="true">
      <img class="login-ink" :src="inkImg" alt="" />
      <div class="ink-mist"></div>
      <div class="visual-content">
        <div class="visual-brand">
          <img class="brand-logo" :src="logoImg" alt="" />
          <span class="brand-text">
            <span class="brand-cn"><strong>墨云</strong><em>壁纸</em></span>
            <small>MOYUN WALLPAPER</small>
          </span>
        </div>
        <div class="visual-caption">
          <p class="caption-title">墨云壁纸管理平台</p>
          <p class="caption-desc">统一管理 · 规范审核 · 安全运营</p>
        </div>
      </div>
    </section>

    <section class="login-panel">
      <div class="login-card" :class="{ 'is-switching': hasSwitched }">
        <div class="card-head">
          <h1>{{ showQr ? "微信登录" : "管理员登录" }}</h1>
          <p>
            {{
              showQr
                ? "请使用微信扫描二维码登录后台管理系统"
                : "请使用管理员账号登录后台管理系统"
            }}
          </p>
        </div>

        <div class="login-stage">
          <Transition name="mode" mode="out-in">
            <div v-if="showQr" key="qr" class="login-view qr-panel">
              <div class="qr-box">
                <Transition name="qr-fade" mode="out-in">
                  <img
                    v-if="qrDataUrl"
                    :key="qrDataUrl"
                    :src="qrDataUrl"
                    alt="扫码登录二维码"
                  />
                  <span v-else class="qr-loading">二维码生成中…</span>
                </Transition>
              </div>
              <p class="qr-tip">请使用微信扫一扫登录</p>
              <p class="qr-refresh">二维码每 2 分钟自动刷新</p>
              <button type="button" class="login-switch-btn" @click="toggleQr">
                <AdminIcon name="user" :size="15" />
                <span>账号密码登录</span>
              </button>
            </div>

            <form
              v-else
              key="form"
              class="login-view login-form"
              novalidate
              @submit.prevent="submit"
            >
              <el-input
                v-model="form.username"
                class="login-input"
                size="large"
                placeholder="请输入管理员账号"
                autocomplete="username"
                maxlength="32"
                aria-label="管理员账号"
                @input="clearError"
              >
                <template #prefix>
                  <AdminIcon name="user" :size="16" />
                </template>
              </el-input>

              <el-input
                v-model="form.password"
                class="login-input"
                size="large"
                :type="showPassword ? 'text' : 'password'"
                placeholder="请输入登录密码"
                autocomplete="current-password"
                maxlength="32"
                aria-label="登录密码"
                @input="clearError"
              >
                <template #prefix>
                  <svg
                    width="16"
                    height="16"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    stroke-width="1.6"
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    aria-hidden="true"
                  >
                    <rect x="5" y="10" width="14" height="10" rx="2" />
                    <path d="M8 10V7a4 4 0 0 1 8 0v3" />
                  </svg>
                </template>
                <template #suffix>
                  <button
                    class="pwd-toggle"
                    type="button"
                    :aria-label="showPassword ? '隐藏密码' : '显示密码'"
                    :title="showPassword ? '隐藏密码' : '显示密码'"
                    @click="showPassword = !showPassword"
                  >
                    <Transition name="eye" mode="out-in">
                      <AdminIcon
                        :key="showPassword ? 'off' : 'on'"
                        :name="showPassword ? 'eyeOff' : 'eye'"
                        :size="16"
                      />
                    </Transition>
                  </button>
                </template>
              </el-input>

              <div class="login-options">
                <label class="remember-check">
                  <input v-model="remember" type="checkbox" />
                  <span class="remember-box" aria-hidden="true"></span>
                  <span class="remember-text">记住账号</span>
                </label>
                <button type="button" class="wechat-login" @click="toggleQr">
                  <AdminIcon name="qrcode" :size="14" />
                  <span>微信登录</span>
                </button>
              </div>

              <div
                class="form-hint"
                :class="{ 'is-error': errorText }"
                role="alert"
                aria-live="polite"
              >
                <Transition name="hint" mode="out-in">
                  <span
                    v-if="errorText"
                    :key="errorText"
                    class="form-hint-text"
                  >
                    {{ errorText }}
                  </span>
                </Transition>
              </div>

              <el-button
                class="login-submit"
                type="primary"
                size="large"
                native-type="submit"
                :loading="submitting"
                :disabled="scanning"
              >
                {{ scanning ? "正在进入后台…" : "登录" }}
              </el-button>
            </form>
          </Transition>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.login-page {
  position: relative;
  min-height: 100vh;
  overflow: hidden;
  background: linear-gradient(
    115deg,
    #f4eee0 0%,
    #eef4ef 16%,
    #fdfbf5 30%,
    #e7f3ed 46%,
    #f6f0e4 60%,
    #edf5f0 78%,
    #fbf8ef 100%
  );
  background-size: 280% 280%;
  animation: page-gradient 20s ease-in-out infinite alternate;
  color: var(--admin-text);
  font-family:
    -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC",
    "Microsoft YaHei", sans-serif;
  font-size: 14px;
}

@keyframes page-gradient {
  0% {
    background-position: 0% 45%;
  }
  50% {
    background-position: 60% 55%;
  }
  100% {
    background-position: 100% 50%;
  }
}

.login-visual {
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0;
  z-index: 1;
  width: 66%;
  overflow: hidden;
  pointer-events: none;
}

.login-ink {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center;
  -webkit-mask-image: linear-gradient(
    to right,
    #000 0%,
    #000 36%,
    rgba(0, 0, 0, 0.86) 52%,
    rgba(0, 0, 0, 0.45) 70%,
    rgba(0, 0, 0, 0.16) 85%,
    transparent 100%
  );
  mask-image: linear-gradient(
    to right,
    #000 0%,
    #000 36%,
    rgba(0, 0, 0, 0.86) 52%,
    rgba(0, 0, 0, 0.45) 70%,
    rgba(0, 0, 0, 0.16) 85%,
    transparent 100%
  );
  animation: ink-drift 30s ease-in-out infinite alternate;
  will-change: transform;
}

@keyframes ink-drift {
  0% {
    transform: scale(1.02) translate3d(-0.6%, 0.3%, 0);
  }
  100% {
    transform: scale(1.045) translate3d(0.6%, -0.3%, 0);
  }
}

.ink-mist {
  position: absolute;
  inset: -8% -4%;
  z-index: 1;
  pointer-events: none;
  background:
    radial-gradient(
      ellipse 38% 26% at 28% 52%,
      rgba(255, 255, 255, 0.68),
      transparent 72%
    ),
    radial-gradient(
      ellipse 36% 24% at 62% 68%,
      rgba(244, 249, 246, 0.62),
      transparent 74%
    ),
    linear-gradient(
      100deg,
      rgba(255, 255, 255, 0) 20%,
      rgba(255, 255, 255, 0.28) 50%,
      rgba(255, 255, 255, 0) 78%
    );
  background-size:
    150% 150%,
    140% 140%,
    200% 100%;
  opacity: 0.7;
  -webkit-mask-image: linear-gradient(
    to right,
    #000 0%,
    #000 36%,
    rgba(0, 0, 0, 0.8) 55%,
    rgba(0, 0, 0, 0.35) 76%,
    transparent 100%
  );
  mask-image: linear-gradient(
    to right,
    #000 0%,
    #000 36%,
    rgba(0, 0, 0, 0.8) 55%,
    rgba(0, 0, 0, 0.35) 76%,
    transparent 100%
  );
  animation: mist-drift 24s ease-in-out infinite alternate;
  will-change: transform, background-position;
}

@keyframes mist-drift {
  0% {
    transform: translate3d(-2.5%, 0.8%, 0) scale(1.02);
    background-position:
      0% 50%,
      100% 40%,
      0% 50%;
  }
  100% {
    transform: translate3d(2.5%, -0.8%, 0) scale(1.06);
    background-position:
      100% 50%,
      0% 60%,
      100% 50%;
  }
}

.visual-content {
  position: absolute;
  inset: 0;
  z-index: 2;
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
  gap: 56px;
  padding: 48px 52px 44px;
  pointer-events: none;
}

.visual-brand {
  display: flex;
  align-items: center;
  gap: 11px;
  align-self: flex-start;
  animation: caption-up 0.6s cubic-bezier(0.22, 1, 0.36, 1) 0.05s both;
}

.brand-logo {
  display: block;
  width: auto;
  height: 40px;
  max-width: 72px;
  flex: 0 0 auto;
  object-fit: contain;
}

.brand-text {
  display: inline-flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
  line-height: 1;
}

.brand-cn {
  display: inline-flex;
  align-items: baseline;
  gap: 2px;
}

.brand-text strong,
.brand-text em {
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: 0.08em;
}

.brand-text strong {
  color: #22312c;
}

.brand-text em {
  font-style: normal;
  color: #356f61;
}

.brand-text small {
  display: block;
  color: #5b6662;
  font-family: "Times New Roman", Georgia, "Noto Serif", serif;
  font-size: 9.5px;
  font-weight: 600;
  font-style: italic;
  letter-spacing: 0;
  line-height: 1;
  white-space: nowrap;
}

.visual-caption {
  align-self: flex-start;
}

.caption-title {
  color: #243a34;
  font-size: 28px;
  font-weight: 600;
  letter-spacing: 2px;
  line-height: 1.4;
  animation: caption-up 0.6s cubic-bezier(0.22, 1, 0.36, 1) 0.15s both;
}

.caption-desc {
  margin-top: 10px;
  color: #566962;
  font-size: 13px;
  letter-spacing: 1px;
  animation: caption-up 0.6s cubic-bezier(0.22, 1, 0.36, 1) 0.25s both;
}

@keyframes caption-up {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.login-panel {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  width: 100%;
  min-height: 100vh;
  padding: 48px clamp(40px, 9vw, 130px);
  box-sizing: border-box;
}

.login-card {
  --login-primary: #2f8a75;
  --login-primary-hover: #267561;
  width: 100%;
  max-width: 368px;
  padding: 34px 32px 24px;
  border: 1px solid rgba(255, 255, 255, 0.72);
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.78);
  box-shadow: 0 14px 42px rgba(49, 68, 60, 0.1);
  backdrop-filter: blur(18px);
  -webkit-backdrop-filter: blur(18px);
}

.card-head {
  margin-bottom: 24px;
  text-align: center;
}

.card-head h1,
.card-head p,
.login-input,
.login-options,
.form-hint,
.login-submit {
  animation: rise-in 0.5s cubic-bezier(0.22, 1, 0.36, 1) both;
}

.card-head h1 {
  color: #1a1d23;
  font-size: 23px;
  font-weight: 600;
  letter-spacing: 1px;
  line-height: 1.3;
  animation-delay: 0.04s;
}

.card-head p {
  margin-top: 8px;
  color: #7b8491;
  font-size: 12.5px;
  animation-delay: 0.1s;
}

@keyframes rise-in {
  from {
    opacity: 0;
    transform: translateY(12px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.login-stage {
  position: relative;
  height: 256px;
}

.login-view {
  position: absolute;
  inset: 0;
}

.login-form {
  display: flex;
  flex-direction: column;
  justify-content: flex-start;
}

.login-card.is-switching .card-head h1,
.login-card.is-switching .card-head p,
.login-card.is-switching .login-input,
.login-card.is-switching .login-options,
.login-card.is-switching .form-hint,
.login-card.is-switching .login-submit {
  animation: none !important;
}

.login-input + .login-input {
  margin-top: 14px;
}

.login-input {
  --el-input-height: 44px;
  width: 100%;
}

.login-form > .login-input:nth-child(1) {
  animation-delay: 0.22s;
}

.login-form > .login-input:nth-child(2) {
  animation-delay: 0.28s;
}

.login-input :deep(.el-input__wrapper) {
  padding: 0 18px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.8) !important;
  box-shadow: 0 0 0 1px rgba(17, 24, 39, 0.08) inset;
  transition:
    box-shadow 0.2s ease,
    background-color 0.2s ease;
}

.login-input :deep(.el-input__wrapper:hover) {
  box-shadow: 0 0 0 1px rgba(17, 24, 39, 0.16) inset;
}

.login-input :deep(.el-input__wrapper.is-focus) {
  background: #ffffff !important;
  box-shadow: 0 0 0 1px var(--login-primary) inset;
}

.login-input :deep(.el-input__inner) {
  height: var(--el-input-height);
  padding: 0;
  color: #1a1d23;
  font-size: 13.5px;
  line-height: var(--el-input-height);
}

.login-input :deep(.el-input__inner::placeholder) {
  color: #9aa2ae;
}

.login-input :deep(.el-input__prefix) {
  margin-right: 6px;
  color: #9aa2ae;
}

.login-input :deep(.el-input__suffix-inner) {
  display: inline-flex;
  align-items: center;
}

.pwd-toggle {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 24px;
  height: 24px;
  padding: 0;
  border: 0;
  color: #9aa2ae;
  background: transparent;
  cursor: pointer;
  transition:
    color 0.2s ease,
    transform 0.15s ease;
}

.pwd-toggle:hover,
.pwd-toggle:focus-visible {
  color: var(--login-primary);
  outline: none;
}

.pwd-toggle:active {
  transform: scale(0.88);
}

.eye-enter-active,
.eye-leave-active {
  transition:
    opacity 0.16s ease,
    transform 0.16s ease;
}

.eye-enter-from,
.eye-leave-to {
  opacity: 0;
  transform: scale(0.8);
}

.login-options {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin: 12px 4px 0;
  animation-delay: 0.32s;
}

.remember-check {
  position: relative;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  color: #5f6f6b;
  font-size: 12.5px;
  line-height: 18px;
  cursor: pointer;
  user-select: none;
}

.remember-check input {
  position: absolute;
  width: 1px;
  height: 1px;
  margin: 0;
  opacity: 0;
}

.remember-box {
  position: relative;
  width: 15px;
  height: 15px;
  flex: 0 0 auto;
  border: 1px solid #b6c6c1;
  border-radius: 4px;
  background: rgba(255, 255, 255, 0.86);
  transition:
    background-color 0.2s ease,
    border-color 0.2s ease;
}

.remember-box::after {
  content: "";
  position: absolute;
  left: 4px;
  top: 1px;
  width: 5px;
  height: 8px;
  border: solid #ffffff;
  border-width: 0 2px 2px 0;
  opacity: 0;
  transform: rotate(45deg) scale(0);
  transition:
    transform 0.16s ease,
    opacity 0.16s ease;
}

.remember-check:hover .remember-box {
  border-color: var(--login-primary);
}

.remember-check input:checked + .remember-box {
  border-color: var(--login-primary);
  background: var(--login-primary);
}

.remember-check input:checked + .remember-box::after {
  opacity: 1;
  transform: rotate(45deg) scale(1);
}

.remember-check input:focus-visible + .remember-box {
  outline: 2px solid rgba(47, 138, 117, 0.35);
  outline-offset: 2px;
}

.wechat-login {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 2px 4px;
  border: 0;
  border-radius: 6px;
  color: var(--login-primary);
  background: transparent;
  font-size: 12.5px;
  line-height: 18px;
  cursor: pointer;
  transition:
    color 0.2s ease,
    background-color 0.2s ease;
}

.wechat-login:hover {
  color: var(--login-primary-hover);
  background: rgba(47, 138, 117, 0.08);
}

.wechat-login:focus-visible {
  outline: 2px solid rgba(47, 138, 117, 0.35);
  outline-offset: 2px;
}

.form-hint {
  min-height: 16px;
  margin: 2px 0 8px;
  padding: 0 4px;
  color: #d7615b;
  font-size: 12px;
  line-height: 16px;
  transition: color 0.2s ease;
  animation-delay: 0.36s;
}

.form-hint-text {
  display: inline-block;
}

.hint-enter-active,
.hint-leave-active {
  transition:
    opacity 0.18s ease,
    transform 0.18s ease;
}

.hint-enter-from,
.hint-leave-to {
  opacity: 0;
  transform: translateY(-4px);
}

.login-submit {
  width: 100%;
  height: 44px;
  border-radius: 999px;
  font-size: 14px;
  font-weight: 600;
  letter-spacing: 1px;
  text-indent: 1px;
  box-shadow: none;
  --el-button-bg-color: var(--login-primary);
  --el-button-border-color: var(--login-primary);
  --el-button-hover-bg-color: var(--login-primary-hover);
  --el-button-hover-border-color: var(--login-primary-hover);
  --el-button-active-bg-color: var(--login-primary);
  --el-button-active-border-color: var(--login-primary);
  --el-button-text-color: #ffffff;
  --el-button-hover-text-color: #ffffff;
  --el-button-disabled-bg-color: var(--login-primary);
  --el-button-disabled-border-color: var(--login-primary);
  --el-button-disabled-text-color: #ffffff;
  transition:
    background-color 0.2s ease,
    border-color 0.2s ease,
    transform 0.2s ease;
  animation-delay: 0.42s;
}

.login-submit:not(.is-disabled):hover {
  transform: translateY(-1px);
}

.login-submit:not(.is-disabled):active {
  transform: translateY(0);
}

.qr-panel {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 0;
}

.qr-panel .login-switch-btn {
  margin-top: 10px;
}

.qr-box {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 156px;
  height: 156px;
  padding: 10px;
  box-sizing: border-box;
  border: 1px solid rgba(47, 138, 117, 0.16);
  border-radius: 16px;
  background: #ffffff;
}

.qr-box img {
  display: block;
  width: 100%;
  height: 100%;
  border-radius: 8px;
  object-fit: contain;
}

.qr-loading {
  color: #7b8491;
  font-size: 12px;
}

.qr-tip {
  margin-top: 12px;
  color: #3f5853;
  font-size: 12.5px;
}

.qr-refresh {
  margin-top: 4px;
  color: #8a9b97;
  font-size: 11.5px;
  letter-spacing: 0.3px;
}

.login-switch-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 5px 12px;
  border: 0;
  border-radius: 999px;
  color: #4f7168;
  background: transparent;
  font-size: 12.5px;
  line-height: 1.4;
  cursor: pointer;
  transition:
    color 0.2s ease,
    background-color 0.2s ease;
}

.login-switch-btn:hover {
  color: var(--login-primary);
  background: rgba(47, 138, 117, 0.08);
}

.login-switch-btn:focus-visible {
  outline: 2px solid rgba(47, 138, 117, 0.35);
  outline-offset: 2px;
}

.mode-enter-active {
  transition:
    opacity 0.2s ease,
    transform 0.24s cubic-bezier(0.22, 1, 0.36, 1);
}

.mode-leave-active {
  pointer-events: none;
  transition: opacity 0.12s ease;
}

.mode-enter-from {
  opacity: 0;
  transform: translateY(6px);
}

.mode-leave-to {
  opacity: 0;
}

.qr-fade-enter-active,
.qr-fade-leave-active {
  transition:
    opacity 0.25s ease,
    transform 0.25s ease;
}

.qr-fade-enter-from,
.qr-fade-leave-to {
  opacity: 0;
  transform: scale(0.96);
}

@media (prefers-reduced-motion: reduce) {
  .login-page,
  .login-ink,
  .ink-mist,
  .visual-brand,
  .caption-title,
  .caption-desc,
  .card-head h1,
  .card-head p,
  .login-input,
  .login-options,
  .form-hint,
  .login-submit,
  .qr-panel {
    animation: none;
  }

  .login-submit,
  .pwd-toggle,
  .wechat-login,
  .login-switch-btn,
  .eye-enter-active,
  .eye-leave-active,
  .hint-enter-active,
  .hint-leave-active,
  .mode-enter-active,
  .mode-leave-active,
  .qr-fade-enter-active,
  .qr-fade-leave-active {
    transition: none;
  }

  .login-submit:not(.is-disabled):hover {
    transform: none;
  }
}

@media (max-width: 900px) {
  .login-visual {
    right: 0;
    bottom: auto;
    width: 100%;
    height: 260px;
  }

  .login-ink {
    object-position: center 55%;
    -webkit-mask-image: linear-gradient(
      to bottom,
      #000 0%,
      #000 55%,
      rgba(0, 0, 0, 0.45) 78%,
      transparent 100%
    );
    mask-image: linear-gradient(
      to bottom,
      #000 0%,
      #000 55%,
      rgba(0, 0, 0, 0.45) 78%,
      transparent 100%
    );
  }

  .ink-mist {
    -webkit-mask-image: linear-gradient(
      to bottom,
      #000 0%,
      #000 55%,
      rgba(0, 0, 0, 0.4) 80%,
      transparent 100%
    );
    mask-image: linear-gradient(
      to bottom,
      #000 0%,
      #000 55%,
      rgba(0, 0, 0, 0.4) 80%,
      transparent 100%
    );
  }

  .visual-content {
    gap: 0;
    padding: 24px;
  }

  .visual-caption {
    display: none;
  }

  .login-panel {
    align-items: flex-start;
    justify-content: center;
    padding: 300px 24px 48px;
  }

  .card-head {
    margin-bottom: 22px;
  }
}

@media (max-width: 480px) {
  .login-visual {
    height: 200px;
  }

  .brand-logo {
    height: 32px;
  }

  .brand-text strong,
  .brand-text em {
    font-size: 18px;
  }

  .login-panel {
    padding: 240px 20px 36px;
  }

  .login-card {
    padding: 28px 22px 24px;
    border-radius: 18px;
  }
}
</style>
