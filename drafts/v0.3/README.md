# Source census integration · v0.3 proposal

[Discussion](https://github.com/anthropics/rattle/issues/355#issuecomment-7893071359) ·
[Scanner](https://github.com/Zdgsd/rattle-pm/blob/ce7b5e8764d7d996d4fadbdfa56fa362b44c96b6/contract-census) ·
[Input](upstream.json) · [Imported data](rattle.json) · [Schema](census.schema.json)

## Reproduction

Run from this directory on Linux with Python 3, Python jsonschema, jq, Git,
Bash, GNU sed and patch. Use a clean checkout preserving symbolic links.
The scan root is the rattle subdirectory, not the entire repository.
The fixture changes only the absolute tree label to a relative path.

```sh
lab=$(mktemp -d)
git clone https://github.com/Zdgsd/rattle-pm.git "$lab/pm"
git -C "$lab/pm" checkout --detach ce7b5e8764d7d996d4fadbdfa56fa362b44c96b6
git clone https://github.com/anthropics/rattle.git "$lab/upstream"
git -C "$lab/upstream" checkout --detach 3237c1496bb7566637d2bacf51c67d8c984d4e56
./reproduce.sh "$lab/pm/contract-census" "$lab/upstream/rattle"
```

For a quick offline import and validation, run the following commands.

```sh
./import.sh anthropics/rattle 3237c1496bb7566637d2bacf51c67d8c984d4e56 rattle < upstream.json
./test.sh
```

## What was measured

All 8,002 .rt paths were checked against Git tree 2000144385f657df9884c1502f07d23242dbbdf6
including 359 symlinks. The library directory has 1,262 paths. The scanner's
`(library)` label instead groups every path outside an examples directory,
including compiler and test sources. It accounts for 72,403 matches.

| Independent run | Equation | Implication | Predicate | Bound | Absent | Matches |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 17,200 | 2,304 | 15,820 | 1,978 | 38,222 | 75,524 |
| Stop at next signature match | 10,515 | 1,673 | 9,854 | 852 | 52,630 | 75,524 |
| Original, regular files only | 15,432 | 2,230 | 14,711 | 1,897 | 35,961 | 70,231 |

The last two rows isolate different effects. Do not combine their differences.
[Diagnostic patch](diagnostic.patch) · [Results](sensitivity.json)

- Lines 40–62 match a function name followed by an opening parenthesis.
  The lookup for each side extends to the end of the file. For example,
  `fn first() {} fn second() ensures { result ≡ 1 } { 1 }` yields two equations.
  Restricting lookup to the next matched signature removes 14,408 nonempty
  assignments. This experiment still misses generics and can match comments.
- Only the first anonymous block on each side is selected. Both
  [booking files](../../examples/booking) have named clauses and are
  reported absent. On [ratwc/src](ratwc.json), the scanner misses
  `count<R: Read>`, so it sees seven matches versus eight functions in the
  [checked report](../../examples/ratwc/report.json). Scanning a dirty working
  directory also includes untracked copies under build caches.
- After stripping some binders, any occurrence of ≡ wins over → and bounds.
  The quantified matching clause is therefore classified as an equation.
  This does not establish logical strength or support by a mutation checker.
  Read errors are silently skipped by the upstream scanner.

## Integration decision

Keep this tree-wide source census alongside v0.2 reports. A single build
cannot represent this input faithfully. The importer records the producer
revision, source repository, revision and relative root supplied by the
caller. Use only the pinned producer. Its JSON alone cannot prove provenance.
The importer checks group totals, recomputes both sides and rejects unknown
shapes, negative counts and inconsistent sums. Missing categories inside a
reported group become zero. A missing census means unavailable.

CI may link a census to a build by repository and revision, displaying the
scan root and counting unit separately. Never join these aggregates to
function IDs or include them in proof rates, review findings or mutation
scores. Keep v0.2 readers and producers unchanged during evaluation.

For a function-level export, ask for a scoped parser with stable declaration
IDs, source ranges, all named and anonymous clauses, explicit skipped files
and a documented symlink policy. Record multiple syntactic features per
clause. Actual applicability needs a checker result with a reason for skips.
