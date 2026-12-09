#!/usr/bin/env bash
# One-time: creates the Play upload key on THIS Mac and writes keystore.properties.
# Both files are gitignored. Back up upload-key.jks and the password offline (password manager + a copy off this machine).
# Losing it is recoverable (Google can reset an upload key) but slow; leaking it lets someone push updates as you.
set -euo pipefail
cd "$(dirname "$0")"

[ -f upload-key.jks ] && { echo "upload-key.jks already exists. Refusing to overwrite."; exit 1; }

if ! /usr/libexec/java_home -v 17+ >/dev/null 2>&1; then
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
  brew install --cask temurin@17
fi
export JAVA_HOME="$(/usr/libexec/java_home -v 17+)"

read -r -s -p "Choose a keystore password (min 6 chars): " PW; echo
read -r -s -p "Repeat it: " PW2; echo
[ "$PW" = "$PW2" ] || { echo "Passwords differ."; exit 1; }

"$JAVA_HOME/bin/keytool" -genkeypair -v \
  -keystore upload-key.jks -storetype PKCS12 \
  -alias upload -keyalg RSA -keysize 4096 -validity 10000 \
  -storepass "$PW" -keypass "$PW" \
  -dname "CN=Hue and Logic Creative Labs LLC, O=Hue and Logic Creative Labs LLC, L=Copperas Cove, ST=TX, C=US"

umask 077
cat > keystore.properties <<EOF
storeFile=upload-key.jks
storePassword=$PW
keyAlias=upload
keyPassword=$PW
EOF
chmod 600 upload-key.jks keystore.properties

echo
echo "Created upload-key.jks and keystore.properties (both gitignored, mode 600)."
echo "Upload certificate SHA-256 (record this):"
"$JAVA_HOME/bin/keytool" -list -v -keystore upload-key.jks -storepass "$PW" | grep "SHA256:"
echo
echo "Now back up upload-key.jks and the password, then run ./build-play-bundle.sh"
