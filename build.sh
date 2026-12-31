#!/usr/bin/env bash
# Builds and signs build/link-to-chrome.apk. Needs a JDK and the Android SDK.
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK folder}"

latest() { ls -d "$1"/* | sort -V | tail -1; }
TOOLS=$(latest "$ANDROID_HOME/build-tools")
JAR=$(latest "$ANDROID_HOME/platforms")/android.jar
KEY=release.keystore

rm -rf build
mkdir -p build/classes
javac --release 8 -classpath "$JAR" -d build/classes src/app/linkfix/Forward.java
"$TOOLS/d8" --release --min-api 23 --lib "$JAR" --output build build/classes/app/linkfix/*.class
"$TOOLS/aapt2" link --manifest AndroidManifest.xml -I "$JAR" -o build/unsigned.apk
(cd build && zip -q unsigned.apk classes.dex)
"$TOOLS/zipalign" -f 4 build/unsigned.apk build/aligned.apk

# Local signing key, created once and ignored by git. Keep it to be able to update the app.
if [ ! -f "$KEY" ]; then
  keytool -genkeypair -keystore "$KEY" -storepass android -keypass android \
    -alias linkfix -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Link to Chrome"
fi
"$TOOLS/apksigner" sign --ks "$KEY" --ks-pass pass:android --out build/link-to-chrome.apk build/aligned.apk
"$TOOLS/apksigner" verify build/link-to-chrome.apk
echo "Built build/link-to-chrome.apk"
