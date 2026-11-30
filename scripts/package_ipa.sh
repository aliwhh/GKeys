#!/usr/bin/env bash
set -euo pipefail

ARCHIVE_PATH="${1:-build/GKeys.xcarchive}"
OUTPUT_IPA="${2:-build/GKeys.ipa}"

APP_PATH="${ARCHIVE_PATH}/Products/Applications/GKeys.app"
APPEX_PATH="${APP_PATH}/PlugIns/GKeysKeyboard.appex"
HOST_PLIST="${APP_PATH}/Info.plist"
EXT_PLIST="${APPEX_PATH}/Info.plist"

if [ ! -d "$APP_PATH" ]; then
  echo "ERROR: Host app missing at $APP_PATH" >&2
  exit 1
fi

if [ ! -d "$APPEX_PATH" ]; then
  echo "ERROR: Keyboard extension missing at $APPEX_PATH" >&2
  exit 1
fi

echo "==> Linting Info.plist files..."
plutil -lint "$HOST_PLIST"
plutil -lint "$EXT_PLIST"

HOST_BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$HOST_PLIST")
EXT_BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$EXT_PLIST")
HOST_SHORT_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$HOST_PLIST")
EXT_SHORT_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$EXT_PLIST")
HOST_BUILD_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$HOST_PLIST")
EXT_BUILD_VER=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$EXT_PLIST")
EXT_POINT=$(/usr/libexec/PlistBuddy -c "Print :NSExtension:NSExtensionPointIdentifier" "$EXT_PLIST")
OPEN_ACCESS=$(/usr/libexec/PlistBuddy -c "Print :NSExtension:NSExtensionAttributes:RequestsOpenAccess" "$EXT_PLIST")

echo "Host Bundle ID:      $HOST_BUNDLE_ID"
echo "Extension Bundle ID: $EXT_BUNDLE_ID"
echo "Host Version:        $HOST_SHORT_VER ($HOST_BUILD_VER)"
echo "Extension Version:   $EXT_SHORT_VER ($EXT_BUILD_VER)"
echo "Extension Point:     $EXT_POINT"
echo "RequestsOpenAccess:  $OPEN_ACCESS"

case "$EXT_BUNDLE_ID" in
  "${HOST_BUNDLE_ID}."*)
    ;;
  *)
    echo "ERROR: Extension bundle ID ($EXT_BUNDLE_ID) must be prefixed by host bundle ID ($HOST_BUNDLE_ID)." >&2
    exit 1
    ;;
esac

if [ "$HOST_SHORT_VER" != "$EXT_SHORT_VER" ] || [ "$HOST_BUILD_VER" != "$EXT_BUILD_VER" ]; then
  echo "ERROR: Host and extension versions do not match." >&2
  exit 1
fi

if [ "$EXT_POINT" != "com.apple.keyboard-service" ]; then
  echo "ERROR: Unexpected NSExtensionPointIdentifier: $EXT_POINT" >&2
  exit 1
fi

if [ "$OPEN_ACCESS" != "true" ]; then
  echo "ERROR: RequestsOpenAccess must be true, got: $OPEN_ACCESS" >&2
  exit 1
fi

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$WORK_DIR/Payload"
ditto "$APP_PATH" "$WORK_DIR/Payload/GKeys.app"

mkdir -p "$(dirname "$OUTPUT_IPA")"
ABS_OUTPUT_DIR="$(cd "$(dirname "$OUTPUT_IPA")" && pwd)"
ABS_OUTPUT_IPA="${ABS_OUTPUT_DIR}/$(basename "$OUTPUT_IPA")"
rm -f "$ABS_OUTPUT_IPA"

(
  cd "$WORK_DIR"
  zip -qry "$ABS_OUTPUT_IPA" Payload
)

echo "==> Verifying IPA archive..."
unzip -tq "$ABS_OUTPUT_IPA"
unzip -l "$ABS_OUTPUT_IPA" | head -n 40
ls -lh "$ABS_OUTPUT_IPA"
echo "==> IPA verification succeeded: $ABS_OUTPUT_IPA"
