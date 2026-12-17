<script setup>
import { computed, onMounted, onUnmounted, ref } from "vue";

const props = defineProps({
  data: { type: Array, default: () => [] },
  labels: { type: Array, default: () => [] },
  height: { type: Number, default: 180 },
  color: { type: String, default: "#c9a96a" },
});

const padding = 24;
const uid = Math.random().toString(36).slice(2, 8);
const stageRef = ref(null);
const chartWidth = ref(520);
const activeIndex = ref(null);
let resizeObserver = null;

const measureWidth = () => {
  const width = stageRef.value?.getBoundingClientRect().width;
  if (width) chartWidth.value = Number(width.toFixed(2));
};

onMounted(() => {
  measureWidth();
  resizeObserver = new ResizeObserver(measureWidth);
  if (stageRef.value) resizeObserver.observe(stageRef.value);
});

onUnmounted(() => {
  resizeObserver?.disconnect();
});

const points = computed(() => {
  const values = props.data;
  if (!values.length) return [];
  const max = Math.max(...values) * 1.15 || 1;
  const stepX =
    values.length > 1
      ? (chartWidth.value - padding * 2) / (values.length - 1)
      : 0;
  return values.map((value, index) => ({
    x: padding + index * stepX,
    y: padding + (props.height - padding * 2) * (1 - value / max),
    value,
  }));
});

const linePath = computed(() =>
  points.value
    .map((point, index) => `${index === 0 ? "M" : "L"}${point.x},${point.y}`)
    .join(" "),
);

const areaPath = computed(() => {
  if (!points.value.length) return "";
  const base = props.height - padding;
  const first = points.value[0];
  const last = points.value[points.value.length - 1];
  const line = points.value
    .slice(1)
    .map((point) => `L${point.x},${point.y}`)
    .join(" ");
  return `M${first.x},${base} L${first.x},${first.y} ${line} L${last.x},${base} L${first.x},${base} Z`;
});

const hitZones = computed(() =>
  points.value.map((point, index, list) => {
    const previous = list[index - 1];
    const next = list[index + 1];
    const left = previous ? (previous.x + point.x) / 2 : 0;
    const right = next
      ? (point.x + next.x) / 2
      : chartWidth.value;
    return {
      index,
      x: left,
      width: Math.max(0, right - left),
    };
  }),
);

const activePoint = computed(() =>
  activeIndex.value === null ? null : points.value[activeIndex.value],
);

const activeLabel = computed(
  () => props.labels[activeIndex.value] ?? `第 ${Number(activeIndex.value) + 1} 项`,
);

const activeValue = computed(() => {
  if (activeIndex.value === null) return "";
  return Number(props.data[activeIndex.value] || 0).toLocaleString("zh-CN");
});

const tooltipStyle = computed(() => {
  if (!activePoint.value) return {};
  const xPercent = (activePoint.value.x / chartWidth.value) * 100;
  return {
    left: `${Math.min(92, Math.max(8, xPercent))}%`,
    top: `${(activePoint.value.y / props.height) * 100}%`,
  };
});
</script>

<template>
  <div class="mini-chart">
    <div
      ref="stageRef"
      class="chart-stage"
      :style="{ height: `${height}px` }"
      @mouseleave="activeIndex = null"
    >
      <svg
        :viewBox="`0 0 ${chartWidth} ${height}`"
        class="chart-svg"
        role="img"
      >
        <defs>
          <linearGradient :id="`grad-${uid}`" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" :stop-color="color" stop-opacity="0.35" />
            <stop offset="100%" :stop-color="color" stop-opacity="0" />
          </linearGradient>
        </defs>

        <g class="grid">
          <line
            v-for="index in 4"
            :key="index"
            :x1="padding"
            :x2="chartWidth - padding"
            :y1="padding + ((height - padding * 2) / 4) * (index - 1)"
            :y2="padding + ((height - padding * 2) / 4) * (index - 1)"
          />
        </g>

        <line
          class="x-axis"
          :x1="padding"
          :x2="chartWidth - padding"
          :y1="height - padding"
          :y2="height - padding"
        />
        <path :d="areaPath" :fill="`url(#grad-${uid})`" />
        <path
          :d="linePath"
          fill="none"
          :stroke="color"
          stroke-width="2.2"
          stroke-linecap="round"
          stroke-linejoin="round"
        />

        <line
          v-if="activePoint"
          class="active-guide"
          :x1="activePoint.x"
          :x2="activePoint.x"
          :y1="padding"
          :y2="height - padding"
        />

        <g class="dots">
          <circle
            v-for="(point, index) in points"
            :key="index"
            :cx="point.x"
            :cy="point.y"
            :r="activeIndex === index ? 4.5 : 3"
            :fill="color"
          />
        </g>

        <g class="axis-labels">
          <text
            v-for="(label, index) in labels"
            :key="index"
            :x="points[index]?.x ?? 0"
            :y="height - 5"
            text-anchor="middle"
          >
            {{ label }}
          </text>
        </g>

        <g class="hit-areas">
          <rect
            v-for="zone in hitZones"
            :key="zone.index"
            :x="zone.x"
            y="0"
            :width="zone.width"
            :height="height"
            fill="none"
            @mouseenter="activeIndex = zone.index"
          />
        </g>
      </svg>

      <div
        v-if="activePoint"
        class="chart-tooltip"
        :style="tooltipStyle"
        aria-hidden="true"
      >
        <span>{{ activeLabel }}</span>
        <strong>{{ activeValue }}</strong>
      </div>
    </div>

  </div>
</template>

<style scoped>
.mini-chart {
  width: 100%;
}

.chart-stage {
  position: relative;
  width: 100%;
}

.chart-svg {
  display: block;
  width: 100%;
  height: 100%;
  overflow: visible;
}

.grid line {
  stroke: var(--admin-border-strong);
  stroke-opacity: 0.72;
  stroke-dasharray: 3 4;
  shape-rendering: crispEdges;
}

.x-axis {
  stroke: var(--admin-border-strong);
  stroke-width: 1;
  shape-rendering: crispEdges;
}

.active-guide {
  stroke: var(--admin-accent-line);
  stroke-width: 1;
  stroke-dasharray: 3 3;
  pointer-events: none;
}

.dots {
  pointer-events: none;
}

.hit-areas rect {
  fill: none;
  cursor: crosshair;
  pointer-events: all;
}

.axis-labels text {
  fill: var(--admin-text-muted);
  font-size: 11px;
  pointer-events: none;
}

.chart-tooltip {
  position: absolute;
  z-index: 3;
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 5px 9px;
  border: 1px solid var(--admin-accent-line);
  color: var(--admin-text);
  background: var(--admin-panel);
  box-shadow: 0 6px 18px rgba(0, 0, 0, 0.22);
  font-size: 11px;
  white-space: nowrap;
  transform: translate(-50%, calc(-100% - 10px));
  pointer-events: none;
}

.chart-tooltip span {
  color: var(--admin-text-muted);
}

.chart-tooltip strong {
  color: var(--admin-accent);
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

</style>
