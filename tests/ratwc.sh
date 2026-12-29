#!/usr/bin/env bash
# Integration test for saromanov/ratwc at the recorded revision.
set -euo pipefail
project=$(realpath "$1")
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
scripts/generate --scan "$project" "$tmp/scan" ratwc
jq -e '(.version=="0.5" and .verification.producer=="rattle-coverage@0.5") and
  (.verification | .verdict=="skipped" and (has("artifact")|not)
  and all(.results[]; .proved==[] and .always==[]) and (.results["ratwc::kernel::matching"].ensures|length)==1)' "$tmp/scan/report.json"
if RATTLE_HOME="$tmp/missing" scripts/generate "$project" "$tmp/bad" ratwc 2>/dev/null; then exit 1; fi
test ! -e "$tmp/bad"
if [[ $# == 2 ]]; then
  checked=$(realpath "$2")
else
  scripts/generate "$project" "$tmp/checked" ratwc
  checked=$tmp/checked
  jq -e '.version=="0.5" and .verification.producer=="rattle-coverage@0.5"' "$checked/report.json"
fi
test -s "$checked/ratwc.verdict"
python3 -m jsonschema -i "$checked/report.json" -i "$tmp/scan/report.json" report.schema.json
jq -se '.[0].functions==.[1].functions and .[0].build.revision=="3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f"
  and .[0].verification.verdict=="checked" and (.[0].functions|length)==8
  and .[0].verification.results["ratwc::kernel::matching"].proved==["ensures","total"]
  and ([.[0].verification.results[]|select(.proved!=[])]|length)==1' "$checked/report.json" "$tmp/scan/report.json"
if jq -e '.version=="0.5"' "$checked/report.json" >/dev/null; then
  jq '.version="0.5" | .verification.producer="rattle-coverage@0.5" | .verification.results[].always=[]' \
    examples/ratwc/report.json > "$tmp/expected"
else
  cp examples/ratwc/report.json "$tmp/expected"
fi
diff -u <(jq -S . "$tmp/expected") <(jq -S . "$checked/report.json")
