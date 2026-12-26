#!/bin/bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

curl --fail --location --retry 3 \
    https://github.com/blinksh/vim/releases/download/v9.1.0187/runtime.zip \
    --output "$temp_dir/runtime.zip"
unzip -q "$temp_dir/runtime.zip" -d "$temp_dir"
cp -R "$temp_dir/runtime/." Resources/vim/
