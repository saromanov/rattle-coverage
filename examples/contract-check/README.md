# A real report with nothing but a review

[Report](report.json) · [The check that found it](https://github.com/rattle-foundation/rattle/blob/de10aa172b8639e5ec5225a108c56afc85c26089/.github/scripts/contracts.py)

The contract check of [rattle-foundation/rattle](https://github.com/rattle-foundation/rattle)
reads two revisions as text and lists what changed in contracts, marks,
specifications and proof switches. This report compares two published releases,
`v0.1.0-preview.1` and `v0.1.0-preview.2`, across every crate of the
repository. The check knows no target, features or toolchain, so there is no
`build` and no `functions`.

| Kind | Findings |
| --- | ---: |
| `weaker` | 9 |
| `unknown` | 2 |
| `note` | 92 |
| `added` | 27 |

## What makes it useful as a fixture

- 23 of the 130 findings have no `function`. Most are about a build file or a
  specification, such as a program that is built without a proof.
- One finding points into the base: a test target that is gone in the head.
- 112 findings have an identity of their own. The other 18 share theirs with
  another one, so they exercise the pairing by count. The check doesn't know
  the type of a method yet, and two clauses without a name in one function
  look the same.
- `before` and `after` are excerpts. Long ones are cut to the part that differs.

A `weaker` finding is a question for a reviewer and not a verdict. Here, for
example, functions of `std::process` are marked `unconfined` now, and
their crate lists more parts without a proof.

## How it was made

The check itself still prints a Markdown table. The report was converted from
its findings, one to one, with crate and module added to each function name.
To see the table:

```sh
git clone https://github.com/rattle-foundation/rattle
cd rattle
git checkout de10aa172b8639e5ec5225a108c56afc85c26089
python3 .github/scripts/contracts.py --base v0.1.0-preview.1 --head v0.1.0-preview.2
```
