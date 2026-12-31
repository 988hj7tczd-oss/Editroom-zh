#!/bin/bash
# Package only a verified Chinese production app; retain corresponding FFmpeg source and licences.
set -euo pipefail
if [[ $# != 3 ]]; then
  echo "Usage: $0 BUILT_APP FFMPEG_9.1_TAR_XZ NEW_OUTPUT_DIRECTORY" >&2
  exit 2
fi
root="$(cd "$(dirname "$0")/.." && pwd)"
app="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
ffsrc="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
[[ "$(shasum -a 256 "$ffsrc" | cut -d ' ' -f 1)" == 1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433 ]] || { echo 'Unexpected FFmpeg source archive checksum' >&2; exit 2; }
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$app/Contents/Info.plist")" == com.aibunkhouse.EditroomZH ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" == 1.7.2 ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Contents/Info.plist")" == 50.2 ]]
/usr/bin/lipo -verify_arch arm64 "$app/Contents/MacOS/Editroom"
/usr/bin/codesign --verify --deep --strict "$app"
mkdir "$3"
out="$(cd "$3" && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
stage="$scratch/staging"
mkdir -p "$stage/第三方许可与源码/FFmpeg"
ditto "$app" "$stage/Editroom 中文版.app"
ln -s /Applications "$stage/Applications"
cp "$root/LICENSE" "$stage/第三方许可与源码/Editroom-MIT.txt"
ffdir="$stage/第三方许可与源码/FFmpeg"
cp "$ffsrc" "$ffdir/ffmpeg-9.1.tar.xz"
cp "$root/scripts/build-ffmpeg.sh" "$ffdir/build-ffmpeg.sh"
cp "$root/Vendor/ffmpeg/README.md" "$root/Vendor/ffmpeg/VERSION" "$ffdir/"
tar -xOf "$ffsrc" ffmpeg-9.1/LICENSE.md > "$ffdir/LICENSE.md"
tar -xOf "$ffsrc" ffmpeg-9.1/COPYING.LGPLv2.1 > "$ffdir/COPYING.LGPLv2.1"
cat > "$stage/开始使用.txt" <<'INFO'
Editroom 中文版 v0.2.0
基于 Editroom 1.7.2 的非官方简体中文版本。

适用：Apple 芯片 Mac；软件标注最低 macOS 14，实际验收环境为 Apple 芯片 Mac（macOS 27.2.1）。
安装：将 Editroom 中文版拖到「应用程序」。可与官方版并存；此更新沿用 v0.1.0 的中文版独立设置目录。不会替换官方版，也不连接官方自动更新源。
MCP：中文版使用与官方版相同的默认本地端口，使用 MCP 时请勿同时运行两版。
签名：采用临时签名（ad-hoc），未经过 Apple 公证。若系统拒绝运行，请勿关闭系统安全设置。
原版来源：https://github.com/robbietilton/Editroom
中文版：https://github.com/988hj7tczd-oss/Editroom-zh
原版 MIT 许可证与 FFmpeg 的许可证、对应源代码和构建脚本均随本镜像提供。
INFO
name=Editroom-ZH-v0.2.0-macOS-arm64.dmg
hdiutil create -quiet -volname 'Editroom 中文版' -fs HFS+ -format UDZO -srcfolder "$stage" "$out/$name"
(cd "$out" && shasum -a 256 "$name" > SHA256SUMS.txt)
