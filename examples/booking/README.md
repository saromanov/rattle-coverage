# A missing owner constraint

This hand-written example follows [8endit's suggestion in issue #1](https://github.com/saromanov/rattle-coverage/issues/1)
and the [rattle-cover booking example](https://github.com/shbhmrzd/rattle-cover/blob/e597a4d57136dec0cfb1d576610368352ddceefe/examples/booking.rt).
The snapshots represent the same logical file, `src/lib.rt`, at two revisions.

| Revision | Contract | Source review |
| --- | --- | --- |
| Before | [before.rt](before.rt) | [before.json](before.json) |
| After | [after.rt](after.rt) | [after.json](after.json) |

For slot 7, previous owner 4 and proposed owner 9, the hypothetical rejected
result `(7, 9, 0)` satisfies the original rejection clause. The corrected
clause requires `result.1 ≡ owner`, ruling it out. Both bodies return
`(7, 4, 0)` for that input. Only the contract and comments changed.

Run from the repository root.

```sh
jq -s -f scripts/diff.jq examples/booking/before.json examples/booking/after.json
```

Expect one resolved observation for clause `rejected` on `booking::reserve`.
These are illustrative source reviews. Neither Rattle nor an external
analyzer produced the fixtures. The [test](../../tests/review.sh) also
exercises display metadata changes, clause identity, multiset counts and
review-only reports.
