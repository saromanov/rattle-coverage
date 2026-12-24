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

## Naming Matters observations

[8endit supplied the observations](https://github.com/saromanov/rattle-coverage/issues/2#issuecomment-7901735961)
for interoperability testing. The [fixture directory](examples/witnesses/naming-matters/)
contains the original manifest and seven unchanged JSON documents
(`anon-01.json` through `anon-07.json`). Their inclusion here does not grant
an MIT license to those documents. See the contributor’s permission above
and the [original manifest](https://rattle-index.vencrow.chatgpt.site/witnesses/naming-matters/manifest.json)
for provenance and scope.
