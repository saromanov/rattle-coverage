# Reviewing mutation results

Run from the repository root with jq, Bash and Python jsonschema.

```sh
scripts/diff examples/triage/base.json examples/triage/head.json
jq -f scripts/triage-summary.jq examples/triage/repair.json
tests/triage.sh
```

The max pair illustrates a rejected-to-survived transition. The separate
[repair example](repair.json) models a wrapper that returns the wrong exit
status. Its archived proof failed, but a repaired proof checked with the
same specification. Both the original rejection and the repair result remain
visible. These three examples and their artifact references are synthetic.
See the [field definitions](../../SPECIFICATION.md#mutation-triage-and-proof-follow-up).

The [Sinapsi SSH gateway fixtures](sinapsi-sshgw/README.md) show original
rejections, independent follow-ups and unreported follow-ups in published runs.

## External interoperability check

[Socialpranker's pinned labels](https://github.com/Socialpranker/rattle-explain/blob/ebc4e7179dd254b82039050b35399227921980ad/docs/rattle-examples-triage.json)
cover 82 implementation survivors in a run across 13 crates. The author
used Claude and source inspection with some Python models. No mutants were
rebuilt for labeling or for this import.

```sh
input=$(mktemp)
curl -fsSL https://raw.githubusercontent.com/Socialpranker/rattle-explain/ebc4e7179dd254b82039050b35399227921980ad/docs/rattle-examples-triage.json -o "$input"
tests/triage.sh "$input"
jq -f scripts/import-triage.jq "$input" | jq .summary
```

Expected counts are 50 intended, 16 equivalent and 16 specification gaps.
The importer keeps the run, method, source locations and original labels.
IDs identify an artifact and index within that run. Use the export as a
collection of mutant records. It lacks per-build control data and individual
verdict files, so it cannot establish a full checked run. The test validates
all 82 objects against the report schema's shared mutant definition and
checks the records against their source, including all seven reason codes.

## A rejection with the answer count unchanged

[Radiolaria P2](radiolaria-p2/) records a one-byte edit, the original proof
diagnostic and the restored run. Run `bash tests/radiolaria-p2.sh` to check
how the reader reports a rejection without a separate proof follow-up.
