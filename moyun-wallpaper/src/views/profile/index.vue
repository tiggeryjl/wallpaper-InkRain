<script setup>
import { computed, onBeforeUnmount, reactive, ref } from "vue";
import { useRouter } from "vue-router";
import { ElMessage } from "element-plus";
import { useUserStore } from "@/store/userloginstatus";

const router = useRouter();
const userStore = useUserStore();

const profile = reactive({
  name: "墨云用户",
  account: "moyun_user",
  email: "moyun@example.com",
  phone: "13800138000",
  signature: "收集每一帧光影，装进你的屏幕。",
  avatar: "墨",
  avatarImage: "",
  avatarBg: "linear-gradient(135deg, #4f7d6a, #283b36)",
  joinedAt: "2026-01-08",
  posts: [
    {
      id: "post-01",
      title: "雨后山谷的晨光",
      excerpt: "清晨的山谷起了一层薄雾，光从云缝里落下来，很安静。",
      cover: "https://picsum.photos/seed/moyun-post-01/720/460",
      tags: ["风景", "4K"],
      time: "2026-03-16",
      likes: 328,
      comments: 24,
      views: 5620,
    },
    {
      id: "post-02",
      title: "海岸线最后的暖色",
      excerpt: "日落前的海面和天空连成同一种颜色，像一幅流动的画。",
      cover: "https://picsum.photos/seed/moyun-post-02/720/460",
      tags: ["海岸", "治愈"],
      time: "2026-03-09",
      likes: 246,
      comments: 18,
      views: 4180,
    },
    {
      id: "post-03",
      title: "雨夜的霓虹街道",
      excerpt: "下雨的夜晚让城市更安静，霓虹灯在地面倒映出另一种色彩。",
      cover: "https://picsum.photos/seed/moyun-post-03/720/460",
      tags: ["城市", "夜景"],
      time: "2026-02-27",
      likes: 512,
      comments: 36,
      views: 8940,
    },
  ],
  likes: [
    {
      id: 7,
      title: "夏日晴空",
      category: "动漫",
      resolution: "4K",
      orientation: "横屏",
      downloads: 3762,
      time: "2026-03-18",
      thumb: "https://picsum.photos/seed/moyun-like-07/720/480",
    },
    {
      id: 21,
      title: "雪地狐狸",
      category: "动物",
      resolution: "4K",
      orientation: "横屏",
      downloads: 3014,
      time: "2026-03-11",
      thumb: "https://picsum.photos/seed/moyun-like-21/720/480",
    },
    {
      id: 34,
      title: "纯色留白",
      category: "极简",
      resolution: "4K",
      orientation: "竖屏",
      downloads: 2468,
      time: "2026-03-02",
      thumb: "https://picsum.photos/seed/moyun-like-34/720/480",
    },
    {
      id: 45,
      title: "山间晨雾",
      category: "风景",
      resolution: "2K",
      orientation: "横屏",
      downloads: 3286,
      time: "2026-02-20",
      thumb: "https://picsum.photos/seed/moyun-like-45/720/480",
    },
  ],
  favorites: [
    {
      id: 12,
      title: "赛博街区",
      category: "游戏",
      resolution: "4K",
      orientation: "横屏",
      downloads: 3891,
      time: "2026-03-15",
      thumb: "https://picsum.photos/seed/moyun-favorite-12/720/480",
    },
    {
      id: 18,
      title: "樱花列车",
      category: "动漫",
      resolution: "1080P",
      orientation: "竖屏",
      downloads: 2587,
      time: "2026-02-26",
      thumb: "https://picsum.photos/seed/moyun-favorite-18/720/480",
    },
    {
      id: 28,
      title: "城市霓虹",
      category: "城市",
      resolution: "4K",
      orientation: "横屏",
      downloads: 4218,
      time: "2026-02-12",
      thumb: "https://picsum.photos/seed/moyun-favorite-28/720/480",
    },
    {
      id: 39,
      title: "几何光影",
      category: "极简",
      resolution: "2K",
      orientation: "横屏",
      downloads: 2196,
      time: "2026-02-03",
      thumb: "https://picsum.photos/seed/moyun-favorite-39/720/480",
    },
  ],
  following: [
    {
      id: "u-linjian",
      name: "林间雾",
      avatar: "林",
      avatarBg: "#4f7d6a",
      signature: "只拍清晨和傍晚的光。",
      followers: 12800,
      followed: true,
    },
    {
      id: "u-yunjian",
      name: "云间客",
      avatar: "云",
      avatarBg: "#6c8cff",
      signature: "在城市里收集安静的角落。",
      followers: 7600,
      followed: true,
    },
    {
      id: "u-guangying",
      name: "光影诗人",
      avatar: "光",
      avatarBg: "#a56a54",
      signature: "用光影写一些不被注意的句子。",
      followers: 4320,
      followed: true,
    },
  ],
  followers: [
    {
      id: "f-xingye",
      name: "星野",
      avatar: "星",
      avatarBg: "#6c8cff",
      signature: "喜欢星空与长曝光。",
      followers: 2150,
      mutual: true,
    },
    {
      id: "f-alan",
      name: "阿岚",
      avatar: "岚",
      avatarBg: "#a56a54",
      signature: "壁纸收藏爱好者。",
      followers: 980,
      mutual: false,
    },
    {
      id: "f-xiangsu",
      name: "像素猎人",
      avatar: "像",
      avatarBg: "#725e91",
      signature: "像素级挑图，只留最顺眼的。",
      followers: 3460,
      mutual: false,
    },
  ],
});

const pointsLevel = 4;
const pointsTitle = "溪山墨痕";
const levelColor = "#5f83e8";
const displayPoints = 1280;
const pointsTargetText = 1800;
const nextPointsTitle = "云起溪山间";
const pointsGap = 520;
const pointsGapText = "520 积分";
const pointsBarWidth = 35;

const statItems = [
  { label: "发帖", value: 15 },
  { label: "分享", value: 32 },
  { label: "获赞", value: 128 },
  { label: "获览", value: 56 },
  { label: "关注", value: 24 },
  { label: "粉丝", value: 36 },
];

const reviewerApplied = ref(false);
const reviewerTip = ref("");
const certificateTip = ref("");
const followedUser = ref(false);
const settingsOpen = ref(false);
const logoutConfirmOpen = ref(false);
const reviewerOpen = ref(false);
const reviewerReadLeft = ref(0);
const reviewerAgreed = ref(false);
const reviewerForm = reactive({
  contact: profile.email,
  reason: "",
  signature: "",
});
const reviewerFormError = ref("");
const certificateOpen = ref(false);
const certificateLoading = ref(false);
const certificatePublished = ref(false);
const publishingCertificate = ref(false);
const certificateCanvas = ref(null);
const pointsRulesOpen = ref(false);
const pointsRecordsOpen = ref(false);
let certificateTimer = null;
let publishCertificateTimer = null;
let reviewerReadTimer = null;

const pointsRecords = [
  {
    id: "record-01",
    method: "每日登录",
    amount: 3,
    at: "2026-12-26T08:30:00+08:00",
  },
  {
    id: "record-02",
    method: "社区发布内容",
    amount: 5,
    at: "2026-12-25T19:20:00+08:00",
  },
  {
    id: "record-03",
    method: "壁纸点赞 · 发布者",
    amount: 1,
    at: "2026-12-25T14:10:00+08:00",
  },
  {
    id: "record-04",
    method: "超过 7 天未登录",
    amount: -1,
    at: "2026-12-18T09:00:00+08:00",
  },
];

const editOpen = ref(false);
const avatarInput = ref(null);
const editForm = reactive({
  name: profile.name,
  email: profile.email,
  signature: profile.signature,
  avatarImage: profile.avatarImage,
});
const editError = ref("");
const remainingNameChanges = ref(3);
const emailChanged = computed(() => editForm.email !== profile.email);
const codeInput = ref("");
const codeSent = ref(false);
const countdown = ref(0);
const pwdMode = ref("verify");
const pwdOld = ref("");
const pwdCode = ref("");
const pwdCountdown = ref(0);
const pwdCodeSent = ref(false);
const pwdNew = ref("");
const pwdConfirm = ref("");
const pwdError = ref("");
const pwdSuccess = ref("");

const privacyOpen = ref(false);
const privacyOptions = [
  {
    key: "publicProfile",
    label: "公开个人主页",
    desc: "允许其他用户访问我的个人主页",
  },
  { key: "showPosts", label: "公开我的帖子", desc: "允许他人查看我发布的帖子" },
  { key: "showLikes", label: "公开我的喜欢", desc: "允许他人查看我喜欢的壁纸" },
  {
    key: "showFavorites",
    label: "公开我的收藏",
    desc: "允许他人查看我收藏的壁纸",
  },
  {
    key: "showFollowing",
    label: "公开关注列表",
    desc: "允许他人查看我的关注列表",
  },
  { key: "showFollowers", label: "公开粉丝列表", desc: "允许他人查看我的粉丝" },
  {
    key: "showLastLogin",
    label: "显示最近登录",
    desc: "在个人信息中显示最近登录时间",
  },
];
const privacyForm = reactive({
  publicProfile: true,
  showLikes: true,
  showFavorites: true,
  showFollowing: true,
  showLastLogin: false,
});

const permissionOpen = ref(false);
const permissionEditingPostId = ref("");
const permissionModes = [
  { value: "public", label: "公开", desc: "所有用户均可查看" },
  { value: "following", label: "仅关注可见", desc: "只有已关注用户可见" },
  { value: "private", label: "仅自己可见", desc: "其他用户不可查看" },
  { value: "whitelist", label: "指定用户可见", desc: "仅选中的用户可以查看" },
  { value: "blacklist", label: "指定用户不可见", desc: "选中的用户不可查看" },
];
const permissionForm = reactive({
  visibility: "public",
});
const selectedPermissionUsers = ref([]);
const permissionError = ref("");
const isTargetedPermission = computed(() =>
  ["whitelist", "blacklist"].includes(permissionForm.visibility),
);
const allSelectableUsers = computed(() => [
  ...profile.following,
  ...profile.followers,
]);

const rewardOpen = ref(false);
const rewardDone = ref(false);
const rewardOptions = [5, 10, 20, 50];
const rewardAmount = ref(10);
const rewardCustom = ref(false);
const rewardCustomValue = ref("");
const rewardError = ref("");
const rewardChannel = ref("wechat");
const rewardSubmitting = ref(false);
const rewardPaid = ref(0);
const rewardTotal = computed(() => {
  if (rewardCustom.value) return Number(rewardCustomValue.value) || 0;
  return rewardAmount.value;
});
let emailCodeTimer = null;
let pwdCodeTimer = null;
let rewardTimer = null;

const openReviewerDialog = () => {
  window.clearInterval(reviewerReadTimer);
  reviewerAgreed.value = false;
  reviewerReadLeft.value = 5;
  reviewerForm.contact = profile.email;
  reviewerForm.reason = "";
  reviewerForm.signature = "";
  reviewerFormError.value = "";
  reviewerOpen.value = true;
  reviewerReadTimer = window.setInterval(() => {
    reviewerReadLeft.value -= 1;
    if (reviewerReadLeft.value <= 0) {
      window.clearInterval(reviewerReadTimer);
      reviewerReadTimer = null;
      reviewerReadLeft.value = 0;
    }
  }, 1000);
};

const closeReviewerDialog = () => {
  window.clearInterval(reviewerReadTimer);
  reviewerReadTimer = null;
  reviewerOpen.value = false;
};

const applyReviewer = () => {
  if (reviewerApplied.value) {
    ElMessage.info("审核员申请正在审核中");
    return;
  }
  openReviewerDialog();
};

const submitReviewer = () => {
  reviewerApplied.value = true;
  reviewerTip.value = "审核员申请已提交，请等待审核";
  closeReviewerDialog();
  ElMessage.success(reviewerTip.value);
};

const drawCertificate = () => {
  const canvas = certificateCanvas.value;
  if (!canvas) return;

  canvas.width = 1200;
  canvas.height = 800;
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#f8efdc";
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.strokeStyle = "#b89043";
  ctx.lineWidth = 12;
  ctx.strokeRect(36, 36, 1128, 728);
  ctx.strokeStyle = "rgba(184, 144, 67, 0.45)";
  ctx.lineWidth = 2;
  ctx.strokeRect(58, 58, 1084, 684);
  ctx.fillStyle = "#6f4c1d";
  ctx.textAlign = "center";
  ctx.font = "bold 64px serif";
  ctx.fillText("荣誉证书", 600, 190);
  ctx.font = "28px serif";
  ctx.fillText("墨云壁纸 · 等级荣誉", 600, 242);
  ctx.fillStyle = "#3f2d16";
  ctx.font = "36px serif";
  ctx.fillText(`授予 ${profile.name}`, 600, 350);
  ctx.font = "30px serif";
  ctx.fillText(`Lv.${pointsLevel} · ${pointsTitle}`, 600, 420);
  ctx.font = "24px serif";
  ctx.fillText("感谢你为墨云壁纸社区带来的优质内容", 600, 510);
  ctx.fillStyle = "#8a6a35";
  ctx.font = "22px serif";
  ctx.fillText("墨云壁纸", 600, 650);
  ctx.fillText("2026 年 12 月 26 日", 600, 690);
};

