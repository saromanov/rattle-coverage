#!/usr/bin/env bash
# Scanner, schema and policy checks without an installed compiler.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
repo=$tmp/demo
git init -q "$repo"
mkdir -p "$repo/src"
cp tests/fixtures/contracts/lib.rt "$repo/src/lib.rt"
echo 'pub fn g() {}' > "$repo/src/inner.rt"
printf 'mod\textra;\n' >> "$repo/src/lib.rt"
printf 'fn\th() {}\n' > "$repo/src/extra.rt"
git -C "$repo" add src
git -C "$repo" -c user.name=test -c user.email=test@example.org commit -qm fixture --no-gpg-sign
scripts/generate --scan "$repo" "$tmp/scan"
base=$tmp/scan/report.json
jq -e '.version=="0.5" and .verification.producer=="rattle-coverage@0.5" and
  (.functions|length)==3 and .functions["demo::inner::g"].line==1 and
  .functions["demo::extra::h"]=={path:"src/extra.rt",line:1} and
  .functions["demo::f"]=={path:"src/lib.rt",line:4} and
  .verification.results["demo::inner::g"].always==[] and
  .verification.results["demo::f"]=={requires:["x < 42"],ensures:["same: result ≡ x","result < 42"],always:["io: ⊤"],proved:[]}' "$base"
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
validate() { python3 -m jsonschema -i "$1" report.schema.json; }
validate "$base"
jq '.version="0.4" | .verification.producer="rattle-coverage@0.4" |
  del(.verification.results[].always)' "$base" > "$tmp/old"
validate "$tmp/old"
jq 'del(.verification.results["demo::f"].always)' "$base" > "$tmp/unrecorded"
validate "$tmp/unrecorded"
for unrecorded in "$tmp/old" "$tmp/unrecorded"; do
  scripts/diff "$unrecorded" "$base" | jq -e '.changes==[]'
  scripts/diff "$base" "$unrecorded" | jq -e '.changes==[]'
done
jq '.verification.results["demo::f"].always=[]' "$base" > "$tmp/head"
validate "$tmp/head"
gate 0
jq -e '.changes==[{function:"demo::f",field:"always",removed:["io: ⊤"],added:[],classification:"potential_regression"}]' "$tmp/result"
scripts/diff "$tmp/head" "$base" | jq -e '
  .changes==[{function:"demo::f",field:"always",removed:[],added:["io: ⊤"],classification:"always_added"}]'

# Exercise the checked report builder with only the requires and ensures symbols.
cat > "$tmp/symbols" <<'SYMBOLS'
Rattle-demo-contracts.f-requires-as-written
Rattle-demo-contracts.f-ensures-as-written
Rattle-demo-contracts.f-ensures-same
SYMBOLS
scanner=$PWD/scripts/inventory.awk
(cd "$repo" && gawk -v crate=demo -f "$scanner" src/lib.rt) |
  jq -Rn --arg name demo --arg revision fixture --arg repository demo --arg mode checked \
    --arg tool fixture --arg target unknown --rawfile symbols "$tmp/symbols" \
    -f scripts/report.jq > "$tmp/checked"
jq '.verification.results["demo::f"].always=[]' "$tmp/checked" > "$tmp/checked-empty"
validate "$tmp/checked"
scripts/diff "$tmp/checked" "$tmp/checked-empty" | jq -e '
  .base=={functions:3,ensures:1,never_panics:0,total:0,proved_postconditions:2} and .head==.base and
  .changes==[{function:"demo::f",field:"always",removed:["io: ⊤"],added:[],classification:"potential_regression"}]'
for invalid in '.version="0.4"' '.verification.results["demo::f"].always=null' \
  '.verification.results["demo::f"].always += .verification.results["demo::f"].always'; do
  jq "$invalid" "$base" > "$tmp/head"
  if validate "$tmp/head" 2>/dev/null; then echo "Accepted $invalid" >&2; exit 1; fi
  gate 2
done
jq '.verification.results["demo::f"].proved += ["always"]' "$tmp/checked" > "$tmp/head"
if validate "$tmp/head" 2>/dev/null; then echo 'Accepted always proof flag' >&2; exit 1; fi
gate 2
if printf 'pub fn f() always io { ⊤ }\n{}\n' |
    gawk -v crate=demo -f scripts/inventory.awk - >/dev/null 2>&1; then
  echo 'accepted inline always clause' >&2
  exit 1
fi
for invalid in 'ensures broken {' 'ensures { }' 'ensures nested { { x } }' '#[cfg(test)]'; do
  printf 'pub fn f()\n%s\n' "$invalid" > "$tmp/invalid.rt"
  if gawk -v crate=demo -f scripts/inventory.awk "$tmp/invalid.rt" >/dev/null 2>&1; then
    echo "accepted invalid clause $invalid" >&2
    exit 1
  fi
done

# Replay is optional in v0.5. Check the shape before comparing counts in jq.
replay=examples/replay.json
validate "$replay"
jq -e -f scripts/check.jq "$replay" >/dev/null
jq -e '.replay.rules | [.unknown, .active, .expired] |
  map([.cases,.reached,.changed]) == [[2,0,0],[2,1,0],[2,1,1]]' "$replay"
for edit in '.version="0.4"' 'del(.build,.functions)' '.replay.rules={}' \
  'del(.replay.rules.active.case_set)' '.replay.rules.active.reached_when=""' \
  '.replay.rules.active.cases=9007199254740992' '.replay.rules.active.reached=0.5' \
  '.replay.rules.active.changed=-1'; do
  jq "$edit" "$replay" > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "Accepted $edit" >&2; exit 1; fi
done
for edit in '.replay.rules.active.changed=2' '.replay.rules.active.reached=3'; do
  jq "$edit" "$replay" > "$tmp/bad"
  validate "$tmp/bad"
  if jq -e -f scripts/check.jq "$tmp/bad" >/dev/null 2>&1; then
    echo "Accepted $edit" >&2; exit 1
  fi
done

# Adding replay evidence leaves the existing proof and mutation comparison intact.
jq --slurpfile sample "$replay" '.version="0.5" | .replay=$sample[0].replay' examples/head.json > "$tmp/with-replay"
validate "$tmp/with-replay"
scripts/diff examples/base.json examples/head.json > "$tmp/expected"
scripts/diff examples/base.json "$tmp/with-replay" > "$tmp/actual"
diff "$tmp/expected" "$tmp/actual"
for edit in '{version,review,replay}' '.version="0.4"'; do
  jq "$edit" "$tmp/with-replay" > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "Accepted $edit" >&2; exit 1; fi
  status=0
  scripts/diff "$tmp/bad" "$tmp/bad" >/dev/null 2>&1 || status=$?
  test "$status" = 2
done
