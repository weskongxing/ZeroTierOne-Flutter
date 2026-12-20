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
/usr/bin/install -m 755 "$build/zerotier-core" "$dest/zerotier-core"
if [ "${CODE_SIGNING_ALLOWED:-YES}" != NO ]; then
  /usr/bin/codesign --force --options runtime --sign "${EXPANDED_CODE_SIGN_IDENTITY:--}" "$dest/zerotier-core"
fi
