import { createRouter, createWebHistory } from "vue-router";
import LoginView from "@/views/login/index.vue";
import LayoutView from "@/views/layout/index.vue";
import DashboardView from "@/views/smartInfo/dashboard/index.vue";
import TrendsView from "@/views/smartInfo/trends/index.vue";
import WallpaperListView from "@/views/wallpaper/list/index.vue";
import CategoryView from "@/views/wallpaper/category/index.vue";
import TagView from "@/views/wallpaper/tag/index.vue";
import CommunityView from "@/views/wallpaper/community/index.vue";
import UploadInfoView from "@/views/wallpaper/UploadInfo.vue";
import UserView from "@/views/user/index.vue";
import CommentView from "@/views/review/comment/index.vue";
import ReportView from "@/views/review/report/index.vue";
import CalendarView from "@/views/sysLog/calendar/index.vue";
import OperLogView from "@/views/sysLog/operlog/index.vue";
import RoleView from "@/views/sys/role/index.vue";
import MenuView from "@/views/sys/menu/index.vue";
import AnnouncementView from "@/views/sysSetting/announcement/index.vue";
import SettingView from "@/views/sysSetting/setting/index.vue";
import ProtectionView from "@/views/security/protection/index.vue";
import BanView from "@/views/security/ban/index.vue";
import SafetyLogView from "@/views/security/safetyLog/index.vue";
import RecycleView from "@/views/security/recycle/index.vue";
import PayView from "@/views/account/pay/index.vue";
import NoticeCenterView from "@/views/NoticeCenter/notice/index.vue";
import EmailView from "@/views/NoticeCenter/email/index.vue";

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
      redirect: "/dashboard",
      children: [
        { path: "dashboard", name: "dashboard", component: DashboardView },
        { path: "trends", name: "trends", component: TrendsView },
        { path: "wallpaper", name: "wallpaper", component: WallpaperListView },
        { path: "category", name: "category", component: CategoryView },
        { path: "tag", name: "tag", component: TagView },
        { path: "community", name: "community", component: CommunityView },
        { path: "uploadInfo", name: "uploadInfo", component: UploadInfoView },
        { path: "user", name: "user", component: UserView },
        { path: "comment", name: "comment", component: CommentView },
        { path: "report", name: "report", component: ReportView },
        { path: "calendar", name: "calendar", component: CalendarView },
        { path: "operlog", name: "operlog", component: OperLogView },
        { path: "role", name: "role", component: RoleView },
        { path: "menu", name: "menu", component: MenuView },
        {
          path: "announcement",
          name: "announcement",
          component: AnnouncementView,
        },
        { path: "setting", name: "setting", component: SettingView },
        { path: "protection", name: "protection", component: ProtectionView },
        { path: "ban", name: "ban", component: BanView },
        { path: "safetyLog", name: "safetyLog", component: SafetyLogView },
        { path: "recycle", name: "recycle", component: RecycleView },
        { path: "pay", name: "pay", component: PayView },
        { path: "notice", name: "notice", component: NoticeCenterView },
        { path: "email", name: "email", component: EmailView },
      ],
    },
    { path: "/login", name: "login", component: LoginView },
  ],
  scrollBehavior() {
    return { top: 0 };
  },
});

export default router;
