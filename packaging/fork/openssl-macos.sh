#!/bin/bash
# Build the OpenSSL libraries for macOS, Intel and Apple Silicon, in bin/openssl-macos.
# On macOS OpenRSAT loads them from its own folder and does not start without them.
set -euo pipefail
. "$(dirname "$0")/env.sh"

work=${RUNNER_TEMP:-/tmp}/openssl
out=$ROOT/bin/openssl-macos
mkdir -p "$work" "$out"
fetch $OPENSSL_URL $OPENSSL_SHA256 "$work/openssl.tar.gz"

build() {
  mkdir -p "$work/$1"
  tar xzf "$work/openssl.tar.gz" -C "$work/$1" --strip-components 1
  cd "$work/$1"
  # /etc/ssl contains the certificates of macOS
  ./Configure "darwin64-$1-cc" shared no-tests no-apps no-docs no-module \
    --prefix=/usr/local --openssldir=/etc/ssl -mmacosx-version-min=11.0
  make -j"$(sysctl -n hw.ncpu)" build_libs
}
pids=()
for arch in x86_64 arm64; do
  build $arch >"$work/$arch.log" 2>&1 &
  pids+=("$arch:$!")
done
for item in "${pids[@]}"; do
  wait "${item#*:}" || { tail -40 "$work/${item%%:*}.log"; exit 1; }
done

for lib in libcrypto libssl; do
  lipo -create -output "$out/$lib.dylib" "$work/x86_64/$lib.3.dylib" "$work/arm64/$lib.3.dylib"
  install_name_tool -id "@loader_path/$lib.dylib" "$out/$lib.dylib"
done
# libssl must use the libcrypto next to it
install_name_tool -change /usr/local/lib/libcrypto.3.dylib @loader_path/libcrypto.dylib "$out/libssl.dylib"
cp "$work/arm64/LICENSE.txt" "$out/OpenSSL-LICENSE.txt"
lipo -info "$out"/*.dylib
otool -L "$out/libssl.dylib"
! otool -L "$out/libssl.dylib" | grep -q /usr/local/
