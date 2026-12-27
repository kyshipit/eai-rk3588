# 通用 aarch64 交叉编译工具链文件（用于 host 上交叉编译 RK3588 Linux 程序）
#
# 用法（在 build 目录）:
#   cmake ../.. \
#       -DCMAKE_TOOLCHAIN_FILE=../../toolchain-aarch64.cmake \
#       -DTOOLCHAIN_PREFIX=/opt/xxx/bin/aarch64-linux-gnu- \
#       -DTOOLCHAIN_SYSROOT=/opt/xxx/aarch64-linux-gnu/sysroot
#
# - 不传 TOOLCHAIN_PREFIX 时使用系统 PATH 里的 aarch64-linux-gnu-gcc/g++，
#   例如 Debian/Ubuntu 安装 gcc-aarch64-linux-gnu 后的前缀。
# - 不传 TOOLCHAIN_SYSROOT 时不设置 CMAKE_SYSROOT（使用编译器自带默认值）。
# - CMAKE_TOOLCHAIN_FILE 必须通过命令行传入，且早于 project() 生效。

set(TOOLCHAIN_PREFIX "" CACHE STRING "交叉编译器前缀（含路径和短横线），如 /opt/atk-dlrk3588-toolchain/bin/aarch64-buildroot-linux-gnu-")
set(TOOLCHAIN_SYSROOT "" CACHE PATH "交叉 sysroot 目录（可选）")

if(TOOLCHAIN_PREFIX STREQUAL "")
    set(TOOLCHAIN_PREFIX "aarch64-linux-gnu-")
endif()

set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

set(CMAKE_C_COMPILER   "${TOOLCHAIN_PREFIX}gcc")
set(CMAKE_CXX_COMPILER "${TOOLCHAIN_PREFIX}g++")

if(NOT TOOLCHAIN_SYSROOT STREQUAL "")
    set(CMAKE_SYSROOT "${TOOLCHAIN_SYSROOT}")
    # 让 find_* 只在 sysroot 内搜索，避免误链 host 的库
    set(CMAKE_FIND_ROOT_PATH "${TOOLCHAIN_SYSROOT}")
    set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
    set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
    set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
    set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
endif()

