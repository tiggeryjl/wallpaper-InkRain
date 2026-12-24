<script setup>
import { onMounted } from "vue";
import { initTheme } from "./utils/theme";
import { useUserStore } from "@/store/userloginstatus";

initTheme();

onMounted(() => {
  useUserStore().loadStorage();
});
</script>

<template>
  <router-view></router-view>
</template>

<style scoped></style>
