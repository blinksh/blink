#!/bin/bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

curl --fail --location --retry 3 \
    https://github.com/blinksh/vim/releases/download/v9.1.0187/runtime.zip \
    --output "$temp_dir/runtime.zip"
(
    cd "$temp_dir"
    printf '%s\n' '4c7e46339e59c4cd61178f5e52b33b22b399c112ef8292dd31a8e1f7243b825d  runtime.zip' | shasum -a 256 -c
    unzip -q runtime.zip
)
cp -R "$temp_dir/runtime/." Resources/vim/
