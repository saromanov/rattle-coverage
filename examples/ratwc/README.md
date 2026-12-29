# ratwc verification coverage

[Generated report](report.json) · [Source at 3f232cf](https://github.com/saromanov/ratwc/tree/3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f)

The release build passed verification. The generator counted eight named
free functions in three source files, including private functions. It
excluded closures, generated implementations and dependencies.

| Recorded guarantee | Functions |
| --- | ---: |
| Explicit proved postcondition | 1/8 |
| No panic, including total functions | 1/8 |
| Totality | 1/8 |

All three rows refer to [kernel::matching](https://github.com/saromanov/ratwc/blob/3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f/src/kernel.rt#L7-L14).
Given at least 64 bytes, the function terminates without panicking.
For each of the first 64 bytes, the corresponding output bit is set
exactly when the byte equals the requested value.
The [AnTT proof](https://github.com/saromanov/ratwc/blob/3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f/proofs/Lib.antt)
addresses this mask calculation. The distinction matters for a word counter.
The report makes no claim about end-to-end Unicode handling or file I/O.

The generator matches source declarations to names in the checked theorem.
This heuristic depends on the toolchain. A manual review agreed on the
function inventory, clauses and guarantees. No mutation runs or axiom
inventory are included.

## Reproduce the report

From the repository root, use the [generator prerequisites](../../README.md#generate-a-report-from-a-rattle-project)
and Rattle built from `3237c1496bb7566637d2bacf51c67d8c984d4e56`.

```sh
git clone https://github.com/saromanov/ratwc.git ratwc-source
git -C ratwc-source checkout --detach 3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f
scripts/generate ratwc-source ratwc-output ratwc
jq -e -f scripts/check.jq ratwc-output/report.json
scripts/diff examples/ratwc/report.json ratwc-output/report.json
```

The recorded report uses format v0.4. The current generator emits v0.5 with
an empty `always` list for each function in this crate.

The JSON references `ratwc.verdict` relative to the generated output bundle.
The repository includes only the report. The generator creates the executable
locally and compares it byte for byte with that build's output. Temporary
source paths can differ across builds, so executable hashes can vary.
