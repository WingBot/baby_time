#!/bin/bash

# 宝宝时光 Docker 管理脚本
# 用于快速启动、停止和管理 Docker 容器

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 打印带颜色的信息
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# 显示帮助信息
show_help() {
    cat << EOF
宝宝时光 Docker 管理脚本

用法: ./docker-run.sh [命令] [选项]

命令:
  dev           启动开发环境 (端口: 5173)
  prod          启动生产环境 (端口: 8080)
  build-dev     构建开发环境镜像
  build-prod    构建生产环境镜像
  stop          停止所有容器
  restart       重启容器
  logs          查看日志
  clean         清理容器和镜像
  status        查看容器状态
  shell         进入容器 shell

示例:
  ./docker-run.sh dev              # 启动开发环境
  ./docker-run.sh prod             # 启动生产环境
  ./docker-run.sh logs dev         # 查看开发环境日志
  ./docker-run.sh shell dev        # 进入开发环境容器

EOF
}

# 检查 Docker 是否安装
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker 未安装，请先安装 Docker"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose 未安装，请先安装 Docker Compose"
        exit 1
    fi
    
    print_info "Docker 环境检查通过"
}

# 启动开发环境
start_dev() {
    print_info "启动开发环境..."
    docker-compose up -d baby-time-dev
    print_info "开发环境已启动"
    print_info "访问地址: http://localhost:5173"
    print_info "查看日志: ./docker-run.sh logs dev"
}

# 启动生产环境
start_prod() {
    print_info "启动生产环境..."
    docker-compose up -d baby-time-prod
    print_info "生产环境已启动"
    print_info "访问地址: http://localhost:8080"
    print_info "查看日志: ./docker-run.sh logs prod"
}

# 构建开发环境镜像
build_dev() {
    print_info "构建开发环境镜像..."
    docker-compose build baby-time-dev
    print_info "开发环境镜像构建完成"
}

# 构建生产环境镜像
build_prod() {
    print_info "构建生产环境镜像..."
    docker-compose build baby-time-prod
    print_info "生产环境镜像构建完成"
}

# 停止所有容器
stop_all() {
    print_info "停止所有容器..."
    docker-compose down
    print_info "所有容器已停止"
}

# 重启容器
restart() {
    ENV=${1:-dev}
    if [ "$ENV" = "dev" ]; then
        print_info "重启开发环境..."
        docker-compose restart baby-time-dev
    elif [ "$ENV" = "prod" ]; then
        print_info "重启生产环境..."
        docker-compose restart baby-time-prod
    else
        print_error "未知环境: $ENV"
        exit 1
    fi
    print_info "容器已重启"
}

# 查看日志
view_logs() {
    ENV=${1:-dev}
    if [ "$ENV" = "dev" ]; then
        docker-compose logs -f baby-time-dev
    elif [ "$ENV" = "prod" ]; then
        docker-compose logs -f baby-time-prod
    else
        print_error "未知环境: $ENV"
        exit 1
    fi
}

# 清理容器和镜像
clean_all() {
    print_warning "这将删除所有容器、镜像和卷"
    read -p "确认继续? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "清理中..."
        docker-compose down -v --rmi all
        print_info "清理完成"
    else
        print_info "已取消"
    fi
}

# 查看容器状态
check_status() {
    print_info "容器状态:"
    docker-compose ps
}

# 进入容器 shell
enter_shell() {
    ENV=${1:-dev}
    if [ "$ENV" = "dev" ]; then
        print_info "进入开发环境容器..."
        docker-compose exec baby-time-dev sh
    elif [ "$ENV" = "prod" ]; then
        print_info "进入生产环境容器..."
        docker-compose exec baby-time-prod sh
    else
        print_error "未知环境: $ENV"
        exit 1
    fi
}

# 主函数
main() {
    # 检查 Docker 环境
    check_docker
    
    # 处理命令
    case "$1" in
        dev)
            start_dev
            ;;
        prod)
            start_prod
            ;;
        build-dev)
            build_dev
            ;;
        build-prod)
            build_prod
            ;;
        stop)
            stop_all
            ;;
        restart)
            restart "$2"
            ;;
        logs)
            view_logs "$2"
            ;;
        clean)
            clean_all
            ;;
        status)
            check_status
            ;;
        shell)
            enter_shell "$2"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "未知命令: $1"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 执行主函数
main "$@"
