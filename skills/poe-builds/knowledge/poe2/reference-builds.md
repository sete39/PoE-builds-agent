---
game: poe2
game_version: "0.5"
last_verified: 2026-12-06
sources:
  - Official forum build threads, https://www.pathofexile.com/forum (PoE1 class forums; PoE2 Builds forum 2216), collected 2026-12-06
  - poe-vault.com build guides (PoE1 only; its PoE2 guide pages failed to render), collected 2026-12-06
  - Each build's own pobb.in page (code and the author's numbers); numbers here recalculated by the engine (PoB-PoE2 0.23.1)
note: Showcase builds chosen by their authors to post, so they lean well-geared. Authors' own configs (charges, ailments, custom mods) are kept; the audit columns show how much those assumptions add. Re-collect each league.
---

# PoE2 reference builds (community, engine-checked)

14 publicly posted builds, each loaded into the engine. Use this file for two things:

1. **Reference for a new build** (`workflows/create-build.md` step 2): find a build in the same
   archetype (same damage type, hit or DoT, attack or spell), then `poe-agent pob load <pobb link>`
   **one or two of them** (not the list) and read its gear, links, tree areas and audit. Credit the
   author when you use their build.
2. **Sanity check for numbers**: the table below is what real endgame builds reach in PoB with
   their authors' configs. A level 90+ build of yours far under the 25th percentile needs a
   reason (budget, SSF, a defence-first goal) or more work.

How the numbers were made: each code was loaded into the pinned PoB, then `pob stats`,
`pob audit` (boss presets, assumptions), `pob underbuilt` and `pob validate`. "Main skill not
representative" means the saved main skill isn't the build's damage (triggers, autobombers,
minion builds whose main group is an aura); its pobb.in page shows the same small number, so
it's excluded from the percentiles. Old tree versions (3_27–3_29 / older PoE2) were recalculated
on current data, so they can differ from what the author saw.

**The PoE2 sample is small** (forum posts with a PoB link are rare for 0.5), so treat the
percentiles as a rough range, not a benchmark. Minion, crossbow and DoT builds are missing.

<!-- generated from 14 builds; representative level 90+: 8 -->

### Observed: community endgame builds (level 90+)

Sample: 8 builds whose PoB DPS the engine reproduces (within -35%/+50% of the number on their pobb.in page) and whose main skill shows real damage (≥0.1M). Values are the authors' own configs, recalculated by the pinned PoB.

