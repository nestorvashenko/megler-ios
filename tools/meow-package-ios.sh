#!/bin/bash
# Package the ARMv7 objects planned and cached by meow into the Cydia .deb.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TC="${MEOW_TC:-${MEOW_TOOLS:-$HOME/.local/share/meow/tools}/theos/toolchain/linux/iphone/bin}"
SDK="${MEOW_TOOLS:-$HOME/.local/share/meow/tools}/theos/sdks"
OBJ="$ROOT/build/obj"
STAGE="$ROOT/build/meow/ios/package-root"
APP="$STAGE/Applications/Megler.app"
OUT="$ROOT/packages/Megler_iOS.deb"

rm -rf "$STAGE"
mkdir -p "$APP/selftest/runtime" "$STAGE/DEBIAN"

# The old iOS malloc must be loaded before UIKit; keep it as a separate dylib.
"$TC/clang" -target armv7-apple-ios6.0 -isysroot "$SDK/iPhoneOS6.1.sdk" -mthumb -march=armv7-a -mfloat-abi=softfp -mfpu=neon \
  -O2 -g -DMG_MALLOC_LIBRARY=1 -dynamiclib -Wl,-dead_strip \
  -install_name /Applications/Megler.app/libmgmalloc.dylib \
  -o "$APP/libmgmalloc.dylib" "$ROOT/core/src/host/darwin/mg_darwin_malloc.c"
"$TC/ldid" -S "$APP/libmgmalloc.dylib"

mapfile -t OBJS < <(find "$OBJ/armv7-core/ios-core" "$OBJ/armv7/ios-sys" "$OBJ/armv7/ios-shell" "$OBJ/armv7/ios-asm" -type f -name '*.o' | sort)
test "${#OBJS[@]}" -gt 100
"$TC/clang" -target armv7-apple-ios6.0 -isysroot "$SDK/iPhoneOS6.1.sdk" -mthumb -march=armv7-a -mfloat-abi=softfp -mfpu=neon \
  -Wl,-dead_strip -o "$APP/Megler" "$APP/libmgmalloc.dylib" "${OBJS[@]}" \
  -framework UIKit -framework Foundation -framework QuartzCore -framework CoreGraphics -framework OpenGLES \
  -framework AudioToolbox -framework AVFoundation -framework CoreText -framework ImageIO -framework MobileCoreServices \
  -framework CoreLocation -framework MediaPlayer -framework CoreMedia -framework CoreVideo -framework CoreMotion \
  -Wl,-U,'_OBJC_CLASS_$_NSObject' -Wl,-U,'_OBJC_METACLASS_$_NSObject'
python3 "$ROOT/tools/ios-check-imports.py" "$APP/Megler" "$TC/nm"
"$TC/ldid" -S"$ROOT/tools/ios.entitlements" "$APP/Megler"

"$TC/clang" -target armv7-apple-ios6.0 -isysroot "$SDK/iPhoneOS6.1.sdk" -mthumb -march=armv7-a -mfloat-abi=softfp -mfpu=neon \
  -O1 -Wall -o "$APP/megler-helper" "$ROOT/app/ios-helper/megler-helper.c"
"$TC/ldid" -S "$APP/megler-helper"

BUILD="$(($(cat "$ROOT/app/ios/build-number.txt" 2>/dev/null || echo 0) + 1))"
sed -e "s/@BUILD@/$BUILD/" -e 's/@VERSION@/0.1.0.0/' "$ROOT/app/ios/Info.plist" > "$APP/Info.plist"
sed -i 's|^</dict>|\t<key>MeglerDevBuild</key>\n\t<true/>\n</dict>|' "$APP/Info.plist"
mkdir -p "$APP/strings"
cp "$ROOT"/app/shared/strings/*.json "$APP/strings/"
cp "$ROOT"/app/ios/strings/*.json "$APP/strings/"
python3 "$ROOT/tools/ios-make-icons.py" "$APP"
cp "$ROOT"/build/guest/armeabi-v7a/*.so "$APP/selftest/" 2>/dev/null || true
cp "$ROOT"/build/guest/armeabi-v7a/runtime/*.so "$APP/selftest/runtime/" 2>/dev/null || true
cp "$ROOT"/build/guest/armeabi-v7a/native-test.apk "$APP/selftest/" 2>/dev/null || true
if [ -f "$ROOT/build/guest/demo/megler-demo.apk" ]; then cp "$ROOT/build/guest/demo/megler-demo.apk" "$APP/"; fi

sed -e "s/@BUILD@/$BUILD/" -e 's/@VERSION@/0.1.0.0/' "$ROOT/app/ios/control" > "$STAGE/DEBIAN/control"
cp "$ROOT/app/ios/postinst" "$STAGE/DEBIAN/postinst"
cp "$ROOT/app/ios/prerm" "$STAGE/DEBIAN/prerm"
chmod 755 "$STAGE/DEBIAN/postinst" "$STAGE/DEBIAN/prerm" "$APP/Megler"
chmod 4755 "$APP/megler-helper"
find "$STAGE" -type d -exec chmod 755 {} +
mkdir -p "$(dirname "$OUT")"
dpkg-deb -Zgzip --root-owner-group -b "$STAGE" "$OUT" >/dev/null
echo "$BUILD" > "$ROOT/app/ios/build-number.txt"
echo "built $OUT ($(du -h "$OUT" | cut -f1))"
