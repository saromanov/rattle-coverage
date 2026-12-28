#!/usr/bin/env bash
# Offline regression for a proof failure with no change in the answer count.
set -euo pipefail
cd "$(dirname "$0")/.."
root=examples/triage/radiolaria-p2
reports=("$root/A.json" "$root/B.json" "$root/A2.json")

python3 - "$root" <<'PY'
import hashlib
import json
import sys
from pathlib import Path
from jsonschema import Draft202012Validator

root = Path(sys.argv[1])

def unique(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("duplicate JSON key")
    return dict(pairs)

def read(path):
    return json.loads(path.read_bytes(), object_pairs_hook=unique)

schema = read(Path("report.schema.json"))
Draft202012Validator.check_schema(schema)
validator = Draft202012Validator(schema)
evidence = read(root / "evidence/runs.json")
for phase in ("A", "B", "A2"):
    validator.validate(read(root / (phase + ".json")))

# Bind the archived diagnostic to the B record, including its final newline.
expected = "27f0c0a3fd6aa4b8928e368f36ab0b2d5febc93c1866688a1c396d01ed303e1a"
actual = hashlib.sha256((root / "evidence/theorem.stderr").read_bytes()).hexdigest()
if actual != expected or actual != evidence["runs"][1]["diagnostic_sha256"]:
    raise ValueError("P2 diagnostic mismatch")
PY

for report in "${reports[@]}"; do
  jq -e -f scripts/check.jq "$report" >/dev/null
done

jq -se '
  .[0:3] as $reports | .[3] as $e |
  $reports[1].implementation as $run |
  $run.mutants["radik_p2::reopen/return/command/constant-0-to-1"] as $m |
  ($e.runs | map(.phase)) == ["A","B","A2"] and
  ($e.runs | map(.admitted_answer_exports)) == [13,13,13] and
  ($e.runs | map(.exit)) == [{contracts:0,theorem:0,typing:0},
    {contracts:0,theorem:1},{contracts:0,theorem:0,typing:0}] and
  ($e.runs[0].source_sha256 == $e.runs[2].source_sha256) and
  ($e.runs[0].source_sha256 != $e.runs[1].source_sha256) and
  all(range(3); . as $i |
    ("models/P2/series/" + $e.runs[$i].phase) as $dir |
    $e.runs[$i].record == ($dir + "/record.json") and
    $reports[$i].version == "0.4" and
    $reports[$i].build.repository == $e.repository and
    $reports[$i].build.revision == ($e.revision + ":" + $dir) and
    ($reports[$i].build | del(.revision)) == ($reports[0].build | del(.revision)) and
    $reports[$i].functions["radik_p2::reopen"] == {path:($dir + "/target/src/lib.rt"),line:29} and
    $reports[$i].verification.inventory == "partial" and
    $reports[$i].verification.results == {} and
    $reports[$i].verification.artifact == "evidence/runs.json") and
  ($reports | map(.verification.verdict)) == ["checked","failed","checked"] and
  ($reports | map(has("implementation"))) == [false,true,false] and
  $run.control == "passed" and $run.mode == "checked" and ($run.mutants | length) == 1 and
  $m.function == "radik_p2::reopen" and $m.outcome == "rejected" and
  ($m | has("proof_followup") | not) and $m.artifact == "evidence/theorem.stderr"
' "${reports[@]}" "$root/evidence/runs.json" >/dev/null

# Exercise the reader itself. Restoring A in A2 does not repair the proof of B.
jq -c -f scripts/triage-summary.jq "${reports[@]}" |
  jq -se 'length == 3 and .[0].implementation == null and .[2].implementation == null and
    .[1].implementation.outcomes == {rejected:1} and
    .[1].implementation.rejected_followup == {unreported:1}' >/dev/null
