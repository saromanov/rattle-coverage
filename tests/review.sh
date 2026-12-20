#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
before=examples/booking/before.json
after=examples/booking/after.json
validate() { python3 -m jsonschema -i "$1" report.schema.json; }
compare() { jq -s -f scripts/diff.jq "$1" "$2"; }
for report in examples/{base,head}.json "$before" "$after"; do
  validate "$report"
  jq -e -f scripts/check.jq "$report" >/dev/null
done
for edit in '.version="0.1"' '.review.findings[].branch_selector=""' '.review.findings[].result_projection=1'; do
  jq "$edit" "$before" > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "Accepted $edit" >&2; exit 1; fi
done
diff <(sed -n '/^{/,$p' examples/booking/before.rt) <(sed -n '/^{/,$p' examples/booking/after.rt)
grep -Fq 'result.1 ≡ owner' examples/booking/after.rt
compare "$before" "$after" | jq -e '
  .base==null and .head==null and .changes==[] and
  .review.new_findings==[] and (.review.resolved_findings|length)==1 and
  (.review.resolved_findings[0] | .branch_selector=="result.2 ≡ 0" and .result_projection=="result.1")'
compare "$after" "$before" | jq -e '(.review.new_findings|length)==1 and .review.resolved_findings==[]'
# Add a second branch and a second projection. Retain both after moving lines.
jq '.review.findings |= (. + [ (.[0]|.branch_selector="result.2 ≡ 1"), (.[0]|.result_projection="result.0") ])' "$before" > "$tmp/old"
jq 'del(.review.findings[0]) | .review.findings[] |= (.line+=5 | .message="reworded")' "$tmp/old" > "$tmp/new"
compare "$tmp/old" "$tmp/new" | jq -e '.review.new_findings==[] and (.review.resolved_findings|length)==1'
for edit in 'del(.review)' '.review.base="other"' '.review.producer="other"'; do
  jq "$edit" "$after" > "$tmp/other"
  compare "$before" "$tmp/other" | jq -e '.review==null'
done
for field in branch_selector result_projection; do
  jq --arg key "$field" 'del(.review.findings[][$key])' "$before" > "$tmp/partial"
  validate "$tmp/partial"
  compare "$tmp/partial" "$after" | jq -e '.review.unmatched_base==1 and .review.resolved_findings==[]'
done
jq '.review.findings |= .+.' "$before" > "$tmp/duplicate"
if compare "$tmp/duplicate" "$after" 2>/dev/null; then exit 1; fi
compare examples/base.json examples/head.json | jq -e '.review==null and (.changes|length)==2'
