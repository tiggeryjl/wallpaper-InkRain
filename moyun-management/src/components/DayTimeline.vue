<script setup>
import { computed } from "vue";
import Icon from "@/components/icon/Icon.vue";
import { fmtTime } from "@/utils/sun";

const props = defineProps({
  sunrise: { type: Date, required: true },
  sunset: { type: Date, required: true },
  now: { type: Date, required: true },
});

const toHour = (date) =>
  date.getHours() + date.getMinutes() / 60 + date.getSeconds() / 3600;
const toPercent = (hour) => Math.min(100, Math.max(0, (hour / 24) * 100));

const sunrisePercent = computed(() => toPercent(toHour(props.sunrise)));
const sunsetPercent = computed(() => toPercent(toHour(props.sunset)));
const nowPercent = computed(() => toPercent(toHour(props.now)));
const dayWidth = computed(() =>
  Math.max(0, sunsetPercent.value - sunrisePercent.value),
);
const nowLabel = computed(() => fmtTime(props.now));
</script>

<template>
  <div class="day-timeline">
    <div class="tl-track">
      <div class="tl-grid">
        <span
          v-for="hour in [6, 12, 18]"
          :key="hour"
          :style="{ left: (hour / 24) * 100 + '%' }"
        ></span>
      </div>
      <div
        class="tl-day"
        :style="{ left: sunrisePercent + '%', width: dayWidth + '%' }"
      ></div>
      <div
        class="tl-tick tl-sunrise"
        :style="{ left: sunrisePercent + '%' }"
      >
        <span class="tl-tick-icon">
          <Icon name="sun" :size="16" />
        </span>
        <span class="tl-tick-label">日出 {{ fmtTime(sunrise) }}</span>
      </div>
      <div class="tl-tick tl-sunset" :style="{ left: sunsetPercent + '%' }">
        <span class="tl-tick-icon">
          <Icon name="moon" :size="16" />
        </span>
        <span class="tl-tick-label">日落 {{ fmtTime(sunset) }}</span>
      </div>
      <div class="tl-now" :style="{ left: nowPercent + '%' }">
        <span class="tl-now-line"></span>
        <span class="tl-now-label">现在 {{ nowLabel }}</span>
      </div>
    </div>
    <div class="tl-axis">
      <span>00:00</span>
      <span>06:00</span>
      <span>12:00</span>
      <span>18:00</span>
      <span>24:00</span>
    </div>
  </div>
</template>

<style scoped>
.day-timeline {
  width: 100%;
  padding-top: 18px;
}

.tl-track {
  position: relative;
  height: 14px;
  margin: 0 36px;
  border-radius: 7px;
  background: var(--admin-border);
}

.tl-grid span {
  position: absolute;
  top: 0;
  bottom: 0;
  width: 1px;
  background: var(--admin-text);
  opacity: 0.22;
}

.tl-day {
  position: absolute;
  top: 0;
  bottom: 0;
  border-radius: 7px;
  background: var(--admin-accent);
}

.tl-tick {
  position: absolute;
  top: 0;
  bottom: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  transform: translateX(-50%);
}

.tl-tick-icon {
  width: 26px;
  height: 26px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  border: 1px solid var(--admin-border);
  border-radius: 50%;
  background: var(--admin-panel-soft);
  transform: translateY(-50%);
}

.tl-sunrise .tl-tick-icon {
  color: var(--admin-warning);
}

.tl-sunset .tl-tick-icon {
  color: var(--admin-info);
}

.tl-tick-label {
  position: absolute;
  top: 13px;
  color: var(--admin-text-muted);
  font-size: 10px;
  white-space: nowrap;
}

.tl-now {
  position: absolute;
  top: -4px;
  bottom: -4px;
  z-index: 2;
  display: flex;
  flex-direction: column;
  align-items: center;
  transform: translateX(-50%);
}

.tl-now-line {
  width: 2px;
  height: 22px;
  border-radius: 1px;
  background: var(--admin-danger);
}

.tl-now-label {
  position: absolute;
  top: -18px;
  color: var(--admin-danger);
  font-size: 10px;
  font-weight: 600;
  white-space: nowrap;
}

.tl-axis {
  display: flex;
  justify-content: space-between;
  margin: 18px 36px 0;
  color: var(--admin-text-muted);
  font-size: 10px;
}
</style>
