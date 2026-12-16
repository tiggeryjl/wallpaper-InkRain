<script setup>
import { computed } from "vue";

const props = defineProps({
  data: { type: Array, default: () => [] },
  labels: { type: Array, default: () => [] },
  height: { type: Number, default: 180 },
  color: { type: String, default: "#c9a96a" },
});

const width = 520;
const padding = 24;
const uid = Math.random().toString(36).slice(2, 8);

const points = computed(() => {
  const values = props.data;
  if (!values.length) return [];
  const max = Math.max(...values) * 1.15 || 1;
  const stepX =
    values.length > 1 ? (width - padding * 2) / (values.length - 1) : 0;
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
  return `M${first.x},${base} ${linePath.value} L${last.x},${base} Z`;
});
</script>

<template>
  <div class="mini-chart">
    <svg
      :viewBox="`0 0 ${width} ${height}`"
      preserveAspectRatio="none"
      class="chart-svg"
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
          :x2="width - padding"
          :y1="padding + ((height - padding * 2) / 4) * (index - 1)"
          :y2="padding + ((height - padding * 2) / 4) * (index - 1)"
        />
      </g>
      <path :d="areaPath" :fill="`url(#grad-${uid})`" />
      <path
        :d="linePath"
        fill="none"
        :stroke="color"
        stroke-width="2.2"
        stroke-linecap="round"
        stroke-linejoin="round"
      />
      <g class="dots">
        <circle
          v-for="(point, index) in points"
          :key="index"
          :cx="point.x"
          :cy="point.y"
          r="3"
          :fill="color"
        />
      </g>
    </svg>
    <div v-if="labels.length" class="chart-labels">
      <span v-for="(label, index) in labels" :key="index">{{ label }}</span>
    </div>
  </div>
</template>

<style scoped>
.mini-chart {
  width: 100%;
}

.chart-svg {
  width: 100%;
  height: v-bind('height + "px"');
  display: block;
}

.grid line {
  stroke: var(--admin-border);
  stroke-dasharray: 3 4;
}

.chart-labels {
  display: flex;
  justify-content: space-between;
  padding: 6px 24px 0;
  color: var(--admin-text-muted);
  font-size: 11px;
}
</style>
