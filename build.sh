#!/bin/bash
# Build SpofiPadSpoof (fat armv7+arm64, iOS 7.0 deployment) on Linux.
# Fat is required: Spotify 1.8.1 is armv7-only, so it runs as a 32-bit
# process even on the 64-bit iPhone 5s.
# Toolchain: L1ghtmann iOS toolchain (clang 11 + Apple ld64) under theos/toolchain,
# iPhoneOS9.3.sdk from theos/sdks (symlinked into theos/sdks),
# Procursus ldid for ad-hoc signing.
# Note: ldid in-place signing fails on this workspace filesystem
# ("Operation not permitted"), so we sign a copy in /tmp and copy it back.
set -euo pipefail
cd "$(dirname "$0")"

export THEOS="$PWD/theos"

make clean all FINALPACKAGE=1 TARGET_CODESIGN=/bin/true

DYLIB=".theos/obj/SpofiPadSpoof.dylib"
cp "$DYLIB" /tmp/SpofiPadSpoof.dylib
./tools/ldid -S /tmp/SpofiPadSpoof.dylib

DEST="layout/Library/MobileSubstrate/DynamicLibraries"
mkdir -p "$DEST" layout/DEBIAN
cp /tmp/SpofiPadSpoof.dylib "$DEST/SpofiPadSpoof.dylib"
cp SpofiPadSpoof.plist "$DEST/SpofiPadSpoof.plist"
cp control layout/DEBIAN/control
chmod 755 "$DEST/SpofiPadSpoof.dylib"
chmod 644 "$DEST/SpofiPadSpoof.plist" layout/DEBIAN/control

find layout -type d -exec chmod 755 {} +

DEB="1.0.4_com.muse.spofipadspoof_iphoneos-arm.deb"
dpkg-deb -Zgzip --root-owner-group --build layout "$DEB"

echo "Built: $DEB"
ls -l "$DEB" "$DEST/SpofiPadSpoof.dylib"
