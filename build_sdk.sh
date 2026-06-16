#!/bin/bash
cd "$(dirname "$0")"

echo "=== 开始编译泰山派 Linux SDK ==="
echo "当前目录: $(pwd)"

sudo docker run -it --rm \
  -v "$(pwd)":/home/lckfb \
  --user root \
  --memory=12g \
  --cpus=6 \
  lckfb_linux_sdk:local \
  /bin/bash -c "cd /home/lckfb && ./install_deps.sh && su - lckfb -c 'cd /home/lckfb && ./build.sh all'"

echo "=== 编译完成，固件位于 rockdev/update.img ==="
