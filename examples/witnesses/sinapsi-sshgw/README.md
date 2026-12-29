# Sinapsi SSH gateway synthetic replay

These v0.4 fixtures come from the [published Sinapsi SSH gateway benchmark](https://github.com/insalata-fresca/sinapsi-sshgw/tree/c805d419042f2637feb9f7cbd78dbac667958913/benchmarks/rattle-coverage).
They record two synthetic read-only requests before and after rule change D4.
Both requests were expected to remain allowed. The [before report](before.json)
contains no findings. The [after report](after.json) links the two observations
where the filter refused the request.

| Case | Before D4 | After D4 |
| --- | --- | --- |
| URL query | [Match](before-url-query.json) | [Mismatch](after-url-query.json) |
| Search pattern | [Match](before-search-pattern.json) | [Mismatch](after-search-pattern.json) |

The [published build record](d3-d4-builds.json) records successful verification
for both builds. The witnesses record the runtime result against the same
expectation. They carry only the synthetic observations.

Run `bash tests/sinapsi-sshgw.sh` from the repository root to check the reports,
resolve the linked witnesses and compare both before/after pairs. Each pair
returns `{"comparable": true, "before": "match", "after": "mismatch"}`.
Reproducing the runtime and proof results requires the original benchmark
toolchain and build inputs.
