#!/bin/bash
# Create the .deb and .rpm packages: package-linux.sh linux-x64|linux-arm64
set -euo pipefail
. "$(dirname "$0")/env.sh"
mode=$1
cd "$ROOT"

case $mode in
  linux-x64) deb_arch=amd64 rpm_arch=x86_64 ;;
  linux-arm64) deb_arch=arm64 rpm_arch=aarch64 ;;
  *) echo "Unknown mode: $mode"; exit 1 ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
stage=$work/stage
app_dir=$stage/opt/$PKG
mkdir -p "$DIST"
summary="Active Directory administration tool (unofficial build)"

install -Dm755 "bin/$mode/OpenRSAT" "$app_dir/$APP"
install -Dm644 assets/icons/OpenRSAT_512.png "$app_dir/$PKG.png"
for po in languages/OpenRSAT.*.po; do
  lang=${po#languages/OpenRSAT.}
  install -Dm644 "$po" "$app_dir/languages/$APP.$lang"
done
install -Dm644 LICENSE "$stage/usr/share/doc/$PKG/copyright"
mkdir -p "$stage/usr/bin" "$stage/usr/share/applications"
ln -s "/opt/$PKG/$APP" "$stage/usr/bin/$PKG"
cat > "$stage/usr/share/applications/$PKG.desktop" <<D
[Desktop Entry]
Name=$APP
Comment=$summary
Exec=/opt/$PKG/$APP
Terminal=false
Type=Application
Icon=/opt/$PKG/$PKG.png
Categories=Utility;
D

# rpm
cat > "$work/$PKG.spec" <<S
%global debug_package %{nil}
%global __os_install_post %{nil}
%global _build_id_links none
Name: $PKG
Version: $VERSION
Release: 1
Summary: $summary
License: GPL-3.0-only
URL: $HOMEPAGE
AutoReqProv: no
Requires: gtk2
Recommends: samba-client krb5-libs openssl-libs

%description
Unofficial build of OpenRSAT by Tranquil IT, from $HOMEPAGE.
It can be installed together with the official package.

%install
cp -a $stage/. %{buildroot}/

%files
/opt/$PKG
/usr/bin/$PKG
/usr/share/applications/$PKG.desktop
%doc /usr/share/doc/$PKG
S
rpmbuild -bb --quiet --target $rpm_arch --define "_topdir $work/rpm" "$work/$PKG.spec"
cp "$work"/rpm/RPMS/$rpm_arch/*.rpm "$DIST/"

# deb
mkdir -p "$stage/DEBIAN"
cat > "$stage/DEBIAN/control" <<C
Package: $PKG
Version: $VERSION
Section: admin
Priority: optional
Architecture: $deb_arch
Installed-Size: $(du -sk "$stage" | cut -f1)
Depends: libc6, libgtk2.0-0 | libgtk2.0-0t64
Recommends: smbclient, libgssapi-krb5-2, libssl3 | libssl3t64
Maintainer: fdefilippo <16714986+fdefilippo@users.noreply.github.com>
Homepage: $HOMEPAGE
Description: $summary
 Unofficial build of OpenRSAT by Tranquil IT.
 It can be installed together with the official package.
C
dpkg-deb --root-owner-group --build "$stage" "$DIST/${PKG}_${VERSION}_$deb_arch.deb"
