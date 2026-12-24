#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
dir=examples/witnesses/naming-matters
(cd "$dir" && sha256sum -c SHA256SUMS)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$dir"/anon-*.json "$tmp/"

jq -e '.observations | length == 7 and
  (map(.file) == [range(1;8) | "anon-0\(.).json"]) and
  (map(.outcome) == ([range(6) | "mismatch"] + ["match"]))' "$dir/manifest.json" >/dev/null

for file in "$tmp"/anon-*.json; do
  name=${file##*/}
  jq -e --arg name "$name" --slurpfile manifest "$dir/manifest.json" '
    $manifest[0] as $m | .method == "source-evaluation" and
    (.subject | (has("function") | not) and .revision == $m.revision and
      "https://github.com/\(.repository)/blob/\(.revision)/\(.path)" ==
      ($m.observations[] | select(.file == $name) | .source))' "$file" >/dev/null
  outcome=$(jq -r --arg name "$name" '.observations[] | select(.file == $name) | .outcome' "$dir/manifest.json")
  # Self-comparison validates a standalone record without inventing a repair.
  scripts/witness compare "$file" "$file" |
    jq -e --arg value "$outcome" '. == {comparable:true,before:$value,after:$value}' >/dev/null
done

# Same transpose input and intent, different source paths.
scripts/witness compare "$tmp/anon-03.json" "$tmp/anon-07.json" |
  jq -e '. == {comparable:false}'

# Exercise the six path-only links in a temporary review-only bundle.
jq -s '{
  version:"0.4", functions:{},
  build:{repository:.[0].subject.repository,revision:.[0].subject.revision,
    crate:"pilot",target:"synthetic",features:[],scope:"all",tests:false,toolchain:"source-only"},
  review:{producer:"fixture@1",base:"pilot",
    repository:.[0].subject.repository,head:.[0].subject.revision,findings:[
    to_entries[] | {rule:"intended-behavior-mismatch",message:.value.intent,
      path:.value.subject.path,line:1,side:"head",witness_artifact:"anon-0\(.key+1).json"}]}
}' "$tmp"/anon-0[1-6].json > "$tmp/report.json"
scripts/witness check "$tmp/report.json" | jq -e '.checked_witnesses==6'
jq -e -f scripts/check.jq "$tmp/report.json"
jq '.review.findings=[]' "$tmp/report.json" > "$tmp/empty.json"
jq -s -f scripts/diff.jq "$tmp/report.json" "$tmp/empty.json" | jq -e '
  .review.unmatched_base==0 and .review.unmatched_head==0 and
  (.review.resolved_findings|length)==6 and .review.new_findings==[] and
  .base==null and .head==null and .changes==[] and .implementation==null and .contract==null'

jq --slurpfile control "$tmp/anon-07.json" '
  .review.findings[0] |= (.path=$control[0].subject.path | .witness_artifact="anon-07.json")
' "$tmp/report.json" > "$tmp/control.json"
if scripts/witness check "$tmp/control.json" 2>"$tmp/error"; then
  echo "Accepted a matching control as a mismatch" >&2
  exit 1
fi
grep -Fq 'finding requires a mismatch' "$tmp/error"

# Recompute the reference values from the supplied integer inputs.
jq -se '
  def dot($a;$b): $a[0]*$b[0] + $a[1]*$b[1];
  def reference:
    .key as $i | .value.input as $x |
    if $i < 2 then dot($x[0];$x[1])
    elif $i == 2 or $i == 6 then $x | transpose
    elif $i == 3 then $x[0][0] + $x[1][1]
    elif $i == 4 then [$x[0][] as $row | [($x[1] | transpose)[] | dot($row;.)]]
    elif $i == 5 then $x[0][0]*$x[1][1] - $x[0][1]*$x[1][0]
    else error("unknown case") end;
  all(to_entries[]; .value.expected == reference)' "$tmp"/anon-*.json
