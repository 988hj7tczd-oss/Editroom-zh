#!/bin/bash
# Builds the Chinese distribution's app from source; copies only upstream's packaged assets.
set -euo pipefail
if [[ $# != 2 ]]; then
  echo "Usage: $0 OFFICIAL_EDITROOM_1.7.2_DMG NEW_OUTPUT_DIRECTORY" >&2
  exit 2
fi
[[ "$(uname -m)" == arm64 ]] || { echo 'Apple Silicon required' >&2; exit 2; }
root="$(cd "$(dirname "$0")/.." && pwd)"
python3 "$root/scripts/check-zh-localization.py"
dmg="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
expected=e7dd8ef8e9d48b7214ec73a7cd30fc576667ebb9b8c24b51f7e75b77878c1a2c
[[ "$(shasum -a 256 "$dmg" | cut -d ' ' -f 1)" == "$expected" ]] || { echo 'Official v1.7.2 disk image checksum mismatch' >&2; exit 2; }
sdk="$(xcrun --sdk macosx --show-sdk-path)"
[[ "$(xcrun --sdk macosx --show-sdk-version)" == 27.2 ]] || { echo 'Use the macOS 27.2 SDK to reproduce this build' >&2; exit 2; }
mkdir "$2"
out="$(cd "$2" && pwd)"
scratch="$(mktemp -d)"
mounted=0
cleanup() {
  if [[ "$mounted" == 1 ]]; then hdiutil detach "$scratch/dmg" >/dev/null; fi
  rm -rf "$scratch"
}
trap cleanup EXIT
mkdir "$scratch/dmg" "$scratch/module-cache"
hdiutil attach -readonly -nobrowse -mountpoint "$scratch/dmg" "$dmg" >/dev/null
mounted=1
official="$scratch/dmg/Editroom.app/Contents"
codesign --verify --deep --strict "${official%/Contents}"
ditto "$root/Editroom" "$scratch/Editroom"
(cd "$scratch"; patch --quiet -p1 < "$root/scripts/zh-clt.patch")
app="$out/Editroom 中文版.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
for name in AppIcon.icns Assets.car Base.mp4; do cp "$official/Resources/$name" "$app/Resources/"; done
cp "$official/MacOS/ffmpeg" "$app/MacOS/"
cp "$official/PkgInfo" "$app/"
python3 - "$official/Info.plist" "$scratch/Editroom/Localizable.xcstrings" "$app" <<'PY'
import json, pathlib, plistlib, sys
original, catalog, dest = map(pathlib.Path, sys.argv[1:])
with original.open('rb') as stream:
    info = plistlib.load(stream)
assert info['CFBundleShortVersionString'] == '1.7.2', 'unexpected upstream version'
assert info['CFBundleVersion'] == '50', 'unexpected upstream build'
for key in list(info):
    if key.startswith(('SU', 'DT')) or key == 'BuildMachineOSBuild':
        del info[key]
info.update(CFBundleDevelopmentRegion='zh-Hans', CFBundleDisplayName='Editroom 中文版',
            CFBundleName='Editroom 中文版', CFBundleIdentifier='com.aibunkhouse.EditroomZH',
            CFBundleVersion='50.2', CFBundleLocalizations=['zh-Hans', 'en'])
for item in info['CFBundleDocumentTypes']:
    item['LSHandlerRank']='Alternate'
types=info.pop('UTExportedTypeDeclarations', [])
for item in types:
    item.pop('UTTypeIcons', None)
info['UTImportedTypeDeclarations']=types
with (dest/'Info.plist').open('wb') as stream:
    plistlib.dump(info, stream)
strings=json.loads(catalog.read_text())['strings']
for lang in ('zh-Hans', 'en'):
    directory=dest/'Resources'/f'{lang}.lproj'
    directory.mkdir()
    values={key: (value.get('localizations', {}).get(lang, {}).get('stringUnit', {}).get('value') or key)
            for key, value in strings.items()}
    with (directory/'Localizable.strings').open('wb') as stream:
        plistlib.dump(values, stream, fmt=plistlib.FMT_BINARY)
PY
(
 cd "$scratch"
 # Relative Swift paths prevent the temporary folder's path entering source-location metadata.
 find Editroom -type f -name '*.swift' ! -name UpdateDriver.swift | LC_ALL=C sort > sources.txt
 xcrun swiftc -sdk "$sdk" -target arm64-apple-macosx14.0 -swift-version 5 -module-name Editroom \
   -parse-as-library -whole-module-optimization -num-threads 6 -module-cache-path "$scratch/module-cache" \
   @sources.txt -o "$app/MacOS/Editroom"
)
codesign --force --sign - --timestamp=none "$app/MacOS/ffmpeg"
codesign --force --sign - --timestamp=none "${app%/Contents}"
codesign --verify --deep --strict "${app%/Contents}"
"$app/MacOS/Editroom" --l10n-smoke -AppleLanguages '(zh-Hans)' > "$out/chinese-smoke.txt"
grep -Fx 'L10N MEDIA=素材库' "$out/chinese-smoke.txt"
grep -Fx 'L10N FORMAT=删除 3 项？' "$out/chinese-smoke.txt"