const openCertificate = () => {
  certificateOpen.value = true;
  certificateLoading.value = true;
  certificatePublished.value = false;
  certificateTip.value = "当前等级可领取荣誉证书";
  window.clearTimeout(certificateTimer);
  certificateTimer = window.setTimeout(() => {
    drawCertificate();
    certificateLoading.value = false;
  }, 250);
};

const closeCertificate = () => {
  window.clearTimeout(certificateTimer);
  window.clearTimeout(publishCertificateTimer);
  certificateOpen.value = false;
  certificateLoading.value = false;
  publishingCertificate.value = false;
};

const downloadCertificate = () => {
  const canvas = certificateCanvas.value;
  if (!canvas) return;
  const link = document.createElement("a");
  link.download = `墨云壁纸-荣誉证书-${profile.name}.png`;
  link.href = canvas.toDataURL("image/png");
  link.click();
};

const publishCertificate = () => {
  publishingCertificate.value = true;
  window.clearTimeout(publishCertificateTimer);
  publishCertificateTimer = window.setTimeout(() => {
    publishingCertificate.value = false;
    certificatePublished.value = true;
    ElMessage.success("荣誉证书已发布到社区");
  }, 500);
};

const openPointsRules = () => {
  pointsRulesOpen.value = true;
};

const openPointsRecords = () => {
  pointsRecordsOpen.value = true;
};

const formatRecordTime = (value) => {
  const date = new Date(value);
  return `${date.getMonth() + 1}月${date.getDate()}日 ${String(
    date.getHours(),
  ).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}`;
};

const toggleUserFollow = () => {
  followedUser.value = !followedUser.value;
  ElMessage.success(followedUser.value ? "关注成功" : "已取消关注");
};

const openReward = () => {
  rewardDone.value = false;
  rewardAmount.value = 10;
  rewardCustom.value = false;
  rewardCustomValue.value = "";
  rewardError.value = "";
  rewardChannel.value = "wechat";
  rewardSubmitting.value = false;
  rewardPaid.value = 0;
  rewardOpen.value = true;
};

const closeReward = () => {
  window.clearTimeout(rewardTimer);
  rewardOpen.value = false;
  rewardDone.value = false;
  rewardSubmitting.value = false;
};

const pickReward = (amount) => {
  rewardAmount.value = amount;
  rewardCustom.value = false;
  rewardError.value = "";
};

const toggleRewardCustom = () => {
  rewardCustom.value = !rewardCustom.value;
  rewardError.value = "";
};

const confirmReward = () => {
  rewardSubmitting.value = true;
  window.clearTimeout(rewardTimer);
  rewardTimer = window.setTimeout(() => {
    rewardPaid.value = rewardTotal.value;
    rewardSubmitting.value = false;
    rewardDone.value = true;
    ElMessage.success("打赏成功");
  }, 500);
};

const openEdit = () => {
  settingsOpen.value = false;
  editForm.name = profile.name;
  editForm.email = profile.email;
  editForm.signature = profile.signature;
  editForm.avatarImage = profile.avatarImage;
  editError.value = "";
  codeInput.value = "";
  codeSent.value = false;
  countdown.value = 0;
  pwdMode.value = "verify";
  pwdOld.value = "";
  pwdCode.value = "";
  pwdNew.value = "";
  pwdConfirm.value = "";
  pwdError.value = "";
  pwdSuccess.value = "";
  editOpen.value = true;
};

const closeEdit = () => {
  window.clearInterval(emailCodeTimer);
  window.clearInterval(pwdCodeTimer);
  editOpen.value = false;
};

const pickAvatar = () => {
  avatarInput.value?.click();
};

const resetAvatarImage = () => {
  editForm.avatarImage = "";
};

