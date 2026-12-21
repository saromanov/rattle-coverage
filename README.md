# rattle-coverage

**What did this pull request prove, and which guarantees did it lose?**

A function can still pass verification after someone removes an important
postcondition. Counting functions with proofs can hide that change.
This project proposes a shared JSON format for comparing Rattle builds in CI.

**Draft v0.3** · [Specification](SPECIFICATION.md) · [JSON Schema](report.schema.json) · [Discussion in Rattle #355](https://github.com/anthropics/rattle/issues/355)

[Try the determinant and max witnesses](examples/witnesses/README.md) to compare a concrete result with an independent expectation, even without a proof verdict.

[Explore the v0.3 source census prototype](drafts/v0.3/README.md) for the contract-census importer, reproduction steps and limitations.

## Try the example

You only need Git and `jq` for this walkthrough. On Ubuntu or Debian, install
them with `sudo apt install git jq`. The two reports are synthetic, so you
can run the comparison without installing Rattle.

```sh
git clone https://github.com/saromanov/rattle-coverage.git
cd rattle-coverage
jq -s -f scripts/diff.jq examples/base.json examples/head.json
```

The [base report](examples/base.json) describes the build before the change.
The [head report](examples/head.json) describes the proposed revision.
Both report proved postconditions for **1 of 2 functions**. Look at the
first entry in `changes` to see what the count misses.

```json
{
  "function": "math::max",
  "field": "ensures",
  "removed": ["result == a || result == b"],
  "added": []
}
```

For inputs 2 and 3, the old contract required 3. The remaining clauses
allow any result at least as large as both inputs, including 4.
A mutation that always returns the largest integer now survives a trial.
Meanwhile, `math::parse` gains a recorded no-panic guarantee.

The comparison returns `"contract": null` because the base report has no
contract mutation run. There is no baseline for that comparison.

## What the report captures

| Evidence | Question for reviewers |
| --- | --- |
| Verification | Which guarantees were proved for this build, and under which assumptions? |
| Implementation mutations | Which changes to function bodies still pass the selected checks? |
| Contract mutations | Which edits to the specification still let the selected proofs pass? |

Tools can contribute these sections independently. An optional `review`
section records findings about a specific diff. The comparison script flags
textual changes for review. It cannot determine whether two clauses are
logically equivalent.

## Compare branch-level review findings

In the [booking example](examples/booking/README.md), the rejection clause
leaves the owner unspecified. The corrected contract preserves it. Run

```sh
jq -s -f scripts/diff.jq examples/booking/before.json examples/booking/after.json
```

The diff reports one resolved finding and no new findings. Proof counts
remain unavailable. Run `tests/review.sh` with Bash, jq and Python jsonschema
to check the example and compatibility with v0.1.

## Check a report

From the repository root, run the consistency checks on both examples.

```sh
jq -e -f scripts/check.jq examples/base.json examples/head.json
```

Expect one `true` per file. This checks references and evidence across fields.
For a full structural check, also validate each file against
[report.schema.json](report.schema.json) with a compatible JSON Schema validator.


## Generate a report from a Rattle project

See the [ratwc example](examples/ratwc/README.md) and its [generated JSON](examples/ratwc/report.json) for a real checked build.

The experimental [generator](scripts/generate) builds the committed Git
`HEAD` in isolation. Uncommitted edits are excluded. Use a new output
directory for each run. On Linux x86-64 it needs Bash, Git, GNU awk, jq,
tar, file, GNU core utilities and a Rattle installation with `rattle-run`
and `UPSTREAM_COMMIT` under `$RATTLE_HOME` (default `~/.rattle`).

```sh
scripts/generate ../ratwc ./coverage ratwc
jq '.verification.results["ratwc::kernel::matching"]' coverage/report.json
```

The last argument defaults to the project directory name. The generator
runs a fresh `--proved --release --build-only` build and compares the output
with the verdict byte for byte. Keep the verdict alongside the JSON.
A build or mapping failure exits nonzero. Use
`scripts/generate --scan ../ratwc ./scan ratwc` without Rattle to collect
declarations only. This sets the verdict to `skipped` and leaves every
`proved` array empty.

The adapter targets simple `src/main.rt` crates with one level of file
modules, one named free function per declaration, single-line signatures
and separate single-line contract clauses. It counts private functions,
excludes generated code and closures, and assumes no features or tests.
Methods, conditional compilation, macros generating items, block comments
and complex syntax are outside its scope. The line scanner can reject or
misread unsupported layouts. Review the inventory before relying on counts.

The adapter matches explicit declarations with generated contract names
in the checked theorem. This is a toolchain-specific heuristic, not a
compiler evidence API. It does not extract axioms or perform mutation tests.
Tested with Rattle `3237c149` and [ratwc at 3f232cf](https://github.com/saromanov/ratwc/tree/3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f).
Run `tests/ratwc.sh ../ratwc` with that checkout and Python jsonschema
installed to exercise both modes and the failure path.

## Contribute

The generator is experimental. If you maintain a verification
or mutation tool, [open an issue](https://github.com/saromanov/rattle-coverage/issues)
with a sample of its output and any fields the format cannot express.
