#!/bin/sh
# Run by Xcode before signing Runner. Use Xcode's actual architecture list.
set -eu
export PATH="/opt/homebrew/bin:/usr/local/bin:/Applications/CMake.app/Contents/bin:$PATH"
if ! command -v cmake >/dev/null 2>&1; then
  echo "error: Install CMake 3.18 or newer to build zerotier-core." >&2
  exit 1
fi
archs=$(printf '%s' "$ARCHS" | tr ' ' ';')
build="$TARGET_TEMP_DIR/zt-core-$(printf '%s' "$ARCHS" | tr ' ' '-')"
dest="$TARGET_BUILD_DIR/$EXECUTABLE_FOLDER_PATH"
case "$CONFIGURATION" in
  Debug) mode=Debug ;;
  *) mode=Release ;;
esac
cmake -S "$PROJECT_DIR/../native/zerotier_core" -B "$build" -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE="$mode" -DCMAKE_OSX_SYSROOT="$SDKROOT" \
  -DCMAKE_OSX_DEPLOYMENT_TARGET="$MACOSX_DEPLOYMENT_TARGET" \
  -DCMAKE_OSX_ARCHITECTURES="$archs"
cmake --build "$build" --target zerotier-core --parallel 4
mkdir -p "$dest"
identity="${EXPANDED_CODE_SIGN_IDENTITY:--}"
/usr/bin/install -m 755 "$build/zerotier-core" "$dest/zerotier-core"
/usr/bin/codesign --force --options runtime --sign "$identity" "$dest/zerotier-core"

# Bind the daemon to the exact signed client slices, including local ad-hoc builds.
requirement=""
flags=""
for arch in $ARCHS; do
  flags="$flags -arch $arch"
  hash=$(/usr/bin/codesign -d --arch "$arch" -vvv "$dest/zerotier-core" 2>&1 | sed -n 's/^CDHash=//p')
  test -n "$hash" || exit 1
  requirement="${requirement:+$requirement or }cdhash H\\\"$hash\\\""
done
printf '#define CLIENT_REQUIREMENT "%s"\n' "$requirement" > "$build/client_requirement.h"
src="$PROJECT_DIR/Daemon"
xcrun clang++ -std=c++17 -fblocks -O2 $flags -isysroot "$SDKROOT" \
  -mmacosx-version-min=13.0 -I"$build" -I"$PROJECT_DIR/../native/zerotier_core/src" \
  "$src/tunnel.cpp" "$src/resolver.mm" -framework Foundation -framework SystemConfiguration -o "$build/zt-tunnel-v2"
/usr/bin/install -m 755 "$build/zt-tunnel-v2" "$dest/zt-tunnel-v2"
/usr/bin/codesign --force --options runtime --sign "$identity" "$dest/zt-tunnel-v2"
plists="$TARGET_BUILD_DIR/$CONTENTS_FOLDER_PATH/Library/LaunchDaemons"
mkdir -p "$plists"
/usr/bin/install -m 644 "$src/com.zerotier.one.zerotierOneFlutter.tunnel.plist" "$plists/"
/usr/bin/install -m 644 "$src/com.zerotier.one.zerotierOneFlutter.tunnel.v2.plist" "$plists/"
