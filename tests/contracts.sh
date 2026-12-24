#!/usr/bin/env bash
# Fast scanner and policy checks without an installed compiler.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
repo=$tmp/demo
git init -q "$repo"
mkdir -p "$repo/src"
cat > "$repo/src/lib.rt" <<'RT'
#[cfg(test)]
mod tests;
pub mod inner;
pub fn f(x: u8) -> u8
    requires {
        x < 42
    }
    ensures same {
        result ≡
          x // same input
    }
    ensures { result < 42 }
{
    x
}
RT
echo 'pub fn g() {}' > "$repo/src/inner.rt"
git -C "$repo" add src
git -C "$repo" -c user.name=test -c user.email=test@example.org commit -qm fixture --no-gpg-sign
scripts/generate --scan "$repo" "$tmp/scan"
base=$tmp/scan/report.json
jq -e '.version=="0.4" and .verification.producer=="rattle-coverage@0.4" and
  (.functions|length)==2 and .functions["demo::inner::g"].line==1 and
  .functions["demo::f"]=={path:"src/lib.rt",line:4} and
  .verification.results["demo::f"]=={requires:["x < 42"],ensures:["same: result ≡ x","result < 42"],proved:[]}' "$base"
gate() {
  local status=0
  scripts/diff --fail-on-removed-ensures "$base" "$tmp/head" > "$tmp/result" || status=$?
  test "$status" = "$1"
}
jq '.verification.results["demo::f"].ensures|=reverse' "$base" > "$tmp/head"
gate 0
jq -e '.base==null and .head==null and .changes==[]' "$tmp/result"
jq '.verification.results["demo::f"].ensures[0]="same: result ≥ x"' "$base" > "$tmp/head"
gate 1
jq -e '.changes[0].classification=="potential_regression"' "$tmp/result"
jq 'del(.functions["demo::f"],.verification.results["demo::f"])' "$base" > "$tmp/head"
gate 1
jq '.verification.inventory="partial"' "$base" > "$tmp/head"
gate 2
jq '.build.crate="another"' "$base" > "$tmp/head"
gate 2
jq 'del(.verification.results["demo::f"].ensures)' "$base" > "$tmp/head"
gate 2
for invalid in 'ensures broken {' 'ensures { }' 'ensures nested { { x } }' '#[cfg(test)]'; do
  printf 'pub fn f()\n%s\n' "$invalid" > "$tmp/invalid.rt"
  if gawk -v crate=demo -f scripts/inventory.awk "$tmp/invalid.rt" >/dev/null 2>&1; then
    echo "accepted invalid clause $invalid" >&2
    exit 1
  fi
done
