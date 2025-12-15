# 多阶段构建 Dockerfile for uni-app Baby Time 项目

# ================================
# Stage 1: 构建阶段
# ================================
FROM node:18-alpine AS builder

# 设置工作目录
WORKDIR /app

# 配置 npm 使用国内镜像源
RUN npm config set registry https://registry.npmmirror.com

# 复制 package.json 和 package-lock.json
COPY package*.json ./

# 安装依赖
RUN npm install --legacy-peer-deps

# 复制项目文件
COPY . .

# 创建src子目录并创建符号链接(修复uni-app CLI路径问题)
RUN mkdir -p src && \
    ln -sf ../manifest.json src/manifest.json && \
    ln -sf ../pages.json src/pages.json

# 构建 H5 版本
RUN npm run build:h5

# ================================
# Stage 2: 生产环境运行阶段
# ================================
FROM nginx:alpine

# 安装必要的工具
RUN apk add --no-cache bash

# 从构建阶段复制构建产物
COPY --from=builder /app/dist/build/h5 /usr/share/nginx/html

# 复制 nginx 配置文件
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 暴露端口
EXPOSE 80

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# 启动 nginx
CMD ["nginx", "-g", "daemon off;"]
