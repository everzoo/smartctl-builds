#!/usr/bin/env bash
# cross-compiles smartctl.exe for windows
set -ex

if [[ -z $1 ]]; then
    echo "args: <src-dir>"
    exit 1
fi
cd "$1/smartmontools"

# suppress `detected dubious ownership` error
git config --global --add safe.directory '*'
git clean -dfx

# for reproducible build:
SOURCE_DATE_EPOCH="$(git log -1 --format=%ct)"
export SOURCE_DATE_EPOCH
# shown in the first line of smartctl's output, tells our build apart from upstream's
build_info="(Sentinowl build with Intel RST support, $(git rev-parse --short=9 HEAD))"
./autogen.sh

./configure \
    --host=x86_64-w64-mingw32 \
    CC=x86_64-w64-mingw32-gcc-posix \
    CXX=x86_64-w64-mingw32-g++-posix \
    LDFLAGS=-static
make -j"$(nproc)" BUILD_INFO="\"${build_info}\""
x86_64-w64-mingw32-strip smartctl.exe
