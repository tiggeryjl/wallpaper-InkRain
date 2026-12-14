import axios from "axios";
import { ElMessage } from "element-plus";

//创建axios实例对象
const request = axios.create({
  // baseURL: 'https://m1.apifoxmock.com/m1/6628842-6336405-default',
  baseURL: "/api",
  timeout: 600000, //600秒
  withCredentials: true,
});

//axios的请求 request 拦截器 - 获取localStorage中的token,在请求头中添加token
request.interceptors.request.use(
  (config) => {
    //成功回调
    return config;
  },
  (error) => {
    //失败回调
    return Promise.reject(error);
  },
);

// axios的响应 response 拦截器
request.interceptors.response.use(
  (response) => {
    //成功回调
    const { data, status } = response;
    if (status === 200) {
      return data;
    } else {
      ElMessage.error("请求失败");
      return Promise.reject(response);
    }
  },
  async (error) => {
    return Promise.reject(error);
  },
);

export default request;
