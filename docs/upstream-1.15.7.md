# Official source integration / Intégration de la source officielle

FR : La version locale 0.6.0-alpha.1 fusionne Curator 1.15.7 avec le port OctoWoW alpha.3. Ce document décrit les preuves techniques ; il ne constitue pas une validation en jeu.

EN: Local build 0.6.0-alpha.1 merges Curator 1.15.7 with the OctoWoW alpha.3 port. This document records technical evidence, not in-game validation.

## Source

- Official archive: [Curator 1.15.7](https://mediafilez.forgecdn.net/files/9878/630/Curator-1.15.7.zip).
- SHA256: `e29e49bd34f41b184df78743f56a09ca7e17f4822b07d006364da8e64189d58e`.
- Original source base: 1.14.3, SHA256 `e01431a31035665b29fff12d3ec082fa50dda3fb75eb5bd73666a462b73c46de`.
- OctoWoW merge base: `0254d968d2ba77227009ff3727e0c5efbcd8bd41`.
- Official [patch notes](https://www.curator-wow.com/patch-notes) advertise 1.15.8. Its archive was not obtained; this build uses 1.15.7. Vanilla portrait menu hooks remain in place.

## Content and limits / Contenu et limites

239 Lua modules; Paladin, Weapon and Winter Veil cases; sixteen-case pallets; souvenirs; revised talents; winter interfaces; expanded trading payloads and inventory. Existing OctoWoW catalogues, local save seals, reward receipts, catch-up, Vanilla models, optional SoftSpoken and performance adaptations remain.

All 9,686 official media members are packaged without conversion: 1,081 added and 260 updated relative to alpha.3, none removed. The legendary/mythic entrance modules are retained with their original notices. Seasonal visuals, corruption and Hallow’s End systems are included. Actual appearance and model availability depend on the 1.12.1 client and require testing there.

Exclusive Forever-only catalogues and Hardcup remain disabled under the existing OctoWoW catalogue policy. Disabled upstream features, including diamonds, are not activated. Official app/site/Exchange and Battle.net services cannot be reproduced by copying the addon. No claim is made that these external services operate on Vanilla. Existing local trading uses the addon channel.

Les fonctionnalités et événements du client moderne ne deviennent pas automatiquement disponibles dans WoW 1.12.1. Les effets, objectifs saisonniers et échanges réels doivent être vérifiés dans le jeu. Les fenêtres calendaires officielles sont conservées ; un événement peut donc être fermé selon la date.

## Reproduction

Place the pinned official ZIP in `release/upstream/Curator-1.15.7.zip` and the pinned 1.14.3 ZIP beside the repository. Run `tools/upgrade_upstream.py`. It converts both official bases, reads the pinned port through `git archive`, merges into ignored staging, resolves the recorded compatibility conflicts and appends `full-port/LegacyBatch157.lua`. It does not replace the shipped tree automatically. Compare and validate the candidate before copying it to `curator-test`. The older `customize_octo.py` pipeline targets 1.14.3 and must not overwrite this upgrade.

Public regression commands (Python 3.12 with the local Lupa runtime for the first three; Python 3.14 or equivalent for native checks):

```text
python tools/test_upstream_candidate.py --root curator-test
python tools/test_upstream_migration.py
python tools/run_upgrade_regressions.py
python tools/run_upstream_native.py
python tools/test_album_open.py
python tools/test_performance.py
python tools/package_release.py 0.6.0-alpha.1 --media-archive release/upstream/Curator-1.15.7.zip
```

Legacy tests are adapted for deliberate upstream changes: commands defer one frame, edition prices differ, the old Smuggler order talent is removed, inspection transitions are animated and deep inspection flips with the right button. The regression adapter executes zero-delay command timers immediately only for the older behavioral blocks; separate UI/native checks advance the actual timers.

## Evidence / Vérifications

- 239/239 scripts compile in native Lua 5.0.
- Native Lua 5.0 startup, UI commands, three case rewards, pallet credit, souvenir credit, five-case accelerated queue (including bonus-case conservation) and five parallel openings pass with mocked client APIs.
- 34/34 adapted legacy behavioral blocks pass in simulated Lua 5.1, including gifts, local trade, catch-up and cinematic/SoftSpoken paths.
- Synthetic alpha.3 save migration preserves cards, finishes, packs, rubies, cases, keys, receipt sentinel and integrity seal; no player save was read.
- Five minimap interruption/fallback scenarios, inventory cache/invalidation/coalescing tests and private-admin exclusion checks pass in native Lua 5.0.
- Packaging checks the complete TOC, notices, source bytes, media CRC/length and ZIP integrity. Private admin remains excluded.
- Performance audit retains cached reopening and coalesced event paints. Measurements use mocked APIs and Lua instructions, not FPS or real client latency.

Validation en jeu restante : entrées des raretés 5/6, effets des cartes et cadeaux d’hiver, déplacements/retournements, caisses simultanées et lots 5/10/20, objectifs des événements, menus joueurs et échange à deux clients. No GitHub publication is implied by this local build.
