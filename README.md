# 墨云 壁纸社区

一个包含用户端、管理端和后端服务的壁纸社区项目。

## 项目结构

```text
wallpaper-InkRain/
├─ moyun-wallpaper/   用户端（Vue 3 + Vite）
├─ moyun-management/  管理端（Vue 3 + Vite + Element Plus）
└─ moyun-project/     后端服务
```

## 环境要求

- Node.js `^22.18.0` 或 `>=24.12.0`
- npm
- Java 17
- Maven
- MySQL

## 启动用户端

```bash
cd moyun-wallpaper
npm install
npm run dev
```

默认访问：`http://localhost:5173`

## 启动管理端

```bash
cd moyun-management
npm install
npm run dev
```

默认访问：`http://localhost:5174`

## 启动后端

1. 创建数据库并导入 `moyun-project/moyun-server/src/main/resources/database/moyun.sql`。
2. 根据本地环境修改 `moyun-project/moyun-server/src/main/resources/application-dev.yml`。
3. 启动服务：

```bash
cd moyun-project/moyun-server
mvn spring-boot:run
```

后端默认地址：`http://localhost:8080`

## 接口代理

两个前端项目的 Vite 开发服务器均已配置代理：

- `/api` → `http://localhost:8080`（转发时移除 `/api`）
- `/ws` → `http://localhost:8080`（WebSocket）

## 常用命令

在 `moyun-wallpaper` 或 `moyun-management` 目录下执行：

```bash
npm run dev      # 启动开发服务器
npm run build    # 构建生产版本
npm run preview  # 预览构建结果
npm run lint     # 检查并自动修复代码格式
```
