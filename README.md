# Verification coverage report 0.1 · working draft

[JSON Schema](report.schema.json) · [Base report](base.json) · [Head report](head.json) · [Consistency checks](check.jq) · [PR comparison](diff.jq)

Proposal for [Rattle #355](https://github.com/anthropics/rattle/issues/355).
One report describes one crate at one revision under one build configuration.
The examples are synthetic. Artifact paths, producers and clauses illustrate the
format. No compiler export or native support by any named tool is assumed.

## Try the PR example

Run in this directory with a Draft 2020-12 validator and jq. The installed
Python jsonschema CLI also works, although deprecated.

```sh
set -e
python3 -m jsonschema -i base.json -i head.json report.schema.json
jq -e -f check.jq base.json head.json
jq -s -f diff.jq base.json head.json
```

Both revisions prove explicit postconditions for 1 of 2 functions. Yet max
loses the clause requiring the result to equal an input. A constant body now
survives a trial. The no-panic count rises from 1 to 2 thanks to parse.
Contract mutation has no baseline, so the comparison returns null.

## Producer agreement

- Emit version 0.1 and at least one section. Omission means unavailable.
  Reject duplicate JSON keys before parsing. Use immutable revision and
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

## Comparison boundaries

The sample diff compares matching functions and unordered clause strings.
Formatting edits can appear as removal plus addition. It compares recorded
proof flags only between checked builds. For mutations it reports only matched
rejected-to-survived transitions under matching producer, profile and mode.
An empty transition list covers only matched cases. Null means unavailable
or incomparable. New sites, removed functions, trust changes and review
findings require separate inspection in this prototype. Do not gate merges
on a composite score.

Before freezing 0.1, agree on stable compiler function IDs, how AnTT evidence
maps to source clauses, and which proof dependencies a mutation run rebuilds.
