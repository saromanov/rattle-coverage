#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mutations=examples/triage/sinapsi-sshgw
replay=examples/witnesses/sinapsi-sshgw

reports=("$mutations"/rattle-*.json "$replay"/{before,after}.json)
python3 - "${reports[@]}" <<'PY'
import json
import sys
from pathlib import Path

from jsonschema import Draft202012Validator

schema = json.loads(Path("report.schema.json").read_text(encoding="utf-8"))
Draft202012Validator.check_schema(schema)
validator = Draft202012Validator(schema)
for report in sys.argv[1:]:
    validator.validate(json.loads(Path(report).read_text(encoding="utf-8")))
PY
for report in "${reports[@]}"; do
  jq -e -f scripts/check.jq "$report" >/dev/null
done

for arm in rattle-astra rattle-neon rattle-opus; do
  report="$mutations/$arm.json"
  violations=11
  repaired=0
  unreported='["M12"]'
  if [[ $arm == rattle-neon ]]; then
    violations=7
    repaired=1
    unreported='["M01","M02","M03","M04"]'
  fi
  jq -f scripts/triage-summary.jq "$report" |
    jq -e --argjson violations "$violations" --argjson repaired "$repaired" \
      --argjson unreported "$unreported" '
      .implementation.outcomes == {rejected:12} and
      .implementation.rejected_followup ==
        ({contract_violation:$violations, unreported:($unreported|length)} +
         (if $repaired == 1 then {verified_after_repair:1} else {} end))
    ' >/dev/null
  jq -e --argjson unreported "$unreported" '
    [.implementation.mutants[] | select(has("proof_followup") | not) | .operator]
    | sort == $unreported
  ' "$report" >/dev/null
  while IFS= read -r artifact; do
    test -s "$mutations/$artifact"
  done < <(jq -r '.implementation.mutants[].proof_followup.artifact // empty' "$report")
done

jq -e '
  .implementation.mutants["gate_filter::main/M12"] |
  .outcome == "rejected" and
  .proof_followup.result == "verified_after_repair" and
  .proof_followup.artifact == "evidence/m12-repair.json" and
  .triage.classification == "specification_gap"
' "$mutations/rattle-neon.json" >/dev/null
jq -e '[.runs[].verified] == [true,false,true]' "$mutations/evidence/m12-repair.json" >/dev/null
test -s "$mutations/evidence/m12-repair.diff"

scripts/witness check "$replay/before.json" | jq -e '.checked_witnesses == 0' >/dev/null
scripts/witness check "$replay/after.json" | jq -e '.checked_witnesses == 2' >/dev/null
for case in url-query search-pattern; do
  scripts/witness compare "$replay/before-$case.json" "$replay/after-$case.json" |
    jq -e '. == {comparable:true, before:"match", after:"mismatch"}' >/dev/null
done
scripts/diff "$replay/before.json" "$replay/after.json" | jq -e '
  .review |
  ([.new_findings[].clause] | sort) == ["search-pattern","url-query"] and
  .resolved_findings == [] and .unmatched_base == 0 and .unmatched_head == 0
' >/dev/null
