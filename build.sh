#!/usr/bin/env bash
# Builds and signs build/link-to-chrome.apk. Needs a JDK and the Android SDK.
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_HOME:?Set ANDROID_HOME to your Android SDK folder}"

latest() { ls -d "$1"/* | sort -V | tail -1; }
TOOLS=$(latest "$ANDROID_HOME/build-tools")
JAR=$(latest "$ANDROID_HOME/platforms")/android.jar
KEY=release.keystore
export KEYSTORE_PASSWORD="${KEYSTORE_PASSWORD:-android}"

rm -rf build
mkdir -p build/classes
javac --release 8 -classpath "$JAR" -d build/classes src/com/fpopic/linkfix/Forward.java
"$TOOLS/d8" --release --min-api 23 --lib "$JAR" --output build build/classes/com/fpopic/linkfix/*.class
"$TOOLS/aapt2" link --manifest AndroidManifest.xml -I "$JAR" -o build/unsigned.apk
(cd build && zip -q unsigned.apk classes.dex)
"$TOOLS/zipalign" -f 4 build/unsigned.apk build/aligned.apk

# Without the release key, sign with a throwaway key. Both are ignored by git.
if [ ! -f "$KEY" ]; then
  keytool -genkeypair -keystore "$KEY" -storepass:env KEYSTORE_PASSWORD \
    -alias linkfix -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Link to Chrome"
fi
"$TOOLS/apksigner" sign --ks "$KEY" --ks-pass env:KEYSTORE_PASSWORD --out build/link-to-chrome.apk build/aligned.apk
"$TOOLS/apksigner" verify --print-certs build/link-to-chrome.apk
echo "Built build/link-to-chrome.apk"
