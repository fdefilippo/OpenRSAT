#!/bin/bash
# Prepare the Windows folder and the portable .zip. The installer is made from
# the same folder by OpenRSAT.iss.
set -euo pipefail
. "$(dirname "$0")/env.sh"
cd "$ROOT"

name=$APP-$VERSION-windows-x64
folder=$DIST/$name
mkdir -p "$folder/locale"
cp bin/win64/OpenRSAT.exe "$folder/$APP.exe"
cp LICENSE "$folder/LICENSE.txt"
for po in languages/OpenRSAT.*.po; do
  cp "$po" "$folder/locale/$APP.${po#languages/OpenRSAT.}"
done
(cd "$DIST" && python3 -m zipfile -c "$name.zip" "$name")
