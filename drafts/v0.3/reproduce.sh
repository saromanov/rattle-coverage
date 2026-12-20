#!/usr/bin/env bash
# Run only with trusted source checkouts. Preserve symlinks for the baseline.
set -euo pipefail
tool=$(realpath "${1:?path to contract-census}")
tree=$(realpath "${2:?path to the rattle subdirectory}")
cd "$(dirname "$0")"
[[ $(git hash-object "$tool") == 4ded04f4a58399a67fa4c5af7996c5147b87b435 ]] || { echo "Unexpected scanner revision" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 "$tool" "$tree" --json > "$tmp/raw"
jq '.tree="rattle"' "$tmp/raw" | diff -u upstream.json -
patch -s -o "$tmp/bounded" "$tool" < diagnostic.patch
python3 "$tmp/bounded" "$tree" --json > "$tmp/bounded.json"
sed '/for rt in sorted(Path(tree).rglob/a\        if rt.is_symlink(): continue' "$tool" > "$tmp/no-links"
python3 "$tmp/no-links" "$tree" --json > "$tmp/regular.json"
jq -s '{original:.[0].ensures_totals,stop_at_next_signature:.[1].ensures_totals,regular_files_only:.[2].ensures_totals}' \
  "$tmp/raw" "$tmp/bounded.json" "$tmp/regular.json" | diff -u sensitivity.json -
./test.sh
