#!/usr/bin/env bash
# references:
#   - `apt source smartmontools; vim smartmontools*/debian/rules` for configure flags
#   - `./autogen.sh && ./configure --help`
#   - `${src_dir}/smartmontools/smartmontools/INSTALL`
set -ex

if [[ -z $1 ]]; then
    echo "args: <src-dir>"
    exit 1
fi
src_dir="$1"

cd "${src_dir}/smartmontools"

# supress `detected dubious ownership` warning
git -c safe.directory='*' clean -dfx

# for reproducible build:
export SOURCE_DATE_EPOCH=1753488000
./autogen.sh

# note: systemd support only seems to apply to `smartd` binary
./configure \
    --without-libsystemd \
    --with-selinux
make
strip smartctl
