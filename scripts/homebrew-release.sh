#!/bin/sh
# Package an already signed app without changing its contents or signature.
set -eu
cd "$(dirname "$0")/.."
repo=${1:-cyriltovena/leech}
if ! printf '%s\n' "$repo" | grep -Eq '^[a-zA-Z0-9_-]+/[a-zA-Z0-9_.-]+$'; then
    echo "Expected GitHub owner/repository" >&2
    exit 2
fi
app=dist/Leech.app
codesign --verify --strict "$app"
lipo "$app/Contents/MacOS/Leech" -verify_arch arm64
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
if ! printf '%s\n' "$version" | grep -Eq '^[0-9]+[.][0-9]+[.][0-9]+$'; then
    echo "Expected a three-part numeric bundle version" >&2
    exit 2
fi
stage=$(mktemp -d "$PWD/dist/.release.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
ditto "$app" "$stage/Leech.app"
cp LICENSE "$stage/"
archive="dist/Leech-$version-arm64.zip"
ditto -c -k --norsrc "$stage" "$archive"
checksum=$(shasum -a 256 "$archive" | cut -d ' ' -f 1)
mkdir -p dist/Casks
cat > dist/Casks/leech-disk.rb <<CASK
cask "leech-disk" do
  version "$version"
  sha256 "$checksum"

  url "https://github.com/$repo/releases/download/v#{version}/Leech-#{version}-arm64.zip"
  name "Leech"
  desc "Disk usage explorer with interactive storage maps"
  homepage "https://github.com/$repo"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Leech.app", target: "Leech Disk.app"
  binary "#{appdir}/Leech Disk.app/Contents/MacOS/Leech", target: "leech"
end
CASK
echo "Prepared $archive and dist/Casks/leech-disk.rb for v$version"
