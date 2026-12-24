<script setup>
import { ref, watch, onMounted, onBeforeUnmount } from "vue";
import beianPolice from "../assets/beian-police.png";
import wechatBadge from "../assets/moyun-wechat.png";
import qqGroupQr from "../assets/moyun-qq-group-qr.jpg";
import logoImg from "../assets/moyun-logo.png";
import logoLightImg from "../assets/moyun-logo-light.png";
import { policyDocs } from "@/utils/policies";
defineEmits(["backTop"]);

const slogans = [
  "以墨为韵，以云为境。汇集高清壁纸，为每一块屏幕铺开一方风景。",
  "专注高清壁纸的浏览、下载与分享，覆盖多端尺寸，让好壁纸触手可及。",
  "墨云壁纸，汇聚横屏与竖屏高清佳作，让每一块屏幕都拥有专属风景。",
  "好壁纸，一屏一世界。高清多端适配，随心浏览与下载。",
  "发现高清壁纸，分享你的屏幕美学，与同好一起装点每一块屏幕。",
];

const sloganChars = slogans.map((line) => Array.from(line));
const lineOffsets = [];
let totalChars = 0;
sloganChars.forEach((chars) => {
  lineOffsets.push(totalChars);
  totalChars += chars.length;
});

const sloganListEl = ref(null);
const visibleChars = ref(0);
let sloganTimer = null;
let sloganObserver = null;

const startSloganTyping = () => {
  if (sloganTimer) return;
  if (visibleChars.value >= totalChars) visibleChars.value = 0;
  sloganTimer = setInterval(() => {
    visibleChars.value += 1;
    if (visibleChars.value >= totalChars) {
      clearInterval(sloganTimer);
      sloganTimer = null;
    }
  }, 22);
};

const stopSloganTyping = () => {
  if (sloganTimer) {
    clearInterval(sloganTimer);
    sloganTimer = null;
  }
  visibleChars.value = 0;
};

onMounted(() => {
  if (typeof IntersectionObserver === "undefined") {
    visibleChars.value = totalChars;
    return;
  }
  sloganObserver = new IntersectionObserver(
    (entries) => {
      if (entries[0].isIntersecting) startSloganTyping();
      else stopSloganTyping();
    },
    { threshold: 0.15 },
  );
  if (sloganListEl.value) sloganObserver.observe(sloganListEl.value);
});

onBeforeUnmount(() => {
  if (sloganTimer) clearInterval(sloganTimer);
  if (sloganObserver) sloganObserver.disconnect();
});

const activePolicy = ref("");
const cnNums = ["一", "二", "三", "四", "五", "六", "七", "八"];

const openPolicy = (name) => {
  activePolicy.value = name;
};

const closePolicy = () => {
  activePolicy.value = "";
};

const onPolicyKeydown = (event) => {
  if (event.key === "Escape") closePolicy();
};

watch(activePolicy, (value) => {
  const locked = Boolean(value);
  document.documentElement.style.overflow = locked ? "hidden" : "";
  document.body.style.overflow = locked ? "hidden" : "";
  if (locked) {
    window.addEventListener("keydown", onPolicyKeydown);
  } else {
    window.removeEventListener("keydown", onPolicyKeydown);
  }
});

onBeforeUnmount(() => {
  document.documentElement.style.overflow = "";
  document.body.style.overflow = "";
  window.removeEventListener("keydown", onPolicyKeydown);
});

