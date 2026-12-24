import { defineStore } from "pinia";
import { ElMessage } from "element-plus";

const emptyUserInfo = () => ({
  id: "",
  nickname: "",
  avatar: "",
  email: "",
  phone: "",
});

export const useUserStore = defineStore("user", {
  state: () => ({
    user_token: "",
    userInfo: emptyUserInfo(),
    sessionChecked: false,
  }),

  actions: {
    loginSuccess(res) {
      this.user_token = res.token;
      this.userInfo = {
        id: res.user.id,
        nickname: res.user.nickname,
        avatar: res.user.avatar,
        email: res.user.email,
        phone: res.user.phone,
      };

      localStorage.setItem("moyun_userInfo", JSON.stringify(this.userInfo));
      this.sessionChecked = true;
    },

    logout() {
      this.user_token = "";
      this.userInfo = emptyUserInfo();
      this.sessionChecked = true;
      localStorage.removeItem("moyun_userInfo");
    },

    // async restoreFromCookie() {
    //   const { getRefreshTokenApi, queryUserInfoApi } =
    //     await import("@/api/auth.js");
    //   const res = await getRefreshTokenApi({ silent: true });
    //   const newToken = res?.code === 200 ? res.data?.token : null;
    //   if (!newToken) throw new Error("未登录");
    //   this.user_token = newToken;
    //   const info = await queryUserInfoApi();
    //   if (info?.data) this.updateUserInfo(info.data);
    //   this.sessionChecked = true;
    //   return true;
    // },

    setToken(token) {
      this.user_token = token || "";
    },

    loadStorage() {
      try {
        const userInfoStr = localStorage.getItem("moyun_userInfo") || "";

        if (userInfoStr) {
          const info = JSON.parse(userInfoStr);
          this.userInfo = {
            id: info.id ?? "",
            nickname: info.nickname ?? "",
            avatar: info.avatar ?? "",
            email: info.email ?? "",
            phone: info.phone ?? "",
          };
        }
      } catch (e) {
        ElMessage.error("登录状态已失效，请重新登录!");
        this.logout();
      }
    },
    updateUserInfo(newInfo) {
      this.userInfo = {
        id: newInfo.id ?? this.userInfo.id,
        nickname: newInfo.nickname ?? this.userInfo.nickname,
        avatar: newInfo.avatar ?? this.userInfo.avatar,
        email: newInfo.email ?? this.userInfo.email,
        phone: newInfo.phone ?? this.userInfo.phone,
      };
      localStorage.setItem("moyun_userInfo", JSON.stringify(this.userInfo));
    },
  },
});
