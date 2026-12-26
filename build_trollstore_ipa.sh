#!/usr/bin/env bash
# 在 macOS 上编译 TrollStore 可安装的 IPA（无需 Apple 开发者账号）
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then
    brew install xcodegen
  else
    echo "ERROR: 需要 xcodegen（brew install xcodegen）" >&2
    exit 1
  fi
fi

xcodegen generate
xcodebuild -project TrollStream.xcodeproj -scheme TrollStream \
  -configuration Release -sdk iphoneos \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build

rm -rf Payload
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/TrollStream.app Payload/

# TrollStore 假签（无需证书）；没有 ldid 时用 ad-hoc 签名兜底
if command -v ldid >/dev/null 2>&1; then
  ldid -S Payload/TrollStream.app/TrollStream
else
  codesign -f -s - Payload/TrollStream.app
fi

rm -f JianghuStream.ipa
zip -qry JianghuStream.ipa Payload
echo "IPA_READY=$(pwd)/JianghuStream.ipa"
