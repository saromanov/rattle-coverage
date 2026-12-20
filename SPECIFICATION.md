# Rattle verification coverage report v0.2

This working draft defines one JSON document per crate, revision and build configuration.
The [schema](report.schema.json) uses [JSON Schema Draft 2020-12](https://json-schema.org/draft/2020-12).
The report version evolves independently of the schema dialect.

## Document structure

| Field | Contents | Required |
| --- | --- | --- |
| `version` | Report format version | Yes |
| `build` | Repository, revision, crate, target, features, scope, test inclusion and toolchain | Yes |
| `functions` | Function IDs mapped to source paths and lines | Yes |
| `verification` | Crate verdict, inventory, trust assumptions and per-function results | Optional |
| `implementation` | Mutations of function bodies | Optional |
| `contract` | Mutations of specifications | Optional |
| `review` | Findings relative to a base revision | Optional |

Include at least one optional section. See the [example report](examples/head.json) for all four sections.
Validate each document against the schema, then run [check.jq](scripts/check.jq)
to check function references, complete inventories and evidence for checked survivors.
Other rules below, including identifier stability, remain the responsibility of producers.

## Writing and merging reports

- Emit `version` as the string `"0.2"` and include at least one evidence section. Omission means unavailable.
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

**Review.** Attach diff-based observations to the exact base revision.
An adapter for rattle-review could emit this section alone. Source edits are
review prompts. Semantic implication requires independent evidence.

### Branch-level review findings (v0.2)

The schema still accepts v0.1 reports. Only v0.2 permits the two new
optional nonempty strings on each `review.findings[]` entry.

| Field | Meaning | Example |
| --- | --- | --- |
| `branch_selector` | Guard identifying the contract branch | `result.2 ≡ 0` |
| `result_projection` | Component the reviewer examined | `result.1` |

Either field can be omitted. For branch comparisons, supply both and use
stable producer-specific spelling. The comparator uses exact string equality
and does not normalize expressions. Use a fully qualified function ID when
available. Otherwise the file path identifies the scope.

[diff.jq](scripts/diff.jq) compares two review snapshots from the same
producer (including version) against the same `review.base`. Missing sections
or different producers or bases yield `review: null`. Use the same review
scope and rules for both snapshots. An empty findings array means the
review ran and reported nothing.

The identity combines rule, function ID (or path), selector and projection.
Line numbers and messages are display metadata. Duplicate identities cause
an error. Entries missing either new field are excluded from matching and
counted in `unmatched_base` and `unmatched_head`. Check those counts before
interpreting the delta, especially when migrating from v0.1.

`new_findings` contains head-only observations and `resolved_findings`
contains base-only observations. Resolved means the structured observation
disappeared. Changes to identifiers or review scope can also cause this.
Neither list changes proof counts. See the [booking fixture](examples/booking/README.md).

## Comparison boundaries

The sample diff compares matching functions and unordered clause strings.
Formatting edits can appear as removal plus addition. It compares recorded
proof flags only between checked builds. For mutations it reports only matched
rejected-to-survived transitions under matching producer, profile and mode.
An empty transition list covers only matched cases. Null means unavailable
or incomparable. New sites, removed functions, trust changes and unstructured review
findings require separate inspection in this prototype. Do not gate merges
on a composite score.

Before freezing 0.2, agree on stable compiler function IDs, how AnTT evidence
maps to source clauses, and which proof dependencies a mutation run rebuilds.
