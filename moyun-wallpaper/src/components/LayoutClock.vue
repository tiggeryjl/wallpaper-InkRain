<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from "vue";

const clockNow = ref(new Date());
const clockParts = computed(() =>
  [
    clockNow.value.getHours(),
    clockNow.value.getMinutes(),
    clockNow.value.getSeconds(),
  ].map((value) => String(value).padStart(2, "0")),
);
const clockDateParts = computed(() => {
  const date = clockNow.value;
  return [
    String(date.getFullYear()),
    String(date.getMonth() + 1).padStart(2, "0"),
    String(date.getDate()).padStart(2, "0"),
  ];
});
const clockLabel = computed(
  () =>
    `当前时间 ${clockDateParts.value[0]}年${clockDateParts.value[1]}月${clockDateParts.value[2]}日 ${clockParts.value[0]}时${clockParts.value[1]}分${clockParts.value[2]}秒`,
);
const WEEK_LABELS = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"];
const CLOCK_COLORS = [
  { dark: "#5bb49f", light: "#2f8b76" },
  { dark: "#8fb4e7", light: "#2563eb" },
  { dark: "#c3b1ea", light: "#6d4fc4" },
  { dark: "#e8a87c", light: "#c2622c" },
  { dark: "#7fc7d9", light: "#1d7f95" },
  { dark: "#d4b483", light: "#8a6a2f" },
  { dark: "#9ad0a8", light: "#2c8a55" },
  { dark: "#e79fb0", light: "#c04a63" },
];

const clockColorIndex = ref(Math.floor(Math.random() * CLOCK_COLORS.length));
const clockColor = computed(() => CLOCK_COLORS[clockColorIndex.value]);
const rotateClockColor = () => {
  const step = 1 + Math.floor(Math.random() * (CLOCK_COLORS.length - 1));
  clockColorIndex.value = (clockColorIndex.value + step) % CLOCK_COLORS.length;
};

const clockDateValue = computed(() => clockDateParts.value.join("."));
const clockWeekText = computed(() => WEEK_LABELS[clockNow.value.getDay()]);
const yearTarget = computed(() => clockNow.value.getFullYear() + 1);
const yearCountdown = computed(() => {
  const now = clockNow.value;
  const target = new Date(now.getFullYear() + 1, 0, 1);
  const totalSeconds = Math.max(0, Math.floor((target - now) / 1000));
  const days = Math.floor(totalSeconds / 86400);
  const hours = String(Math.floor((totalSeconds % 86400) / 3600)).padStart(
    2,
    "0",
  );
  const minutes = String(Math.floor((totalSeconds % 3600) / 60)).padStart(
    2,
    "0",
  );
  const seconds = String(totalSeconds % 60).padStart(2, "0");
  return `${days}天 ${hours}:${minutes}:${seconds}`;
});

let clockTimer = null;
let lastClockMinute = new Date().getMinutes();
const tickClock = () => {
  clockNow.value = new Date();
  if (clockNow.value.getMinutes() !== lastClockMinute) {
    lastClockMinute = clockNow.value.getMinutes();
    rotateClockColor();
  }
  clockTimer = window.setTimeout(
    tickClock,
    1000 - (Date.now() % 1000) + 8,
  );
};

const traceTop = ref(null);
const traceRight = ref(null);
const traceBottom = ref(null);
const traceLeft = ref(null);
const reduceMotion =
  typeof window !== "undefined" &&
  window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
const clampUnit = (value) => Math.min(1, Math.max(0, value));
let traceRaf = null;

const stepTrace = () => {
  const topEl = traceTop.value;
  const rightEl = traceRight.value;
  if (topEl && rightEl) {
    const width = topEl.offsetWidth;
    const height = rightEl.offsetHeight;
    const perimeter = 2 * (width + height) || 1;
    const widthRatio = width / perimeter;
    const heightRatio = height / perimeter;
    const now = new Date();
    const progress = (now.getSeconds() + now.getMilliseconds() / 1000) / 60;

    topEl.style.transform = `scaleX(${clampUnit(progress / widthRatio)})`;
    rightEl.style.transform = `scaleY(${clampUnit(
      (progress - widthRatio) / heightRatio,
    )})`;
    if (traceBottom.value) {
      traceBottom.value.style.transform = `scaleX(${clampUnit(
        (progress - widthRatio - heightRatio) / widthRatio,
      )})`;
    }
    if (traceLeft.value) {
      traceLeft.value.style.transform = `scaleY(${clampUnit(
        (progress - widthRatio - heightRatio - widthRatio) / heightRatio,
      )})`;
    }
  }
  traceRaf = window.requestAnimationFrame(stepTrace);
};

onMounted(() => {
  tickClock();
  if (!reduceMotion) traceRaf = window.requestAnimationFrame(stepTrace);
});

onBeforeUnmount(() => {
  window.clearTimeout(clockTimer);
  if (traceRaf) window.cancelAnimationFrame(traceRaf);
});
</script>

<template>
  <div
    class="nav-clock"
    :style="{
      '--clock-dark': clockColor.dark,
      '--clock-light': clockColor.light,
    }"
    role="timer"
    aria-live="off"
    :aria-label="clockLabel"
    :title="clockLabel"
  >
    <span class="clock-date-block">
      <span class="clock-date-text">
        <span class="clock-date-num">{{ clockDateValue }}</span>
        <span class="clock-week">{{ clockWeekText }}</span>
      </span>
      <span class="clock-countdown">
        <em>距 {{ yearTarget }} 年</em>
        <b>{{ yearCountdown }}</b>
      </span>
    </span>
    <span class="clock-box">
      <span class="clock-trace" aria-hidden="true">
        <i ref="traceTop" class="trace-side trace-top"></i>
        <i ref="traceRight" class="trace-side trace-right"></i>
        <i ref="traceBottom" class="trace-side trace-bottom"></i>
        <i ref="traceLeft" class="trace-side trace-left"></i>
      </span>
      <span class="clock-hm">{{ clockParts[0] }}:{{ clockParts[1] }}</span>
    </span>
  </div>
