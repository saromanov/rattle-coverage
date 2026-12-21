#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp examples/witnesses/*.json "$tmp/"
before=$tmp/before.json
after=$tmp/after.json
reject() {
  if "$@" 2>/dev/null; then echo "Unexpected success: $*" >&2; exit 1; fi
}
for report in "$before" "$after"; do
  jq -e -f scripts/check.jq "$report" >/dev/null
done
scripts/witness check "$before" | jq -e '.checked_witnesses==2'
scripts/witness check "$after" | jq -e '.checked_witnesses==0'
jq -s -f scripts/diff.jq "$before" "$after" | jq -e '
  .base==null and .head==null and .changes==[] and .implementation==null and .contract==null
  and .review.unmatched_base==2 and .review.unmatched_head==0
  and .review.new_findings==[] and .review.resolved_findings==[]'
for fn in determinant max; do
  a=$tmp/$fn-before.json
  b=$tmp/$fn-after.json
  scripts/witness compare "$a" "$b" | jq -e '
    . == {comparable:true,before:"mismatch",after:"match"}'
  for edit in '.intent="other"' '.scope="other"' '.method="runtime-test"' \
    '.subject.path="other"' '.input=[]' '.expected=42'; do
    jq "$edit" "$b" > "$tmp/other"
    scripts/witness compare "$a" "$tmp/other" | jq -e '. == {comparable:false}'
  done
done
jq -e '.input==[[0,0],[0,0]] and .observed==1 and
  .expected==(.input | .[0][0]*.[1][1] - .[1][0]*.[0][1])' "$tmp/determinant-before.json"
jq -e '.input==[2,3] and .observed==255 and .expected==(.input|max)' "$tmp/max-before.json"
for edit in '.version="0.1"' '.version="0.2"' \
  '.review.findings[0].witness_artifact="../bad.json"' \
  '.review.findings[0].witness_artifact="missing.json"'; do
  jq "$edit" "$before" > "$tmp/bad"
  reject scripts/witness check "$tmp/bad"
done
for edit in 'del(.expected)' '.method="proof"' '.subject.revision="after"' \
  '.subject.function="math::determinant"' '.observed=.expected'; do
  jq "$edit" examples/witnesses/max-before.json > "$tmp/max-before.json"
  reject scripts/witness check "$before"
done
# Adding evidence must preserve an existing branch identity.
jq '.review.findings[] |= (.branch_selector="x" | .result_projection="result.0")' "$before" > "$tmp/with"
jq 'del(.review.findings[].witness_artifact)' "$tmp/with" > "$tmp/without"
jq -s -f scripts/diff.jq "$tmp/without" "$tmp/with" | jq -e '
  .review.new_findings==[] and .review.resolved_findings==[] and .review.unmatched_head==0'
# A type mismatch or decimal precision loss must not turn into a match.
for value in true 1.00000000000000001; do
  sed "s/\"observed\": 255/\"observed\": $value/;s/\"expected\": 3/\"expected\": 1/" \
    examples/witnesses/max-before.json > "$tmp/max-before.json"
  scripts/witness check "$before" | jq -e '.checked_witnesses==2'
done
