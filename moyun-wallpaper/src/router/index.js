import { createRouter, createWebHistory } from "vue-router";
import LayoutView from "@/views/layout/index.vue";
import LandscapeView from "@/views/landscape/index.vue";
import PortraitView from "@/views/portrait/index.vue";
import CommunityView from "@/views/community/index.vue";
import LoginView from "@/views/login/index.vue";
import WallpaperDetailView from "@/components/WallpaperDetail.vue";

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) return savedPosition;
    else return { top: 0 };
  },
  routes: [
    {
      path: "",
      name: "",
      component: LayoutView,
      redirect: "/landscape",
      children: [
        {
          path: "landscape",
          name: "landscape",
          component: LandscapeView,
        },
        {
          path: "portrait",
          name: "portrait",
          component: PortraitView,
        },
        {
          path: "community",
          name: "community",
          component: CommunityView,
        },
        {
          path: "/wallpaper/:id",
          name: "wallpaper",
          component: WallpaperDetailView,
        },
      ],
    },
    {
      path: "/login",
      name: "login",
      component: LoginView,
    },
  ],
  scrollBehavior() {
    return { top: 0 };
  },
});

export default router;
