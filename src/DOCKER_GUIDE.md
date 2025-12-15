# 🐳 Docker 部署指南

本项目支持使用 Docker 进行编译、构建和运行,避免本地环境配置问题。

## 📋 前置要求

- Docker 20.10+ 
- Docker Compose 2.0+

### 安装 Docker

**Ubuntu/Debian:**
```bash
curl -fsSL https://get.docker.com | bash -s docker --mirror Aliyun
sudo usermod -aG docker $USER
```

**CentOS/RHEL:**
```bash
curl -fsSL https://get.docker.com | bash -s docker --mirror Aliyun
sudo systemctl start docker
sudo systemctl enable docker
```

**验证安装:**
```bash
docker --version
docker-compose --version
```

## 🚀 快速开始

### 方式一: 使用管理脚本(推荐)

项目提供了便捷的管理脚本 `docker-run.sh`:

```bash
# 查看帮助
./docker-run.sh help

# 启动开发环境
./docker-run.sh dev

# 启动生产环境
./docker-run.sh prod

# 查看状态
./docker-run.sh status

# 查看日志
./docker-run.sh logs dev

# 停止所有服务
./docker-run.sh stop
```

### 方式二: 使用 Docker Compose

**启动开发环境:**
```bash
# 构建并启动开发环境
docker-compose up -d baby-time-dev

# 访问应用
open http://localhost:5173
```

**启动生产环境:**
```bash
# 构建并启动生产环境
docker-compose up -d baby-time-prod

# 访问应用
open http://localhost:8080
```

## 📦 Docker 镜像说明

### 开发环境镜像 (Dockerfile.dev)

- **基础镜像**: node:18-alpine
- **端口**: 5173
- **特性**:
  - 支持热更新
  - 源代码挂载
  - 实时编译
  - 适合开发调试

### 生产环境镜像 (Dockerfile)

- **基础镜像**: node:18-alpine (构建) + nginx:alpine (运行)
- **端口**: 80 (映射到宿主机 8080)
- **特性**:
  - 多阶段构建,镜像更小
  - 静态文件优化
  - Nginx 性能配置
  - 适合生产部署

## 🔧 常用命令

### 构建镜像

```bash
# 构建开发环境镜像
docker-compose build baby-time-dev

# 构建生产环境镜像
docker-compose build baby-time-prod

# 强制重新构建(不使用缓存)
docker-compose build --no-cache baby-time-prod
```

### 启动服务

```bash
# 启动开发环境(前台运行,查看日志)
docker-compose up baby-time-dev

# 启动开发环境(后台运行)
docker-compose up -d baby-time-dev

# 启动生产环境
docker-compose up -d baby-time-prod
```

### 停止和删除

```bash
# 停止服务
docker-compose stop

# 停止并删除容器
docker-compose down

# 停止并删除容器、网络、卷
docker-compose down -v

# 停止并删除所有(包括镜像)
docker-compose down -v --rmi all
```

### 查看日志

```bash
# 查看开发环境日志
docker-compose logs -f baby-time-dev

# 查看生产环境日志
docker-compose logs -f baby-time-prod

# 查看最近100行日志
docker-compose logs --tail=100 baby-time-dev
```

### 进入容器

```bash
# 进入开发环境容器
docker-compose exec baby-time-dev sh

# 进入生产环境容器
docker-compose exec baby-time-prod sh

# 在容器中执行命令
docker-compose exec baby-time-dev npm run build:h5
```

### 容器管理

```bash
# 查看运行状态
docker-compose ps

# 重启服务
docker-compose restart baby-time-dev

# 查看资源使用情况
docker stats
```

## 🌐 访问应用

### 开发环境
- **地址**: http://localhost:5173
- **特性**: 热更新、开发工具、详细日志

### 生产环境
- **地址**: http://localhost:8080
- **特性**: 优化构建、Gzip压缩、缓存策略

## 📂 目录结构

```
src/
├── Dockerfile              # 生产环境 Dockerfile
├── Dockerfile.dev          # 开发环境 Dockerfile
├── docker-compose.yml      # Docker Compose 配置
├── .dockerignore          # Docker 构建忽略文件
├── nginx.conf             # Nginx 配置文件
├── docker-run.sh          # 管理脚本
└── DOCKER_GUIDE.md        # 本文档
```

## 🔍 故障排查

### 端口被占用

```bash
# 查看端口占用
lsof -i :5173
lsof -i :8080

# 修改端口(编辑 docker-compose.yml)
ports:
  - "3000:5173"  # 修改为其他端口
```

### 容器无法启动

```bash
# 查看详细日志
docker-compose logs baby-time-dev

# 检查容器状态
docker-compose ps

# 重新构建镜像
docker-compose build --no-cache baby-time-dev
```

### 权限问题

```bash
# 将当前用户加入 docker 组
sudo usermod -aG docker $USER

# 重新登录或执行
newgrp docker
```

### 清理 Docker 资源

```bash
# 清理未使用的容器
docker container prune

# 清理未使用的镜像
docker image prune -a

# 清理未使用的卷
docker volume prune

# 清理所有未使用的资源
docker system prune -a
```

## 🚀 生产环境部署

### 1. 构建生产镜像

```bash
docker-compose build baby-time-prod
```

### 2. 启动服务

```bash
docker-compose up -d baby-time-prod
```

### 3. 验证部署

```bash
# 检查容器状态
docker-compose ps

# 检查健康状态
docker inspect --format='{{.State.Health.Status}}' baby-time-prod

# 访问应用
curl http://localhost:8080
```

### 4. 配置反向代理(可选)

如果需要配置域名和HTTPS,可以使用Nginx反向代理:

```nginx
server {
    listen 80;
    server_name yourdomain.com;
    
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

## 📊 性能优化

### 镜像优化

1. **多阶段构建**: 已实现,生产镜像约 50MB
2. **.dockerignore**: 排除不必要的文件
3. **层缓存**: package.json 单独复制,优化构建速度

### Nginx 优化

1. **Gzip 压缩**: 已启用,减少传输大小
2. **静态资源缓存**: 1年缓存期
3. **SPA 路由**: 支持前端路由

## 🔒 安全建议

1. **不要在镜像中存储敏感信息**
2. **使用非 root 用户运行容器**(已配置)
3. **定期更新基础镜像**
4. **限制容器资源使用**

```yaml
# 在 docker-compose.yml 中添加资源限制
deploy:
  resources:
    limits:
      cpus: '0.5'
      memory: 512M
```

## 📝 环境变量配置

可以通过环境变量配置应用:

```yaml
# docker-compose.yml
environment:
  - NODE_ENV=production
  - API_BASE_URL=https://api.example.com
  - APP_TITLE=宝宝时光
```

或使用 .env 文件:

```bash
# .env
NODE_ENV=production
API_BASE_URL=https://api.example.com
```

## 🆘 获取帮助

- 查看管理脚本帮助: `./docker-run.sh help`
- Docker 官方文档: https://docs.docker.com
- Docker Compose 文档: https://docs.docker.com/compose

## 📞 技术支持

如遇到问题:
1. 查看日志: `./docker-run.sh logs dev`
2. 检查状态: `./docker-run.sh status`
3. 重新构建: `./docker-run.sh build-dev`
4. 提交 Issue

---

**祝您使用愉快! 🎉**
