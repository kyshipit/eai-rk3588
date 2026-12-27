#!/bin/bash
# 在 RK3588 板端直接编译（不走交叉编译工具链）。
#
# 使用方式（在板子上，源码目录 runtime/ 下）:
#   chmod +x build-board.sh
#   ./build-board.sh
#
# 依赖：
#   - 板端 cmake / make / g++（gcc 支持 C++11）
#   - 系统已安装：OpenCV 4（带 OpenCVConfig.cmake）、librknnrt.so、librkllmrt.so、
#     librga.so、libturbojpeg、libsndfile、libfftw3f、libkaldi-native-fbank-core
#   - 头文件：仓库 3rdparty/ 下已带 rknn_api.h / rkllm.h / im2d.h 等；OpenCV 头文件由
#     find_package(OpenCV) 自动定位
#
# 可选环境变量：
#   BUILD_DIR      构建目录，默认 build/board_aarch64
#   INSTALL_DIR    安装目录，默认 install/rk3588_linux_aarch64/rknn_eai_rk3588
#   TARGET_SOC     SoC 类型，默认 rk3588
#   CMAKE_EXTRA    追加给 cmake 的参数，如 -DOpenCV_DIR=/usr/lib/aarch64-linux-gnu/cmake/opencv4
#   JOBS           并行编译数，默认 nproc

set -e

TARGET_SOC=${TARGET_SOC:-rk3588}
BUILD_TYPE=Release

ROOT_PWD=$( cd "$( dirname "$0" )" && pwd )
BUILD_DIR=${BUILD_DIR:-${ROOT_PWD}/build/board_aarch64}
INSTALL_DIR=${INSTALL_DIR:-${ROOT_PWD}/install/${TARGET_SOC}_linux_aarch64/rknn_eai_rk3588}
JOBS=${JOBS:-$(nproc)}

echo "==================================="
echo "BUILD_MODE=board (native on RK3588)"
echo "TARGET_SOC=${TARGET_SOC}"
echo "BUILD_DIR=${BUILD_DIR}"
echo "INSTALL_DIR=${INSTALL_DIR}"
echo "CXX=$(command -v g++ || true)"
echo "JOBS=${JOBS}"
echo "==================================="

mkdir -p "${BUILD_DIR}"
[[ -d "${INSTALL_DIR}" ]] && rm -rf "${INSTALL_DIR}"

cd "${BUILD_DIR}"

# 板端原生：显式指定系统 g++，不走 toolchain 文件
cmake "${ROOT_PWD}" \
    -DBUILD_MODE=board \
    -DTARGET_SOC=${TARGET_SOC} \
    -DCMAKE_C_COMPILER=gcc \
    -DCMAKE_CXX_COMPILER=g++ \
    -DCMAKE_BUILD_TYPE=${BUILD_TYPE} \
    -DCMAKE_INSTALL_PREFIX=${INSTALL_DIR} \
    ${CMAKE_EXTRA}

make -j"${JOBS}"
make install

echo "==================================="
echo "构建完成。启动： cd ${ROOT_PWD} && ./run.sh"
echo "==================================="