const onAvatarChange = (event) => {
  const file = event.target.files?.[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = () => {
    editForm.avatarImage = String(reader.result || "");
  };
  reader.readAsDataURL(file);
  event.target.value = "";
};

const sendEmailCode = () => {
  codeSent.value = true;
  countdown.value = 60;
  window.clearInterval(emailCodeTimer);
  emailCodeTimer = window.setInterval(() => {
    countdown.value -= 1;
    if (countdown.value <= 0) {
      window.clearInterval(emailCodeTimer);
      countdown.value = 0;
    }
  }, 1000);
  ElMessage.success("验证码已发送");
};

const switchPwdMode = (nextMode) => {
  pwdMode.value = nextMode;
  pwdError.value = "";
  pwdSuccess.value = "";
};

const sendPwdCode = () => {
  pwdCodeSent.value = true;
  pwdCountdown.value = 60;
  window.clearInterval(pwdCodeTimer);
  pwdCodeTimer = window.setInterval(() => {
    pwdCountdown.value -= 1;
    if (pwdCountdown.value <= 0) {
      window.clearInterval(pwdCodeTimer);
      pwdCountdown.value = 0;
    }
  }, 1000);
  ElMessage.success("验证码已发送");
};

const submitPasswordChange = () => {
  pwdError.value = "";
  pwdSuccess.value = "密码修改成功";
  pwdOld.value = "";
  pwdCode.value = "";
  pwdNew.value = "";
  pwdConfirm.value = "";
  ElMessage.success(pwdSuccess.value);
};

const saveEdit = () => {
  if (editForm.name !== profile.name && remainingNameChanges.value > 0) {
    remainingNameChanges.value -= 1;
  }
  profile.name = editForm.name;
  profile.email = editForm.email;
  profile.signature = editForm.signature;
  profile.avatarImage = editForm.avatarImage;
  closeEdit();
  ElMessage.success("资料已保存");
};

const openPrivacy = () => {
  settingsOpen.value = false;
  privacyOpen.value = true;
};

const savePrivacy = () => {
  privacyOpen.value = false;
  ElMessage.success("隐私设置已保存");
};

const handleLogout = () => {
  settingsOpen.value = false;
  logoutConfirmOpen.value = true;
};

const confirmLogout = () => {
  logoutConfirmOpen.value = false;
  userStore.logout();
  router.push("/landscape");
};

const tabs = [
  { key: "posts", label: "帖子" },
  { key: "likes", label: "喜欢" },
  { key: "favorites", label: "收藏" },
  { key: "following", label: "关注" },
  { key: "followers", label: "粉丝" },
];

const activeTab = ref("posts");
const permissionMap = {
  "post-01": "公开",
  "post-02": "仅关注可见",
  "post-03": "公开",
};

const activeWallpapers = computed(() =>
  activeTab.value === "likes" ? profile.likes : profile.favorites,
);

const followList = computed(() => profile.following);

const emptyText = computed(
  () =>
    ({
      posts: "暂无发布的帖子",
      likes: "暂无喜欢的壁纸",
      favorites: "暂无收藏的壁纸",
      following: "暂无关注用户",
      followers: "暂无粉丝",
    })[activeTab.value] || "暂无数据",
);

const formatCount = (value) =>
  value >= 10000 ? `${(value / 10000).toFixed(1)}万` : String(value);

const permissionLabel = (postId) => permissionMap[postId] || "公开";

const openPost = (post) => {
  ElMessage.info(`打开帖子：${post.title}`);
};

const openPermission = (post) => {
  permissionEditingPostId.value = post.id;
  const currentLabel = permissionLabel(post.id);
  const currentMode = permissionModes.find(
    (mode) => mode.label === currentLabel,
  );
  permissionForm.visibility = currentMode?.value || "public";
  selectedPermissionUsers.value = [];
  permissionError.value = "";
  permissionOpen.value = true;
};

const togglePermissionUser = (userId) => {
  const index = selectedPermissionUsers.value.indexOf(userId);
  if (index >= 0) selectedPermissionUsers.value.splice(index, 1);
  else selectedPermissionUsers.value.push(userId);
};

const savePermission = () => {
  const mode = permissionModes.find(
    (item) => item.value === permissionForm.visibility,
  );
  permissionMap[permissionEditingPostId.value] = mode?.label || "公开";
  permissionOpen.value = false;
  ElMessage.success("权限设置已保存");
};

const openWallpaper = (item) => {
  router.push({ name: "wallpaper", params: { id: item.id } });
};

const handleCardMove = (event) => {
  const card = event.currentTarget;
  const rect = card.getBoundingClientRect();
  const x = (event.clientX - rect.left) / rect.width - 0.5;
  const y = (event.clientY - rect.top) / rect.height - 0.5;
  card.style.setProperty("--rx", `${-y * 4}deg`);
  card.style.setProperty("--ry", `${x * 4}deg`);
  card.style.setProperty("--mx", String(x + 0.5));
  card.style.setProperty("--my", String(y + 0.5));
};

const resetCardTilt = (event) => {
  const card = event.currentTarget;
  card.style.setProperty("--rx", "0deg");
  card.style.setProperty("--ry", "0deg");
  card.style.setProperty("--mx", "0.5");
  card.style.setProperty("--my", "0.5");
};

const toggleFollow = (item) => {
  item.followed = !item.followed;
  ElMessage.success(
    item.followed ? `已关注 ${item.name}` : `已取消关注 ${item.name}`,
  );
};

const toggleMutualFollow = (item) => {
  item.mutual = !item.mutual;
  ElMessage.success(
    item.mutual ? `已回关 ${item.name}` : `已取消关注 ${item.name}`,
  );
};

onBeforeUnmount(() => {
  window.clearInterval(reviewerReadTimer);
  window.clearInterval(emailCodeTimer);
  window.clearInterval(pwdCodeTimer);
  window.clearTimeout(rewardTimer);
  window.clearTimeout(certificateTimer);
  window.clearTimeout(publishCertificateTimer);
});
</script>

<template>
  <div>
    <section class="profile-card">
      <span
        class="profile-avatar"
        :style="profile.avatarImage ? {} : { background: profile.avatarBg }"
      >
        <img
          v-if="profile.avatarImage"
          :src="profile.avatarImage"
          alt="用户头像"
        />
        <template v-else>{{ profile.avatar }}</template>
      </span>

      <div class="profile-info">
        <div class="profile-name-row">
          <h1 class="profile-name">{{ profile.name }}</h1>
        </div>
        <p class="profile-signature">
          {{ profile.signature || "这个人很懒，什么都没有留下。" }}
        </p>

        <div class="points-block">
          <div class="points-head">
            <span
              class="points-level"
              :style="{ color: levelColor, background: `${levelColor}1f` }"
            >
              Lv.{{ pointsLevel }}
            </span>
            <span class="points-title">{{ pointsTitle }}</span>
            <span class="points-value">
              <span class="points-label">积分</span>
              <b>{{ displayPoints }}</b>
              <em>/ {{ pointsTargetText }}</em>
            </span>
            <span class="points-tip">
              <div v-if="pointsGap > 0">
                距「{{ nextPointsTitle }}」还差 {{ pointsGapText }}
              </div>
              <div v-else>已达成当前最高等级</div>
            </span>
          </div>
          <div class="points-foot">
            <div
              class="points-track"
              role="progressbar"
              aria-valuemin="0"
              aria-valuemax="100"
              :aria-valuenow="Math.round(pointsBarWidth)"
              :aria-label="`积分进度 Lv.${pointsLevel}`"
            >
              <span
                class="points-fill"
                :style="{ width: `${pointsBarWidth}%`, background: levelColor }"
              >
                <span class="points-shine" aria-hidden="true"></span>
              </span>
            </div>
          </div>
          <div class="points-actions">
            <div class="reviewer-wrap">
              <button
                class="points-rule-btn reviewer-btn"
                :class="{ applied: reviewerApplied }"
                type="button"
                @click="applyReviewer"
              >
                <svg
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <path
                    d="M12 3.2 5 5.8v5.4c0 4.3 2.9 7.6 7 9.6 4.1-2 7-5.3 7-9.6V5.8L12 3.2z"
                  ></path>
                  <path d="m9.2 11.6 2 2 3.6-3.8"></path>
                </svg>
                <span>{{ reviewerApplied ? "审核中" : "申请审核员" }}</span>
              </button>
              <transition name="tip-fade">
                <span v-if="reviewerTip" class="reviewer-tip">{{
                  reviewerTip
                }}</span>
              </transition>
            </div>
            <div class="certificate-wrap">
              <button
                class="points-rule-btn certificate-btn"
                type="button"
                @click="openCertificate"
              >
                <svg
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  stroke-width="1.8"
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  aria-hidden="true"
                >
                  <circle cx="12" cy="9" r="5"></circle>
                  <path d="M8.4 13.2 7.4 21l4.6-2.3L16.6 21l-1-7.8"></path>
                </svg>
                <span>荣誉证书</span>
              </button>
              <transition name="tip-fade">
                <span v-if="certificateTip" class="certificate-tip">{{
                  certificateTip
                }}</span>
              </transition>
            </div>
            <button
              class="points-rule-btn"
              type="button"
              @click="openPointsRules"
            >
              <svg
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <circle cx="12" cy="12" r="9"></circle>
                <path d="M12 16v-4"></path>
                <path d="M12 8h.01"></path>
              </svg>
              <span>积分规则</span>
            </button>
            <button
              class="points-rule-btn"
              type="button"
              @click="openPointsRecords"
            >
              <svg
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="1.8"
                stroke-linecap="round"
                stroke-linejoin="round"
                aria-hidden="true"
              >
                <circle cx="12" cy="12" r="9"></circle>
                <path d="M12 7.5V12l3 1.8"></path>
              </svg>
              <span>积分记录</span>
            </button>
          </div>
        </div>

        <div class="profile-stats-row">
          <div class="profile-stats">
            <span
              v-for="item in statItems"
              :key="item.label"
              class="profile-stat"
            >
              <span class="stat-label">{{ item.label }}</span>
              <span class="stat-value">{{ item.value }}</span>
            </span>
          </div>
          <div class="profile-quick-actions">
            <button
              class="profile-follow"
              :class="{ followed: followedUser }"
              type="button"
              @click="toggleUserFollow"
            >
              {{ followedUser ? "已关注" : "关注" }}
            </button>
            <button class="profile-reward" type="button" @click="openReward">
              打赏
            </button>
          </div>
        </div>
      </div>

      <div
        v-if="settingsOpen"
        class="setting-mask"
        @click="settingsOpen = false"
      ></div>

      <div class="profile-actions">
        <div class="profile-setting-wrap">
          <button
            class="profile-setting"
            :class="{ active: settingsOpen }"
            type="button"
            :aria-expanded="settingsOpen"
            @click="settingsOpen = !settingsOpen"
          >
            <span>设置</span>
            <svg
              class="profile-setting-arrow"
              :class="{ open: settingsOpen }"
              width="12"
              height="12"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              stroke-width="2"
              stroke-linecap="round"
              stroke-linejoin="round"
              aria-hidden="true"
            >
              <path d="m6 9 6 6 6-6"></path>
            </svg>
          </button>
          <div v-if="settingsOpen" class="setting-menu">
            <button class="setting-item" type="button" @click="openEdit">
              编辑信息
            </button>
            <button class="setting-item" type="button" @click="openPrivacy">
              隐私管理
            </button>
          </div>
        </div>
        <div ref="logoutWrapEl" class="profile-logout-wrap">
          <button class="profile-logout" type="button" @click="handleLogout">
            退出登录
          </button>
          <div name="logout-pop">
            <div
              v-if="logoutConfirmOpen"
              class="logout-confirm"
              role="dialog"
              aria-label="退出登录确认"
            >
              <span class="logout-confirm-text">确定要退出当前账号吗？</span>
              <div class="logout-confirm-actions">
                <button
                  class="logout-confirm-btn"
                  type="button"
                  @click="logoutConfirmOpen = false"
                >
                  取消
                </button>
                <button
                  class="logout-confirm-btn is-danger"
                  type="button"
                  @click="confirmLogout"
                >
                  退出
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <div>
      <div class="profile-tabs" aria-label="用户信息分类">
        <div
          v-for="tab in tabs"
          :key="tab.key"
          type="button"
          class="profile-tab"
          :class="{ active: activeTab === tab.key }"
          @click="activeTab = tab.key"
        >
          {{ tab.label }}
        </div>
      </div>
      <section class="profile-panel">
        <div v-if="activeTab === 'posts'">
          <div v-if="profile.posts.length" class="post-grid">
            <div
              v-for="post in profile.posts"
              :key="post.id"
              class="post-card"
              role="button"
              tabindex="0"
              @click="openPost(post)"
              @keydown.enter.prevent="openPost(post)"
            >
              <div class="post-cover">
                <img
                  v-if="post.cover"
                  :src="post.cover"
                  :alt="post.title"
                  loading="lazy"
                />
              </div>
              <div class="post-body">
                <h2>{{ post.title }}</h2>
                <p>{{ post.excerpt }}</p>
                <div class="post-tags">
                  <span v-for="tag in post.tags" :key="tag">#{{ tag }}</span>
                </div>
                <div class="post-meta">
                  <span>{{ post.time }}</span>
                  <span>{{ formatCount(post.likes) }} 赞</span>
                  <span>{{ formatCount(post.comments) }} 评论</span>
                  <span>{{ formatCount(post.views) }} 浏览</span>
                  <button
                    class="post-permission-btn"
                    type="button"
                    title="权限设置"
                    @click.stop="openPermission(post)"
                  >
                    <svg
                      width="11"
                      height="11"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      stroke-width="1.9"
                      stroke-linecap="round"
                      stroke-linejoin="round"
                      aria-hidden="true"
                    >
                      <rect x="5" y="10" width="14" height="10" rx="2"></rect>
                      <path d="M8 10V7a4 4 0 0 1 8 0v3"></path>
                    </svg>
                    <span>{{ permissionLabel(post.id) }}</span>
                  </button>
                </div>
              </div>
            </div>
          </div>
          <p v-else class="profile-empty">{{ emptyText }}</p>
        </div>

        <div v-else-if="activeTab === 'likes' || activeTab === 'favorites'">
          <div v-if="activeWallpapers.length" class="wallpaper-grid">
            <div
              v-for="item in activeWallpapers"
              :key="`${activeTab}-${item.id}`"
              class="wallpaper-card"
              @pointermove="handleCardMove"
              @pointerleave="resetCardTilt"
            >
              <div class="wallpaper-cover">
                <img
                  :src="item.thumb"
                  :alt="item.title"
                  loading="lazy"
                  draggable="false"
                />
                <div class="wallpaper-hover-info">
                  <span class="wallpaper-hover-tag">{{ item.category }}</span>
                  <p class="wallpaper-hover-title">{{ item.title }}</p>
                  <p class="wallpaper-hover-meta">
                    <span class="wallpaper-hover-meta-item">
                      <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path
                          d="M12 3l2.2 5.8L20 11l-5.8 2.2L12 19l-2.2-5.8L4 11l5.8-2.2z"
                        ></path>
                      </svg>
                      {{ item.resolution }}
                    </span>
                    <span class="wallpaper-hover-meta-item">
                      <svg viewBox="0 0 24 24" aria-hidden="true">
                        <rect x="3" y="6" width="18" height="12" rx="2"></rect>
                      </svg>
                      {{ item.orientation || "横屏" }}
                    </span>
                    <span class="wallpaper-hover-meta-item">
                      <svg viewBox="0 0 24 24" aria-hidden="true">
                        <path d="M12 4v11M7 11l5 5 5-5M5 20h14"></path>
                      </svg>
                      {{ (item.downloads || 0).toLocaleString() }} 下载
                    </span>
                  </p>
                  <button
                    type="button"
                    class="wallpaper-hover-cta"
                    @click="openWallpaper(item)"
                  >
                    查看
                  </button>
                </div>
              </div>
              <div class="wallpaper-body">
                <strong>{{ item.title }}</strong>
                <span>{{ item.category }} · {{ item.resolution }}</span>
                <small>
                  {{ activeTab === "likes" ? "喜欢于" : "收藏于" }}
                  {{ item.time }}
                </small>
              </div>
            </div>
          </div>
          <p v-else class="profile-empty">{{ emptyText }}</p>
        </div>

        <div v-else-if="activeTab === 'following'">
          <div v-if="followList.length" class="user-list">
            <div v-for="item in followList" :key="item.id" class="user-row">
              <span class="user-avatar" :style="{ background: item.avatarBg }">
                {{ item.avatar }}
              </span>
              <div class="user-text">
                <strong>{{ item.name }}</strong>
                <span>{{ item.signature }}</span>
              </div>
              <span class="user-followers">
                {{ formatCount(item.followers) }} 粉丝
              </span>
              <button
                type="button"
                class="follow-btn"
                :class="{ followed: item.followed }"
                @click="toggleFollow(item)"
              >
                {{ item.followed ? "已关注" : "关注" }}
              </button>
            </div>
          </div>
          <p v-else class="profile-empty">{{ emptyText }}</p>
        </div>

        <div v-else>
          <div v-if="profile.followers.length" class="user-list">
            <div
              v-for="item in profile.followers"
              :key="item.id"
              class="user-row"
            >
              <span class="user-avatar" :style="{ background: item.avatarBg }">
                {{ item.avatar }}
              </span>
              <div class="user-text">
                <strong>{{ item.name }}</strong>
                <span>{{ item.signature }}</span>
              </div>
              <span class="user-followers">
                {{ formatCount(item.followers) }} 粉丝
              </span>
              <button
                type="button"
                class="follow-btn"
                :class="{ followed: item.mutual }"
                @click="toggleMutualFollow(item)"
              >
                {{ item.mutual ? "互相关注" : "回关" }}
              </button>
            </div>
          </div>
          <p v-else class="profile-empty">{{ emptyText }}</p>
        </div>
      </section>
    </div>

    <!-- 申请审核员 -->
    <div>
      <div
        v-if="reviewerOpen"
        class="edit-mask"
        @click.self="closeReviewerDialog"
      >
        <section
          class="edit-dialog reviewer-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="申请审核员"
        >
          <header class="edit-head">
            <h2>申请审核员</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="closeReviewerDialog"
            >
              ×
            </button>
          </header>

          <div class="reviewer-body">
            <div class="reviewer-col reviewer-col--read">
              <section class="reviewer-section">
                <h3>审核员职责</h3>
                <ol class="reviewer-notes">
                  <li>
                    审核社区投稿与评论，判断内容是否合规、是否与壁纸主题相关。
                  </li>
                  <li>处理用户举报，24 小时内给出审核结论并记录理由。</li>
                  <li>保持中立客观，不得利用权限删改他人正常内容。</li>
                </ol>
              </section>

              <section class="reviewer-section">
                <h3>管理条例</h3>
                <ol class="reviewer-notes">
                  <li>所有审核操作需留存记录，接受社区监督与定期复核。</li>
                  <li>
                    审核需依据社区规范独立判断，不得因个人喜好或关系亲疏区别处理。
                  </li>
                  <li>
                    对存疑内容应先提交复核，不得擅自批量删除内容或封禁账号。
                  </li>
                  <li>严禁泄露用户隐私、审核记录及内部讨论内容。</li>
                  <li>
                    严禁滥用权限、参与互赞刷分或为自己及他人谋取不当利益。
                  </li>
                  <li>连续 30 天未参与审核，将自动取消审核员身份。</li>
                  <li>
                    发现违规审核行为，首次警告并暂停权限，情节严重者永久取消资格。
                  </li>
                  <li>
                    主动退出审核员身份需提前告知，并完成在办事项与记录的交接。
                  </li>
                </ol>
              </section>
            </div>

            <div class="reviewer-col reviewer-col--form">
              <label
                class="reviewer-agree"
                :class="{ locked: reviewerReadLeft > 0 }"
              >
                <input
                  v-model="reviewerAgreed"
                  type="checkbox"
                  :disabled="reviewerReadLeft > 0"
                />
                <span>
                  <template v-if="reviewerReadLeft > 0">
                    请阅读以上条例（{{ reviewerReadLeft }}s）
                  </template>
                  <template v-else>我已阅读并同意《审核员管理条例》</template>
                </span>
              </label>

              <div class="reviewer-form" :class="{ disabled: !reviewerAgreed }">
                <label class="reviewer-field">
                  <span>申请邮箱</span>
                  <input
                    v-model="reviewerForm.contact"
                    type="email"
                    :disabled="!reviewerAgreed"
                    placeholder="name@example.com"
                  />
                </label>
                <label class="reviewer-field">
                  <span>备注</span>
                  <textarea
                    v-model="reviewerForm.reason"
                    rows="1"
                    :disabled="!reviewerAgreed"
                    placeholder="选填"
                  ></textarea>
                </label>
                <label class="reviewer-field reviewer-sign">
                  <span>签名</span>
                  <input
                    id="reviewer-signature"
                    name="reviewerSignature"
                    v-model="reviewerForm.signature"
                    type="text"
                    maxlength="20"
                    :disabled="!reviewerAgreed"
                    placeholder="请输入姓名作为签名"
                  />
                  <div
                    class="reviewer-sign-preview"
                    :class="{ empty: !reviewerForm.signature }"
                  >
                    {{ reviewerForm.signature || "签名预览" }}
                  </div>
                </label>
                <p v-if="reviewerFormError" class="reviewer-error">
                  {{ reviewerFormError }}
                </p>
              </div>
            </div>
          </div>

          <footer class="edit-foot">
            <button
              class="edit-cancel"
              type="button"
              @click="closeReviewerDialog"
            >
              取消
            </button>
            <button
              class="edit-save"
              type="button"
              :disabled="!reviewerAgreed"
              @click="submitReviewer"
            >
              提交申请
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 荣誉证书 -->
    <div>
      <div
        v-if="certificateOpen"
        class="edit-mask"
        @click.self="closeCertificate"
      >
        <section
          class="edit-dialog certificate-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="荣誉证书"
        >
          <header class="edit-head">
            <h2>荣誉证书</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="closeCertificate"
            >
              ×
            </button>
          </header>

          <div class="certificate-body">
            <div v-if="certificateLoading" class="certificate-loading">
              <span class="certificate-spinner" aria-hidden="true"></span>
              <p>荣誉证书生成中…</p>
            </div>
            <canvas
              v-show="!certificateLoading"
              ref="certificateCanvas"
              class="certificate-canvas"
            ></canvas>
            <p v-if="!certificateLoading" class="certificate-hint">
              证书图片由系统生成，可下载高清 PNG 保存或分享
            </p>
          </div>

          <footer class="edit-foot">
            <button class="edit-cancel" type="button" @click="closeCertificate">
              关闭
            </button>
            <button
              class="edit-cancel"
              type="button"
              :disabled="certificateLoading"
              @click="downloadCertificate"
            >
              下载证书
            </button>
            <button
              class="edit-save"
              type="button"
              :disabled="publishingCertificate || certificateLoading"
              @click="publishCertificate"
            >
              {{
                certificatePublished
                  ? "已发布"
                  : publishingCertificate
                    ? "发布中…"
                    : "发布到社区"
              }}
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 积分规则 -->
    <div>
      <div
        v-if="pointsRulesOpen"
        class="edit-mask"
        @click.self="pointsRulesOpen = false"
      >
        <section
          class="edit-dialog points-rules-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="积分规则"
        >
          <header class="edit-head">
            <h2>积分规则</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="pointsRulesOpen = false"
            >
              ×
            </button>
          </header>

          <div class="points-rules">
            <section class="rules-section">
              <h3>积分获取</h3>
              <ul class="rules-gain">
                <li><span>新用户注册（仅 1 次）</span><b>+10 积分</b></li>
                <li><span>壁纸点赞 · 发布者</span><b>+1 积分 / 次</b></li>
                <li><span>壁纸点赞 · 点赞者</span><b>+0.5 积分 / 次</b></li>
                <li><span>评论点赞 · 发布者</span><b>+1 积分 / 次</b></li>
                <li><span>评论点赞 · 点赞者</span><b>+0.5 积分 / 次</b></li>
                <li>
                  <span>分享壁纸 · 好友点击链接进入</span><b>+0.5 积分 / 次</b>
                </li>
                <li><span>每日登录</span><b>+1 ~ +3 积分</b></li>
                <li>
                  <span>社区发布内容</span><b>+5 积分 / 次 · 每日 2 次</b>
                </li>
                <li><span>单日积分上限</span><b>12 积分</b></li>
              </ul>
            </section>

            <div class="rules-side">
              <section class="rules-section">
                <h3>注意事项</h3>
                <ul class="rules-notes">
                  <li>积分变动实时生效，单日最多累计 12 积分。</li>
                  <li>超过 7 天未登录扣 1 积分，最低 50 积分（1 级）。</li>
                  <li>评论被举报且审核通过扣 3 积分。</li>
                  <li>
                    Lv.5 可用同款壁纸制作手机壳，Lv.10
                    可申请审核员并获得荣誉称号证书。
                  </li>
                  <li>等级随积分变化，扣分后可能回落到对应等级。</li>
                </ul>
              </section>

              <section class="rules-section rules-warn">
                <h3>违规获取积分的后果</h3>
                <ul class="rules-notes">
                  <li>
                    使用脚本、外挂批量操作，或组织互赞互评刷分，将扣除异常积分并冻结积分获取
                    7～30 天。
                  </li>
                  <li>
                    恶意刷分影响排行榜与推荐结果，清空全部积分并降回最低等级。
                  </li>
                  <li>
                    批量注册小号、攻击接口或篡改数据，永久封禁账号，情节严重的公示处理。
                  </li>
                  <li>
                    涉及侵犯他人权益或违法行为的，保留追究法律责任的权利。
                  </li>
                </ul>
              </section>
            </div>
          </div>

          <footer class="edit-foot">
            <button
              class="edit-save"
              type="button"
              @click="pointsRulesOpen = false"
            >
              我知道了
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 积分记录 -->
    <div>
      <div
        v-if="pointsRecordsOpen"
        class="edit-mask"
        @click.self="pointsRecordsOpen = false"
      >
        <section
          class="edit-dialog points-records-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="积分记录"
        >
          <header class="edit-head">
            <h2>积分记录</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="pointsRecordsOpen = false"
            >
              ×
            </button>
          </header>

          <div class="points-records">
            <ul v-if="pointsRecords.length" class="records-list">
              <li
                v-for="record in pointsRecords"
                :key="record.id"
                class="record-item"
              >
                <span class="record-main">
                  <span class="record-method">{{ record.method }}</span>
                  <span class="record-time">{{
                    formatRecordTime(record.at)
                  }}</span>
                </span>
                <b
                  class="record-amount"
                  :class="{ negative: record.amount < 0 }"
                >
                  {{ record.amount > 0 ? "+" : "" }}{{ record.amount }} 积分
                </b>
              </li>
            </ul>
            <p v-else class="records-empty">暂无积分记录</p>
          </div>

          <footer class="edit-foot">
            <button
              class="edit-save"
              type="button"
              @click="pointsRecordsOpen = false"
            >
              关闭
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 编辑信息 -->
    <div>
      <div v-if="editOpen" class="edit-mask" @click.self="closeEdit">
        <section
          class="edit-dialog edit-profile-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="编辑资料"
        >
          <header class="edit-head">
            <h2>编辑资料</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="closeEdit"
            >
              ×
            </button>
          </header>

          <div class="edit-layout">
            <div class="edit-main">
              <div class="edit-avatar-row">
                <span
                  class="edit-avatar-preview"
                  :style="
                    editForm.avatarImage ? {} : { background: profile.avatarBg }
                  "
                >
                  <img
                    v-if="editForm.avatarImage"
                    :src="editForm.avatarImage"
                    alt="头像预览"
                  />
                  <template v-else>{{ profile.avatar }}</template>
                </span>
                <div class="edit-avatar-actions">
                  <button
                    class="edit-avatar-btn"
                    type="button"
                    @click="pickAvatar"
                  >
                    更换头像
                  </button>
                  <button
                    v-if="editForm.avatarImage"
                    class="edit-avatar-reset"
                    type="button"
                    @click="resetAvatarImage"
                  >
                    恢复默认头像
                  </button>
                </div>
                <input
                  id="edit-avatar"
                  name="avatar"
                  ref="avatarInput"
                  class="edit-avatar-input"
                  type="file"
                  accept="image/*"
                  @change="onAvatarChange"
                />
              </div>

              <div class="edit-form">
                <label class="edit-field">
                  <span class="edit-field-head">
                    <span>用户名</span>
                    <small>每月可修改 3 次</small>
                  </span>
                  <input
                    id="edit-name"
                    name="name"
                    v-model="editForm.name"
                    class="edit-input"
                    type="text"
                    maxlength="20"
                    placeholder="请输入用户名"
                  />
                  <span
                    class="edit-name-hint"
                    :class="{ exhausted: remainingNameChanges === 0 }"
                  >
                    本月剩余修改次数：{{ remainingNameChanges }} 次
                  </span>
                </label>

                <label class="edit-field">
                  <span>邮箱</span>
                  <input
                    id="edit-email"
                    name="email"
                    v-model="editForm.email"
                    class="edit-input"
                    type="email"
                    placeholder="请输入邮箱"
                  />
                </label>

                <div v-if="emailChanged" class="edit-code-wrap">
                  <div class="edit-code-row">
                    <input
                      id="edit-email-code"
                      name="email-code"
                      v-model="codeInput"
                      class="edit-input edit-code-input"
                      type="text"
                      maxlength="6"
                      inputmode="numeric"
                      placeholder="请输入原邮箱验证码"
                    />
                    <button
                      class="edit-code-btn"
                      type="button"
                      :disabled="countdown > 0"
                      @click="sendEmailCode"
                    >
                      {{
                        countdown > 0 ? `${countdown}s 后重发` : "获取验证码"
                      }}
                    </button>
                  </div>
                  <p v-if="codeSent" class="edit-code-hint">
                    验证码已发送至原邮箱 {{ profile.email }}
                  </p>
                </div>

                <label class="edit-field">
                  <span class="edit-field-head">
                    <span>个性签名</span>
                    <small>{{ editForm.signature.length }}/60</small>
                  </span>
                  <textarea
                    id="edit-signature"
                    name="signature"
                    v-model="editForm.signature"
                    class="edit-textarea"
                    maxlength="60"
                    placeholder="写一句介绍自己的话"
                  ></textarea>
                </label>
              </div>

              <p v-if="editError" class="edit-error" aria-live="polite">
                {{ editError }}
              </p>
            </div>

            <aside class="edit-side">
              <div class="edit-pwd">
                <div class="edit-pwd-title">修改密码</div>
                <div class="edit-pwd-body">
                  <div class="edit-pwd-tabs">
                    <button
                      type="button"
                      class="edit-pwd-tab"
                      :class="{ active: pwdMode === 'verify' }"
                      @click="switchPwdMode('verify')"
                    >
                      验证当前密码
                    </button>
                    <button
                      type="button"
                      class="edit-pwd-tab"
                      :class="{ active: pwdMode === 'email' }"
                      @click="switchPwdMode('email')"
                    >
                      忘记密码？邮箱验证
                    </button>
                  </div>

                  <div class="edit-pwd-mode">
                    <label v-if="pwdMode === 'verify'" class="edit-field">
                      <span>当前密码</span>
                      <input
                        id="pwd-old"
                        name="current-password"
                        v-model="pwdOld"
                        class="edit-input"
                        type="password"
                        autocomplete="current-password"
                        placeholder="请输入上一次使用的密码"
                        @copy.prevent
                        @cut.prevent
                        @paste.prevent
                        @contextmenu.prevent
                      />
                    </label>

                    <div v-else class="edit-code-wrap">
                      <div class="edit-code-row">
                        <input
                          id="pwd-code"
                          name="pwd-code"
                          v-model="pwdCode"
                          class="edit-input edit-code-input"
                          type="text"
                          maxlength="6"
                          inputmode="numeric"
                          placeholder="请输入邮箱验证码"
                        />
                        <button
                          class="edit-code-btn"
                          type="button"
                          :disabled="pwdCountdown > 0"
                          @click="sendPwdCode"
                        >
                          {{
                            pwdCountdown > 0
                              ? `${pwdCountdown}s 后重发`
                              : "获取验证码"
                          }}
                        </button>
                      </div>
                      <p v-if="pwdCodeSent" class="edit-code-hint">
                        验证码已发送至邮箱 {{ profile.email }}
                      </p>
                    </div>
                  </div>

                  <label class="edit-field">
                    <span>新密码</span>
                    <input
                      id="pwd-new"
                      name="new-password"
                      v-model="pwdNew"
                      class="edit-input"
                      type="password"
                      autocomplete="new-password"
                      placeholder="8-16 位，至少 2 种字符"
                      @copy.prevent
                      @cut.prevent
                      @paste.prevent
                      @contextmenu.prevent
                    />
                  </label>

                  <label class="edit-field">
                    <span>确认新密码</span>
                    <input
                      id="pwd-confirm"
                      name="confirm-password"
                      v-model="pwdConfirm"
                      class="edit-input"
                      type="password"
                      autocomplete="new-password"
                      placeholder="请再次输入新密码"
                      @copy.prevent
                      @cut.prevent
                      @paste.prevent
                      @contextmenu.prevent
                    />
                  </label>

                  <div class="edit-pwd-msg">
                    <p
                      v-if="pwdError"
                      class="edit-pwd-error"
                      aria-live="polite"
                    >
                      {{ pwdError }}
                    </p>
                    <p
                      v-if="pwdSuccess"
                      class="edit-pwd-success"
                      aria-live="polite"
                    >
                      {{ pwdSuccess }}
                    </p>
                  </div>

                  <button
                    type="button"
                    class="edit-pwd-submit"
                    @click="submitPasswordChange"
                  >
                    确认修改密码
                  </button>
                </div>
              </div>
            </aside>
          </div>

          <footer class="edit-foot">
            <button class="edit-cancel" type="button" @click="closeEdit">
              取消
            </button>
            <button class="edit-save" type="button" @click="saveEdit">
              保存
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 隐私管理 -->
    <div>
      <div
        v-if="privacyOpen"
        class="edit-mask"
        @click.self="privacyOpen = false"
      >
        <section
          class="edit-dialog privacy-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="隐私管理"
        >
          <header class="edit-head">
            <h2>隐私管理</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="privacyOpen = false"
            >
              ×
            </button>
          </header>

          <div class="privacy-list">
            <div
              v-for="item in privacyOptions"
              :key="item.key"
              class="privacy-row"
            >
              <div class="privacy-text">
                <strong>{{ item.label }}</strong>
                <span>{{ item.desc }}</span>
              </div>
              <button
                class="privacy-switch"
                :class="{ on: privacyForm[item.key] }"
                type="button"
                role="switch"
                :aria-checked="privacyForm[item.key]"
                :aria-label="item.label"
                @click="privacyForm[item.key] = !privacyForm[item.key]"
              >
                <span class="privacy-switch-thumb"></span>
              </button>
            </div>
          </div>

          <footer class="edit-foot">
            <button
              class="edit-cancel"
              type="button"
              @click="privacyOpen = false"
            >
              取消
            </button>
            <button class="edit-save" type="button" @click="savePrivacy">
              保存
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 帖子权限设置 -->
    <div>
      <div
        v-if="permissionOpen"
        class="edit-mask"
        @click.self="permissionOpen = false"
      >
        <section
          class="edit-dialog permission-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="权限设置"
        >
          <header class="edit-head">
            <h2>权限设置</h2>
            <button
              class="edit-close"
              type="button"
              aria-label="关闭"
              @click="permissionOpen = false"
            >
              ×
            </button>
          </header>

          <div class="permission-body">
            <div class="permission-options">
              <button
                v-for="mode in permissionModes"
                :key="mode.value"
                class="permission-option"
                :class="{ active: permissionForm.visibility === mode.value }"
                type="button"
                @click="permissionForm.visibility = mode.value"
              >
                <span class="permission-radio"></span>
                <span class="permission-option-text">
                  <strong>{{ mode.label }}</strong>
                  <small>{{ mode.desc }}</small>
                </span>
              </button>
            </div>

            <div class="permission-users-panel">
              <template v-if="isTargetedPermission">
                <p class="permission-tip">
                  {{
                    permissionForm.visibility === "whitelist"
                      ? "选择可见该帖子的用户"
                      : "选择不可见该帖子的用户"
                  }}
                </p>
                <div class="permission-users">
                  <button
                    v-for="user in allSelectableUsers"
                    :key="user.id"
                    class="permission-user"
                    :class="{
                      selected: selectedPermissionUsers.includes(user.id),
                    }"
                    type="button"
                    @click="togglePermissionUser(user.id)"
                  >
                    <span
                      class="permission-user-avatar"
                      :style="{ background: user.avatarBg }"
                    >
                      {{ user.avatar }}
                    </span>
                    <span class="permission-user-name">{{ user.name }}</span>
                    <span class="permission-user-check">✓</span>
                  </button>
                </div>
              </template>
              <div v-else class="permission-users-empty">
                <p>
                  选择「指定用户可见」或「指定用户不可见」后，可在此设置用户范围
                </p>
              </div>
            </div>
          </div>

          <p v-if="permissionError" class="edit-error" aria-live="polite">
            {{ permissionError }}
          </p>

          <footer class="edit-foot">
            <button
              class="edit-cancel"
              type="button"
              @click="permissionOpen = false"
            >
              取消
            </button>
            <button class="edit-save" type="button" @click="savePermission">
              保存
            </button>
          </footer>
        </section>
      </div>
    </div>

    <!-- 打赏设置 -->
    <div>
      <div v-if="rewardOpen" class="edit-mask" @click.self="closeReward">
        <section
          class="reward-dialog"
          role="dialog"
          aria-modal="true"
          aria-label="打赏支持"
        >
          <button
            class="rw-close"
            type="button"
            aria-label="关闭"
            @click="closeReward"
          >
            <svg viewBox="0 0 24 24" aria-hidden="true">
              <path d="M6 6l12 12M18 6L6 18"></path>
            </svg>
          </button>

          <template v-if="!rewardDone">
            <div class="rw-head">
              <span class="rw-badge" aria-hidden="true">
                <svg viewBox="0 0 24 24">
                  <path
                    d="M12 20s-7.2-4.4-9-8.3C1.6 8.4 3.5 5 6.9 5c2 0 3.4 1.1 4.2 2.3l.9 1.3.9-1.3C13.7 6.1 15.1 5 17.1 5c3.4 0 5.3 3.4 3.9 6.7C19.2 15.6 12 20 12 20z"
                  ></path>
                </svg>
              </span>
              <h2>打赏支持</h2>
              <p>喜欢 {{ profile.name }} 的分享？请 TA 喝杯咖啡</p>
            </div>

            <span class="rw-label">选择金额</span>
            <div class="rw-amounts">
              <button
                v-for="amount in rewardOptions"
                :key="amount"
                type="button"
                class="rw-amount"
                :class="{ active: !rewardCustom && rewardAmount === amount }"
                @click="pickReward(amount)"
              >
                <em>¥</em>{{ amount }}
              </button>
              <button
                type="button"
                class="rw-amount rw-amount--custom"
                :class="{ active: rewardCustom }"
                @click="toggleRewardCustom"
              >
                {{ rewardCustom ? "取消" : "自定义" }}
              </button>
            </div>

            <div v-if="rewardCustom" class="rw-custom">
              <span>¥</span>
              <input
                id="reward-custom-input"
                name="reward-custom"
                v-model="rewardCustomValue"
                type="number"
                min="1"
                max="1000"
                inputmode="decimal"
                placeholder="输入 1 - 1000 之间的金额"
                aria-label="自定义打赏金额"
                @input="rewardError = ''"
              />
            </div>

            <span class="rw-label">支付方式</span>
            <div class="rw-channels">
              <button
                type="button"
                :class="{ active: rewardChannel === 'wechat' }"
                @click="rewardChannel = 'wechat'"
              >
                <svg
                  class="rw-brand rw-brand--wechat"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    d="M8.691 2.188C3.891 2.188 0 5.476 0 9.53c0 2.212 1.17 4.203 3.002 5.55a.59.59 0 0 1 .213.665l-.39 1.48c-.019.07-.048.141-.048.213 0 .163.13.295.29.295a.326.326 0 0 0 .167-.054l1.903-1.114a.864.864 0 0 1 .717-.098 10.16 10.16 0 0 0 2.837.403c.276 0 .543-.027.811-.05-.857-2.578.157-4.972 1.932-6.446 1.703-1.415 3.882-1.98 5.853-1.838-.576-3.583-4.196-6.348-8.596-6.348zM5.785 5.991c.642 0 1.162.529 1.162 1.18a1.17 1.17 0 0 1-1.162 1.178A1.17 1.17 0 0 1 4.623 7.17c0-.651.52-1.18 1.162-1.18zm5.813 0c.642 0 1.162.529 1.162 1.18a1.17 1.17 0 0 1-1.162 1.178 1.17 1.17 0 0 1-1.162-1.178c0-.651.52-1.18 1.162-1.18zm5.34 2.867c-1.797-.052-3.746.512-5.28 1.786-1.72 1.428-2.687 3.72-1.78 6.22.942 2.453 3.666 4.229 6.884 4.229.826 0 1.622-.12 2.361-.336a.722.722 0 0 1 .598.082l1.584.926a.272.272 0 0 0 .14.047c.134 0 .24-.111.24-.247 0-.06-.023-.12-.038-.177l-.327-1.233a.582.582 0 0 1-.023-.156.49.49 0 0 1 .201-.398C23.024 18.48 24 16.82 24 14.98c0-3.21-2.931-5.837-6.656-6.088V8.89c-.135-.01-.27-.027-.407-.03zm-2.53 3.274c.535 0 .969.44.969.982a.976.976 0 0 1-.969.983.976.976 0 0 1-.969-.983c0-.542.434-.982.97-.982zm4.844 0c.535 0 .969.44.969.982a.976.976 0 0 1-.969.983.976.976 0 0 1-.969-.983c0-.542.434-.982.969-.982z"
                  ></path>
                </svg>
                微信支付
              </button>
              <button
                type="button"
                :class="{ active: rewardChannel === 'alipay' }"
                @click="rewardChannel = 'alipay'"
              >
                <svg
                  class="rw-brand rw-brand--alipay"
                  viewBox="0 0 24 24"
                  aria-hidden="true"
                >
                  <path
                    d="M19.695 15.07c3.426 1.158 4.203 1.22 4.203 1.22V3.846c0-2.124-1.705-3.845-3.81-3.845H3.914C1.808.001.102 1.722.102 3.846v16.31c0 2.123 1.706 3.845 3.813 3.845h16.173c2.105 0 3.81-1.722 3.81-3.845v-.157s-6.19-2.602-9.315-4.119c-2.096 2.602-4.8 4.181-7.607 4.181-4.75 0-6.361-4.19-4.112-6.949.49-.602 1.324-1.175 2.617-1.497 2.025-.502 5.247.313 8.266 1.317a16.796 16.796 0 0 0 1.341-3.302H5.781v-.952h4.799V6.975H4.77v-.953h5.81V3.591s0-.409.411-.409h2.347v2.84h5.744v.951h-5.744v1.704h4.69a19.453 19.453 0 0 1-1.986 5.06c1.424.52 2.702 1.011 3.654 1.333m-13.81-2.032c-.596.06-1.71.325-2.321.869-1.83 1.608-.735 4.55 2.968 4.55 2.151 0 4.301-1.388 5.99-3.61-2.403-1.182-4.438-2.028-6.637-1.809"
                  ></path>
                </svg>
                支付宝
              </button>
            </div>

            <p v-if="rewardError" class="rw-error">{{ rewardError }}</p>

            <button
              class="rw-submit"
              type="button"
              :disabled="rewardTotal < 1 || rewardSubmitting"
              @click="confirmReward"
            >
              <span
                v-if="rewardSubmitting"
                class="rw-spinner"
                aria-hidden="true"
              ></span>
              <template v-if="rewardSubmitting">支付中…</template>
              <template v-else>
                确认打赏 <em>¥{{ rewardTotal || 0 }}</em>
              </template>
            </button>
            <p class="rw-tip">打赏为自愿行为，金额将用于内容创作与站点维护。</p>
          </template>

          <div v-else class="rw-success">
            <span class="rw-success-icon">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path d="M4.5 12.5l4.6 4.6L19.5 6.8"></path>
              </svg>
            </span>
            <h3>打赏成功</h3>
            <p>
              已向 {{ profile.name }} 打赏
              <strong>¥{{ rewardPaid }}</strong>
              ，感谢你的支持。
            </p>
            <button
              class="rw-submit rw-submit--ghost"
              type="button"
              @click="closeReward"
            >
              完成
            </button>
          </div>
        </section>
      </div>
    </div>
  </div>
