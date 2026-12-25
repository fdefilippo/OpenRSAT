#!/bin/bash
# Toolchain for macOS: FPC 3.2.4 (Intel and Apple Silicon) and Lazarus 4.0.
set -euo pipefail
. "$(dirname "$0")/env.sh"

tmp=${RUNNER_TEMP:-/tmp}
fetch "$FPC_MACOS_URL" $FPC_MACOS_SHA256 "$tmp/fpc.dmg"
hdiutil attach -quiet -nobrowse -mountpoint "$tmp/fpc" "$tmp/fpc.dmg"
sudo installer -pkg "$(find "$tmp/fpc" -maxdepth 2 -name '*.pkg' -o -maxdepth 2 -name '*.mpkg' | head -1)" -target /
hdiutil detach -quiet "$tmp/fpc"

sudo git clone -q --depth 1 -b $LAZARUS_TAG https://gitlab.com/freepascal.org/lazarus/lazarus.git /opt/lazarus
sudo chown -R "$(id -u)" /opt/lazarus
make -C /opt/lazarus lazbuild LCL_PLATFORM=cocoa >"$tmp/lazarus.log" 2>&1 || { tail -50 "$tmp/lazarus.log"; exit 1; }
