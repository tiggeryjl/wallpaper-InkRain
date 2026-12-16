<script setup>
import { getIcon } from "@/utils/icons";

defineProps({
  name: { type: String, required: true },
  size: { type: [Number, String], default: 19 },
});
</script>

<template>
  <svg
    class="admin-icon"
    :width="size"
    :height="size"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    stroke-width="1.6"
    stroke-linecap="round"
    stroke-linejoin="round"
    v-html="getIcon(name)"
  ></svg>
</template>

<style scoped>
.admin-icon {
  display: inline-block;
  vertical-align: middle;
  flex-shrink: 0;
}
</style>
