# Two specifications that admit constant answers

These synthetic snapshots use [before](before/math.txt) and [after](after/math.txt)
as revision roots. The definitions are pseudocode evaluated by inspection.
No Rattle build, AnTT check or upstream execution is claimed.

| Function | What the constant satisfies | Input | Before | After | Independent expectation |
| --- | --- | --- | --- | --- | --- |
| determinant | Multiplicativity, since 1 × 1 = 1 | 2×2 zero matrix | 1 | 0 | Both signed products are zero |
| max | 255 bounds both unsigned bytes from above | 2, 3 | 255 | 3 | The last element of the sorted pair is 3 |

The [before report](before.json) links two mismatches. The [after report](after.json)
has no findings. The two after observations record what happened on re-evaluation.
Without those files, an empty list would tell us nothing about either input.

From the repository root, use Python 3.9+, Python jsonschema with Draft 2020-12
support, Bash and jq.

```sh
dir=examples/witnesses
scripts/witness check "$dir/before.json"
scripts/witness check "$dir/after.json"
scripts/witness compare "$dir/determinant-before.json" "$dir/determinant-after.json"
scripts/witness compare "$dir/max-before.json" "$dir/max-after.json"
jq -s -f scripts/diff.jq "$dir/before.json" "$dir/after.json"
bash tests/witness.sh
```

Both explicit comparisons return
`{"comparable": true, "before": "mismatch", "after": "match"}`.
The review diff reports two resolved findings, no new findings and zero
unmatched counts. Proof and mutation summaries remain unavailable. These examples follow
[issue #2](https://github.com/saromanov/rattle-coverage/issues/2).

See also the [seven external Naming Matters observations](naming-matters/README.md).
The [Sinapsi SSH gateway replay fixtures](sinapsi-sshgw/README.md) show two
comparable observations changing from match to mismatch.
