# rattle-coverage

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**What did this pull request prove, and which guarantees did it lose?**

A function can still pass verification after someone removes an important
postcondition. Counting functions with proofs can hide that change.
This project proposes a shared JSON format for comparing Rattle builds in CI.

**Draft v0.5** · [Specification](SPECIFICATION.md) · [JSON Schema](report.schema.json) · [Issue #6](https://github.com/saromanov/rattle-coverage/issues/6) · [Discussion in Rattle #355](https://github.com/anthropics/rattle/issues/355)

[Try the determinant and max witnesses](examples/witnesses/README.md) to compare a concrete result with an independent expectation, even without a proof verdict.

[Explore the v0.3 source census prototype](drafts/v0.3/README.md) for the contract-census importer, reproduction steps and limitations.

[Mutation triage in v0.4](examples/triage/README.md) records reviewer labels and follow-up checks separately from the original outcome.

[Radiolaria P2](examples/triage/radiolaria-p2/README.md) shows a proof rejection while the admitted answer count stays unchanged.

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
  "added": [],
  "classification": "potential_regression"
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

## Compare review findings

In the [booking example](examples/booking/README.md), the rejection clause
leaves the owner unspecified. The corrected contract preserves it. Run

```sh
jq -s -f scripts/diff.jq examples/booking/before.json examples/booking/after.json
```

The diff reports one resolved finding and no new findings. Proof counts
remain unavailable. Run `tests/review.sh` with Bash, jq and Python jsonschema
to check the example, review-only reports, finding identity and multiset counts.

The [contract check example](examples/contract-check/README.md) is a real
review-only report: 130 findings between two releases of a compiler. Run
`tests/contract-check.sh` with the same tools to check it.

A review finding requires `rule`, `message`, `path`, `line` and `side`
(`base` or `head`). Optional display metadata includes `kind` (`weaker`,
`unknown`, `note` or `added`), nonempty `before` and `after` excerpts and
`function`. `clause` is optional and participates in finding identity. A
report whose only evidence section is `review` may omit `build` and `functions`;
it identifies the subject with `review.repository`, `review.base` and
`review.head`. When both `build` and `review` are present, the repository and
head must match. `witness_artifact` is allowed only when `build` and `functions`
are present. The comparator matches findings by rule, function ID or path, and
clause. It ignores display metadata, counts duplicate identities as multisets,
and keeps `unmatched_base` and `unmatched_head` at zero.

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

Both modes inventory `always io` declarations in the v0.5 `always` field.
The generator emits `[]` for functions with no such declarations. The diff
compares `always` only when both reports record it for the same function.
These declarations are outside the proof counts and the removed-ensures policy.

### Libraries and contract changes in CI

Pass the crate directory, including a subdirectory of a larger Git checkout.
The generator reads the committed tree and retains repository-relative source
locations. Exactly one of `src/lib.rt` and `src/main.rt` must exist. For a
library the generator inventories the original source, then adds an empty
entry point to a temporary copy for `rattle-run`. The report records this
adapter in the toolchain. This supports standalone crates using the standard
library. It does not resolve a Bazel dependency graph.

```sh
scripts/generate ../Ironwire/crates/request_line ./base
# After committing the contract change in the project
scripts/generate ../Ironwire/crates/request_line ./head
scripts/diff --fail-on-removed-ensures base/report.json head/report.json > changes.json
```

Without the flag, `scripts/diff` prints the JSON comparison and allows
removals. With the flag it still prints the diff and returns 1 for a removed
postcondition, including one on a deleted function. Rewrites and renames can
trigger this policy. It compares text and cannot decide logical implication.
Exit 2 indicates a comparison or input error, including partial inventories
under the policy. Two complete scans can check declarations without proofs.
Only complete checked builds get proof counts.

`tests/contracts.sh` needs Python jsonschema. For the proof integration test, run
`tests/ironwire.sh ../Ironwire` with a local checkout containing
[031334e](https://github.com/chtouroudev-ui/Ironwire/tree/031334e81f3176d8fe7b5959a3b8767972ce0838/crates/request_line),
Rattle and Python jsonschema. The test removes `settled` and its proof in a
temporary clone. Both builds retain 9/9 functions with proved postconditions,
while `proved_postconditions` drops from 18 to 17. It checks the CI exit
status in both directions. The original checkout stays untouched.

The scanner accepts one level of file modules, one free function per
declaration, single-line signatures and named or unnamed contract clauses
starting on separate lines. Clauses may span lines. It skips file modules
marked with a standalone `#[cfg(test)]`. Private functions count. Generated
code and closures are excluded. Methods, other conditional compilation,
item macros, nested clause braces, quoted contract strings and block comments
are unsupported. Review the inventory before relying on counts.

The adapter matches `requires` and `ensures` declarations with generated contract names
in the checked theorem. This is a toolchain-specific heuristic, not a
compiler evidence API. It does not extract axioms or perform mutation tests.
Tested with Rattle `3237c149` and [ratwc at 3f232cf](https://github.com/saromanov/ratwc/tree/3f232cf7384dd2cf896a5c0ff1eeec64779e0c4f).
Run `tests/ratwc.sh ../ratwc` with that checkout and Python jsonschema
installed to exercise both modes and the failure path.

## Contribute

The generator is experimental. If you maintain a verification
or mutation tool, [open an issue](https://github.com/saromanov/rattle-coverage/issues)
with a sample of its output and any fields the format cannot express.

## License

The [MIT License](LICENSE) covers the original specification, JSON schemas,
documentation, scripts and tests in this repository. You can use the schemas
in your own tools and distribute modified copies. Include the copyright and
permission notice when distributing copies or substantial portions.

See [third-party notices](THIRD_PARTY_NOTICES.md) for external fixtures,
adapted examples and upstream source excerpts.