// 官方QQ群二维码：悬停即显，点击可固定显示，点击弹层外区域收起
const QQ_GROUP_NUMBER = "528923080";
const qqOpen = ref(false);
const qqCopied = ref(false);
let qqCopyTimer = null;
const toggleQqPop = () => {
  qqOpen.value = !qqOpen.value;
};
const copyQqNumber = async () => {
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(QQ_GROUP_NUMBER);
    } else {
      const area = document.createElement("textarea");
      area.value = QQ_GROUP_NUMBER;
      area.style.position = "fixed";
      area.style.opacity = "0";
      document.body.appendChild(area);
      area.select();
      document.execCommand("copy");
      area.remove();
    }
    qqCopied.value = true;
    if (qqCopyTimer) clearTimeout(qqCopyTimer);
    qqCopyTimer = setTimeout(() => {
      qqCopied.value = false;
    }, 1600);
  } catch (e) {
    /* 剪贴板不可用时静默忽略 */
  }
};
const closeQqPop = (event) => {
  if (event.target.closest(".contact-qq")) return;
  qqOpen.value = false;
};
onMounted(() => document.addEventListener("click", closeQqPop));
onBeforeUnmount(() => {
  document.removeEventListener("click", closeQqPop);
  if (qqCopyTimer) clearTimeout(qqCopyTimer);
});
</script>

