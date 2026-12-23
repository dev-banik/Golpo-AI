#!/usr/bin/env bash
# GolpoAI release builder.
#
#   tools/release.sh            # build the version currently in app/pubspec.yaml
#
# Steps: read version → refuse if releases/v<version>/ already has an APK →
# flutter test → flutter build apk --release (signed with the persistent
# keystore) → verify signature → copy APK + CHANGELOG section + BUILD_INFO.md
# into releases/v<version>/.
#
# Signing: reads key.properties from $GOLPOAI_KEY_PROPERTIES or
# ~/.golpoai-signing/key.properties (never committed).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/app"
export PATH="$HOME/development/flutter/bin:$PATH"
KEYPROPS="${GOLPOAI_KEY_PROPERTIES:-$HOME/.golpoai-signing/key.properties}"

# apksigner needs a JDK: use $JAVA_HOME, else the JDK Flutter is configured with.
if ! java -version >/dev/null 2>&1; then
  JDK_DIR="${JAVA_HOME:-$(flutter config --list 2>/dev/null | awk -F': ' '/jdk-dir/{print $2}' | tr -d '"')}"
  [ -n "$JDK_DIR" ] && [ -x "$JDK_DIR/bin/java" ] || { echo "ERROR: no JDK found (set JAVA_HOME)"; exit 1; }
  export JAVA_HOME="$JDK_DIR" PATH="$JDK_DIR/bin:$PATH"
fi

[ -f "$KEYPROPS" ] || { echo "ERROR: signing config not found at $KEYPROPS"; exit 1; }

FULL_VERSION=$(grep -E '^version:' "$APP/pubspec.yaml" | awk '{print $2}')
VERSION="${FULL_VERSION%%+*}"
CODE="${FULL_VERSION##*+}"
OUT="$ROOT/releases/v$VERSION"

if [ -f "$OUT/app-release.apk" ]; then
  echo "ERROR: $OUT/app-release.apk already exists. Bump the version in app/pubspec.yaml (never overwrite a release)."
  exit 1
fi

# versionCode must increase across releases
for info in "$ROOT"/releases/v*/BUILD_INFO.md; do
  [ -f "$info" ] || continue
  prev=$(grep -E '^- versionCode:' "$info" | awk '{print $3}')
  if [ -n "$prev" ] && [ "$CODE" -le "$prev" ]; then
    echo "ERROR: versionCode $CODE must be greater than $prev (from $info)"; exit 1
  fi
done

cd "$APP"
echo "==> flutter test"
flutter test

echo "==> flutter build apk --release ($VERSION+$CODE)"
GOLPOAI_KEY_PROPERTIES="$KEYPROPS" flutter build apk --release --target-platform android-arm,android-arm64

APK="$APP/build/app/outputs/flutter-apk/app-release.apk"
[ -f "$APK" ] || { echo "ERROR: APK not produced"; exit 1; }

BT=$(ls -d "${ANDROID_HOME:-$HOME/Library/Android/sdk}"/build-tools/* | sort -V | tail -1)
echo "==> verifying signature"
"$BT/apksigner" verify --print-certs "$APK" | tee /tmp/golpo_cert.txt | grep -E "Signer #1 certificate (DN|SHA-256)"
CERT_SHA=$(grep "Signer #1 certificate SHA-256" /tmp/golpo_cert.txt | awk -F': ' '{print $2}')
if grep -q "CN=Android Debug" /tmp/golpo_cert.txt; then echo "ERROR: APK is debug-signed"; exit 1; fi

mkdir -p "$OUT"
cp "$APK" "$OUT/app-release.apk"

# CHANGELOG section for this version
awk -v v="## [$VERSION]" 'index($0, v)==1{p=1; print; next} /^## \[/{if(p) exit} p' "$ROOT/CHANGELOG.md" > "$OUT/CHANGELOG.md"
[ -s "$OUT/CHANGELOG.md" ] || echo "## [$VERSION]" > "$OUT/CHANGELOG.md"

SHA=$(shasum -a 256 "$OUT/app-release.apk" | awk '{print $1}')
SIZE=$(du -h "$OUT/app-release.apk" | awk '{print $1}')
cat > "$OUT/BUILD_INFO.md" <<EOF
# GolpoAI v$VERSION — build info

- versionName: $VERSION
- versionCode: $CODE
- Built: $(date -u +"%Y-%m-%d %H:%M UTC")
- APK: app-release.apk ($SIZE)
- APK SHA-256: \`$SHA\`
- Signing certificate SHA-256: \`$CERT_SHA\`
- Flutter: $(flutter --version 2>/dev/null | head -1)
- Java: $(java -version 2>&1 | head -1)
- Git commit: $(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo n/a)
- Min Android: 7.0 (API 24) · ABIs: arm64-v8a, armeabi-v7a

Install: copy app-release.apk to the phone, open it, allow "Install unknown apps"
for your file manager/browser once. Updates install over the previous version
(same signing key) and keep all projects.
EOF

echo "==> Release ready: $OUT"
ls -la "$OUT"
