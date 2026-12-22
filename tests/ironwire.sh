#!/usr/bin/env bash
# Exercise real proof checking in a private local clone, including a contract removal.
set -euo pipefail
project=$(realpath "${1:?pass the path to a local Ironwire checkout}")
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
rev=031334e81f3176d8fe7b5959a3b8767972ce0838
git clone -q --local --no-checkout "$project" "$tmp/Ironwire"
git -C "$tmp/Ironwire" checkout -q --detach "$rev"
git -C "$tmp/Ironwire" remote set-url origin https://github.com/chtouroudev-ui/Ironwire.git
crate=$tmp/Ironwire/crates/request_line
scripts/generate --scan "$crate" "$tmp/scan"
scripts/generate "$crate" "$tmp/base"
# Remove only the contract, its proof and the two obsolete imports.
sed -i '/^    ensures settled {$/,/^    }$/d' "$crate/src/lib.rt"
sed -i -e 's/, parse_request_line-returns-clause-settled-goal//' \
  -e '/^from Rattle.request_line.specs.Stable use parse_request_line-append$/d' \
  -e '/^-- Roadmap contract 3:/,/^$/d' "$crate/proofs/Lib.antt"
git -C "$tmp/Ironwire" -c user.name=fixture -c user.email=fixture@example.org \
  commit -qm 'Remove settled' --no-gpg-sign -- crates/request_line
scripts/generate "$crate" "$tmp/head"
base=$tmp/base/report.json
head=$tmp/head/report.json
python3 -m jsonschema -i "$base" -i "$head" -i "$tmp/scan/report.json" report.schema.json
jq -se --arg rev "$rev" '
  .[0].build.revision==$rev and .[1].build.revision!=$rev and
  .[0].functions==.[2].functions and
  .[0].functions["request_line::parse_request_line"]=={path:"crates/request_line/src/lib.rt",line:204} and
  .[2].verification.verdict=="skipped" and
  all(.[2].verification.results[]; .proved==[]) and
  (.[0].verification.results|map_values(.ensures))==(.[2].verification.results|map_values(.ensures))
' "$base" "$head" "$tmp/scan/report.json"
scripts/diff "$base" "$head" > "$tmp/diff"
jq -e '
  .base=={functions:9,total:9,never_panics:9,ensures:9,proved_postconditions:18} and
  .head==(.base|.proved_postconditions=17) and
  .removed_functions==[] and (.changes|length)==1 and
  (.changes[0] | .function=="request_line::parse_request_line" and
    .field=="ensures" and .classification=="potential_regression" and
    .added==[] and (.removed|length)==1 and
    (.removed[0]|startswith("settled: ¬") and endswith("≡ specs.parse_request_line buf.now")))
' "$tmp/diff"
status=0
scripts/diff --fail-on-removed-ensures "$base" "$head" > "$tmp/gated" || status=$?
test "$status" = 1
cmp "$tmp/diff" "$tmp/gated"
scripts/diff --fail-on-removed-ensures "$head" "$base" >/dev/null
cat "$tmp/diff"
