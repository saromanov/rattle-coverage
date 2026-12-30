# Rattle verification coverage report v0.5

This working draft defines one JSON document per crate, revision and build configuration.
The [schema](report.schema.json) uses [JSON Schema Draft 2020-12](https://json-schema.org/draft/2020-12).
The report version evolves independently of the schema dialect.
The schema accepts versions `"0.4"` and `"0.5"`. The optional `always` field
in verification results and the optional `replay` section are available in v0.5.

## Document structure

| Field | Contents | Required |
| --- | --- | --- |
| `version` | Report format version | Yes |
| `build` | Repository, revision, crate, target, features, scope, test inclusion and toolchain | Unless review is the sole evidence section |
| `functions` | Function IDs mapped to source paths and lines | Unless review is the sole evidence section |
| `verification` | Crate verdict, inventory, trust assumptions and per-function results | Optional |
| `implementation` | Mutations of function bodies | Optional |
| `contract` | Mutations of specifications | Optional |
| `review` | Findings relative to a base revision | Optional |
| `replay` | Cases that reached each rule and changed responses | Optional |

Include at least one optional section. `build` and `functions` may both be omitted
only when `review` is the sole evidence section. If `verification`,
`implementation`, `contract`, `replay`, `build` or `functions` is present, both `build`
and `functions` are required. See the [combined report](examples/head.json)
and the [replay example](examples/replay.json).
Validate each document against the schema, then run [check.jq](scripts/check.jq)
to check function references when functions are present, complete inventories,
evidence for checked survivors, replay count ordering and review repository and head consistency.
Other rules below, including identifier stability, remain the responsibility of producers.

## Writing and merging reports

- Emit `version` as the string `"0.5"` for this draft and include at least one evidence section. Omission means unavailable.
  Reject duplicate JSON keys during parsing. Use immutable revision and
  toolchain identifiers, sorted enabled features, and a target identifying
  the executable when scope is reachable. Use repository-relative paths and
  one-based lines. Include all relevant build flags in the toolchain identity.
- Key functions by fully qualified crate path including impl/trait context.
  Disambiguate collisions deterministically. Keep line numbers out of keys.
  Renames are unmatched unless a separate mapping establishes identity.
- A producer may emit only its own section and referenced functions. Merge
  only identical version and build objects. Union function maps, reject
  conflicting locations or differing copies of the same section, then
  revalidate. Never add counts from overlapping reports. A complete inventory
  must enumerate exactly the scoped functions, including excluded ones.
- Record producer name and version. Resolve artifact references relative to
  the CI artifact bundle. Keep original verdicts available for inspection.
  Validation checks claims for consistency. It cannot authenticate evidence.

## Reading the evidence

**Verification.** A checked verdict refers to the crate theorem. Populate
proved only with guarantees established for this build by evidence attributable
to that function. A successful crate build alone cannot populate these rows.
Use an empty proved list for skipped proofs, exclusions or unavailable mappings.
Missing membership means no recorded proof. Never infer a counterexample.
Requires and ensures hold individual source clauses, including unproved ones.
The optional `always` list holds declared clauses such as `always io`, which
states what holds after each system call. Omission means unrecorded and `[]`
means known empty. These declarations are outside `proved` and all proof counts.
The ensures flag means all explicit postconditions were proved. Count total
towards never_panics. Rows overlap. Divide each count by the complete scoped
inventory only for checked builds. An empty inventory gives no percentage.
For axioms, assumptions and exclusions, omission means unknown and [] means
known empty. Review changes in these lists before interpreting proof deltas.

**Implementation and contract mutations.** Keep separate runs. Use a stable
mutant key built from function, semantic site, operator and replacement.
Profile identifies operator set, proof repair strategy, downstream targets,
timeouts and other run settings. Control runs the original under that profile.
A failed or missing control invalidates scoring. Trial includes .dev runs.
Checked survivors require their own verdict artifact. Rejected means proof
rejection, which may reflect body-specific proof scripts. Survived means
the selected checks passed. Neither outcome establishes intent or equivalence.

For each comparable run report rejected / (rejected + survived), alongside
raw counts for compile_error, timeout, error and skipped. A zero denominator
is undefined. Never pool modes or extrapolate incremental results to a crate.
For example, 1,140 rejected and 82 survivors give 1,140/1,222, with 11
compile failures reported separately. A surviving deleted postcondition may
still matter to external callers. Weakening a precondition can make the
implementation harder to prove. Preserve the operator and actual edit.

### Replay counts

`replay` names the `producer` and the `baseline` run or revision used for
comparison. Its `rules` object maps each reported rule ID to one row.
Describe the inputs and counting unit in `case_set` and the condition that
triggers the rule in `reached_when`.

- `cases` counts the cases in that set.
- `reached` counts cases that triggered the rule in the reported build.
- `changed` counts those reached cases whose full response differs from the
  baseline for the same input. A different reason alone counts.

Count each case at most once per rule. An absent row means unreported.
An explicit zero records a measurement. The schema accepts integers from
0 through 2^53 minus 1 for exact comparison in jq. Run `scripts/check.jq`
after schema validation to enforce `changed <= reached <= cases`.

In the [synthetic example](examples/replay.json), both codes are known.
The unknown-code rule never fires. SAVE still gives the same discount.
Both revisions reject OLD, but the reason changes from `invalid` to `expired`.
These counts are separate from proof coverage, mutation totals and
individual witnesses. The sample diff ignores them.

### Mutation triage and proof follow-up

Both mutation sections accept optional per-mutant `triage` and
`proof_followup` objects. Keep the original `outcome` unchanged. The diff ignores both objects
when matching transitions. Neither changes verification counts.

`triage.classification` records a reviewer's assessment.

| Value | Meaning |
| --- | --- |
| `intended` | The behavior is deliberately outside the stated guarantee. |
| `equivalent` | Review found no observable difference in scope. This is not a proof of equivalence. |
| `specification_gap` | The reviewer identified a missing intended guarantee. |
| `needs_review` | Review has started but the decision is pending. |

Omit triage for an unreviewed mutation. Optional `reason` and `comment`
are nonempty strings. Producers may use their own reason codes, including
`same_result`, `unreachable_code` and `outside_stated_claim`. Do not carry
labels forward on a run-local ID alone.

Only an original `rejected` outcome can have a `proof_followup`. Record
the checker name and version in `checker`, an evidence reference relative
to the bundle in `artifact`, and exactly one `result` below.

| Result | Evidence needed |
| --- | --- |
| `inconclusive` | A follow-up was attempted but did not settle the question. |
| `contract_violation` | A validated counterexample satisfying the preconditions and violating the contract, or a checked proof of violation. |
| `verified_after_repair` | A checked verdict for the same mutant with only proof changes. Keep the specification, assumptions and build scope fixed. |

An unchanged count of admitted answer exports does not establish that the
theorem check passed. Restoring the original implementation is not a proof
repair of the same mutant and does not justify `verified_after_repair`.

Omission means no follow-up reported. A failed proof or a failed repair alone
cannot establish a violation. If the contract itself was mutated, hold that
mutated contract fixed for the follow-up. The schema validates the presence
of references, not the contents of the evidence. Report rejection rates as
sensitivity to the original checks, never as the fraction of defects ruled
out by the specification. See the [examples](examples/triage/README.md).

**Review.** Attach diff-based observations to the exact base revision.
An adapter for rattle-review could emit this section alone. Source edits are
review prompts. Semantic implication requires independent evidence.

### Review findings

A `review` object requires nonempty `producer`, `base`, `repository`, `head`
and a `findings` array. `base` and `head` identify the compared revisions and
`repository` identifies the repository, so a review-only report needs no build.
When both `build` and `review` are present, `review.repository` must equal
`build.repository` and `review.head` must equal `build.revision`.

Review-only reports omit `build` and `functions`. That shape is allowed only when
`review` is the sole evidence section. A report with `build` or `functions` must
include both. The same applies to reports containing `verification`,
`implementation`, `contract` or `replay`.

Each entry in `review.findings` requires nonempty `rule`, `message` and `path`,
a one-based `line`, and `side`. `side` is `base` or `head` and identifies which
revision `path` and `line` refer to.

Optional fields describe the change for a reader:

| Field | Meaning |
| --- | --- |
| `kind` | `weaker`, `unknown`, `note` or `added`. Display metadata. |
| `before` | Nonempty excerpt of the earlier text. |
| `after` | Nonempty excerpt of the later text. |
| `function` | Fully qualified function ID when the finding concerns a function. |
| `clause` | Nonempty clause name when the finding concerns one clause. |
| `witness_artifact` | Relative JSON observation path, permitted only when `build` and `functions` are present. |

When one side has no text, omit that excerpt instead of writing an empty string.
`kind`, `before`, `after`, `side`, `message`, `line` and `witness_artifact` are
not part of finding identity. `clause` is part of finding identity.

### Review comparator

[diff.jq](scripts/diff.jq) compares two review snapshots only when they share
`producer`, `base` and `repository`. Their `head` values and build revisions may
differ. Missing sections or different producers, bases or repositories yield
`review: null`. Use the same review scope and rules for both snapshots. An empty
findings array means the review ran and reported nothing.

Finding identity combines `rule`, the function ID (or `path` when `function` is
absent), and the optional `clause`. Display metadata and witness references do
not participate. Occurrences with the same identity form a multiset instead of
causing an error. Within each identity, occurrences keep their input array
order. The first `min(count_base, count_head)` occurrences pair by position.
Extra base occurrences go to `resolved_findings`, and extra head occurrences go
to `new_findings`. Results are ordered by the lexicographically sorted identity
key, then by occurrence order. As a result, two identical identities in base and
one in head produce one resolved finding; one in base and two in head produce
one new finding.

`unmatched_base` and `unmatched_head` are always `0`: every finding has an
identity and pairs by count. A change to `rule`, function, path or clause
produces a new and resolved pair instead of an unmatched entry. A resolved
finding means the structured observation disappeared. Neither list changes
proof or mutation counts. See the [booking fixture](examples/booking/README.md).

### Intended behavior witnesses

A review finding may include `witness_artifact`, a relative JSON file path
under the directory containing the report. Use simple file names as defined
in the report schema. Bundle the file with the report. The field is permitted
only when `build` and `functions` are present and is rejected in a review-only
report, because a witness repeats the build repository and revision. The source
census remains a separate prototype.

Use [witness.schema.json](witness.schema.json) for each observation.
`subject` repeats the build repository and pinned revision, the finding path
and, when present, its function ID. Use `intent` to identify the independent
reference definition and its version. Change it when the expectation changes.
`scope` identifies the evaluation domain and relevant conditions, including
configuration, numeric semantics and any restrictions. Record how the result
was obtained in `method` (`source-evaluation` or `runtime-test`).

Record `input`, `observed` and independently derived `expected` as JSON values.
A linked finding requires a mismatch. A matching re-evaluation can be kept
as a standalone artifact. Neither outcome changes proof or mutation counts.
The checker validates records and links. It does not execute programs or
authenticate the reference definition.

Run `scripts/witness check REPORT` alongside `scripts/check.jq`. Run
`scripts/witness compare BEFORE AFTER` on two explicit observation files.
Only revision and observed value may vary for a comparable pair. The tool
compares JSON values independently of object key order, preserving array order and
distinguishing booleans from numbers. Numbers use exact decimal
comparison. A change of intent, scope, method, subject identity, input or
expected value yields `{"comparable":false}`. A match covers one input only.

The review diff never reads artifacts and ignores `witness_artifact`. A missing
witness never establishes a fix. See the [worked examples](examples/witnesses/README.md).

## Comparison boundaries

The generator joins clause lines with spaces, collapses horizontal whitespace
and records a named clause as `name: expression`. In checked mode, named
`requires` and `ensures` clauses also require their individual theorem symbol.
For complete checked inventories,
`proved_postconditions` sums the lengths of the ensures lists on rows with
the ensures proof flag. The existing `ensures` count still counts functions.

The sample diff compares matching functions and unordered clause strings.
It compares `always` for a function only when both results contain the field.
A removed postcondition, removed `always` declaration or added precondition
is a `potential_regression`. Other clause changes are `postcondition_added`,
`always_added` or `precondition_removed`. Proof changes use
`proof_loss` when any flag disappears and `proof_gain` otherwise.
For two complete inventories, `removed_functions` lists absent function IDs
and their previous postconditions. Otherwise this field is null.
Formatting edits can appear as removal plus addition. It compares recorded
proof flags only between checked builds. For mutations it reports only matched
rejected-to-survived transitions under matching producer, profile and mode.
An empty transition list covers only matched cases. Null means unavailable
or incomparable. New sites, removed functions, trust changes and review finding
identity changes require separate inspection in this prototype. Do not gate merges
on a composite score.

Before freezing the format, agree on stable compiler function IDs, how AnTT evidence
maps to source clauses, and which proof dependencies a mutation run rebuilds.
