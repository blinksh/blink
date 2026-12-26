#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

if ! command -v xcodebuild >/dev/null || ! xcrun --sdk iphoneos --show-sdk-path >/dev/null; then
  echo "Install Xcode 26 or later with the iOS SDK, or run Build Blink IPA in GitHub Actions." >&2
  exit 1
fi

git submodule update --init --recursive
./get_frameworks.sh
./get_resources.sh

if [[ ! -f developer_setup.xcconfig ]]; then
  cp template_setup.xcconfig developer_setup.xcconfig
fi

output_dir="$PWD/build/personal"
mkdir -p "$output_dir"
staging_dir="$(mktemp -d "$output_dir/staging.XXXXXX")"
trap 'rm -rf "$staging_dir"' EXIT

xcodebuild build \
  -project Blink.xcodeproj \
  -scheme Blink \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$output_dir/DerivedData" \
  "CONFIGURATION_BUILD_DIR=$staging_dir/products" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_ENTITLEMENTS= \
  DEVELOPMENT_TEAM= \
  BUNDLE_ID=local.blink.personal \
  GROUP_ID= \
  CLOUD_ID= \
  REVCAT_PUBKEY= \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS=BLINK_PUBLISHING_OPTION_DEVELOPER

app="$staging_dir/products/Blink.app"
if [[ ! -f "$app/Info.plist" || ! -x "$app/Blink" ]]; then
  echo "Xcode did not produce Blink.app for iOS." >&2
  exit 1
fi
if [[ "$(xcrun lipo -archs "$app/Blink")" != 'arm64' ]]; then
  echo "The personal IPA requires an arm64 device executable." >&2
  exit 1
fi

mkdir "$staging_dir/Payload"
mv "$app" "$staging_dir/Payload/"
# The Files provider requires a shared App Group. Personal profiles use local app storage.
rm -rf "$staging_dir/Payload/Blink.app/PlugIns"
ditto -c -k --keepParent "$staging_dir/Payload" "$staging_dir/Blink-Personal.ipa"
unzip -tq "$staging_dir/Blink-Personal.ipa"
mv -f "$staging_dir/Blink-Personal.ipa" "$output_dir/Blink-Personal.ipa"
echo "Unsigned IPA: $output_dir/Blink-Personal.ipa"
