#!/bin/bash
# 脚本解释器：指定使用 /bin/bash 执行此脚本

set -e
# 错误退出：脚本中任何命令执行失败（返回非零退出码）时立即终止脚本


# ============================================
# 颜色定义（用于终端输出着色，提高可读性）
# ============================================
RED='\033[0;31m'      # 红色：用于错误信息
GREEN='\033[0;32m'    # 绿色：用于成功信息
YELLOW='\033[1;33m'   # 黄色：用于警告/提示信息
NC='\033[0m'          # No Color：恢复默认颜色


# ============================================
# 参数检查：确保用户提供了正确数量的参数
# ============================================
if [ $# -ne 1 ]; then
    # 如果参数个数不等于1，打印用法说明
    echo "用法: $0 [amd|arm]"
    echo "  amd : 使用 amd64 架构 (适用于 x86_64 宿主机)"
    echo "  arm : 使用 arm64 架构 (适用于 aarch64 宿主机)"
    exit 1  # 以错误码1退出脚本
fi


# ============================================
# 架构参数处理：根据用户输入选择对应的配置
# ============================================
ARCH="$1"              # 将第一个命令行参数赋值给变量ARCH
if [ "$ARCH" = "amd" ]; then
    # AMD64架构配置
    BASE_IMAGE_TAR="ubuntu-base-18.04.5-base-amd64.tar.gz"   # Ubuntu基础镜像文件名
    DOCKER_TAG="ubuntu:bionic-amd64"                         # 导入后的Docker标签
    BUILD_IMAGE="tspi-builder:amd64"                         # 编译镜像名称
elif [ "$ARCH" = "arm" ]; then
    # ARM64架构配置
    BASE_IMAGE_TAR="ubuntu-base-18.04.5-base-arm64.tar.gz"   # Ubuntu基础镜像文件名
    DOCKER_TAG="ubuntu:bionic-arm64"                         # 导入后的Docker标签
    BUILD_IMAGE="tspi-builder:arm64"                         # 编译镜像名称
else
    # 参数错误处理
    echo -e "${RED}错误：参数必须是 amd 或 arm${NC}"
    exit 1  # 以错误码1退出脚本
fi


# ============================================
# 打印当前配置信息（带颜色）
# ============================================
echo -e "${GREEN}=== 架构: $ARCH ==="
echo "基础镜像文件: $BASE_IMAGE_TAR"
echo "Docker 标签: $DOCKER_TAG"
echo -e "编译镜像: $BUILD_IMAGE${NC}"

# ============================================
# 1. 安装 Docker（如果未安装）
# ============================================
if ! command -v docker &> /dev/null; then
    # 如果docker命令不存在，则进行安装
    
    echo -e "${YELLOW}>>> 安装 Docker...${NC}"
    
    # 添加阿里云Docker仓库的GPG密钥
    curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg \
        | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # 添加阿里云Docker仓库到源列表
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
        https://mirrors.aliyun.com/docker-ce/linux/ubuntu $(lsb_release -cs) stable" \
        | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # 更新软件源并安装Docker引擎
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io
    
    # 将当前用户加入docker组（无需sudo即可执行docker命令）
    sudo usermod -aG docker $USER
    
    # 提示用户重新登录使权限生效
    echo -e "${YELLOW}>>> Docker 安装完成，请重新登录后再次运行此脚本${NC}"
    exit 0  # 退出脚本，等待用户重新登录
else
    # Docker已安装，跳过安装步骤
    echo -e "${GREEN}>>> Docker 已安装${NC}"
fi


# ============================================
# 2. 检查 docker 组权限
# ============================================
if ! groups $USER | grep -q docker; then
    # 如果当前用户不在docker组中
    echo -e "${YELLOW}>>> 用户不在 docker 组，正在添加...${NC}"
    sudo usermod -aG docker $USER  # 添加用户到docker组
    echo -e "${YELLOW}>>> 请重新登录后再次运行此脚本${NC}"
    exit 0  # 退出脚本，等待用户重新登录
fi

