#!/bin/bash
# Build the application: build.sh linux-x64|linux-arm64|win64|macosx-intel|macosx-arm64
# The result goes to bin/<mode>/.
set -euo pipefail
. "$(dirname "$0")/env.sh"
mode=$1
cd "$ROOT"

lazbuild="/opt/lazarus/lazbuild --lazarusdir=/opt/lazarus"

if [ ! -d submodules/mORMot2/static/x86_64-linux ]; then
  fetch $MORMOT_STATIC_URL $MORMOT_STATIC_SHA256 /tmp/mormot2static.tgz
  tar xzf /tmp/mormot2static.tgz -C submodules/mORMot2/static
fi

if ! grep -q -- "-$SUFFIX'" sources/version.inc; then
  python3 packaging/fork/rebrand.py "$APP" "$VERSION" "$SUFFIX"
fi

# Without these the package does not compile on macOS Intel: see drop-units.py
if [ "$mode" = macosx-intel ] && grep -q mormot.db.sql.odbc submodules/mORMot2/packages/lazarus/mormot2.lpk; then
  python3 packaging/fork/drop-units.py mormot.db.sql.odbc mormot.db.sql.oracle
fi

for package in \
  submodules/mORMot2/packages/lazarus/mormot2.lpk \
  submodules/pltis_uicomponents/pack/pltis_uicomponents.lpk \
  submodules/pltis_utils/pltis_utils.lpk \
  submodules/pltis_virtualtrees/virtualtreeview_package.lpk \
  submodules/metadarkstyle/metadarkstyle.lpk \
  submodules/metadarkstyle/metadarkstyledsgn.lpk \
  submodules/pltis_djoin/pack/pltis_djoin.lpk \
  packages/OpenRSATCore/OpenRSATCore.lpk \
  packages/OpenRSATGUI/OpenRSATGUI.lpk
do
  $lazbuild --add-package-link "$package" >/tmp/links.log || { cat /tmp/links.log; exit 1; }
done

log=/tmp/build-$mode.log
if ! $lazbuild --build-mode="$mode" sources/OpenRSAT.lpi >"$log" 2>&1; then
  grep -E '([Ee]rror|Fatal):|^Error|^ld:|Undefined' "$log" | head -40
  tail -20 "$log"
  exit 1
fi
ls -l "bin/$mode/"