| Stat | 25th pct | Median | 75th pct |
|---|---|---|---|
| DPS, Pinnacle preset (authors' config) | 1.1M | 1.6M | 11.4M |
| DPS, Uber preset | 0.3M | 0.5M | 3.4M |
| PoB TotalEHP | 16k | 20k | 26k |
| Life + ES | 2029 | 2352 | 3968 |
| Physical max hit | 4k | 5k | 8k |
| Lowest elemental max hit | 14k | 16k | 29k |
| Chaos max hit | 8k | 11k | 19k |

## Builds by archetype


### dot/ailment

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 81 Crit Poisonburst Arrow Pathfinder [PoE 2]](https://pobb.in/ML9fXTvv6aze) | 81 | 0_5 | (9k, main skill not representative) | – | 10k | 1783/79 | 3k / 10k | [forum](https://www.pathofexile.com/forum/view-thread/3951132), PussyPicasso#6454 |

### melee/attack

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 100 Crit Flicker Strike Amazon [PoE 2]](https://pobb.in/cfGX8dxpObcW) | 100 | 0_5 | 11.4M | 3.4M | 26k | 2235/119 | 3k / 10k | [forum](https://www.pathofexile.com/forum/view-thread/3985106), Jeff_Sixsmith#3573 |
| [Level 95 Crit His Scattering Calamity Titan [PoE 2]](https://pobb.in/-zasbQAOwuvq) | 95 | 0_5 | 1.1M | 0.3M | 13k | 1872/0 | 6k / 21k | [forum](https://www.pathofexile.com/forum/view-thread/3980267), wishdropper#0634 |
| [Level 95 Hybrid Crit Whirling Assault Martial Artist [PoE 2]](https://pobb.in/vdObLGtT-Fx1) | 95 | 0_5 | (0.2M, main skill not representative) | – | 91k | 1772/4156 | 6k / 22k | [forum](https://www.pathofexile.com/forum/view-thread/3957207), wishdropper#0634 |
| [Level 91 Hammer of the Gods Gemling Legionnaire [PoE 2]](https://pobb.in/0xY0JOUcxiQ7) | 91 | 0_5 | (94k, main skill not representative) | – | 25k | 4301/0 | 6k / 17k | [forum](https://www.pathofexile.com/forum/view-thread/3955734), TuskDeluxe#4953 |
| [Level 95 Crater Smith of Kitava [PoE 2]](https://pobb.in/-daBP7D2IP1s) | 95 | 0_5 | (2k, main skill not representative) | – | 10k | 1993/81 | 3k / 9k | [forum](https://www.pathofexile.com/forum/view-thread/3942759), Zombiism#7445 |

### other

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 92 Crit Long Fuse II Warbringer [PoE 2]](https://pobb.in/Q-I7zDUt-5XA) | 92 | 0_5 | 2.0M | 0.6M | 16k | 2042/308 | 4k / 12k | [forum](https://www.pathofexile.com/forum/view-thread/3980192), BlackShephard148#2312 |
| [Level 96 Crit Stampede Martial Artist [PoE 2]](https://pobb.in/uNOUhQNjvDx_) | 96 | 0_5 | 1.4M | 0.4M | 22k | 1611/0 | 9k / 30k | [forum](https://www.pathofexile.com/forum/view-thread/3978527), drasch21#7099 |
| [Level 13 Twister Gemling Legionnaire [PoE 2]](https://pobb.in/ZUR8q-fk8_eX) — league-start leveling (L13 PoB, Act 1 gem setup) | 13 | 0_5 | (0k, main skill not representative) | – | 1k | 320/0 | 0k / 0k | [forum](https://www.pathofexile.com/forum/view-thread/4001076), thinking#9951 |
| [Level 95 Mirror of Refraction Chronomancer [PoE 2]](https://pobb.in/c8HYI9CH5Lzi) | 95 | 0_5 | (0k, main skill not representative) | – | 11k | 2053/205 | 5k / 16k | [forum](https://www.pathofexile.com/forum/view-thread/4000271), thinking#9951 |

### projectile attack

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 94 Hybrid Explosive Grenade Gemling Legionnaire [PoE 2]](https://pobb.in/qrogEZWwzwMw) | 94 | 0_5 | 0.2M | 56k | 30k | 2313/1655 | 4k / 15k | [forum](https://www.pathofexile.com/forum/view-thread/3973742), wishdropper#0634 |

### spell

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 97 Glacial Bolt Gemling Legionnaire [PoE 2]](https://pobb.in/vumnO2ffqxaz) | 97 | 0_5 | 52.3M | 15.7M | 24k | 3245/0 | 5k / 16k | [forum](https://www.pathofexile.com/forum/view-thread/3982502), drasch21#7099 |
| [Level 95 Hybrid Crit Coiling Bolts Blood Mage [PoE 2]](https://pobb.in/WpqoVxBMWDEq) | 95 | 0_5 | 1.7M | 0.5M | 19k | 3129/3406 | 8k / 29k | [forum](https://www.pathofexile.com/forum/view-thread/3962922), wishdropper#0634 |
| [Level 95 Crit Frostbolt Chronomancer [PoE 2]](https://pobb.in/X1fCumqZdKTo) | 95 | 0_5 | 0.1M | 38k | 9k | 1863/166 | 4k / 14k | [forum](https://www.pathofexile.com/forum/view-thread/4000271), thinking#9951 |

### Added 2026-12-06 (second pass, not in the percentiles above)

Measured the same way (engine, authors' configs, Pinnacle preset, CombinedDPS). Not merged
into the percentile table; with them the level 90+ representative sample is 10.

| Build | Lvl | DPS (Pinnacle) | Uber | EHP | Life/ES | Source and author's notes |
|---|---|---|---|---|---|---|
| [Level 93 Hybrid Crit Comet Invoker](https://pobb.in/wn89rpZVGhsL) | 93 | 0.90M | 0.27M | 25k | 1/9576 (CI) | [forum 3964088](https://www.pathofexile.com/forum/view-thread/3964088), Kelvynn#6607. Cast on Critical Comet; biggest config effects: 4 stages, enemy Shocked |
| [Level 96 Hybrid Crit Comet Stormweaver](https://pobb.in/c2oP9ShIWk2A) | 96 | 0.51M | 0.15M | 23k | 1/8772 (CI) | Same thread and author (comparison build): "Stormweaver is a stronger boss killer than the Invoker BUT only with high budget gear"; "almost a million" in the post is per Comet hit, not DPS |
| [Level 90 Crit Whirling Assault Smith of Kitava](https://pobb.in/YLvAnRmhzG94) | 90 | (87k, main skill may not be representative) | – | 20k | 2856/0 | [forum 4000687](https://www.pathofexile.com/forum/view-thread/4000687), SanaviEronaile#4603: damage comes from "explosions of Detonate Dead" on each spin; config: Surrounded −46% if reset |

Also measured, not usable as references: an Iron Ward Chronomancer (forum 4005038; the saved
main group does no damage, the guide gives no DPS) and a Tawhoa's totem Gemling (main group
does no damage). Two builds with more than 9 gem groups triggered PoB's group-limit warning.
