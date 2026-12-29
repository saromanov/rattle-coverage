# Sinapsi SSH gateway mutation reports

These v0.4 fixtures come from the [published Sinapsi SSH gateway benchmark](https://github.com/insalata-fresca/sinapsi-sshgw/tree/c805d419042f2637feb9f7cbd78dbac667958913/benchmarks/rattle-coverage)
and follow the [maintainer's request](https://github.com/anthropics/rattle/issues/355#issuecomment-8097406221).
The benchmark used AI assistance to export the reports and run the original checks.

| Build | Original `rejected` | `contract_violation` | `verified_after_repair` | Follow-up absent |
| --- | ---: | ---: | ---: | ---: |
| [rattle-astra](rattle-astra.json) | 12 | 11 | 0 | 1 |
| [rattle-neon](rattle-neon.json) | 12 | 7 | 1 | 4 |
| [rattle-opus](rattle-opus.json) | 12 | 11 | 0 | 1 |

All 36 original attempts were recorded as `rejected` with the archived
proofs. The 29 contract-violation follow-ups pair a kernel-checked
specification or helper-contract result in [evidence](evidence/) with the
mutant's observed result in the [published mutation ledger](https://github.com/insalata-fresca/sinapsi-sshgw/blob/c805d419042f2637feb9f7cbd78dbac667958913/benchmarks/rattle-stage1-followups/scores/mutation-results.json).
The Neon follow-ups for M05 through M07 check the changed helper's contract.
The six mutants without a reported follow-up omit `proof_followup`.

Neon M12 probes an existing gap: a clean end of input returns status 2.
Its archived proof rejected the mutant. The [rerun record](evidence/m12-repair.json)
and [repair diff](evidence/m12-repair.diff) show the same mutant verifying
after a proof-only repair with the original contract. The report keeps
the rejection, the later verification and the triage label in separate fields.

Resolve `proof_followup.artifact` from this directory. Resolve each
`change` path against the [pinned benchmark source tree](https://github.com/insalata-fresca/sinapsi-sshgw/tree/c805d419042f2637feb9f7cbd78dbac667958913)
and function paths against the source revision named in `build`.

From the repository root, run `bash tests/sinapsi-sshgw.sh` with Bash, jq,
Python 3.9+ and jsonschema. The test checks the recorded reports, evidence
references and [synthetic replay observations](../../witnesses/sinapsi-sshgw/README.md).
Executing the benchmark proofs requires the original toolchain and build inputs.
