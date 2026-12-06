---
game: poe1
game_version: "3.30"
last_verified: 2026-12-06
sources:
  - Official forum build threads, https://www.pathofexile.com/forum (PoE1 class forums; PoE2 Builds forum 2216), collected 2026-12-06
  - poe-vault.com build guides, collected 2026-12-06
  - Each build's own pobb.in page (code and the author's numbers); numbers here recalculated by the engine (PoB 2.69.0)
note: Showcase builds chosen by their authors to post, so they lean well-geared. Authors' own configs (charges, ailments, custom mods) are kept; the audit columns show how much those assumptions add. Re-collect each league.
---

# PoE1 reference builds (community, engine-checked)

41 publicly posted builds, each loaded into the engine. Use this file for two things:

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

<!-- generated from 41 builds; representative level 90+: 28 -->

### Observed: community endgame builds (level 90+)

Sample: 28 builds whose PoB DPS the engine reproduces (within -35%/+50% of the number on their pobb.in page) and whose main skill shows real damage (≥0.5M). Values are the authors' own configs, recalculated by the pinned PoB.

| Stat | 25th pct | Median | 75th pct |
|---|---|---|---|
| DPS, Pinnacle preset (authors' config) | 6.6M | 27.6M | 70.4M |
| DPS, Uber preset | 2.0M | 8.3M | 21.1M |
| PoB TotalEHP | 53k | 110k | 173k |
| Life + ES | 4309 | 5854 | 6997 |
| Physical max hit | 12k | 14k | 27k |
| Lowest elemental max hit | 34k | 51k | 66k |
| Chaos max hit | 8k | 26k | 40k |

## Builds by archetype


### dot/ailment

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 100 Toxic Rain Pathfinder [3.30]](https://pobb.in/gzVTJCkWXFan) | 100 | 3_30 | 32.3M | 9.7M | 120k | 5962/0 | 49k / 93k | [poe-vault](https://www.poe-vault.com/guides/toxic-rain-pathfinder-build-guide), PathofEvening |
| [Level 90 Lacerate of Haemorrhage Gladiator [3.27]](https://pobb.in/6aPoNRN2E_1j) | 90 | 3_27 | 2.2M | 0.7M | 143k | 4025/0 | 8k / 24k | [poe-vault](https://www.poe-vault.com/guides/lacerate-gladiator-build-guide), PoEVault |
| [Level 91 Crit CoC Detonate Dead of Chain Reaction Saboteur [3.27]](https://pobb.in/tStB2hsyB0ju) — league start (hit-based variant) | 91 | 3_27 | (0.4M, main skill not representative) | – | 27k | 3986/18 | 10k / 33k | [forum](https://www.pathofexile.com/forum/view-thread/3476163), Juminoh#0785 |
| [Level 97 Crit Volatile Dead Assassin [3.29]](https://pobb.in/myyKr9vSEdrZ) — endgame (poison variant, 100% delirious T17) | 97 | 3_29 | (0.2M, main skill not representative) | – | 47k | 4860/364 | 12k / 40k | [forum](https://www.pathofexile.com/forum/view-thread/3476163), Juminoh#0785 |
| [Level 92 Crit CoC Detonate Dead of Chain Reaction Assassin [3.29]](https://pobb.in/Sza4lFBx0iDi) — league start (poison variant, Delirious Forge) | 92 | 3_29 | (47k, main skill not representative) | – | 24k | 5221/117 | 7k / 25k | [forum](https://www.pathofexile.com/forum/view-thread/3476163), Juminoh#0785 |
| [Level 100 Herald of Agony Juggernaut [3.30]](https://pobb.in/FJU0tJsOdhkr) — first of 4 PoB links (stage label not verified; thread says PoB in progress) | 100 | 3_30 | (0k, main skill not representative) | – | 313k | 6991/76 | 47k / 153k | [forum](https://www.pathofexile.com/forum/view-thread/3452768), WARPAINTER#1787 |

### melee/attack

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 98 Crit Cyclone of Tumult Slayer [3.30]](https://pobb.in/r2y23Cdk8gmz) | 98 | 3_30 | 108.2M | 32.5M | 195k | 4506/92 | 17k / 76k | [poe-vault](https://www.poe-vault.com/guides/murder-on-a-budget-cyclone-slayer-build-guide), VizzarD |
| [Level 97 CI Crit CoC Reap Assassin [3.30]](https://pobb.in/4D4GjuBS_JZg) | 97 | 3_30 | 92.4M | 27.7M | 332k | 1/7615 | 13k / 41k | [forum](https://www.pathofexile.com/forum/view-thread/3999812), wishdropper#0634 |
| [Level 97 Smite Slayer [3.30]](https://pobb.in/fMj6AbCDgZvO) | 97 | 3_30 | 70.1M | 21.0M | 113k | 3388/305 | 12k / 46k | [forum](https://www.pathofexile.com/forum/view-thread/4022165), wishdropper#0634 |
| [Level 98 Lacerate Gladiator [3.30]](https://pobb.in/unj7-LQd-Yes) | 98 | 3_30 | 44.7M | 19.0M | ? | 4105/0 | 16k / 54k | [forum](https://www.pathofexile.com/forum/view-thread/4022564), inner_blaze#0890 |
| [Level 99 Hybrid Crit Dominating Blow of Inspiring Guardian [3.29]](https://pobb.in/b1-NsnqhC3LJ) — week 1 goal (pre-Bonemeld, pre-CI), Unholy Trinity variant | 99 | 3_29 | (9.8M, main skill not representative) | – | 195k | 3666/3637 | 18k / 43k | [forum](https://www.pathofexile.com/forum/view-thread/3879280), Gerrador#4355 |
| [Level 93 Crit Dominating Blow of Inspiring Guardian [3.29]](https://pobb.in/-n6vRNk5zxqv) — early progression goal (pre-Bonemeld, pre-Aegis/ES), Unholy Trinity variant | 93 | 3_29 | (8.3M, main skill not representative) | – | 42k | 3196/349 | 9k / 12k | [forum](https://www.pathofexile.com/forum/view-thread/3879280), Gerrador#4355 |
| [Level 92 Domination Guardian [3.28]](https://pobb.in/3MCc02jU8lSX) | 92 | 3_28 | 5.2M | 1.6M | 157k | 4996/569 | 13k / 36k | [poe-vault](https://www.poe-vault.com/guides/dominating-blow-guardian-buildguide), GhazzyTV |
| [Level 91 Domination Champion [3.28]](https://pobb.in/zQDYcxwpMg7U) — budget PoB (1) | 91 | 3_28 | 3.9M | 1.2M | 53k | 4683/46 | 11k / 32k | [poe-vault](https://www.poe-vault.com/guides/dominating-blow-champion-build-guide), GhazzyTV |

### minion

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 100 Vaal Animate Weapon Chieftain [3.28]](https://pobb.in/wosHydAU-onR) | 100 | 3_28 | 109.3M | 32.8M | 483k | 5957/124 | 39k / 79k | [poe-vault](https://www.poe-vault.com/guides/animate-weapon-chieftain-build-guide), GhazzyTV |
| [Level 100 CI Raise Spectre Elementalist [3.29]](https://pobb.in/_52RDaVNNXNE) | 100 | 3_29 | 108.7M | 32.6M | 155k | 1/9157 | 27k / 85k | [poe-vault](https://www.poe-vault.com/guides/dark-bargain-elementalist-build-guide), GhazzyTV |
| [Level 100 MoM Summon Raging Spirit Necromancer [3.29]](https://pobb.in/7_6IS6EVRZfT) | 100 | 3_29 | 53.5M | 17.3M | 131k | 5061/2186 | 27k / 66k | [poe-vault](https://www.poe-vault.com/guides/balormage-summon-raging-spirits-necromancer-build-guide), BalorMage |
| [Level 98 Animate Guardian Champion [3.28]](https://pobb.in/_QT4VVBBnWW1) — budget PoB (2) | 98 | 3_28 | 14.6M | 4.4M | 106k | 4410/47 | 33k / 66k | [poe-vault](https://www.poe-vault.com/guides/dominating-blow-champion-build-guide), GhazzyTV |
| [Level 100 MoM Summon Holy Relic of Conviction Necromancer [3.29]](https://pobb.in/gEq-VXhE80r7) — endgame | 100 | 3_29 | 11.4M | 3.4M | 1063k | 5601/242 | 45k / 59k | [poe-vault](https://www.poe-vault.com/guides/holy-relic-necromancer-build-guide), BalorMage |
| [Level 94 Animate Weapon of Ranged Arms Chieftain [3.27]](https://pobb.in/AJzPmOha4ZEf) | 94 | 3_27 | 4.8M | 1.4M | 130k | 5650/254 | 16k / 57k | [poe-vault](https://www.poe-vault.com/guides/animate-weapon-chieftain-build-guide), GhazzyTV |
| [Level 92 Raise Spectre Necromancer [3.28]](https://pobb.in/0rBi20lhVp9l) | 92 | 3_28 | 4.2M | 1.3M | 182k | 5810/583 | 14k / 41k | [poe-vault](https://www.poe-vault.com/guides/the-spectre-summoner-build-guide), GhazzyTV |
| [Level 89 Summon Reaper Necromancer [3.29]](https://pobb.in/cX8pmgZ9mSEY) | 89 | 3_29 | (60k, main skill not representative) | – | 9k | 2893/0 | 8k / 9k | [forum](https://www.pathofexile.com/forum/view-thread/4015580), Wrecker_of_Days#7691 |
| [Level 94 Hybrid Animate Weapon of Self Reflection Ascendant [3.30]](https://pobb.in/TbLnneOqy0sJ) | 94 | 3_30 | (0k, main skill not representative) | – | 12k | 4142/1165 | 6k / 19k | [forum](https://www.pathofexile.com/forum/view-thread/4022292), JoBilly#7588 |

### projectile attack

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 97 Hybrid Crit Kinetic Fusillade Ascendant [3.30]](https://pobb.in/4zWAGNTZFoNd) | 97 | 3_30 | 176.4M | 52.9M | 35k | 2225/1931 | 8k / 30k | [forum](https://www.pathofexile.com/forum/view-thread/3999497), wishdropper#0634 |
| [Level 94 Hybrid MoM Crit Tornado of Elemental Turbulence Inquisitor [3.29]](https://pobb.in/GtWMZtty-7o2) — endgame | 94 | 3_29 | 77.9M | 23.4M | 173k | 9358/2156 | 15k / 59k | [poe-vault](https://www.poe-vault.com/guides/tornado-inquisitor-build-guide), BalorMage |
| [Level 97 Crit Ensnaring Arrow Saboteur [3.29]](https://pobb.in/1WFSqUy75njv) — endgame (10-mod T17 with wisps) | 97 | 3_29 | 5.7M | 1.7M | 102k | 5103/391 | 9k / 31k | [forum](https://www.pathofexile.com/forum/view-thread/3474950), Juminoh#0785 |
| [Level 91 Crit Ensnaring Arrow Saboteur [3.29]](https://pobb.in/tlcgyjzygwGB) — league start | 91 | 3_29 | 0.9M | 0.3M | 19k | 4239/70 | 7k / 23k | [forum](https://www.pathofexile.com/forum/view-thread/3474950), Juminoh#0785 |
| [Level 94 Crit Vaal Lightning Strike Slayer [3.30]](https://pobb.in/-w8g3uufOo4x) | 94 | 3_30 | (0.3M, main skill not representative) | – | 35k | 3547/0 | 38k / 35k | [forum](https://www.pathofexile.com/forum/view-thread/4020405), CurbHunter#4065 |

### spell

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 95 Hybrid Crit Divine Blast of Radiance Berserker [3.29]](https://pobb.in/PE8CjWXBLAKj) | 95 | 3_29 | 70.4M | 21.1M | 49k | 3663/2201 | 15k / 34k | [forum](https://www.pathofexile.com/forum/view-thread/3994239), wishdropper#0634 |
| [Level 99 Hybrid Crit Flames of Judgement Assassin [3.30]](https://pobb.in/NQWGxUeQSTrg) | 99 | 3_30 | (24.4M, main skill not representative) | – | 118k | 5338/1522 | 11k / 33k | [forum](https://www.pathofexile.com/forum/view-thread/4022411), Akmarum#5277 |
| [Level 90 LL Crit Flameblast Inquisitor [3.30]](https://pobb.in/XZqQsRdlzFZJ) | 90 | 3_30 | 21.4M | 6.4M | 84k | 11515/4031 | 16k / 56k | [poe-vault](https://www.poe-vault.com/guides/flameblast-inquisitor-build-guide), Lexyu |
| [Level 100 Hybrid Arc Elementalist [3.29]](https://pobb.in/QzvahDi2uUUb) | 100 | 3_29 | 16.0M | 4.8M | 694k | 5290/1707 | 48k / 122k | [forum](https://www.pathofexile.com/forum/view-thread/3824370), Ryvient#5306 |
| [Level 90 Hybrid Crit Cold Snap of Power Elementalist [3.30]](https://pobb.in/jmQTKtOemixc) | 90 | 3_30 | 7.6M | 2.3M | 27k | 2752/996 | 7k / 21k | [forum](https://www.pathofexile.com/forum/view-thread/4018211), username23#5230 |
| [Level 85 CI MoM Crit Winter Orb Occultist [3.30]](https://pobb.in/LGZRShk4N0HF) | 85 | 3_30 | 7.3M | 2.2M | 116k | 1/7287 | 12k / 16k | [poe-vault](https://www.poe-vault.com/guides/winter-orb-occultist-build-guide), Lexyu |

### totem/trap/mine/brand

| Build | Lvl | Tree | DPS (Pinnacle) | Uber | EHP | Life/ES | Phys / min-ele max hit | Source |
|---|---|---|---|---|---|---|---|---|
| [Level 100 Grace Hierophant [3.29]](https://pobb.in/IVpwp0NTTrme) — min-max | 100 | 3_29 | 56.9M | 17.1M | 102k | 6183/369 | 12k / 56k | [poe-vault](https://www.poe-vault.com/guides/shrapnel-ballista-hierophant-build-guide), POEGuy |
| [Level 96 Hybrid MoM Crit Storm Brand Hierophant [3.29]](https://pobb.in/FoV3z4bGqqTV) | 96 | 3_29 | 51.8M | 15.6M | 34k | 2684/729 | 14k / 48k | [forum](https://www.pathofexile.com/forum/view-thread/3997202), wishdropper#0634 |
| [Level 100 Grace Hierophant [3.29]](https://pobb.in/fw66mh2PgIPK) — non-Mageblood | 100 | 3_29 | 30.2M | 9.1M | 83k | 6724/422 | 13k / 41k | [poe-vault](https://www.poe-vault.com/guides/shrapnel-ballista-hierophant-build-guide), POEGuy |
| [Level 100 Grace Hierophant [3.29]](https://pobb.in/nwxzb0uRh2Bz) — Mageblood | 100 | 3_29 | 25.1M | 7.5M | 98k | 5997/434 | 12k / 55k | [poe-vault](https://www.poe-vault.com/guides/shrapnel-ballista-hierophant-build-guide), POEGuy |
| [Level 90 MoM Scorching Ray Hierophant [3.30]](https://pobb.in/PlMqt_c44ImD) — current 3.30 (PoB, all configs) | 90 | 3_30 | 6.6M | 2.0M | 14k | 2335/523 | 4k / 13k | [forum](https://www.pathofexile.com/forum/view-thread/3931287), Kaczuś#2032 |
| [Level 78 Explosive Arrow Totem Hierophant [3.29]](https://pobb.in/kQGOsJn7IbQX) | 78 | 3_29 | (0.4M, main skill not representative) | – | 20k | 2701/205 | 8k / 12k | [poe-vault](https://www.poe-vault.com/guides/explosive-arrow-ballista-hierophant-build-guide), POEGuy |
| [Level 65 Crit Icicle Mine Deadeye [3.27]](https://pobb.in/GXjtownDJIeO) — low budget league starter (first of ~31 PoB links; stage label not verified, pobb is level 65) | 65 | 3_27 | (85k, main skill not representative) | – | 6k | 1996/171 | 2k / 8k | [forum](https://www.pathofexile.com/forum/view-thread/3359700), 99prosorc#1700 |
