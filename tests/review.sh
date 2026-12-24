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
for edit in '.version="0.1"' '.version="0.3"' \
  'del(.review.findings[0].side)' '.review.findings[0].side="both"' \
  '.review.findings[0].kind="other"' \
  '.review.findings[0].before=""' '.review.findings[0].after=""' \
  '.review.findings[0].clause=""' \
  'del(.review.repository)' 'del(.review.head)' \
  'del(.build)' 'del(.functions)' \
  '.review.findings[0].branch_selector="x"' \
  '.review.findings[0].result_projection="result.1"'; do
  jq "$edit" "$before" > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "Accepted $edit" >&2; exit 1; fi
done
for edit in 'del(.build)' 'del(.functions)'; do
  jq "$edit" examples/base.json > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "Accepted $edit on base" >&2; exit 1; fi
done
for edit in '.review.repository="other/math"' '.review.head="other"'; do
  jq "$edit" "$before" > "$tmp/bad"
  validate "$tmp/bad"
  if jq -e -f scripts/check.jq "$tmp/bad" >/dev/null 2>&1; then
    echo "Accepted $edit" >&2; exit 1
  fi
done
diff <(sed -n '/^{/,$p' examples/booking/before.rt) <(sed -n '/^{/,$p' examples/booking/after.rt)
grep -Fq 'result.1 ≡ owner' examples/booking/after.rt
compare "$before" "$after" | jq -e '
  .base==null and .head==null and .changes==[] and
  .review.new_findings==[] and (.review.resolved_findings|length)==1 and
  (.review.resolved_findings[0] | .rule=="unmentioned-result-projection" and .clause=="rejected") and
  .review.unmatched_base==0 and .review.unmatched_head==0'
compare "$after" "$before" | jq -e '
  (.review.new_findings|length)==1 and .review.resolved_findings==[] and
  .review.unmatched_base==0 and .review.unmatched_head==0'
jq '.review.findings |= (. + [(.[0]|.clause="accepted"|.message="Another finding.")])' "$before" > "$tmp/two"
validate "$tmp/two"
jq 'del(.review.findings[0]) | .review.findings[0] |= (.line+=5
  | .message="reworded"
  | .kind="weaker"
  | .before="old excerpt"
  | .after="new excerpt"
  | .side="base")' "$tmp/two" > "$tmp/moved"
validate "$tmp/moved"
compare "$tmp/two" "$tmp/moved" | jq -e '
  .review.new_findings==[] and (.review.resolved_findings|length)==1 and
  .review.resolved_findings[0].clause=="rejected" and
  .review.unmatched_base==0 and .review.unmatched_head==0'
jq '.review.findings[0].clause="accepted"' "$before" > "$tmp/clause"
validate "$tmp/clause"
compare "$before" "$tmp/clause" | jq -e '
  (.review.new_findings|length)==1 and (.review.resolved_findings|length)==1 and
  .review.new_findings[0].clause=="accepted" and
  .review.resolved_findings[0].clause=="rejected"'
jq 'del(.review.findings[0].function)' "$before" > "$tmp/path-before"
jq 'del(.review.findings[0].function) | .review.findings[0].path="src/other.rt"' "$before" > "$tmp/path-after"
validate "$tmp/path-before"
validate "$tmp/path-after"
compare "$tmp/path-before" "$tmp/path-after" | jq -e '
  (.review.new_findings|length)==1 and (.review.resolved_findings|length)==1'
jq '.review.findings |= .+.' "$before" > "$tmp/duplicate"
validate "$tmp/duplicate"
compare "$tmp/duplicate" "$before" | jq -e '
  .review.new_findings==[] and (.review.resolved_findings|length)==1 and
  .review.unmatched_base==0 and .review.unmatched_head==0'
compare "$before" "$tmp/duplicate" | jq -e '
  (.review.new_findings|length)==1 and .review.resolved_findings==[] and
  .review.unmatched_base==0 and .review.unmatched_head==0'
jq 'del(.build,.functions)' "$before" > "$tmp/ro-before"
jq 'del(.build,.functions)' "$after" > "$tmp/ro-after"
validate "$tmp/ro-before"
validate "$tmp/ro-after"
jq -e -f scripts/check.jq "$tmp/ro-before" >/dev/null
jq -e -f scripts/check.jq "$tmp/ro-after" >/dev/null
scripts/diff "$tmp/ro-before" "$tmp/ro-after" | jq -e '
  .review.new_findings==[] and (.review.resolved_findings|length)==1 and
  .review.unmatched_base==0 and .review.unmatched_head==0'
jq '.review.findings[0].witness_artifact="w.json" | del(.build,.functions)' "$before" > "$tmp/ro-witness"
if validate "$tmp/ro-witness" 2>/dev/null; then
  echo "Accepted witness_artifact in a review-only report" >&2
  exit 1
fi
jq '.review.findings[0].witness_artifact="w.json"' "$before" > "$tmp/with-witness"
validate "$tmp/with-witness"
for edit in 'del(.review)' '.review.base="other"' '.review.producer="other"' '.review.repository="other"'; do
  jq "$edit" "$after" > "$tmp/other"
  compare "$before" "$tmp/other" | jq -e '.review==null'
done
jq '.review.head="other-head"' "$after" > "$tmp/other-head"
validate "$tmp/other-head"
compare "$before" "$tmp/other-head" | jq -e '
  .review.new_findings==[] and (.review.resolved_findings|length)==1'
compare examples/base.json examples/head.json | jq -e '.review==null and (.changes|length)==2'
