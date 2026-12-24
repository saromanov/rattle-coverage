# Naming Matters · external v0.4 observations

[8endit shared these fixtures in #2](https://github.com/saromanov/rattle-coverage/issues/2#issuecomment-7901735961)
and invited their use for interoperability testing. This snapshot preserves the
[original manifest](https://rattle-index.vencrow.chatgpt.site/witnesses/naming-matters/manifest.json)
and seven observations, with the version marker updated to `0.4` for the current
witness schema. [SHA256SUMS](SHA256SUMS) pins this copy.
The [local manifest](manifest.json) links each observation to its source at
[AnTT algebra pilot revision e8e35b5](https://github.com/pghiasia/antt-linear-algebra/tree/e8e35b523e751548b15d43044d6eaf1bac07a6c9).

The contributor inspected anonymous definitions and calculated reference
answers with exact integer arithmetic. Each operation is a field named
`solution.f`, so the pinned file path identifies the subject without a
`subject.function` ID.

| File | Operation | Observed | Expected |
| --- | --- | --- | --- |
| [01](anon-01.json) | Constant dot product | 0 | 1 |
| [02](anon-02.json) | Projected dot product | 0 | 1 |
| [03](anon-03.json) | Transpose | Input unchanged | Off-diagonal entries swapped |
| [04](anon-04.json) | Trace of identity | 1 | 2 |
| [05](anon-05.json) | Product of two identities | Zero matrix | Identity matrix |
| [06](anon-06.json) | Determinant of zero | 1 | 0 |
| [07](anon-07.json) | Transpose control | Off-diagonal entries swapped | Off-diagonal entries swapped |

Run `bash tests/naming-matters.sh` from the repository root with the
[witness prerequisites](../README.md) and `sha256sum`. The test runs offline.
It validates the recorded data without executing AnTT or replaying proofs.
The six mismatches concern intended behavior. The control matches on one
input. Cases 03 and 07 have different source paths, so they cannot show a
repair across revisions.
The test also recomputes all seven expected values from the integer inputs.
