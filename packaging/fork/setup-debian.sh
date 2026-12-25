#!/bin/bash
# Toolchain for Debian 12: FPC 3.2.2 and Lazarus 4.0.
# "setup-debian.sh win64" also adds the units needed to build for Windows.
set -euo pipefail
. "$(dirname "$0")/env.sh"

apt-get update -q
apt-get install -y -q --no-install-recommends \
  fpc make binutils gcc git curl ca-certificates python3 file \
  libgtk2.0-dev rpm

if [ ! -x /opt/lazarus/lazbuild ]; then
  git clone -q --depth 1 -b $LAZARUS_TAG https://gitlab.com/freepascal.org/lazarus/lazarus.git /opt/lazarus
  make -C /opt/lazarus lazbuild >/tmp/lazarus.log 2>&1 || { tail -50 /tmp/lazarus.log; exit 1; }
fi

if [ "${1:-}" = win64 ]; then
  apt-get install -y -q --no-install-recommends binutils-mingw-w64-x86-64
  fetch $FPC_SOURCE_URL $FPC_SOURCE_SHA256 /tmp/fpcsrc.tar.gz
  tar xzf /tmp/fpcsrc.tar.gz -C /opt
  export FPCDIR=/opt/fpc-3.2.2
  opts="OS_TARGET=win64 CPU_TARGET=x86_64 PP=$(readlink -f "$(command -v ppcx64)")"
  opts="$opts CROSSBINDIR=/usr/bin BINUTILSPREFIX=x86_64-w64-mingw32-"
  { make -j"$(nproc)" -C $FPCDIR/rtl $opts &&
    make -C $FPCDIR/packages $opts FPMAKEOPT="-T $(nproc)"; } >/tmp/fpc.log 2>&1 || { tail -50 /tmp/fpc.log; exit 1; }

  units=/opt/fpc-win64
  mkdir -p $units/rtl
  cp -r $FPCDIR/rtl/units/x86_64-win64/. $units/rtl/
  for dir in $FPCDIR/packages/*/units/x86_64-win64; do
    name=$(basename "$(dirname "$(dirname "$dir")")")
    mkdir -p $units/$name
    cp -r "$dir"/. $units/$name/
  done
  cat >> /etc/fpc.cfg <<CFG
#ifdef win64
-Fu$units/*
-Fu$units/rtl
#endif
CFG
fi
