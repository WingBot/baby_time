# Docker镜像源配置指南

如果遇到Docker镜像拉取失败,可以配置国内镜像源:

## 方法一: 修改Docker配置文件

创建或编辑 `/etc/docker/daemon.json`:

```bash
sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json <<-'EOF'
{
  "registry-mirrors": [
    "https://docker.1panel.live",
    "https://hub.rat.dev",
    "https://docker.chenby.cn",
    "https://docker.m.daocloud.io"
  ]
}
EOF

# 重启Docker服务
sudo systemctl daemon-reload
sudo systemctl restart docker
```

## 方法二: 使用代理

如果您有代理服务器:

```bash
sudo mkdir -p /etc/systemd/system/docker.service.d
sudo tee /etc/systemd/system/docker.service.d/http-proxy.conf <<-'EOF'
[Service]
Environment="HTTP_PROXY=http://proxy.example.com:8080"
Environment="HTTPS_PROXY=http://proxy.example.com:8080"
Environment="NO_PROXY=localhost,127.0.0.1"
EOF

sudo systemctl daemon-reload
sudo systemctl restart docker
```

## 方法三: 手动拉取镜像

使用其他可用的镜像源:

```bash
# 拉取 node 镜像
docker pull dockerproxy.cn/library/node:18-alpine

# 重新标记
docker tag dockerproxy.cn/library/node:18-alpine node:18-alpine

# 拉取 nginx 镜像
docker pull dockerproxy.cn/library/nginx:alpine
docker tag dockerproxy.cn/library/nginx:alpine nginx:alpine
```

## 验证配置

```bash
# 查看配置
docker info | grep -A 10 "Registry Mirrors"

# 测试拉取
docker pull hello-world
```
