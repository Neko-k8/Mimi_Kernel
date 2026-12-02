#!/bin/bash

echo
echo "--- Setting up Clang-Primary Toolchain ---"

TOOLCHAIN_DIR="/run/media/shiroyura/Shiroyura/Kernel_Buld/toolchain"
CLANG_ROOT="$TOOLCHAIN_DIR/neutron-clang-06092026"
GCC_ROOT="$TOOLCHAIN_DIR/aarch64--glibc--stable-2026.08-1"

export CLANG_PATH="$CLANG_ROOT/bin"
export PATH="$CLANG_PATH:${PATH}"
export ARCH=arm64
export SUBARCH=arm64
export CLANG_TRIPLE=aarch64-linux-gnu-

MAKE_FLAGS=(
    LLVM=1 
    LLVM_IAS=1 
    O=out
    ARCH=$ARCH
    CC=clang
    HOSTCC=clang
    HOSTCXX=clang++
    CROSS_COMPILE=aarch64-linux-gnu-
    CROSS_COMPILE_ARM32=arm-linux-gnueabi-
    KCFLAGS="-w -Wno-error=return-mismatch"
    HOSTCFLAGS=-DOPENSSL_ENGINE_STUBS
)

export PATH="$CLANG_PATH:$GCC_ROOT/bin:${PATH}"

echo "Clang version:"
$CLANG_PATH/clang --version

echo
echo "--- Set DEFCONFIG (NX669J) ---"
mkdir -p out

make "${MAKE_FLAGS[@]}" NX669J_defconfig

echo
echo "--- Build The Good Stuff ---"

make "${MAKE_FLAGS[@]}" -j$(nproc)

gzip -1 -n -k -f out/arch/arm64/boot/Image