<template>
  <footer class="site-footer">
    <div class="footer-watermark" aria-hidden="true">
      <img class="footer-watermark-logo" :src="logoLightImg" alt="" />
      <span class="footer-watermark-text">墨云壁纸</span>
    </div>
    <div class="footer-grid">
      <div class="footer-brand">
        <div class="footer-brand-top">
          <img
            class="footer-logo footer-logo--light"
            :src="logoLightImg"
            alt="墨云壁纸"
          />
          <img
            class="footer-logo footer-logo--dark"
            :src="logoImg"
            alt="墨云壁纸"
          />
          <div class="footer-brand-text">
            <span class="footer-brand-cn"
              ><strong>墨云</strong><em>壁纸</em></span
            >
            <span class="footer-brand-en">MOYUN WALLPAPER</span>
          </div>
        </div>
        <ul ref="sloganListEl" class="slogan-list">
          <li v-for="(chars, li) in sloganChars" :key="li">
            <span
              v-for="(char, ci) in chars"
              :key="ci"
              class="slogan-char"
              :class="{ 'is-hidden': lineOffsets[li] + ci >= visibleChars }"
              >{{ char }}</span
            >
          </li>
        </ul>
      </div>

      <div class="footer-col">
        <h3>导航</h3>
        <ul>
          <li><span class="footer-link">横屏/竖屏壁纸</span></li>
          <li><span class="footer-link">社区</span></li>
          <li><span class="footer-link">消息</span></li>
          <li><span class="footer-link">登录</span></li>
          <li><span class="footer-link">投稿</span></li>
        </ul>
      </div>

      <div class="footer-col">
        <h3>联系我们</h3>
        <ul class="footer-contact">
          <li>
            <span class="contact-title"
              ><svg
                class="footer-ico footer-ico--wechat"
                width="14"
                height="14"
                viewBox="0 0 24 24"
                fill="currentColor"
                aria-hidden="true"
              >
                <path
                  d="M8.691 2.188C3.891 2.188 0 5.476 0 9.53c0 2.212 1.17 4.203 3.002 5.55a.59.59 0 0 1 .213.665l-.39 1.48c-.019.07-.048.141-.048.213 0 .163.13.295.29.295a.326.326 0 0 0 .167-.054l1.903-1.114a.864.864 0 0 1 .717-.098 10.16 10.16 0 0 0 2.837.403c.276 0 .543-.027.811-.05-.857-2.578.157-4.972 1.932-6.446 1.703-1.415 3.882-1.98 5.853-1.838-.576-3.583-4.196-6.348-8.596-6.348zM5.785 5.991c.642 0 1.162.529 1.162 1.18a1.17 1.17 0 0 1-1.162 1.178A1.17 1.17 0 0 1 4.623 7.17c0-.651.52-1.18 1.162-1.18zm5.813 0c.642 0 1.162.529 1.162 1.18a1.17 1.17 0 0 1-1.162 1.178 1.17 1.17 0 0 1-1.162-1.178c0-.651.52-1.18 1.162-1.18zm5.34 2.867c-1.797-.052-3.746.512-5.28 1.786-1.72 1.428-2.687 3.72-1.78 6.22.942 2.453 3.666 4.229 6.884 4.229.826 0 1.622-.12 2.361-.336a.722.722 0 0 1 .598.082l1.584.926a.272.272 0 0 0 .14.047c.134 0 .24-.111.24-.247 0-.06-.023-.12-.038-.177l-.327-1.233a.582.582 0 0 1-.023-.156.49.49 0 0 1 .201-.398C23.024 18.48 24 16.82 24 14.98c0-3.21-2.931-5.837-6.656-6.088V8.89c-.135-.01-.27-.027-.407-.03zm-2.53 3.274c.535 0 .969.44.969.982a.976.976 0 0 1-.969.983.976.976 0 0 1-.969-.983c0-.542.434-.982.97-.982zm4.844 0c.535 0 .969.44.969.982a.976.976 0 0 1-.969.983.976.976 0 0 1-.969-.983c0-.542.434-.982.969-.982z"
                ></path></svg
              >微信公众号</span
            >
            <img
              class="contact-qr"
              :src="wechatBadge"
              alt="微信搜一搜、扫码关注墨云壁纸"
              width="640"
              height="234"
              loading="lazy"
              decoding="async"
              draggable="false"
            />
          </li>
          <li>
            <span class="contact-title"
              ><svg
                class="footer-ico footer-ico--mail"
                width="13"
                height="13"
                viewBox="0 0 24 24"
                aria-hidden="true"
              >
                <defs>
                  <linearGradient id="mail-grad" x1="0" y1="0" x2="1" y2="1">
                    <stop offset="0" stop-color="#5aa2ff"></stop>
                    <stop offset="1" stop-color="#2f6fe0"></stop>
                  </linearGradient>
                </defs>
                <rect
                  x="2.2"
                  y="4.8"
                  width="19.6"
                  height="14.4"
                  rx="2.8"
                  fill="url(#mail-grad)"
                ></rect>
                <path
                  d="M3.6 7.4 12 13.2l8.4-5.8"
                  fill="none"
                  stroke="#ffffff"
                  stroke-width="1.7"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                ></path></svg
              >意见反馈</span
            >
            <small
              ><a
                class="contact-link"
                href="mailto:moyunbizhi@qq.com?subject=%E6%84%8F%E8%A7%81%E5%8F%8D%E9%A6%88"
                >moyunbizhi@qq.com</a
              ></small
            >
            <small
              ><a
                class="contact-link"
                href="mailto:admin@qq.com?subject=%E6%84%8F%E8%A7%81%E5%8F%8D%E9%A6%88"
                >admin@qq.com</a
              ></small
            >
          </li>
          <li class="contact-qq" :class="{ 'is-open': qqOpen }">
            <button
              class="contact-title contact-title--btn"
              type="button"
              aria-haspopup="dialog"
              :aria-expanded="qqOpen"
              @click.stop="toggleQqPop"
            >
              <svg
                class="footer-ico footer-ico--qq"
                width="14"
                height="14"
                viewBox="0 0 24 24"
                fill="currentColor"
                aria-hidden="true"
              >
                <path
                  d="M21.395 15.035a40 40 0 0 0-.803-2.264l-1.079-2.695c.001-.032.014-.562.014-.836C19.526 4.632 17.351 0 12 0S4.474 4.632 4.474 9.241c0 .274.013.804.014.836l-1.08 2.695a39 39 0 0 0-.802 2.264c-1.021 3.283-.69 4.643-.438 4.673.54.065 2.103-2.472 2.103-2.472 0 1.469.756 3.387 2.394 4.771-.612.188-1.363.479-1.845.835-.434.32-.379.646-.301.778.343.578 5.883.369 7.482.189 1.6.18 7.14.389 7.483-.189.078-.132.132-.458-.301-.778-.483-.356-1.233-.646-1.846-.836 1.637-1.384 2.393-3.302 2.393-4.771 0 0 1.563 2.537 2.103 2.472.251-.03.581-1.39-.438-4.673"
                ></path>
              </svg>
              官方QQ群
            </button>
            <div class="qq-pop" role="dialog" aria-label="官方QQ群二维码">
              <img
                class="qq-pop-img"
                :src="qqGroupQr"
                alt="官方QQ群二维码：群号 528923080"
                width="280"
                height="280"
                loading="lazy"
                decoding="async"
                draggable="false"
              />
              <span class="qq-pop-tip">
                群号 {{ QQ_GROUP_NUMBER }}
                <button
                  class="qq-copy"
                  type="button"
                  @click.stop="copyQqNumber"
                >
                  {{ qqCopied ? "已复制" : "复制" }}
                </button>
              </span>
            </div>
          </li>
        </ul>
      </div>

      <div class="footer-col">
        <h3>协议与条款</h3>
        <ul>
          <li v-for="(doc, name) in policyDocs" :key="name">
            <span
              class="footer-link footer-link-clickable"
              role="button"
              tabindex="0"
              @click="openPolicy(name)"
              @keydown.enter.prevent="openPolicy(name)"
            >
              <svg
                class="footer-ico"
                width="12"
                height="12"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
              >
                <template v-if="name === '用户协议'">
                  <path
                    d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"
                  ></path>
                  <path d="M14 3v5h5"></path>
                  <path d="m9 14 2 2 4-4"></path>
                </template>
                <template v-else-if="name === '隐私政策'">
                  <path
                    d="M12 3 5 6v5c0 4 2.9 7.6 7 9 4.1-1.4 7-5 7-9V6z"
                  ></path>
                  <circle cx="12" cy="11" r="1.7"></circle>
                  <path d="M12 12.7V15"></path>
                </template>
                <template v-else-if="name === '版权声明'">
                  <circle cx="12" cy="12" r="9"></circle>
                  <path
                    d="M15 9.5a3.4 3.4 0 0 0-4.6 0 3.6 3.6 0 0 0 0 5 3.4 3.4 0 0 0 4.6 0"
                  ></path>
                </template>
                <template v-else-if="name === '侵权投诉'">
                  <path d="M5 21V4"></path>
                  <path d="M5 4h12l-2 4 2 4H5"></path>
                  <path d="M5 16h8"></path>
                </template>
                <template v-else>
                  <path
                    d="M10.3 3.9 2.6 17.4A2 2 0 0 0 4.3 20.4h15.4a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0"
                  ></path>
                  <path d="M12 9.5v4"></path>
                  <path d="M12 17h.01"></path>
                </template></svg
              >{{ name }}</span
            >
          </li>
        </ul>
      </div>
    </div>

    <div class="footer-bottom">
      <div class="footer-legal">
        <span>© 2027 墨云壁纸权利所有</span>
        <span>ICP备案号：待补充</span>
        <span class="footer-police">
          <img :src="beianPolice" alt="公安备案" class="footer-police-img" />
          公安备案号：待补充
        </span>
      </div>
    </div>
  </footer>

  <Teleport to="body">
    <transition name="policy-fade">
      <div v-if="activePolicy" class="policy-mask" @click.self="closePolicy">
        <section class="policy-dialog" role="dialog" aria-modal="true">
          <header class="policy-head">
            <div class="policy-title">
              <h2>{{ activePolicy }}</h2>
              <span
                >版本 {{ policyDocs[activePolicy].version }} · 生效日期
                {{ policyDocs[activePolicy].effective }}</span
              >
            </div>
            <button
              class="policy-close"
              type="button"
              aria-label="关闭"
              @click="closePolicy"
            >
              <svg
                width="16"
                height="16"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                stroke-linecap="round"
              >
                <path d="M6 6l12 12M18 6 6 18"></path>
              </svg>
            </button>
          </header>
          <div class="policy-body">
            <section
              v-for="(chapter, ci) in policyDocs[activePolicy].chapters"
              :key="ci"
              class="policy-chapter"
            >
              <h3>{{ chapter.title }}</h3>
              <article
                v-for="(article, ai) in chapter.articles"
                :key="ai"
                class="policy-article"
              >
                <h4>{{ article.title }}</h4>
                <p v-for="(text, pi) in article.paragraphs" :key="pi">
                  {{ text }}
                </p>
                <ul
                  v-if="article.items && article.items.length"
                  class="policy-items"
                >
                  <li v-for="(item, ii) in article.items" :key="ii">
                    （{{ cnNums[ii] }}）{{ item }}
                  </li>
                </ul>
              </article>
            </section>
          </div>
        </section>
      </div>
    </transition>
  </Teleport>