</template>

<style scoped>
.profile-card {
  position: relative;
  display: flex;
  align-items: center;
  gap: 24px;
  width: 100%;
  max-width: 1120px;
  margin: 18px auto 0;
  padding: 26px 28px;
  border: 1px solid var(--border-soft);
  border-radius: 17px;
  color: var(--text-main);
  background: var(--surface-soft);
  box-shadow: inset 0 1px 0 var(--border-soft);
  box-sizing: border-box;
}

.profile-avatar {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 96px;
  height: 96px;
  overflow: hidden;
  border-radius: 50%;
  color: #ffffff;
  font-size: 34px;
  font-weight: 700;
  user-select: none;
}

.profile-avatar img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.profile-info {
  flex: 1;
  min-width: 0;
}

.profile-name-row {
  display: flex;
  align-items: center;
  gap: 10px;
  padding-right: 250px;
}

.profile-name {
  margin: 0;
  color: var(--text-main);
  font-size: 20px;
  font-weight: 700;
  letter-spacing: 0.02em;
}

.profile-signature {
  margin: 6px 0 0;
  color: var(--text-muted);
  font-size: 13px;
  line-height: 1.7;
}

.points-block {
  max-width: 380px;
  margin-top: 13px;
}

.points-head {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 8px;
  color: var(--text-muted);
  font-size: 12px;
}

