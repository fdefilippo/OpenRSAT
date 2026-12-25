# Names used by every package of this unofficial build.
# They differ from the official ones, so that both can be installed together.
SUFFIX=fdefilippo
APP=OpenRSAT-$SUFFIX            # application, executable, Windows and macOS name
PKG=openrsat-$SUFFIX            # .deb and .rpm package, command and folder in /opt
HOMEPAGE=https://github.com/fdefilippo/OpenRSAT

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
DIST=$ROOT/dist

# Upstream version plus the build number: 0.4.611.12
# For a release it is the last number of the tag: v0.4.611-fdefilippo.1 -> 0.4.611.1
if [ "${GITHUB_REF_TYPE:-}" = tag ]; then BUILD_NUMBER=${GITHUB_REF_NAME##*.}; fi
BASE_VERSION=$(sed -n "s/.*VERSION = '\([0-9]*\.[0-9]*\.[0-9]*\).*/\1/p" "$ROOT/sources/version.inc")
BUILD_NUMBER=${BUILD_NUMBER:-0}
VERSION=$BASE_VERSION.$BUILD_NUMBER

LAZARUS_TAG=lazarus_4_0
FPC_SOURCE_URL=https://downloads.freepascal.org/fpc/dist/3.2.2/source/fpc-3.2.2.source.tar.gz
FPC_SOURCE_SHA256=d542e349de246843d4f164829953d1f5b864126c5b62fd17c9b45b33e23d2f44
FPC_MACOS_URL=https://downloads.sourceforge.net/project/freepascal/Mac%20OS%20X/3.2.4/fpc-3.2.4.intelarm64-macosx.dmg
FPC_MACOS_SHA256=e71fa1d8cd9894299793dac0e15510ae000441501930b57458fdbddb5ff86e05
OPENSSL_URL=https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz
OPENSSL_SHA256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
MORMOT_STATIC_URL=https://github.com/synopse/mORMot2/releases/download/2.4-stable/mormot2static.tgz
MORMOT_STATIC_SHA256=ae2d8da212c5b4f2778370de7aee965f7fd82eef911da27eeb797d6db06db449

# fetch URL SHA256 FILE
fetch() {
  curl -fsSL --retry 5 --retry-all-errors -o "$3" "$1"
  if command -v sha256sum >/dev/null; then echo "$2  $3" | sha256sum -c -
  else echo "$2  $3" | shasum -a 256 -c -; fi
}
