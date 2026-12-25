#!/usr/bin/env bash
# Builds the web version into build/web, ready to be deployed (#155).
#
# Browsers may keep .js and .ttf files for hours without asking whether they
# changed. So every build is served from an address of its own: only the files
# that browsers always check again stay at the root, index.html above all.
#
#   index.html, 404.html, manifest.json, icons, _headers
#   b/<hash>/  the app
#   e/<hash>/  Flutter's drawing engine. It is half of the download, and changes
#              only with a new Flutter version.
#
# The hash is that of the files in the folder: when they stay the same, so does
# the address, and nothing is downloaded again.
#
# Flutter must be in PATH. On Cloudflare Pages the commit comes from
# CF_PAGES_COMMIT_SHA; it is only noted in index.html.
set -euo pipefail
cd "$(dirname "$0")/.."

out=build/web
commit=${CF_PAGES_COMMIT_SHA:-$(git rev-parse HEAD)}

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
  <meta name=\"commit\" content=\"$commit\">"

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

echo "Built $out: commit $commit, app b/$build, engine e/$engine"
