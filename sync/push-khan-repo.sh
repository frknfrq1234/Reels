#!/usr/bin/env bash
# Copies the restaurant site from pizza/ into its own repository and points the
# admin panel's publishing engine at that repository.
#
#   ./sync/push-khan-repo.sh frknfrq1234/Khan-restaurant-
#
# Needs write access to the target repo for the authenticated `gh` account.
set -euo pipefail

TARGET="${1:-frknfrq1234/Khan-restaurant-}"
SRC="$(cd "$(dirname "$0")/.." && pwd)/pizza"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

gh repo view "$TARGET" >/dev/null            # fail early with a clear error
git clone -q "https://github.com/${TARGET}.git" "$WORK/repo"
cd "$WORK/repo"

cp "$SRC/index.html" "$SRC/admin.html" "$SRC/menu.json" .
rm -rf assets && cp -r "$SRC/assets" .

python3 - "$TARGET" <<'PY'
import sys
target = sys.argv[1]
path = 'admin.html'
s = open(path, encoding='utf-8').read()
pairs = [
    ("var GH_REPO = 'frknfrq1234/Reels'", f"var GH_REPO = '{target}'"),
    ("var GH_PATH = 'pizza/menu.json'", "var GH_PATH = 'menu.json'"),
    ('Connected to <b>frknfrq1234/Reels</b>', f'Connected to <b>{target}</b>'),
    ('href="https://github.com/frknfrq1234/Reels/upload/main/pizza"',
     f'href="https://github.com/{target}/upload/main"'),
    ('Upload the photo to the <code>pizza/assets</code> folder',
     'Upload the photo to the <code>assets</code> folder'),
    ('Only select repositories \u2192 Reels</b>',
     f'Only select repositories \u2192 {target.split("/")[1]}</b>'),
]
for old, new in pairs:
    if old in s:
        s = s.replace(old, new, 1)
    else:
        print('warn: pattern not found (already applied?):', old[:48])
open(path, 'w', encoding='utf-8').write(s)
PY

git add -A
if git diff --cached --quiet; then
  echo "Nothing to publish - target repo already up to date."
else
  git -c user.name="Khan Restaurant" -c user.email="admin@khanrestaurant.local" \
      commit -q -m "Update the Khan Restaurant site from the Reels workspace"
  git push -q origin HEAD:main
  echo "Pushed to github.com/${TARGET}"
fi

if ! gh api "repos/${TARGET}/pages" >/dev/null 2>&1; then
  gh api -X POST "repos/${TARGET}/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null \
    && echo "GitHub Pages switched on: https://${TARGET%%/*}.github.io/${TARGET#*/}/"
fi
