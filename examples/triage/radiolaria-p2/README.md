# P2 · The answer count stays at 13 while the theorem fails

[Reopening a case](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/A/target/src/lib.rt#L29-L43)
must leave the command field at 0. In B a [one-byte edit](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/intentional-error.patch)
sets it to 1 (send). The contract and proof stay fixed.

| Report | Command | Admitted answer exports | Theorem step | Typing |
| --- | ---: | ---: | --- | --- |
| [A](A.json) · control | 0 | 13 | passed | passed |
| [B](B.json) · mutation | 1 | 13 | failed | not run |
| [A2](A2.json) · restoration | 0 | 13 | passed | passed |

Why does the count stay at 13? The failed obligation lives in `proofs`.
The [existing proof](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/A/target/proofs/Lib.antt#L26-L27)
supplies `1 ≡ 1` where the changed body requires `1 ≡ 0`. The
[original diagnostic](evidence/theorem.stderr) names `reopen-returns-clause-silent`.
All three archived `answers` interfaces have the same 13 admitted entries.

## Read the fixture

Run from the repository root with Bash, jq, Python 3 and jsonschema.

```sh
jq -f scripts/triage-summary.jq examples/triage/radiolaria-p2/B.json
bash tests/radiolaria-p2.sh
```

B contributes one `rejected` implementation mutant and one `unreported`
follow-up for that same mutant. A2 restores the original body. No separate
proof follow-up was performed on B, so `proof_followup` is absent.
Only B contains a mutation run. A supplies its passing control.
See [Rattle #355](https://github.com/anthropics/rattle/issues/355#issuecomment-8097406221).

## Evidence

Each revision uses `commit:path` to identify one archived phase. Function
paths start at the lab root. Artifact paths start in this directory.
The partial inventory locates `reopen`. Per-function results remain empty.

[evidence/runs.json](evidence/runs.json) joins the [published counts](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/README.md#L22-L31)
to exit codes and input digests from [A](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/A/record.json),
[B](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/B/record.json) and
[A2](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/A2/record.json).
The [lab archive](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/REPRODUCE.md#L50-L56)
reconstructs B's source from the recorded edit. The diagnostic keeps the
original compiler path. The local test checks the reports and saved evidence
offline without running Rattle. See [provenance](../../../THIRD_PARTY_NOTICES.md#radiolaria-p2).