</template>

<style scoped>
.site-footer {
  position: relative;
  z-index: 1;
  flex: 0 0 auto;
  overflow: hidden;
  width: 100%;
  max-width: 100%;
  margin: 0;
  box-sizing: border-box;
  padding: 46px clamp(24px, 4.5vw, 88px) 0;
  border-top: 1px solid var(--border-soft);
  background: linear-gradient(180deg, var(--panel-color), var(--panel-solid));
  -webkit-backdrop-filter: blur(24px) saturate(140%);
  backdrop-filter: blur(24px) saturate(140%);
}
.footer-watermark {
  position: absolute;
  top: 50%;
  left: 50%;
  z-index: 0;
  display: flex;
  align-items: center;
  gap: clamp(8px, 1.2vw, 18px);
  transform: translate(-50%, -50%);
  /* 水印统一墨色：文字与 logo 使用同一颜色与透明度 */
  --wm-alpha: 0.085;
  --wm-ink: rgba(255, 255, 255, var(--wm-alpha));
  color: var(--wm-ink);
  /* 统一基准字号：文字与 logo 高度都以此换算；控制在右侧微信横幅左侧，避免被遮挡 */
  font-size: clamp(72px, 10vw, 140px);
  white-space: nowrap;
  pointer-events: none;
  user-select: none;
}
.footer-watermark-logo {
  /* 与中文字形实际字面高度（约 0.82em）对齐 */
  height: 0.82em;
  width: auto;
  flex: 0 0 auto;
  object-fit: contain;
  opacity: var(--wm-alpha, 0.085);
  filter: brightness(0) invert(1);
}
.footer-watermark-text {
  font-size: 1em;
  font-weight: 900;
  line-height: 1;
  letter-spacing: 12px;
  color: var(--wm-ink);
  text-shadow: none;
}
html[data-theme="light"] .footer-watermark {
  --wm-alpha: 0.07;
  --wm-ink: rgba(17, 24, 39, var(--wm-alpha));
}
html[data-theme="light"] .footer-watermark-logo {
  filter: brightness(0);
}
.footer-grid {
  position: relative;
  z-index: 1;
  display: grid;
  /* 列宽按新顺序：品牌 / 导航 / 协议与条款 / 联系我们 */
  grid-template-columns: 1.7fr 1fr 1fr 1.25fr;
  gap: 32px;
  padding-bottom: 38px;
}

