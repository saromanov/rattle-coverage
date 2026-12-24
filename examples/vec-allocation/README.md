# Same capacity, different allocator requests

[Issue #1469](https://github.com/anthropics/rattle/issues/1469) proposes a
contract for the calls made to an allocator. This synthetic example isolates
why even exact capacity alone cannot establish that contract.

For eight four-byte elements both versions return an empty vector with capacity
eight. Reading the [before](before/vec.txt) and [after](after/vec.txt)
pseudocode gives the following ordered request sizes.

| Revision | Requests (bytes) | Total requested | Live at return |
|---|---|---:|---:|
| Before | 32 | 32 | 32 |
| After | 16, 32 | 48 | 32 |

The temporary is freed before the second allocation. Freeing it does not
subtract from cumulative requests. The expectation comes from the proposed
one-call rule for positive n, assuming success and no overflow. A zero-byte
request would need its own case with an empty trace.

Run from the repository root with Python jsonschema and jq.

```sh
d=examples/vec-allocation
scripts/witness check "$d/before.json"
scripts/witness check "$d/after.json"
scripts/witness compare "$d/before-observation.json" "$d/after-observation.json"
jq -s -f scripts/diff.jq "$d/before.json" "$d/after.json"
```

The explicit comparison returns `{"comparable":true,"before":"match","after":"mismatch"}`.
The review diff lists one new finding and no resolved findings, with both
unmatched counts zero. The CLI validates the
manually recorded observations and compares them. It does not execute the
pseudocode. Proof coverage stays null. This illustrates a review check for
one input and makes no claim about the actual Rattle allocator or a proof
for all n.
