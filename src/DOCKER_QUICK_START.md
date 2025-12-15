# 🚀 Docker快速开始

## 一分钟启动应用

如果您的系统已安装Docker,只需几条命令即可运行应用!

### 步骤 1: 准备镜像(首次运行)

由于网络原因,建议先手动拉取基础镜像:

```bash
# 拉取node镜像
docker pull docker.1panel.live/library/node:18-alpine
docker tag docker.1panel.live/library/node:18-alpine node:18-alpine

# 拉取nginx镜像  
docker pull docker.1panel.live/library/nginx:alpine
docker tag docker.1panel.live/library/nginx:alpine nginx:alpine
```

### 步骤 2: 启动应用

```bash
cd /home/czzr/Project_ws/baby_time/src

# 方式一: 使用管理脚本(推荐)
./docker-run.sh dev

# 方式二: 使用docker-compose
docker-compose up -d baby-time-dev
```

### 步骤 3: 访问应用

打开浏览器访问: **http://localhost:5173**

就这么简单! 🎉

## 常用命令

```bash
# 查看日志
./docker-run.sh logs dev

# 查看状态
./docker-run.sh status  

# 停止服务
./docker-run.sh stop

# 重启服务
./docker-run.sh restart dev

# 进入容器
./docker-run.sh shell dev
```

## 生产环境部署

```bash
# 构建生产镜像
./docker-run.sh build-prod

# 启动生产服务
./docker-run.sh prod

# 访问: http://localhost:8080
```

## 完整文档

- 详细部署指南: [DOCKER_GUIDE.md](./DOCKER_GUIDE.md)
- 镜像源配置: [DOCKER_MIRROR.md](./DOCKER_MIRROR.md)
- 项目说明: [README.md](./README.md)

## 遇到问题?

1. **端口被占用**: 编辑 `docker-compose.yml` 修改端口
2. **镜像拉取失败**: 参考 `DOCKER_MIRROR.md` 配置镜像源
3. **查看错误日志**: `./docker-run.sh logs dev`
4. **清理重建**: `./docker-run.sh clean` 然后重新开始

---

**祝您使用愉快!** 如有问题,请查看 `DOCKER_GUIDE.md` 获取详细帮助。
