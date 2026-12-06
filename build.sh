#!/usr/bin/env bash
# بناء APK لتطبيق Home Gym – جيم البيت
# المتطلبات: JDK 17، Android SDK (build-tools;34.0.0 و platforms;android-34)
set -e

: "${JAVA_HOME:?set JAVA_HOME to a JDK 17}"
: "${ANDROID_HOME:?set ANDROID_HOME to your Android SDK}"
BT="$ANDROID_HOME/build-tools/34.0.0"
PLAT="$ANDROID_HOME/platforms/android-34/android.jar"
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$HERE/build"

rm -rf "$WORK"; mkdir -p "$WORK/gen" "$WORK/classes" "$WORK/dex"

# 1) الموارد
"$BT/aapt2" compile --dir "$HERE/android/res" -o "$WORK/res.zip"
"$BT/aapt2" link -o "$WORK/base.apk" -I "$PLAT" \
  --manifest "$HERE/android/AndroidManifest.xml" "$WORK/res.zip" \
  --java "$WORK/gen" --min-sdk-version 23 --target-sdk-version 34 \
  --version-code 2 --version-name 1.1

# 2) جافا
javac -encoding UTF-8 --release 8 -classpath "$PLAT" -d "$WORK/classes" \
  $(find "$HERE/android/java" "$WORK/gen" -name '*.java')

# 3) dex
"$BT/d8" --lib "$PLAT" --min-api 23 --output "$WORK/dex" $(find "$WORK/classes" -name '*.class')

# 4) تجميع الـ APK
cp "$WORK/base.apk" "$WORK/app.apk"
( cd "$WORK" && zip -q -j app.apk dex/classes.dex )
rm -rf "$WORK/assets"; mkdir -p "$WORK/assets"; cp -r "$HERE/www" "$WORK/assets/www"
( cd "$WORK" && zip -qr app.apk assets )
"$BT/zipalign" -f -p 4 "$WORK/app.apk" "$WORK/app-aligned.apk"

# 5) التوقيع
"$BT/apksigner" sign --ks "$HERE/keystore/hg.keystore" \
  --ks-pass pass:HomeGym2026 --key-pass pass:HomeGym2026 \
  --out "$HERE/HomeGym-1.1.apk" "$WORK/app-aligned.apk"

"$BT/apksigner" verify "$HERE/HomeGym-1.1.apk" && echo "OK: $HERE/HomeGym-1.1.apk"
