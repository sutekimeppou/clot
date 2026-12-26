#!/bin/sh
# Builds dist/Clot.app and restarts clot if it's running.
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"

# A self-signed certificate, made once and kept in its own keychain. macOS ties the Accessibility
# permission to it, so the permission survives rebuilds.
keys="${XDG_DATA_HOME:-$HOME/.local/share}/clot/signing"
keychain="$keys/clot.keychain-db"
if [ ! -f "$keys/ready" ]; then
  rm -rf "$keys"
  mkdir -p "$keys"
  chmod 700 "$keys"
  (
    umask 077
    /usr/bin/openssl rand -hex 24 > "$keys/password"
    pass=$(cat "$keys/password")
    cat > "$keys/cert.conf" <<'CONF'
[req]
distinguished_name = name
x509_extensions = ext
prompt = no
[name]
CN = Clot local signing
[ext]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CONF
    /usr/bin/openssl req -x509 -newkey rsa:2048 -nodes -days 7300 -config "$keys/cert.conf" \
      -keyout "$keys/key.pem" -out "$keys/cert.pem" 2>/dev/null
    /usr/bin/openssl pkcs12 -export -inkey "$keys/key.pem" -in "$keys/cert.pem" \
      -out "$keys/cert.p12" -passout "file:$keys/password"
    security create-keychain -p "$pass" "$keychain"
    security set-keychain-settings "$keychain"
    security import "$keys/cert.p12" -k "$keychain" -P "$pass" -T /usr/bin/codesign >/dev/null
    security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$pass" "$keychain" >/dev/null
    rm "$keys/key.pem" "$keys/cert.p12" "$keys/cert.conf"
  )
  touch "$keys/ready"
fi
security unlock-keychain -p "$(cat "$keys/password")" "$keychain"
identity=$(/usr/bin/openssl x509 -in "$keys/cert.pem" -noout -fingerprint -sha1 | sed 's/.*=//; s/://g')

requirement() { codesign -d -r- "$1" 2>/dev/null | sed -n 's/^.*designated => //p'; }

app=dist/Clot.app
bin="$app/Contents/MacOS/clot"
before=$(requirement "$app" || true)
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build -o dist/clot.new
mv -f dist/clot.new "$bin"
cp packaging/Info.plist "$app/Contents/Info.plist"
cp packaging/Clot.icns "$app/Contents/Resources/"
codesign --force --sign "$identity" --keychain "$keychain" "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"

# With a new certificate the old permission can't match, though its switch would still look on.
if [ "$(requirement "$app")" != "$before" ]; then
  tccutil reset Accessibility local.clot
  echo "Turn Clot on in System Settings > Privacy & Security > Device Control and Data Access."
fi

if launchctl print "gui/$(id -u)/local.clot" >/dev/null 2>&1; then "$bin" start; fi
