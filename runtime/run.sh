#!/bin/bash
# runtime/ 启动入口：自动定位 install 目录里的 run.sh 并转发。
# 从任意 cwd 调用都行，例如：
#   cd runtime && ./run.sh
#   ~/work/eai-rk3588/runtime/run.sh

SELF_DIR=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
INSTALL="$SELF_DIR/install/rk3588_linux_aarch64/rknn_eai_rk3588"

if [[ ! -x "$INSTALL/run.sh" ]]; then
    echo "未找到构建产物：$INSTALL/run.sh" >&2
    echo "请先构建：cd $SELF_DIR && ./build-board.sh" >&2
    exit 1
fi

exec "$INSTALL/run.sh" "$@"