#!/usr/bin/env bash
# The review-only report of rattle-foundation/rattle: shape, counts and the comparator on shared identities.
set -euo pipefail
cd "$(dirname "$0")/.."
report=examples/contract-check/report.json
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 -m jsonschema -i "$report" report.schema.json
jq -e -f scripts/check.jq "$report" >/dev/null
jq -e '(has("build") or has("functions") | not) and (.review.findings
  | length==130 and ([.[]|select(.side=="base")]|length)==1
  and ([.[]|select(has("function")|not)]|length)==23
  and (group_by(.kind)|map({(.[0].kind): length})|add)=={"added":27,"note":92,"unknown":2,"weaker":9})' "$report" >/dev/null
# 112 findings have an identity of their own, the other 18 share theirs.
jq -e '.review.findings | group_by([.rule, .function // .path, .clause]) | map(length)
  | (map(select(.==1))|add)==112 and (map(select(.>1))|add)==18' "$report" >/dev/null
# The same report twice: nothing is new, nothing is resolved.
jq -se -f scripts/diff.jq "$report" "$report" |
  jq -e '.review|.new_findings==[] and .resolved_findings==[]' >/dev/null
# One of several findings with the same identity goes: exactly one is resolved.
jq '.review.findings |= (group_by([.rule, .function // .path, .clause]) | sort_by(-length) | .[0] |= .[1:] | add)' "$report" > "$tmp/head.json"
jq -se -f scripts/diff.jq "$report" "$tmp/head.json" |
  jq -e '.review|.new_findings==[] and (.resolved_findings|length)==1' >/dev/null
echo "contract-check: ok"