.points-level {
  padding: 1px 7px;
  border-radius: 6px;
  font-size: 11px;
  font-weight: 600;
  letter-spacing: 0.02em;
}

.points-title {
  color: var(--text-secondary);
  font-size: 11.5px;
  font-weight: 600;
  letter-spacing: 0.06em;
}

.points-value {
  display: inline-flex;
  align-items: baseline;
  gap: 3px;
  font-variant-numeric: tabular-nums;
}

.points-label {
  color: var(--text-muted);
  font-size: 11px;
}

.points-value b {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.points-value em {
  color: var(--text-muted);
  font-size: 11px;
  font-style: normal;
}

.points-tip {
  margin-left: auto;
  color: var(--text-muted);
  font-size: 11px;
}

.points-foot {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-top: 7px;
}

.points-track {
  position: relative;
  flex: 1;
  height: 6px;
  overflow: hidden;
  border-radius: 999px;
  background: var(--surface-hover);
}

.points-fill {
  position: relative;
  display: block;
  height: 100%;
  overflow: hidden;
  border-radius: inherit;
}

.points-shine {
  position: absolute;
  top: 0;
  bottom: 0;
  left: 0;
  width: 42%;
  background: linear-gradient(
    90deg,
    transparent,
    rgba(0, 0, 0, 0.16),
    transparent
  );
  animation: points-shine 3.6s cubic-bezier(0.4, 0, 0.2, 1) infinite;
}

@keyframes points-shine {
  0% {
    transform: translateX(-140%);
  }

  60%,
  100% {
    transform: translateX(320%);
  }
}

.points-actions {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
  margin-top: 10px;
}

.points-rule-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  flex: 0 0 auto;
  height: 24px;
  padding: 0 8px;
  border: 1px solid var(--border-soft);
  border-radius: 7px;
  color: var(--text-muted);
  background: transparent;
  font-family: inherit;
  font-size: 11px;
  cursor: pointer;
  transition:
    color 0.2s ease,
    border-color 0.2s ease,
    background 0.2s ease;
}

