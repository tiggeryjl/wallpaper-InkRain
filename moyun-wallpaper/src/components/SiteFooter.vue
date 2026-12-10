<script setup>
import beianPolice from "../assets/beian-police.png";
defineEmits(["backTop"]);
</script>

<template>
  <footer class="site-footer">
    <div class="footer-grid">
      <div class="footer-brand">
        <div class="footer-brand-top">
          <span class="footer-logo">壁</span>
          <div class="footer-brand-text">
            <strong>壁屿</strong>
            <span>BIYU WALLPAPER</span>
          </div>
        </div>
        <p class="footer-desc">
          专注高清壁纸的浏览与下载，覆盖电脑、手机、平板多端尺寸，让每一块屏幕都拥有自己的风景。
        </p>
      </div>

      <div class="footer-col">
        <h3>浏览</h3>
        <ul>
          <li><span class="footer-link">横屏壁纸</span></li>
          <li><span class="footer-link">竖屏壁纸</span></li>
          <li><span class="footer-link">社区</span></li>
          <li><span class="footer-link">我要投稿</span></li>
        </ul>
      </div>

      <div class="footer-col">
        <h3>联系我们</h3>
        <ul class="footer-contact">
          <li>
            <span class="contact-title"
              ><svg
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
                <path d="M4 12a8 8 0 0 1 16 0"></path>
                <path
                  d="M4 12v4a2 2 0 0 0 2 2h2v-6H4zM20 12v4a2 2 0 0 1-2 2h-2v-6h4z"
                ></path></svg
              >在线客服</span
            >
            <small>微信公众号「壁屿」</small>
          </li>
          <li>
            <span class="contact-title"
              ><svg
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
                <rect x="3" y="5" width="18" height="14" rx="2"></rect>
                <path d="m3 7 9 6 9-6"></path></svg
              >意见反馈</span
            >
            <small>hello@biyu.design</small>
          </li>
          <li>
            <span class="contact-title"
              ><svg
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
                <path d="M10 13a5 5 0 0 0 7 0l2-2a5 5 0 0 0-7-7l-1 1"></path>
                <path
                  d="M14 11a5 5 0 0 0-7 0l-2 2a5 5 0 0 0 7 7l1-1"
                ></path></svg
              >合作联系</span
            >
            <small>请注明来意</small>
          </li>
        </ul>
      </div>

      <div class="footer-col">
        <h3>协议与条款</h3>
        <ul>
          <li
            v-for="item in [
              '用户协议',
              '隐私政策',
              '版权声明',
              '侵权投诉',
              '免责声明',
            ]"
            :key="item"
          >
            <span class="footer-link"
              ><svg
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
                <path
                  d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"
                ></path>
                <path d="M14 2v6h6M8 13h8M8 17h8"></path></svg
              >{{ item }}</span
            >
          </li>
        </ul>
      </div>
    </div>

    <div class="footer-bottom">
      <div class="footer-legal">
        <span>© 2026 壁屿 · 保留所有权利</span>
        <span>ICP备案号：待补充</span>
        <span class="footer-police">
          <img :src="beianPolice" alt="公安备案" class="footer-police-img" />
          公安备案号：待补充
        </span>
      </div>
    </div>
  </footer>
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
  background: linear-gradient(
    180deg,
    var(--panel-color),
    var(--panel-solid)
  );
  -webkit-backdrop-filter: blur(24px) saturate(140%);
  backdrop-filter: blur(24px) saturate(140%);
}
.site-footer::before {
  content: "壁";
  position: absolute;
  right: -14px;
  bottom: -78px;
  z-index: 0;
  font-size: 330px;
  font-weight: 900;
  line-height: 1;
  color: var(--border-soft);
  pointer-events: none;
  user-select: none;
}
.footer-grid {
  position: relative;
  z-index: 1;
  display: grid;
  grid-template-columns: 1.7fr 1fr 1.25fr 1fr;
  gap: 32px;
  padding-bottom: 38px;
}
.footer-brand-top {
  display: flex;
  align-items: center;
  gap: 12px;
}
.footer-logo {
  width: 40px;
  height: 40px;
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  border-radius: 12px;
  background: linear-gradient(135deg, #fff, #dbe3ee);
  color: #111827;
  font-size: 20px;
  font-weight: 800;
  box-shadow:
    inset 0 1px 0 #fff,
    0 8px 20px rgba(0, 0, 0, 0.25);
}
.footer-brand-text {
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.footer-brand-text strong {
  color: var(--text-main);
  font-size: 17px;
  font-weight: 700;
  letter-spacing: 0.5px;
}
.footer-brand-text span {
  color: var(--text-muted);
  font-size: 9px;
  letter-spacing: 1.6px;
}
.footer-desc {
  max-width: 330px;
  margin: 16px 0 18px;
  color: var(--text-muted);
  font-size: 12px;
  line-height: 1.9;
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
  cursor: pointer;
  transition: color 0.2s ease;
}
.footer-link:hover {
  color: var(--text-main);
}
.footer-ico {
  flex: 0 0 auto;
  opacity: 0.65;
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
