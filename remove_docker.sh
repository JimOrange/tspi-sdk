#!/bin/bash
set -e

echo "=== 开始彻底删除 Docker ==="

# 1. 停止并删除所有容器（如果有）
echo ">>> 停止并删除所有容器..."
docker stop $(docker ps -aq) 2>/dev/null || true
docker rm $(docker ps -aq) 2>/dev/null || true

# 2. 卸载 Docker 引擎相关包
echo ">>> 卸载 Docker 引擎..."
sudo apt purge -y docker-ce docker-ce-cli containerd.io

# 3. 删除 Docker 数据和配置文件
echo ">>> 删除 Docker 数据和配置..."
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd

# 4. 删除 Docker 的 APT 源和 GPG 密钥
echo ">>> 删除 Docker APT 源和 GPG 密钥..."
sudo rm -f /etc/apt/sources.list.d/docker.list
sudo rm -f /usr/share/keyrings/docker-archive-keyring.gpg

# 5. 清理 APT 缓存（可选）
echo ">>> 更新 APT 缓存..."
sudo apt update

echo "=== Docker 已彻底删除！==="
echo "现在你可以运行 ./SetupAndRun.sh amd 来测试自动安装。"