.points-rule-btn svg {
  width: 12px;
  height: 12px;
}

.points-rule-btn:hover {
  border-color: var(--border-strong);
  color: var(--text-main);
  background: var(--surface-hover);
}

.points-rule-btn:focus-visible {
  outline: 2px solid var(--tag-color);
  outline-offset: 2px;
}

.reviewer-wrap,
.certificate-wrap {
  position: relative;
  flex: 0 0 auto;
}

.reviewer-btn.applied {
  border-color: rgba(95, 211, 154, 0.4);
  color: #5fd39a;
}

.reviewer-tip,
.certificate-tip {
  position: absolute;
  bottom: calc(100% + 10px);
  left: 50%;
  z-index: 20;
  width: max-content;
  max-width: 250px;
  padding: 9px 13px;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  color: var(--text-secondary);
  background: #27292f;
  font-size: 11px;
  line-height: 1.6;
  transform: translateX(-50%);
}

.tip-fade-enter-active,
.tip-fade-leave-active {
  transition:
    opacity 0.18s ease,
    transform 0.2s ease;
}

.tip-fade-enter-from,
.tip-fade-leave-to {
  opacity: 0;
  transform: translateX(-50%) translateY(4px);
}

.profile-stats-row {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 10px 16px;
  margin-top: 16px;
}

.profile-stats {
  display: flex;
  flex-wrap: wrap;
  gap: 8px 24px;
  font-size: 13px;
}

.profile-quick-actions {
  display: inline-flex;
  align-items: center;
  gap: 8px;
}

.profile-stat {
  display: inline-flex;
  align-items: baseline;
  gap: 5px;
}

.stat-label {
  color: var(--text-muted);
}

.stat-value {
  color: var(--text-main);
  font-weight: 600;
}

.profile-actions {
  position: absolute;
  top: 20px;
  right: 22px;
  z-index: 2;
  display: flex;
  align-items: center;
  gap: 8px;
}

.setting-mask {
  position: fixed;
  inset: 0;
  z-index: 1;
}

.profile-follow,
.profile-reward,
.profile-logout,
.profile-setting {
  height: 32px;
  padding: 0 14px;
  border-radius: 9px;
  font-family: inherit;
  font-size: 12px;
  cursor: pointer;
  transition:
    border-color 0.16s ease,
    color 0.16s ease,
    background 0.16s ease,
    opacity 0.16s ease;
}

.profile-follow {
  border: 1px solid var(--border-strong);
  color: var(--text-main);
  background: transparent;
}

