#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
base=examples/triage/base.json
head=examples/triage/head.json
validate() { python3 -m jsonschema -i "$1" report.schema.json; }
for f in "$base" "$head" examples/triage/repair.json examples/base.json examples/head.json; do
  validate "$f"
  jq -e -f scripts/check.jq "$f" >/dev/null
done
for edit in '.version="0.2"' '.version="0.1"' '.contract.mutants[].triage.classification="unknown"' \
  '.implementation.mutants[].triage.reason=""' \
  '.implementation.mutants[].proof_followup={result:"contract_violation",checker:"x@1",artifact:"ref"}'; do
  jq "$edit" "$head" > "$tmp/bad"
  if validate "$tmp/bad" 2>/dev/null; then echo "accepted $edit" >&2; exit 1; fi
done
for result in inconclusive verified_after_repair contract_violation; do
  jq --arg r "$result" '.implementation.mutants[].proof_followup.result=$r' "$base" > "$tmp/followup"
  validate "$tmp/followup"
done
jq 'del(.implementation.mutants[].proof_followup.artifact)' "$base" > "$tmp/bad"
if validate "$tmp/bad" 2>/dev/null; then exit 1; fi
scripts/diff "$base" "$head" | jq -e '.implementation.rejected_to_survived==["math::max/body/max-int"]'
diff <(scripts/diff examples/base.json examples/head.json) <(scripts/diff "$base" "$head")
jq -f scripts/triage-summary.jq examples/triage/repair.json | jq -e '.implementation | .outcomes=={rejected:1} and .rejected_followup=={verified_after_repair:1}'
jq -f scripts/triage-summary.jq examples/head.json | jq -e '.implementation.survivor_triage=={unreviewed:1}'
if (( $# == 0 )); then exit 0; fi
source_file=$1
jq -e -f scripts/import-triage.jq "$source_file" > "$tmp/import"
jq -e '(.records|length)==82 and .summary.classifications=={intended:50,equivalent:16,specification_gap:16}' "$tmp/import"
# Validate all imported objects against exactly the same definition used in both runs.
jq '{ "$schema", "$defs", type:"array", items:{"$ref":"#/$defs/mutant"} }' report.schema.json > "$tmp/schema"
jq '[.records[].mutant]' "$tmp/import" > "$tmp/records"
python3 -m jsonschema -i "$tmp/records" "$tmp/schema"
jq -se '([.[0].crates[].survivors[] | del(.path,.line,.public)] ==
  [.[1].records[] | {id} + .mutant])' "$source_file" "$tmp/import"
for edit in '.summary.mutants.survived+=1' '.crates[].survivors[].id="duplicate"' '.crates[0].mutants.survived+=1'; do
  if jq "$edit" "$source_file" | jq -e -f scripts/import-triage.jq >/dev/null 2>&1; then exit 1; fi
done
