# Third-party notices

The [MIT License](LICENSE) covers original rattle-coverage material.
The following materials retain their upstream terms. None of these files
is required to use the report or witness JSON schemas.

## Apache License 2.0

A copy of the [Apache License 2.0](LICENSES/Apache-2.0.txt) is included.

### rattle-pm

Copyright 2026 Zdgsd

[diagnostic.patch](drafts/v0.3/diagnostic.patch) includes excerpts of
[contract-census at ce7b5e8](https://github.com/Zdgsd/rattle-pm/blob/ce7b5e8764d7d996d4fadbdfa56fa362b44c96b6/contract-census).
The diagnostic change stops contract lookup at the next matched signature.
The [census notes](drafts/v0.3/README.md) identify the scanner, input tree
and changes used to produce the experimental JSON results.

### rattle-cover

[before.rt](examples/booking/before.rt) and [after.rt](examples/booking/after.rt)
adapt the [booking example by shbhmrzd](https://github.com/shbhmrzd/rattle-cover/blob/e597a4d57136dec0cfb1d576610368352ddceefe/examples/booking.rt)
under its [upstream license](https://github.com/shbhmrzd/rattle-cover/blob/e597a4d57136dec0cfb1d576610368352ddceefe/LICENSE).
Both files change the comments and reverse the conditional branches.
The second also adds the owner-preservation condition.

### rattle-foundation/rattle

Copyright 2026 Anthropic PBC

This product includes software developed at Anthropic PBC.
rattle-foundation/rattle is a modified version of Anthropic's Rattle and of
[Open Rattle](https://github.com/openrattleorg/rattle), maintained by its contributors.
See the upstream NOTICE ([preview.1](https://github.com/rattle-foundation/rattle/blob/v0.1.0-preview.1/NOTICE),
[preview.2](https://github.com/rattle-foundation/rattle/blob/v0.1.0-preview.2/NOTICE)).

[report.json](examples/contract-check/report.json) includes excerpts of contracts
and build files of rattle-foundation/rattle at two releases:
[v0.1.0-preview.1](https://github.com/rattle-foundation/rattle/tree/v0.1.0-preview.1) (what was there before)
and [v0.1.0-preview.2](https://github.com/rattle-foundation/rattle/tree/v0.1.0-preview.2).
Both are under the Apache-2.0 license ([preview.1](https://github.com/rattle-foundation/rattle/blob/v0.1.0-preview.1/LICENSE),
[preview.2](https://github.com/rattle-foundation/rattle/blob/v0.1.0-preview.2/LICENSE)).
Long excerpts are shortened.

## Radiolaria P2

Copyright (c) 2026 Andrii Akhtanin

Andrii Akhtanin licenses his contributions to the [P2 fixture](examples/triage/radiolaria-p2/),
its [test](tests/radiolaria-p2.sh) and accompanying documentation under the
[MIT License](LICENSE). For [theorem.stderr](examples/triage/radiolaria-p2/evidence/theorem.stderr),
this grant covers only material he owns in the [original diagnostic](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/B/theorem.stderr),
including the [quoted proof line](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/models/P2/series/A/target/proofs/Lib.antt#L27).
This grant does not extend to the rest of Radiolaria or change the
[research lab license](https://github.com/AAkhtanin/radiolaria-research-lab/blob/2e92ffc607b4c96dea4b49e95605eb223021160e/LICENSE).

The diagnostic is reproduced unchanged. Any third-party material retains
its upstream terms. See the [Rattle license](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/LICENSE),
the [local Apache 2.0 license](LICENSES/Apache-2.0.txt) and the
[Rattle NOTICE](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/NOTICE).

> Rattle
>
> Copyright 2026 Anthropic PBC
>
> This product includes software developed at Anthropic PBC.

## Naming Matters observations

[8endit supplied the observations](https://github.com/saromanov/rattle-coverage/issues/2#issuecomment-7901735961)
for interoperability testing. The [fixture directory](examples/witnesses/naming-matters/)
contains the original manifest and seven unchanged JSON documents
(`anon-01.json` through `anon-07.json`). Their inclusion here does not grant
an MIT license to those documents. See the contributor’s permission above
and the [original manifest](https://rattle-index.vencrow.chatgpt.site/witnesses/naming-matters/manifest.json)
for provenance and scope.

## Sinapsi SSH gateway benchmark fixtures

Copyright (c) 2026 insalata-fresca

The [mutation reports and evidence](examples/triage/sinapsi-sshgw/) and
[synthetic replay reports and evidence](examples/witnesses/sinapsi-sshgw/)
are unchanged copies from the
[published benchmark](https://github.com/insalata-fresca/sinapsi-sshgw/tree/c805d419042f2637feb9f7cbd78dbac667958913/benchmarks/rattle-coverage).
They retain the [upstream MIT license](LICENSES/sinapsi-sshgw-MIT.txt).
