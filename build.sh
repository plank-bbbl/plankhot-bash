#!/bin/bash
# PlankHot Bash build script: downloads official GNU Bash source + official
# patches, applies PlankHot branding to --version, builds one target.
set -euo pipefail
TARGET="${1:?usage: build.sh <target>}"
BASH_VER="5.3"
PATCH_MAX=20
WORK="$(pwd)/work-$TARGET"
rm -rf "$WORK"; mkdir -p "$WORK"; cd "$WORK"

curl -fsSL -O "https://ftp.gnu.org/gnu/bash/bash-${BASH_VER}.tar.gz"
tar xzf "bash-${BASH_VER}.tar.gz"
cd "bash-${BASH_VER}"
for i in $(seq -w 1 $PATCH_MAX); do
  curl -fsSL "https://ftp.gnu.org/gnu/bash/bash-${BASH_VER}-patches/bash53-0${i}" | patch -p0 -s
done
# Branding only: --version line. Upstream copyright/GPL lines untouched.
sed -i.bak 's/GNU bash, version/PlankHot Bash (based on GNU bash), version/' shell.c version.c
rm -f shell.c.bak version.c.bak

case "$TARGET" in
  linux-x86_64|linux-aarch64)
    export CC=musl-gcc CFLAGS="-Os" LDFLAGS="-static"
    ./configure --disable-nls --without-bash-malloc
    ;;
  android-arm64)
    # aarch64 musl static binary: runs in Termux and on arm64 Linux.
    if [ ! -x /tmp/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc ]; then
      curl -fsSL https://musl.cc/aarch64-linux-musl-cross.tgz | tar xz -C /tmp
    fi
    export CC=/tmp/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc
    export CFLAGS="-Os" LDFLAGS="-static"
    ./configure --host=aarch64-linux-musl --disable-nls --without-bash-malloc \
      bash_cv_getcwd_malloc=yes \
      bash_cv_job_control_missing=present \
      bash_cv_sys_named_pipes=present \
      bash_cv_ulimit_maxfds=yes \
      bash_cv_under_sys_siglist=yes \
      ac_cv_func_strcoll_works=yes \
      ac_cv_func_working_mktime=yes \
      gt_cv_int_divbyzero_sigfpe=yes
    ;;
  macos-arm64|macos-x86_64)
    export CFLAGS="-Os"
    ./configure --disable-nls --without-bash-malloc
    ;;
  ios-arm64)
    SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
    export CC="clang -arch arm64 -isysroot $SDK -miphoneos-version-min=15.0"
    export CFLAGS="-Os"
    ./configure --host=arm64-apple-darwin --disable-nls --without-bash-malloc \
      bash_cv_getcwd_malloc=yes \
      bash_cv_job_control_missing=present \
      bash_cv_sys_named_pipes=present \
      bash_cv_ulimit_maxfds=yes \
      bash_cv_under_sys_siglist=yes \
      ac_cv_func_strcoll_works=yes \
      ac_cv_func_working_mktime=yes \
      gt_cv_int_divbyzero_sigfpe=yes
    ;;
  *) echo "unknown target $TARGET"; exit 1;;
esac

make -j"$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"
file bash || true
mkdir -p "$WORK/pkg"
cp bash "$WORK/pkg/plankhot-bash"
cp COPYING "$WORK/pkg/LICENSE-GPLv3.txt"
cd "$WORK/pkg"
tar czf "$WORK/plankhot-bash-${BASH_VER}.20-${TARGET}.tar.gz" plankhot-bash LICENSE-GPLv3.txt
echo "ARTIFACT=$WORK/plankhot-bash-${BASH_VER}.20-${TARGET}.tar.gz"
