# rattle-coverage

**What did this pull request prove, and which guarantees did it lose?**

A function can still pass verification after someone removes an important
postcondition. Counting functions with proofs can hide that change.
This project proposes a shared JSON format for comparing Rattle builds in CI.

**Draft v0.1** · [Specification](SPECIFICATION.md) · [JSON Schema](report.schema.json) · [Discussion in Rattle #355](https://github.com/anthropics/rattle/issues/355)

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

## Check a report

From the repository root, run the consistency checks on both examples.

```sh
jq -e -f scripts/check.jq examples/base.json examples/head.json
```

Expect one `true` per file. This checks references and evidence across fields.
For a full structural check, also validate each file against
[report.schema.json](report.schema.json) with a compatible JSON Schema validator.

## Contribute

This repository contains a format proposal and example scripts. It does
not yet collect evidence from Rattle or AnTT. If you maintain a verification
or mutation tool, [open an issue](https://github.com/saromanov/rattle-coverage/issues)
with a sample of its output and any fields the format cannot express.