</template>

<style scoped>
.nav-clock {
  --clock-accent: var(--clock-dark, #5bb49f);
  --clock-glow: var(--clock-dark, #5bb49f);
  display: inline-flex;
  align-items: center;
  gap: 10px;
  height: 38px;
  flex-shrink: 0;
  user-select: none;
}

html[data-theme="light"] .nav-clock {
  --clock-accent: var(--clock-light, #2f8b76);
  --clock-glow: var(--clock-light, #2f8b76);
}

.clock-date-block {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 3px;
}

.clock-date-text {
  display: inline-flex;
  align-items: baseline;
  gap: 6px;
  color: var(--text-muted);
  font-size: 10px;
  letter-spacing: 0.12em;
  white-space: nowrap;
}

.clock-countdown {
  display: inline-flex;
  align-items: baseline;
  gap: 5px;
  color: var(--text-muted);
  font-size: 9.5px;
  letter-spacing: 0.04em;
  white-space: nowrap;
}

.clock-countdown em {
  font-style: normal;
  opacity: 0.8;
}

.clock-countdown b {
  color: var(--clock-accent);
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.clock-date-num {
  color: var(--text-secondary);
  font-size: 11.5px;
  font-weight: 600;
  letter-spacing: 0.06em;
  font-variant-numeric: tabular-nums;
}

.clock-week {
  color: var(--text-muted);
  font-size: 10.5px;
  letter-spacing: 0.08em;
}

.clock-box {
  position: relative;
  display: flex;
  align-items: center;
  gap: 8px;
  height: 38px;
  padding: 0 10px;
  border: 1px solid var(--border-soft);
}

.clock-trace {
  position: absolute;
  inset: -1px;
  pointer-events: none;
}

.trace-side {
  position: absolute;
  display: block;
  overflow: hidden;
  background: var(--clock-glow);
  transition: background-color 0.8s ease;
  will-change: transform;
}

.trace-side::after {
  content: "";
  position: absolute;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.92),
    transparent
  );
  animation: traceGlassX 2.8s linear infinite;
}

.trace-top::after,
.trace-bottom::after {
  top: 0;
  bottom: 0;
  left: 0;
  width: 55%;
}

.trace-right::after,
.trace-left::after {
  top: 0;
  right: 0;
  left: 0;
  height: 55%;
  background: linear-gradient(
    180deg,
    transparent,
    rgba(255, 255, 255, 0.92),
    transparent
  );
  animation-name: traceGlassY;
}

.trace-right::after {
  animation-delay: 0.7s;
}

.trace-bottom::after {
  animation-delay: 1.4s;
}

.trace-left::after {
  animation-delay: 2.1s;
}

@keyframes traceGlassX {
  from {
    transform: translateX(-120%);
  }
  to {
    transform: translateX(300%);
  }
}

@keyframes traceGlassY {
  from {
    transform: translateY(-120%);
  }
  to {
    transform: translateY(300%);
  }
}

.trace-top {
  top: 0;
  right: 0;
  left: 0;
  height: 1.5px;
  transform: scaleX(0);
  transform-origin: left center;
}

.trace-right {
  top: 0;
  right: 0;
  bottom: 0;
  width: 1.5px;
  transform: scaleY(0);
  transform-origin: center top;
}

.trace-bottom {
  right: 0;
  bottom: 0;
  left: 0;
  height: 1.5px;
  transform: scaleX(0);
  transform-origin: right center;
}

.trace-left {
  top: 0;
  bottom: 0;
  left: 0;
  width: 1.5px;
  transform: scaleY(0);
  transform-origin: center bottom;
}

.clock-hm {
  min-width: 4.4ch;
  color: var(--text-main);
  font-family:
    "Segoe UI", "SF Pro Display", "Helvetica Neue", Arial, sans-serif;
  font-size: 20px;
  font-weight: 700;
  font-variant-numeric: tabular-nums;
  line-height: 1;
  letter-spacing: 0.02em;
  text-align: center;
}

@media (max-width: 1400px) {
  .nav-clock {
    gap: 8px;
  }

  .clock-hm {
    font-size: 18px;
  }

  .clock-date-text {
    gap: 5px;
  }

  .clock-date-num {
    font-size: 11px;
  }

  .clock-week {
    font-size: 10px;
  }
}

@media (max-width: 1240px) {
  .nav-clock {
    gap: 6px;
  }

  .clock-box {
    gap: 6px;
    padding: 2px 8px 3px;
  }

  .clock-hm {
    font-size: 16px;
    letter-spacing: 0.03em;
  }

  .clock-date-num {
    font-size: 10.5px;
  }

  .clock-week {
    font-size: 9.5px;
  }
}

@media (max-width: 1100px) {
  .nav-clock {
    gap: 4px;
  }

  .clock-date-block {
    display: none;
  }

  .clock-hm {
    font-size: 14px;
  }
}

@media (max-width: 960px) {
  .nav-clock {
    display: none;
  }
}

@media (prefers-reduced-motion: reduce) {
  .trace-side {
    transform: none !important;
  }

  .trace-side::after {
    display: none;
  }
}
</style>
