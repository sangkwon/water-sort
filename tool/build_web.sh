#!/usr/bin/env bash
# Builds the web version into build/web, ready to be deployed (#155).
#
# Browsers may keep .js and .ttf files for hours without asking whether they
# changed. So every build is served from an address of its own: only the files
# that browsers always check again stay at the root, index.html above all.
#
#   index.html, en/index.html, 404.html, manifest.json, icons, _headers
#   b/<hash>/  the app
#   e/<hash>/  Flutter's drawing engine. It is half of the download, and changes
#              only with a new Flutter version.
#
# The hash is that of the files in the folder: when they stay the same, so does
# the address, and nothing is downloaded again.
#
# Flutter must be in PATH. On Cloudflare Pages the commit comes from
# CF_PAGES_COMMIT_SHA; it is only noted in index.html. So is the version, which
# the settings screen reads from there: in the app it would change the hash.
set -euo pipefail
cd "$(dirname "$0")/.."

out=build/web
commit=${CF_PAGES_COMMIT_SHA:-$(git rev-parse HEAD)}
version=$(tool/version.sh)

sha256() {
  if command -v sha256sum >/dev/null; then sha256sum "$@"; else shasum -a 256 "$@"; fi
}

# Prints a hash of the names and contents of all files in a folder.
folder_hash() {
  (
    cd "$1"
    find . -type f | LC_ALL=C sort | while IFS= read -r file; do sha256 "$file"; done
  ) | sha256 | cut -c 1-16
}

# replace <file> <old line> <new line>: fails unless the line is there once.
replace() {
  if [ "$(grep -cxF -- "$2" "$1")" != 1 ]; then
    echo "build_web.sh: expected this line once in $1: $2" >&2
    exit 1
  fi
  OLD=$2 NEW=$3 awk '$0 == ENVIRON["OLD"] { $0 = ENVIRON["NEW"] } { print }' "$1" > "$1.new"
  mv "$1.new" "$1"
}

# Leftovers of an earlier build would be deployed too.
rm -rf "$out"
flutter build web --release --wasm --no-web-resources-cdn

app=$out/b/new
mkdir -p "$app" "$out/e"

engine=$(folder_hash "$out/canvaskit")
mv "$out/canvaskit" "$out/e/$engine"
replace "$out/flutter_bootstrap.js" 'const config = {};' "const config = { canvasKitBaseUrl: '/e/$engine/' };"

mv "$out"/{assets,fonts,flutter.js,flutter_bootstrap.js,main.dart.js,main.dart.mjs,main.dart.wasm,version.json} "$app"
# Not used: this app has no service worker, and the source map is Flutter's own.
rm -f "$out"/{flutter_service_worker.js,flutter.js.map,.last_build_id}

build=$(folder_hash "$app")
mv "$app" "$out/b/$build"
replace "$out/index.html" '  <base href="/">' "  <base href=\"/b/$build/\">
  <meta name=\"commit\" content=\"$commit\">
  <meta name=\"version\" content=\"$version\">"

# The page again with the English texts for search engines (#165).
mkdir -p "$out/en"
cp "$out/index.html" "$out/en/index.html"
replace "$out/en/index.html" '<html lang="ko">' '<html lang="en">'
replace "$out/en/index.html" '  <title>워터 소트 (Water Sort) - 광고 없는 무제한 물 색깔 퍼즐</title>' \
  '  <title>Water Sort - Unlimited Color Puzzle, No Ads</title>'
replace "$out/en/index.html" '  <meta name="description" content="광고 없이, 횟수 제한 없이 하고 싶은 만큼 즐기는 무료 퍼즐 게임. 색깔 물을 옮겨 같은 색끼리 모으세요. 레벨은 끝없이 이어지고, 설치 없이 바로 시작합니다.">' \
  '  <meta name="description" content="A free puzzle game with no ads and no limits: play as much as you like. Pour colored water until every bottle holds one color. Endless levels, nothing to install.">'
replace "$out/en/index.html" '  <link rel="canonical" href="https://watersort.commit101.com/">' \
  '  <link rel="canonical" href="https://watersort.commit101.com/en/">'

# An installed app starts from what the manifest says. All of that has to be at
# the root: the folders are gone after the next deploy.
for file in index.html 404.html _headers manifest.json favicon.png icons/Icon-192.png; do
  [ -f "$out/$file" ] || { echo "build_web.sh: $out/$file is missing" >&2; exit 1; }
done
for text in 'href="/manifest.json"' 'href="/favicon.png"' 'href="/icons/Icon-192.png"'; do
  grep -qF "$text" "$out/index.html" || { echo "build_web.sh: index.html lacks $text" >&2; exit 1; }
done
for file in flutter_bootstrap.js main.dart.js main.dart.wasm assets/FontManifest.json; do
  [ -f "$out/b/$build/$file" ] || { echo "build_web.sh: b/$build/$file is missing" >&2; exit 1; }
done

echo "Built $out: version $version, commit $commit, app b/$build, engine e/$engine"
