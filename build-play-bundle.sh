#!/usr/bin/env bash
# Builds the Play Store bundle (ShakeLight.aab) signed with the upload key. Run ./make-upload-key.sh once first.
# Sideload APKs still come from ./build-on-mac.sh.
set -euo pipefail
cd "$(dirname "$0")"

[ -f keystore.properties ] || { echo "No keystore.properties. Run ./make-upload-key.sh first."; exit 1; }

command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
if ! /usr/libexec/java_home -v 17+ >/dev/null 2>&1; then
  brew install --cask temurin@17
fi
export JAVA_HOME="$(/usr/libexec/java_home -v 17+)"

brew list --cask android-commandlinetools >/dev/null 2>&1 || brew install --cask android-commandlinetools
export ANDROID_HOME="$(brew --prefix)/share/android-commandlinetools"
yes | sdkmanager --sdk_root="$ANDROID_HOME" --licenses >/dev/null || true
sdkmanager --sdk_root="$ANDROID_HOME" "platforms;android-36" "build-tools;36.0.0" "platform-tools"
echo "sdk.dir=$ANDROID_HOME" > local.properties

chmod +x gradlew
./gradlew --no-daemon clean bundleRelease

cp app/build/outputs/bundle/release/app-release.aab ./ShakeLight.aab

# Verify it is signed with the upload key, not the debug key.
SIGNER="$("$JAVA_HOME/bin/jarsigner" -verify -verbose -certs ShakeLight.aab | grep -m1 "Signed by" || true)"
echo "$SIGNER"
if echo "$SIGNER" | grep -qi "Android Debug"; then
  echo "ERROR: bundle is debug-signed. Play will reject it. Check keystore.properties."; exit 1
fi

shasum -a 256 ShakeLight.aab
echo
echo "Built: $(pwd)/ShakeLight.aab  -> upload this in Play Console (Testing > Internal testing > Create release)."
