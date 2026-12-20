#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
run() { ./import.sh anthropics/rattle 3237c1496bb7566637d2bacf51c67d8c984d4e56 rattle; }
run < upstream.json | diff -u rattle.json -
python3 -m jsonschema -i rattle.json -i ratwc.json census.schema.json
jq -e '(.totals.ensures|add)==75524 and (.totals.requires|add)==75524 and
  .totals.ensures.equation==17200 and .totals.ensures.absent==38222 and
  (has("verification")|not)' rattle.json
jq -se '((.[0].totals.ensures|add)==7) and ((.[1].functions|length)==8)
  and (.[0].source.revision==.[1].build.revision)' ratwc.json ../../examples/ratwc/report.json
for edit in '.ensures_totals.absent+=1' '.per_example.zlib.requires.absent+=1' \
  '.per_example.zlib.ensures.unknown=0' '.per_example.zlib.ensures.bound=-1'; do
  if jq "$edit" upstream.json | run >/dev/null 2>&1; then exit 1; fi
done