/* 「联系我们」与「协议与条款」两列互换左右位置，列宽保持不变 */
.footer-grid > .footer-col:nth-child(3) {
  order: 2;
}

.footer-grid > .footer-col:nth-child(4) {
  order: 1;
}
.footer-brand-top {
  display: flex;
  align-items: center;
  gap: 12px;
}
.footer-logo {
  width: auto;
  height: 44px;
  max-width: 76px;
  display: block;
  flex: 0 0 auto;
  object-fit: contain;
}

.footer-logo--dark {
  display: none;
}

html[data-theme="light"] .footer-logo--light {
  display: none;
}

html[data-theme="light"] .footer-logo--dark {
  display: block;
}
.footer-brand-text {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
  line-height: 1;
}
.footer-brand-cn {
  display: inline-flex;
  align-items: baseline;
  gap: 2px;
  line-height: 1;
}
.footer-brand-cn strong {
  color: var(--text-main);
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: 0.08em;
  line-height: 1;
}
.footer-brand-cn em {
  color: #5bb49f;
  font-family: "Songti SC", "Noto Serif SC", "STSong", "SimSun", serif;
  font-style: normal;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: 0.08em;
  line-height: 1;
}
html[data-theme="light"] .footer-brand-cn em {
  color: #1f7a68;
}
.footer-brand-en {
  color: var(--text-secondary);
  font-family: "Times New Roman", Georgia, "Noto Serif", serif;
  font-size: 9.5px;
  font-weight: 600;
  font-style: italic;
  letter-spacing: 0;
  line-height: 1;
  white-space: nowrap;
}
.slogan-list {
  list-style: none;
  display: flex;
  flex-direction: column;
  gap: 6px;
  max-width: 400px;
  margin: 16px 0 18px;
  padding: 0;
}
.slogan-list li {
  position: relative;
  padding-left: 12px;
  color: var(--text-muted);
  font-size: 11px;
  line-height: 1.7;
  letter-spacing: 0.01em;
}
.slogan-char {
  opacity: 1;
  transition: opacity 0.12s ease;
}
.slogan-char.is-hidden {
  opacity: 0;
}
.slogan-list li::before {
  content: "";
  position: absolute;
  top: 0.62em;
  left: 1px;
  width: 5px;
  height: 5px;
  border-radius: 50% 50% 50% 0;
  background: var(--text-main);
  transform: rotate(-45deg);
}
.footer-col h3 {
  margin: 0 0 15px;
  color: var(--text-secondary);
  font-size: 12px;
  font-weight: 600;
  letter-spacing: 0.5px;
}
.footer-col ul {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.footer-link {
  display: flex;
  align-items: center;
  gap: 7px;
  color: var(--text-muted);
  font-size: 12px;
  cursor: default;
  user-select: none;
  transition: color 0.2s ease;
}
.footer-link-clickable {
  cursor: pointer;
  user-select: none;
}
.footer-link-clickable:hover {
  color: var(--text-main);
}
.policy-mask {
  position: fixed;
  inset: 0;
  z-index: 2000;
  display: grid;
  place-items: center;
  padding: 24px;
  background: var(--overlay-strong);
  -webkit-backdrop-filter: blur(8px);
  backdrop-filter: blur(8px);
}
.policy-dialog {
  --dialog-accent: #5bb49f;
  --dialog-accent-soft: rgba(91, 180, 159, 0.12);
  --dialog-accent-line: rgba(91, 180, 159, 0.38);
  display: flex;
  flex-direction: column;
  width: min(640px, 100%);
  max-height: min(78vh, 720px);
  overflow: hidden;
  border: 1px solid var(--dialog-accent-line);
  border-top: 2px solid var(--dialog-accent);
  border-radius: 20px;
  background: var(--panel-solid);
  box-shadow: 0 28px 70px var(--shadow-color);
}
html[data-theme="light"] .policy-dialog {
  --dialog-accent: #1f7a68;
  --dialog-accent-soft: rgba(31, 122, 104, 0.09);
  --dialog-accent-line: rgba(31, 122, 104, 0.24);
}
.policy-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  padding: 22px 26px 18px;
  border-bottom: 1px solid var(--border-soft);
  background: linear-gradient(
    135deg,
    var(--dialog-accent-soft),
    transparent 64%
  );
}
.policy-title {
  display: flex;
  flex-direction: column;
  gap: 5px;
}
.policy-title h2 {
  margin: 0;
  color: var(--text-main);
  font-size: 18px;
  font-weight: 700;
  letter-spacing: 0.04em;
}
.policy-title span {
  color: var(--text-muted);
  font-size: 11px;
  letter-spacing: 0.04em;
}
.policy-close {
  display: grid;
  place-items: center;
  width: 32px;
  height: 32px;
  flex: 0 0 auto;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  color: var(--text-secondary);
  background: transparent;
  cursor: pointer;
  transition:
    color 0.18s ease,
    background 0.18s ease,
    border-color 0.18s ease;
}
.policy-close:hover {
  border-color: var(--dialog-accent-line);
  color: var(--dialog-accent);
  background: var(--dialog-accent-soft);
}
.policy-body {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  padding: 8px 26px 24px;
  scrollbar-width: none;
}
.policy-body::-webkit-scrollbar {
  display: none;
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
  list-style: none;
  margin: 6px 0 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.policy-items li {
  color: var(--text-secondary);
  font-size: 13px;
  line-height: 1.8;
}
.policy-fade-enter-active,
.policy-fade-leave-active {
  transition: opacity 0.22s ease;
}
.policy-fade-enter-active .policy-dialog,
.policy-fade-leave-active .policy-dialog {
  transition:
    transform 0.26s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.22s ease;
}
.policy-fade-enter-from,
.policy-fade-leave-to {
  opacity: 0;
}
.policy-fade-enter-from .policy-dialog,
.policy-fade-leave-to .policy-dialog {
  opacity: 0;
  transform: translateY(14px) scale(0.96);
}
@media (max-width: 620px) {
  .policy-mask {
    padding: 14px;
  }
  .policy-head {
    padding: 18px 18px 14px;
  }
  .policy-body {
    padding: 6px 18px 20px;
  }
}
.footer-ico {
  flex: 0 0 auto;
  opacity: 0.65;
}
/* QQ 官方企鹅图标：使用品牌蓝，明暗主题下都清晰可辨 */
.footer-ico--qq {
  color: #12b7f5;
  opacity: 0.95;
}
/* 微信官方图标：使用微信绿 */
.footer-ico--wechat {
  color: #07c160;
  opacity: 0.95;
}
/* 意见反馈：蓝色渐变信封，保留清晰色彩 */
.footer-ico--mail {
  opacity: 1;
}

/* —— 页脚悬停微交互：只做颜色与光晕变化，不位移不缩放 —— */
.footer-contact li {
  transition: color 0.22s ease;
}

.footer-contact li:hover .contact-title {
  color: var(--text-main);
}

.footer-ico--wechat,
.footer-ico--mail,
.footer-ico--qq {
  transition: filter 0.26s ease;
}

.footer-contact li:hover .footer-ico--wechat {
  filter: saturate(1.2) drop-shadow(0 0 4px rgba(7, 193, 96, 0.42));
}

.footer-contact li:hover .footer-ico--mail {
  filter: saturate(1.15) drop-shadow(0 0 4px rgba(74, 140, 247, 0.42));
}

.footer-contact li:hover .footer-ico--qq {
  filter: saturate(1.15) drop-shadow(0 0 4px rgba(18, 183, 245, 0.48));
}

.footer-link-clickable .footer-ico {
  transition:
    color 0.22s ease,
    opacity 0.22s ease;
}

.footer-link-clickable:hover .footer-ico {
  opacity: 1;
}
.footer-contact li {
  display: flex;
  flex-direction: column;
  gap: 3px;
  color: var(--text-secondary);
  font-size: 12px;
}
.contact-title {
  display: flex;
  align-items: center;
  gap: 7px;
}
.footer-contact small {
  margin-left: 19px;
  color: var(--text-muted);
  font-size: 11px;
}
.contact-link {
  color: inherit;
  text-decoration: none;
  cursor: pointer;
  background-image: linear-gradient(currentColor, currentColor);
  background-repeat: no-repeat;
  background-position: 0 100%;
  background-size: 0 1px;
  transition:
    color 0.18s ease,
    background-size 0.26s cubic-bezier(0.4, 0, 0.2, 1);
}
.contact-link:hover,
.contact-link:focus,
.contact-link:active,
.contact-link:visited {
  color: var(--text-main);
  text-decoration: none;
  outline: none;
  background-size: 100% 1px;
}

/* 微信公众号横幅：跟在条目下方，与文字左对齐，纯静态图片 */
.contact-qr {
  display: block;
  width: 132px;
  max-width: calc(100% - 19px);
  height: auto;
  margin: 7px 0 0 19px;
  border-radius: 9px;
  pointer-events: none;
}

/* 官方QQ群二维码浮层：悬停即显，点击可固定显示 */
.contact-qq {
  position: relative;
  /* 宽度收缩到文字本身，浮层才能真正以文字中心居中 */
  align-self: flex-start;
}

.contact-title--btn {
  padding: 0;
  border: 0;
  background: none;
  color: inherit;
  font: inherit;
  cursor: pointer;
  text-align: left;
}

.qq-pop {
  --dialog-accent: #5bb49f;
  --dialog-accent-soft: rgba(91, 180, 159, 0.12);
  --dialog-accent-line: rgba(91, 180, 159, 0.38);
  position: absolute;
  left: 50%;
  bottom: calc(100% + 10px);
  z-index: 6;
  display: flex;
  flex-direction: column;
  gap: 6px;
  width: 152px;
  padding: 8px;
  border: 1px solid var(--dialog-accent-line);
  border-top: 2px solid var(--dialog-accent);
  border-radius: 12px;
  background: var(--panel-solid);
  box-shadow: 0 14px 34px var(--shadow-color);
  opacity: 0;
  visibility: hidden;
  transform: translateX(-50%);
  transition:
    opacity 0.2s ease,
    visibility 0s linear 0.2s;
}
html[data-theme="light"] .qq-pop {
  --dialog-accent: #1f7a68;
  --dialog-accent-soft: rgba(31, 122, 104, 0.09);
  --dialog-accent-line: rgba(31, 122, 104, 0.24);
}

.contact-qq:hover .qq-pop,
.contact-qq:focus-within .qq-pop,
.contact-qq.is-open .qq-pop {
  opacity: 1;
  visibility: visible;
  transition-delay: 0s;
}

.qq-pop-img {
  display: block;
  width: 100%;
  height: auto;
  border-radius: 7px;
}

.qq-pop-tip {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  color: var(--text-muted);
  font-size: 10px;
  line-height: 1.4;
  letter-spacing: 0.2px;
  white-space: nowrap;
}

/* 群号复制按钮：小胶囊，只做颜色变化 */
.qq-copy {
  flex: 0 0 auto;
  padding: 2px 7px;
  border: 1px solid var(--dialog-accent-line);
  border-radius: 999px;
  background: transparent;
  color: var(--dialog-accent);
  font: inherit;
  font-size: 10px;
  line-height: 1.4;
  white-space: nowrap;
  cursor: pointer;
  transition:
    color 0.18s ease,
    border-color 0.18s ease,
    background 0.18s ease;
}

.qq-copy:hover {
  color: var(--dialog-accent);
  border-color: var(--dialog-accent);
  background: var(--dialog-accent-soft);
}

.footer-bottom {
  position: relative;
  z-index: 1;
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 12px 24px;
  padding: 15px 0 17px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-muted);
  font-size: 11px;
}
.footer-legal {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px 16px;
}
.footer-police {
  display: flex;
  align-items: center;
  gap: 5px;
}
.footer-police-img {
  width: 14px;
  height: 14px;
  object-fit: contain;
  display: block;
}

@media (max-width: 1000px) {
  .footer-grid {
    grid-template-columns: 1fr 1fr;
    gap: 28px 24px;
  }
  .footer-brand {
    grid-column: 1 / -1;
  }
}
@media (max-width: 620px) {
  .site-footer {
    padding: 32px 20px 0;
  }
  .footer-watermark {
    display: none;
  }
  .footer-grid {
    grid-template-columns: 1fr;
  }
  .footer-brand {
    grid-column: auto;
  }
  .footer-bottom {
    justify-content: flex-start;
  }
}
</style>