.profile-follow:hover {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.profile-follow.followed {
  border-color: var(--border-soft);
  color: var(--text-muted);
}

.profile-reward {
  border: 1px solid rgba(217, 164, 65, 0.5);
  color: #d9a441;
  background: rgba(217, 164, 65, 0.1);
}

.profile-reward:hover {
  border-color: rgba(217, 164, 65, 0.8);
  background: rgba(217, 164, 65, 0.18);
}

.profile-logout {
  border: 1px solid rgba(224, 106, 103, 0.45);
  color: #e06a67;
  background: rgba(224, 106, 103, 0.08);
}

.profile-logout:hover {
  border-color: rgba(253, 84, 81, 0.74);
  color: #ffffff;
  font-weight: 500;
  background: rgb(253, 67, 64);
}

.profile-setting {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  border: 1px solid var(--border-soft);
  color: var(--text-secondary);
  background: transparent;
}

.profile-setting:hover,
.profile-setting.active {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.profile-setting-arrow {
  transition: transform 0.2s ease;
}

.profile-setting-arrow.open {
  transform: rotate(180deg);
}

.profile-setting-wrap,
.profile-logout-wrap {
  position: relative;
  display: inline-flex;
  align-items: center;
}

.setting-menu {
  position: absolute;
  top: calc(100% + 6px);
  right: 0;
  z-index: 4;
  min-width: 96px;
  padding: 6px;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  background: var(--surface-color);
  box-shadow: 0 12px 28px var(--shadow-color);
}

.setting-item {
  display: block;
  width: 100%;
  padding: 7px 10px;
  border: 0;
  border-radius: 7px;
  color: var(--text-main);
  background: transparent;
  font-size: 12px;
  text-align: left;
  cursor: pointer;
}

.setting-item:hover {
  background: var(--surface-hover);
}

.logout-confirm {
  position: absolute;
  top: calc(100% + 8px);
  left: 50%;
  z-index: 251;
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 10px;
  padding: 12px 14px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  color: var(--text-main);
  background: #27292f;
  font-size: 12px;
  transform: translateX(-50%);
}

.logout-confirm-text {
  white-space: nowrap;
}

.logout-confirm-actions {
  display: flex;
  gap: 8px;
}

.logout-confirm-btn {
  height: 30px;
  padding: 0 14px;
  border: 1px solid var(--border-soft);
  border-radius: 8px;
  color: var(--text-main);
  background: transparent;
  font-family: inherit;
  font-size: 12px;
  cursor: pointer;
}

.logout-confirm-btn:hover {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.logout-confirm-btn.is-danger {
  border-color: rgba(224, 106, 103, 0.45);
  color: #e06a67;
}

.logout-pop-enter-active,
.logout-pop-leave-active {
  transition:
    opacity 0.18s ease,
    transform 0.18s ease;
}

.logout-pop-enter-from,
.logout-pop-leave-to {
  opacity: 0;
  transform: translateX(-50%) translateY(-6px) scale(0.98);
}

.edit-mask {
  position: fixed;
  inset: 0;
  z-index: 300;
  display: grid;
  place-items: center;
  padding: 20px;
  background: rgba(0, 0, 0, 0.52);
  overscroll-behavior: contain;
}

.edit-dialog {
  display: flex;
  flex-direction: column;
  width: min(100%, 720px);
  max-height: calc(100vh - 40px);
  overflow: hidden;
  border: 1px solid var(--border-soft);
  border-radius: 18px;
  color: var(--text-main);
  background: var(--panel-solid);
  box-shadow: 0 24px 60px var(--shadow-color);
}

.edit-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 20px 24px 16px;
}

.edit-head h2 {
  margin: 0;
  color: var(--text-main);
  font-size: 18px;
  font-weight: 700;
}

.edit-close {
  display: grid;
  place-items: center;
  width: 30px;
  height: 30px;
  padding: 0;
  border: 0;
  border-radius: 8px;
  color: var(--text-muted);
  background: transparent;
  font-size: 21px;
  cursor: pointer;
}

.edit-close:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.edit-foot {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding: 14px 24px 18px;
}

.edit-cancel,
.edit-save {
  height: 36px;
  padding: 0 16px;
  border-radius: 9px;
  font-family: inherit;
  font-size: 12px;
  cursor: pointer;
}

.edit-cancel {
  border: 1px solid var(--border-soft);
  color: var(--text-secondary);
  background: transparent;
}

.edit-cancel:hover:not(:disabled) {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.edit-save {
  border: 0;
  color: var(--button-text);
  background: var(--button-bg);
  font-weight: 600;
}

.edit-save:hover:not(:disabled) {
  opacity: 0.88;
}

.edit-cancel:disabled,
.edit-save:disabled {
  cursor: not-allowed;
  opacity: 0.5;
}

.reviewer-dialog {
  width: min(100%, 800px);
}

.reviewer-body {
  display: grid;
  grid-template-columns: 1.08fr 0.92fr;
  gap: 24px;
  min-height: 0;
  overflow-y: auto;
  padding: 18px 24px;
}

.reviewer-col {
  display: flex;
  flex-direction: column;
  gap: 14px;
  min-width: 0;
}

.reviewer-col--read {
  padding-right: 22px;
  border-right: 1px solid var(--border-soft);
}

.reviewer-section h3 {
  margin: 0 0 6px;
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.reviewer-notes {
  margin: 0;
  padding-left: 18px;
  color: var(--text-muted);
  font-size: 12px;
  line-height: 1.8;
}

.reviewer-agree {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 12px;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  color: var(--text-secondary);
  font-size: 12px;
  cursor: pointer;
}

.reviewer-agree.locked {
  color: var(--text-muted);
  cursor: default;
}

.reviewer-agree input {
  width: 14px;
  height: 14px;
  accent-color: var(--button-bg);
}

.reviewer-form {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.reviewer-form.disabled {
  opacity: 0.5;
}

.reviewer-field {
  display: flex;
  flex-direction: column;
  gap: 5px;
  color: var(--text-secondary);
  font-size: 12px;
}

.reviewer-field input,
.reviewer-field textarea {
  width: 100%;
  padding: 9px 11px;
  border: 1px solid var(--border-soft);
  border-radius: 9px;
  outline: none;
  color: var(--text-main);
  background: var(--surface-soft);
  font: inherit;
  resize: none;
  box-sizing: border-box;
}

.reviewer-field input:focus,
.reviewer-field textarea:focus {
  border-color: var(--border-hover-color);
}

.reviewer-sign-preview {
  display: flex;
  align-items: center;
  height: 52px;
  padding: 0 12px;
  overflow: hidden;
  border-bottom: 1px dashed var(--border-soft);
  color: var(--text-main);
  font-family: "KaiTi", "STKaiti", "楷体", serif;
  font-size: 22px;
  font-style: italic;
  white-space: nowrap;
  text-overflow: ellipsis;
}

.reviewer-sign-preview.empty {
  color: var(--text-muted);
  font-size: 12px;
  font-style: normal;
}

.reviewer-error {
  margin: 0;
  color: #e06a67;
  font-size: 11px;
}

.certificate-dialog {
  width: min(100%, 680px);
}

.certificate-body {
  min-height: 0;
  overflow-y: auto;
  padding: 18px 22px 6px;
}

.certificate-canvas {
  display: block;
  width: 100%;
  height: auto;
  border-radius: 8px;
  background: #f8efdc;
  box-shadow: 0 16px 36px rgba(20, 14, 4, 0.22);
}

.certificate-loading {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  min-height: 300px;
  color: var(--text-muted);
  font-size: 12px;
}

.certificate-loading p,
.certificate-hint {
  margin: 0;
}

.certificate-spinner {
  width: 30px;
  height: 30px;
  border: 2px solid var(--border-soft);
  border-top-color: var(--tag-color);
  border-radius: 50%;
  animation: certificate-spin 0.8s linear infinite;
}

.certificate-hint {
  margin-top: 12px;
  color: var(--text-muted);
  font-size: 11px;
  text-align: center;
}

@keyframes certificate-spin {
  to {
    transform: rotate(360deg);
  }
}

.points-rules-dialog {
  width: min(100%, 760px);
}

.points-rules {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 16px 28px;
  min-height: 0;
  overflow-y: auto;
  padding: 18px 24px;
}

.rules-section h3 {
  margin: 0 0 8px;
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.rules-side {
  display: flex;
  flex-direction: column;
  gap: 16px;
  padding-left: 22px;
  border-left: 1px solid var(--border-soft);
}

.rules-gain {
  display: flex;
  flex-direction: column;
  margin: 0;
  padding: 0;
  list-style: none;
}

.rules-gain li {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  padding: 10px 0;
  border-bottom: 1px solid var(--border-soft);
  color: var(--text-secondary);
  font-size: 12px;
}

.rules-gain li:last-child {
  border-bottom: 0;
}

.rules-gain b {
  color: var(--tag-color);
  font-size: 12px;
  white-space: nowrap;
}

.rules-notes {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin: 0;
  padding-left: 15px;
}

.rules-notes li {
  color: var(--text-secondary);
  font-size: 12px;
  line-height: 1.7;
}

.rules-notes li::marker {
  color: var(--tag-color);
}

.rules-warn h3 {
  color: #d9765e;
}

.rules-warn li::marker {
  color: #d9765e;
}

.points-records-dialog {
  width: min(100%, 560px);
  height: 520px;
  max-height: calc(100vh - 40px);
}

.points-records {
  flex: 1;
  min-height: 0;
  overflow-y: auto;
  padding: 4px 24px 12px;
  scrollbar-width: none;
}

.points-records::-webkit-scrollbar {
  display: none;
}

.records-list {
  display: flex;
  flex-direction: column;
  margin: 0;
  padding: 0;
  list-style: none;
}

.record-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 12px 0;
  border-bottom: 1px solid var(--border-soft);
}

.record-item:last-child {
  border-bottom: 0;
}

.record-main {
  display: flex;
  flex-direction: column;
  gap: 4px;
  min-width: 0;
}

.record-method {
  color: var(--text-main);
  font-size: 12.5px;
}

.record-time {
  color: var(--text-muted);
  font-size: 10.5px;
}

.record-amount {
  color: var(--tag-color);
  font-size: 12.5px;
  font-weight: 600;
  white-space: nowrap;
}

.record-amount.negative {
  color: var(--text-muted);
}

.records-empty {
  margin: 0;
  padding: 36px 0;
  color: var(--text-muted);
  font-size: 12px;
  text-align: center;
}

.privacy-dialog {
  width: min(100%, 440px);
}

.privacy-list {
  display: flex;
  flex-direction: column;
  padding: 4px 24px 12px;
  overflow-y: auto;
}

.privacy-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
  padding: 11px 0;
  border-bottom: 1px solid var(--border-soft);
}

.privacy-row:last-child {
  border-bottom: 0;
}

.privacy-text {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}

.privacy-text strong {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 500;
}

.privacy-text span {
  color: var(--text-muted);
  font-size: 11px;
}

.privacy-switch {
  position: relative;
  flex: 0 0 auto;
  width: 38px;
  height: 22px;
  padding: 0;
  border: 1px solid var(--border-soft);
  border-radius: 999px;
  background: var(--surface-hover);
  cursor: pointer;
}

.privacy-switch-thumb {
  position: absolute;
  top: 2px;
  left: 2px;
  width: 16px;
  height: 16px;
  border-radius: 50%;
  background: var(--text-muted);
  transition:
    transform 0.18s ease,
    background 0.18s ease;
}

.privacy-switch.on {
  border-color: transparent;
  background: var(--button-bg);
}

.privacy-switch.on .privacy-switch-thumb {
  background: var(--button-text);
  transform: translateX(16px);
}

.permission-dialog {
  width: min(100%, 720px);
}

.permission-body {
  display: flex;
  align-items: flex-start;
  gap: 18px;
  min-height: 0;
  overflow-y: auto;
  padding: 18px 24px;
}

.permission-options {
  display: flex;
  flex: 0 0 250px;
  flex-direction: column;
  gap: 8px;
}

.permission-users-panel {
  flex: 1;
  min-width: 0;
}

.permission-users-empty {
  display: grid;
  place-items: center;
  height: 268px;
  padding: 16px;
  border: 1px dashed var(--border-soft);
  border-radius: 10px;
  color: var(--text-muted);
  font-size: 12px;
  line-height: 1.7;
  text-align: center;
}

.permission-users-empty p {
  margin: 0;
}

.permission-option {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  color: var(--text-main);
  background: transparent;
  text-align: left;
  cursor: pointer;
}

.permission-option:hover,
.permission-option.active {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.permission-radio {
  position: relative;
  flex: 0 0 auto;
  width: 16px;
  height: 16px;
  border: 1px solid var(--border-strong);
  border-radius: 50%;
}

.permission-option.active .permission-radio {
  border-color: var(--text-main);
}

.permission-option.active .permission-radio::after {
  content: "";
  position: absolute;
  top: 3px;
  left: 3px;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: var(--text-main);
}

.permission-option-text {
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}

.permission-option-text strong {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 500;
}

.permission-option-text small {
  color: var(--text-muted);
  font-size: 11px;
}

.permission-tip {
  margin: 0 0 8px;
  color: var(--text-secondary);
  font-size: 12px;
}

.permission-users {
  display: flex;
  flex-direction: column;
  gap: 4px;
  height: 240px;
  padding: 4px;
  overflow-y: auto;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  scrollbar-width: none;
}

.permission-users::-webkit-scrollbar {
  display: none;
}

.permission-user {
  display: flex;
  align-items: center;
  gap: 10px;
  width: 100%;
  padding: 7px 8px;
  border: 0;
  border-radius: 8px;
  color: var(--text-main);
  background: transparent;
  font-size: 12px;
  text-align: left;
  cursor: pointer;
}

.permission-user:hover,
.permission-user.selected {
  background: var(--surface-hover);
}

.permission-user-avatar {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 26px;
  height: 26px;
  border-radius: 50%;
  color: #ffffff;
  font-size: 11px;
  font-weight: 600;
}

.permission-user-name {
  flex: 1;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.permission-user-check {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 16px;
  height: 16px;
  border: 1px solid var(--border-strong);
  border-radius: 5px;
  color: transparent;
  font-size: 10px;
}

.permission-user.selected .permission-user-check {
  border-color: transparent;
  color: var(--button-text);
  background: var(--button-bg);
}

.edit-profile-dialog {
  width: min(100%, 760px);
}

.edit-layout {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
  gap: 22px;
  align-items: start;
  min-height: 0;
  overflow-y: auto;
  padding: 18px 24px;
}

.edit-main,
.edit-side {
  min-width: 0;
}

.edit-main {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.edit-side {
  padding-left: 22px;
  border-left: 1px solid var(--border-soft);
}

.edit-avatar-row {
  display: flex;
  align-items: center;
  gap: 14px;
}

.edit-avatar-preview {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 64px;
  height: 64px;
  overflow: hidden;
  border-radius: 50%;
  color: #ffffff;
  font-size: 22px;
  font-weight: 600;
}

.edit-avatar-preview img {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.edit-avatar-actions {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  gap: 6px;
}

.edit-avatar-btn {
  height: 30px;
  padding: 0 12px;
  border: 1px solid var(--border-strong);
  border-radius: 8px;
  color: var(--text-main);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
}

.edit-avatar-btn:hover {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.edit-avatar-reset {
  padding: 0;
  border: 0;
  color: var(--text-muted);
  background: transparent;
  font-size: 11px;
  cursor: pointer;
}

.edit-avatar-input {
  display: none;
}

.edit-form {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.edit-field {
  display: flex;
  flex-direction: column;
  gap: 8px;
  color: var(--text-secondary);
  font-size: 12px;
}

.edit-field-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.edit-field-head small {
  color: var(--text-muted);
  font-size: 11px;
}

.edit-input,
.edit-textarea {
  width: 100%;
  border: 1px solid var(--border-soft);
  border-radius: 10px;
  outline: none;
  color: var(--text-main);
  background: var(--surface-soft);
  font: inherit;
  font-size: 13px;
}

.edit-input {
  height: 40px;
  padding: 0 12px;
}

.edit-textarea {
  min-height: 84px;
  padding: 10px 12px;
  line-height: 1.7;
  resize: none;
}

.edit-input:focus,
.edit-textarea:focus {
  border-color: var(--border-hover-color);
}

.edit-input::placeholder,
.edit-textarea::placeholder {
  color: var(--text-muted);
}

.edit-code-wrap {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.edit-code-row {
  display: flex;
  gap: 8px;
}

.edit-code-input {
  flex: 1;
  min-width: 0;
}

.edit-code-btn {
  flex: 0 0 auto;
  height: 40px;
  padding: 0 14px;
  border: 1px solid var(--border-strong);
  border-radius: 10px;
  color: var(--text-main);
  background: transparent;
  font-size: 12px;
  white-space: nowrap;
  cursor: pointer;
}

.edit-code-btn:disabled {
  cursor: not-allowed;
  opacity: 0.5;
}

.edit-code-hint,
.edit-name-hint {
  margin: 0;
  color: var(--text-muted);
  font-size: 11px;
  line-height: 1.6;
}

.edit-name-hint.exhausted,
.edit-error {
  color: #ff9b9b;
}

.edit-pwd {
  padding: 16px;
  border: 1px solid var(--border-soft);
  border-radius: 14px;
  background: var(--surface-soft);
}

.edit-pwd-title {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 700;
}

.edit-pwd-body {
  display: flex;
  flex-direction: column;
  gap: 12px;
  margin-top: 14px;
}

.edit-pwd-mode {
  min-height: 0;
}

.edit-pwd-msg {
  min-height: 18px;
}

.edit-pwd-tabs {
  display: flex;
  gap: 8px;
}

.edit-pwd-tab {
  flex: 1;
  height: 32px;
  border: 1px solid var(--border-soft);
  border-radius: 9px;
  color: var(--text-muted);
  background: transparent;
  font-size: 12px;
  cursor: pointer;
}

.edit-pwd-tab:hover,
.edit-pwd-tab.active {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.edit-pwd-tab.active {
  font-weight: 600;
}

.edit-pwd-error,
.edit-pwd-success {
  margin: 0;
  font-size: 12px;
}

.edit-pwd-error {
  color: #ff9b9b;
}

.edit-pwd-success {
  color: #7dffc4;
}

.edit-pwd-submit {
  height: 36px;
  border: 0;
  border-radius: 10px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.edit-pwd-submit:hover {
  opacity: 0.88;
}

.reward-dialog {
  position: relative;
  width: min(100%, 424px);
  max-height: calc(100vh - 40px);
  overflow-y: auto;
  padding: 26px 26px 22px;
  border: 1px solid var(--border-soft);
  border-radius: 18px;
  color: var(--text-main);
  background: var(--panel-solid);
  box-shadow: 0 24px 60px var(--shadow-color);
  scrollbar-width: none;
}

.reward-dialog::-webkit-scrollbar {
  display: none;
}

.rw-close {
  position: absolute;
  top: 14px;
  right: 14px;
  display: grid;
  place-items: center;
  width: 28px;
  height: 28px;
  padding: 0;
  border: 0;
  border-radius: 50%;
  color: var(--text-muted);
  background: transparent;
  cursor: pointer;
}

.rw-close svg {
  width: 14px;
  height: 14px;
  fill: none;
  stroke: currentColor;
  stroke-width: 2;
}

.rw-close:hover {
  color: var(--text-main);
  background: var(--surface-hover);
}

.rw-head {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  margin-bottom: 20px;
  text-align: center;
}

.rw-badge {
  display: grid;
  place-items: center;
  width: 44px;
  height: 44px;
  border: 1px solid var(--border-soft);
  border-radius: 50%;
  background: var(--surface-soft);
}

.rw-badge svg {
  width: 20px;
  height: 20px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.7;
}

.rw-head h2 {
  margin: 2px 0 0;
  font-size: 17px;
  font-weight: 600;
}

.rw-head p {
  margin: 0;
  color: var(--text-secondary);
  font-size: 12px;
  line-height: 1.7;
}

.rw-label {
  display: block;
  margin: 0 0 8px;
  color: var(--text-muted);
  font-size: 11px;
}

.rw-amounts {
  display: grid;
  grid-template-columns: repeat(5, minmax(0, 1fr));
  gap: 8px;
  margin-bottom: 16px;
}

.rw-amount {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 1px;
  height: 46px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  color: var(--text-main);
  background: var(--surface-soft);
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
}

.rw-amount em {
  font-size: 11px;
  font-style: normal;
  opacity: 0.65;
}

.rw-amount:hover,
.rw-amount.active {
  border-color: var(--border-hover-color);
  background: var(--surface-hover);
}

.rw-amount--custom {
  font-size: 12px;
  font-weight: 500;
}

.rw-custom {
  display: flex;
  align-items: center;
  gap: 8px;
  height: 44px;
  padding: 0 14px;
  margin-bottom: 16px;
  border: 1px solid var(--border-hover-color);
  border-radius: 12px;
  background: var(--surface-soft);
}

.rw-custom span {
  color: var(--text-muted);
}

.rw-custom input {
  flex: 1;
  min-width: 0;
  height: 100%;
  border: 0;
  outline: none;
  color: var(--text-main);
  background: transparent;
}

.rw-channels {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 8px;
  margin-bottom: 18px;
}

.rw-channels button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  height: 44px;
  border: 1px solid var(--border-soft);
  border-radius: 12px;
  color: var(--text-secondary);
  background: var(--surface-soft);
  cursor: pointer;
}

.rw-channels button:hover,
.rw-channels button.active {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.rw-brand {
  width: 15px;
  height: 15px;
  fill: currentColor;
}

.rw-brand--wechat {
  color: #07c160;
}

.rw-brand--alipay {
  color: #1677ff;
}

.rw-error {
  margin: -8px 0 12px;
  color: #e2534d;
  font-size: 11.5px;
}

.rw-submit {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  width: 100%;
  height: 46px;
  border: 0;
  border-radius: 12px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
}

.rw-submit:disabled {
  cursor: not-allowed;
  opacity: 0.5;
}

.rw-submit--ghost {
  margin-top: 8px;
  border: 1px solid var(--border-soft);
  color: var(--text-main);
  background: transparent;
}

.rw-spinner {
  width: 13px;
  height: 13px;
  border: 2px solid currentColor;
  border-right-color: transparent;
  border-radius: 50%;
  animation: rw-spin 0.7s linear infinite;
}

@keyframes rw-spin {
  to {
    transform: rotate(360deg);
  }
}

.rw-tip {
  margin: 12px 0 0;
  color: var(--text-muted);
  font-size: 11px;
  line-height: 1.7;
  text-align: center;
}

.rw-success {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
  padding: 14px 0 4px;
  text-align: center;
}

.rw-success-icon {
  display: grid;
  place-items: center;
  width: 54px;
  height: 54px;
  border: 1px solid var(--border-hover-color);
  border-radius: 50%;
  background: var(--surface-soft);
}

.rw-success-icon svg {
  width: 24px;
  height: 24px;
  fill: none;
  stroke: currentColor;
  stroke-width: 2.2;
}

.rw-success h3,
.rw-success p {
  margin: 0;
}

.rw-success p {
  color: var(--text-secondary);
  font-size: 12px;
  line-height: 1.75;
}

.profile-tabs {
  display: flex;
  align-items: center;
  gap: 28px;
  width: 100%;
  max-width: 1120px;
  margin: 22px auto 0;
  padding: 0 4px;
  overflow-x: auto;
  border-bottom: 1px solid var(--border-soft);
  box-sizing: border-box;
  scrollbar-width: none;
}

.profile-tabs::-webkit-scrollbar {
  display: none;
}

.profile-tab {
  position: relative;
  flex: 0 0 auto;
  padding: 10px 2px 12px;
  color: var(--text-muted);
  font-size: 14px;
  cursor: pointer;
  transition: color 0.16s ease;
}

.profile-tab:hover,
.profile-tab.active {
  color: var(--text-main);
}

.profile-tab.active {
  font-weight: 600;
}

.profile-tab.active::after {
  content: "";
  position: absolute;
  right: 0;
  bottom: -1px;
  left: 0;
  height: 2px;
  border-radius: 2px;
  background: var(--text-main);
}

.profile-panel {
  width: 100%;
  max-width: 1120px;
  min-height: 380px;
  margin: 16px auto 48px;
  padding: 18px;
  border: 1px solid var(--border-soft);
  border-radius: 17px;
  background: var(--surface-soft);
  box-shadow: inset 0 1px 0 var(--border-soft);
  box-sizing: border-box;
}

.profile-empty {
  display: grid;
  place-items: center;
  min-height: 340px;
  margin: 0;
  color: var(--text-muted);
  font-size: 13px;
}

.post-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 14px;
}

.post-card {
  overflow: hidden;
  border-radius: 13px;
  background: var(--surface-color);
  cursor: pointer;
  transition:
    transform 0.22s ease,
    box-shadow 0.22s ease;
}

.post-card:hover {
  box-shadow: 0 18px 40px var(--shadow-color);
  transform: translateY(-3px);
}

.post-cover {
  overflow: hidden;
}

.post-card img {
  display: block;
  width: 100%;
  aspect-ratio: 16 / 7;
  object-fit: cover;
  background: var(--surface-hover);
  transition: transform 0.45s ease;
}

.post-card:hover img {
  transform: scale(1.04);
}

.post-body {
  padding: 14px;
}

.post-body h2 {
  margin: 0;
  color: var(--text-main);
  font-size: 15px;
  font-weight: 600;
  line-height: 1.5;
}

.post-body p {
  display: -webkit-box;
  margin: 7px 0 0;
  overflow: hidden;
  color: var(--text-secondary);
  font-size: 12px;
  line-height: 1.7;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
}

.post-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 11px;
}

.post-tags span {
  padding: 3px 8px;
  border-radius: 7px;
  color: var(--tag-color);
  background: var(--tag-bg);
  font-size: 10px;
}

.post-meta {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px 14px;
  margin-top: 12px;
  padding-top: 11px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-muted);
  font-size: 11px;
}

.post-permission-btn {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  height: 24px;
  margin-left: auto;
  padding: 0 8px;
  border: 1px solid var(--border-soft);
  border-radius: 7px;
  color: var(--text-muted);
  background: transparent;
  font-size: 11px;
  white-space: nowrap;
  cursor: pointer;
}

.post-permission-btn:hover {
  border-color: var(--border-hover-color);
  color: var(--text-main);
  background: var(--surface-hover);
}

.wallpaper-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 14px;
}

.wallpaper-card {
  position: relative;
  overflow: hidden;
  border-radius: 13px;
  background: var(--surface-color);
  transform: perspective(900px) rotateX(var(--rx, 0deg))
    rotateY(var(--ry, 0deg));
  transition:
    transform 0.18s ease-out,
    box-shadow 0.25s ease,
    filter 0.3s ease;
}

.wallpaper-grid:hover .wallpaper-card:not(:hover) {
  filter: brightness(0.74) saturate(0.88);
}

.wallpaper-card:hover {
  box-shadow:
    0 22px 46px var(--shadow-color),
    0 0 0 1px var(--border-strong);
}

.wallpaper-cover {
  position: relative;
  overflow: hidden;
}

.wallpaper-card img {
  display: block;
  width: 100%;
  aspect-ratio: 16 / 10;
  object-fit: cover;
  background: var(--surface-hover);
  pointer-events: none;
  transition: transform 0.5s ease;
}

.wallpaper-card:hover img {
  transform: scale(1.08);
}

.wallpaper-hover-info {
  position: absolute;
  top: 50%;
  left: 50%;
  z-index: 2;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 7px;
  max-width: 88%;
  padding: 15px 20px 13px;
  border: 1px solid var(--border-strong);
  border-radius: 16px;
  background: linear-gradient(
    160deg,
    var(--media-hover-start),
    var(--media-hover-end)
  );
  -webkit-backdrop-filter: blur(12px);
  backdrop-filter: blur(12px);
  box-shadow: 0 16px 40px var(--shadow-color);
  text-align: center;
  opacity: 0;
  transform: translate(-50%, -44%) scale(0.92);
  pointer-events: none;
  transition:
    opacity 0.22s ease,
    transform 0.32s ease;
}

.wallpaper-card:hover .wallpaper-hover-info {
  opacity: 1;
  transform: translate(-50%, -50%) scale(1);
}

.wallpaper-hover-tag {
  padding: 3px 10px;
  border-radius: 999px;
  color: var(--tag-color);
  background: var(--tag-bg);
  font-size: 10px;
  font-weight: 600;
}

.wallpaper-hover-title {
  max-width: 100%;
  margin: 0;
  overflow: hidden;
  color: var(--text-main);
  font-size: 14px;
  font-weight: 700;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.wallpaper-hover-meta {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin: 0;
  padding-top: 7px;
  border-top: 1px solid var(--border-soft);
  color: var(--text-secondary);
  font-size: 10px;
  white-space: nowrap;
}

.wallpaper-hover-meta-item {
  display: inline-flex;
  align-items: center;
  gap: 3px;
}

.wallpaper-hover-meta-item svg {
  width: 10px;
  height: 10px;
  fill: none;
  stroke: currentColor;
  stroke-width: 1.8;
  stroke-linecap: round;
  stroke-linejoin: round;
}

.wallpaper-hover-cta {
  padding: 4px 14px;
  border: 1px solid var(--border-strong);
  border-radius: 8px;
  color: var(--text-main);
  background: var(--surface-soft);
  font-size: 10px;
  font-weight: 600;
  cursor: pointer;
  pointer-events: auto;
}

.wallpaper-hover-cta:hover {
  background: var(--surface-hover);
}

.wallpaper-body {
  display: flex;
  flex-direction: column;
  gap: 4px;
  padding: 12px 13px;
}

.wallpaper-body strong {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.wallpaper-body span,
.wallpaper-body small {
  color: var(--text-secondary);
  font-size: 11px;
}

.wallpaper-body small {
  color: var(--text-muted);
}

.user-list {
  display: flex;
  flex-direction: column;
}

.user-row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 13px 4px;
  border-bottom: 1px solid var(--border-soft);
}

.user-row:last-child {
  border-bottom: 0;
}

.user-avatar {
  display: grid;
  place-items: center;
  flex: 0 0 auto;
  width: 42px;
  height: 42px;
  border-radius: 50%;
  color: #ffffff;
  font-size: 15px;
  font-weight: 600;
}

.user-text {
  display: flex;
  flex: 1;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}

.user-text strong {
  color: var(--text-main);
  font-size: 13px;
  font-weight: 600;
}

.user-text span {
  overflow: hidden;
  color: var(--text-muted);
  font-size: 12px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.user-followers {
  flex: 0 0 auto;
  color: var(--text-muted);
  font-size: 12px;
}

.follow-btn {
  flex: 0 0 auto;
  height: 30px;
  padding: 0 14px;
  border: 1px solid var(--border-strong);
  border-radius: 999px;
  color: var(--button-text);
  background: var(--button-bg);
  font-size: 12px;
  cursor: pointer;
}

.follow-btn.followed {
  color: var(--text-secondary);
  background: transparent;
}

html[data-theme="light"] .points-shine {
  background: linear-gradient(
    90deg,
    transparent,
    rgba(255, 255, 255, 0.55),
    transparent
  );
}

html[data-theme="light"] .reviewer-tip,
html[data-theme="light"] .certificate-tip,
html[data-theme="light"] .logout-confirm {
  background: #ffffff;
}

html[data-theme="light"] .reviewer-btn.applied {
  color: #2f8f68;
}

@media (max-width: 860px) {
  .reviewer-body {
    grid-template-columns: 1fr;
  }

  .reviewer-col--read {
    padding-right: 0;
    border-right: 0;
  }

  .points-rules {
    grid-template-columns: 1fr;
  }

  .rules-side {
    padding-left: 0;
    border-left: 0;
  }

  .permission-body {
    flex-direction: column;
  }

  .permission-options {
    flex: 0 0 auto;
    width: 100%;
  }

  .edit-layout {
    grid-template-columns: 1fr;
  }

  .edit-side {
    padding-left: 0;
    border-left: 0;
  }
}

@media (max-width: 760px) {
  .profile-card {
    flex-direction: column;
    align-items: flex-start;
    padding: 22px 18px;
  }

  .profile-avatar {
    width: 76px;
    height: 76px;
    font-size: 27px;
  }

  .profile-info {
    width: 100%;
  }

  .profile-name-row {
    padding-right: 0;
  }

  .points-tip {
    margin-left: 0;
  }

  .profile-actions {
    position: static;
    width: 100%;
    justify-content: flex-end;
    order: 3;
    margin-top: 4px;
  }

  .profile-tabs {
    gap: 22px;
    padding: 0 12px;
  }

  .profile-panel {
    width: 100%;
    padding: 14px;
  }

  .post-grid {
    grid-template-columns: 1fr;
  }

  .wallpaper-grid {
    grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
  }

  .user-followers {
    display: none;
  }

  .rw-amounts {
    grid-template-columns: repeat(3, minmax(0, 1fr));
  }
}

@media (prefers-reduced-motion: reduce) {
  .points-shine {
    animation: none;
  }
}
</style>
