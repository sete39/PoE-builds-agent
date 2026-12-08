---
game: poe2
game_version: "0.5"
last_verified: 2026-12-06
sources:
  - Official forum build threads, https://www.pathofexile.com/forum (PoE1 class forums; PoE2 Builds forum 2216), collected 2026-12-06
  - poe-vault.com build guides (PoE1 only; its PoE2 guide pages failed to render), collected 2026-12-06
  - maxroll.gg PoE2 planner guides (tier 3), extracted by the person 2026-12, converted and measured by the engine 2026-12-07
  - Each build's own pobb.in page (code and the author's numbers); numbers here recalculated by the engine (PoB-PoE2 0.23.1)
note: Showcase builds chosen by their authors to post, so they lean well-geared. Authors' own configs (charges, ailments, custom mods) are kept; the audit columns show how much those assumptions add. Re-collect each league.
---

# PoE2 reference builds (community, engine-checked)

> **These are 0.5 builds.** 1.0.0 (2026-12-11) refunds every passive tree, moves the jewel
> sockets, removes 38 support entries (Bleed, Poison, Armour Break, the elemental Penetration
> supports among them), cuts crit and Cast on Critical energy, and changes many skills and
> uniques (`current.md`, `patch-1.0/`). Use them for structure (archetype, links, gear
> priorities) and check each support and unique against `patch-1.0/` before copying anything.
> Their numbers are 0.5 numbers.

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

## Maxroll 0.5.5 planner builds (converted, measured 2026-12-07)

43 maxroll PoE2 guides with planner data (0.5.4/0.5.5, all by maxroll's named authors), which
the person extracted and gave us. The engine converted each planner profile to a PoB build
(tree, attribute choices, weapon-set passives, gems, items) and measured it with PoB-PoE2
0.23.1. **Read the numbers as rough floors, not as what the build does** (where Spirit is
over-reserved, the DPS may count a buff the character can't run alongside the others):

- **Default config, no jewels.** The extract has no jewel items, so allocated jewel sockets are
  empty, and nodes reached only through a jewel (radius or another class's start) are
  dropped. No charges, buffs, ailments or skill options were set. DPS is the Pinnacle preset
  (PoE2's default boss), CombinedDPS. Main skill: the active skill named in the guide's
  title when it shows damage, else a hand-set override (Comet, Grim Pillars and others), else
  the group with the most DPS (most minion guides).
- **Not comparable with the community table above**, which uses the authors' own configs.
- Planner gear is a template: in 25 of the 40 endgame-most profiles the items leave at least
  one elemental resistance under 75% (column "Res"), and 29 of 40 miss some attribute
  requirement even after the converter fills attribute nodes the planner left unchosen
  (probably partly the missing jewels; column omitted). Guides tell readers to
  fill resists on gear; the planner does not show it.

Grade: **A** = the endgame profile converts nearly whole (jewel loss ≤6% of nodes) with
resists capped, so its tree, links and gear are a usable reference. **B** = usable for links,
tree areas and gear priorities, but the gaps listed matter. Grades say how complete the planner
is, not how strong the build is.

| Grade | Guide | Author | Ascendancy | Main skill | Profile | DPS (floor) | Life/ES | EHP | Res F/C/L | Gaps |
|---|---|---|---|---|---|---|---|---|---|---|
| A | [companion spirit walker](https://maxroll.gg/poe2/build-guides/companion-spirit-walker-build-guide) | zizaran | Spirit Walker | Wild Protector | Ziz lvl 90 pre Sylvan | 79k | 2120/127 | 12k | 75/75/75 | 7/122 nodes need the missing jewels |
| A | [entangle oracle](https://maxroll.gg/poe2/build-guides/entangle-oracle-build-guide) | velyna | Oracle | Entangle | Endgame | 39k | 2976/0 | 14k | 75/75/75 | Spirit over-reserved |
| A | [essence drain lich](https://maxroll.gg/poe2/build-guides/essence-drain-lich-build-guide) | havoc | Lich | Essence Drain | Aspirational | 116k | 1806/14749 | 45k | 75/75/75 | 8/155 nodes need the missing jewels |
| A | [grim pillars spell totem oracle](https://maxroll.gg/poe2/build-guides/grim-pillars-spell-totem-oracle-build-guide) | Palsteron | Oracle | Grim Pillars | Endgame+++ | 16k | 1/6386 | 15k | 75/75/75 | – |
| A | [lightning minion acolyte of chayula](https://maxroll.gg/poe2/build-guides/lightning-minion-acolyte-of-chayula-build-guide) | helmbreaker | Acolyte of Chayula | Skeletal Storm Mage Minion | Late | 30k | 1679/7807 | 69k | 75/75/75 | – |
| A | [minion army acolyte of chayula](https://maxroll.gg/poe2/build-guides/minion-army-acolyte-of-chayula-build-guide) | helmbreaker | Acolyte of Chayula | Wolf Pack | Late | 32k | 1679/7709 | 64k | 75/75/75 | – |
| A | [minion army spirit walker](https://maxroll.gg/poe2/build-guides/minion-army-spirit-walker-build-guide) | helmbreaker | Spirit Walker | Wild Protector | Late | 624k | 1/6255 | 55k | 75/75/75 | – |
| A | [shield wall titan endgame](https://maxroll.gg/poe2/build-guides/shield-wall-titan-endgame-build-guide) | carn | Titan | Shield Wall | Endgame | 40k | 3777/0 | 42k | 75/75/75 | PoB skill options at default raise DPS: bannerPlanted ×1.5 |
| A | [shield wall warbringer](https://maxroll.gg/poe2/build-guides/shield-wall-warbringer-build-guide) | carn | Warbringer | Shield Wall | Endgame | 24k | 3142/0 | 24k | 75/75/75 | PoB skill options at default raise DPS: bannerPlanted ×1.4 |
| A | [storm mage lich](https://maxroll.gg/poe2/build-guides/storm-mage-lich-build-guide) | helmbreaker | Lich | Skeletal Storm Mage Minion | Late | 85k | 1873/12412 | 39k | 75/75/75 | – |
| B | [arc stormweaver](https://maxroll.gg/poe2/build-guides/arc-stormweaver-build-guide) | havoc | Stormweaver | Arc | Min-Max | 284k | 1/7599 | 18k | 67/67/67 | 12/155 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 67%); PoB skill options at default raise DPS: arcLightningInfused ×3.0 |
| B | [disciple of varashta minion](https://maxroll.gg/poe2/build-guides/disciple-of-varashta-minion-build-guide) | helmbreaker | Disciple of Varashta | Ruzhan, the Blazing Sword | Late Fire and Sand | 77k | 1/10385 | 27k | 67/75/75 | 6/133 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 67%) |
| B | [disciple of varashta plant](https://maxroll.gg/poe2/build-guides/disciple-of-varashta-plant-build-guide) | goratha | Disciple of Varashta | Thrashing Vines | CI Late Game Swap | 127k | 1/8511 | 22k | 58/75/75 | 8/146 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 58%); Spirit over-reserved |
| B | [falling thunder martial artist](https://maxroll.gg/poe2/build-guides/falling-thunder-martial-artist-build-guide) | milkybk | Martial Artist | Falling Thunder | Endgame (CI) | 79k | 1/3828 | 20k | 61/61/61 | planner gear leaves resists uncapped (lowest 61%) |
| B | [flameblast oil grenade gemling](https://maxroll.gg/poe2/build-guides/flameblast-oil-grenade-gemling-build-guide) | cptngarbage | Gemling Legionnaire | Flameblast | Min-Max | 73k | 1825/166 | 5k | -50/-50/-50 | planner gear leaves resists uncapped (lowest -50%); Spirit over-reserved |
| B | [frostbolt cast on crit comet disciple of varashta](https://maxroll.gg/poe2/build-guides/frostbolt-cast-on-crit-comet-disciple-of-varashta-build-guide) | zen_m | Disciple of Varashta | Comet | Min Maxed | 285k | 1/9155 | 22k | 75/75/38 | 8/152 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 38%); Spirit over-reserved; Comet at its own cast rate (PoB 0.23.1 applies no Cast on Critical rate) |
| B | [frostbolt cast on crit comet oracle](https://maxroll.gg/poe2/build-guides/frostbolt-cast-on-crit-comet-oracle) | zen_m | Oracle | Comet | Min Maxed | 600k | 1/4998 | 13k | 75/75/50 | planner gear leaves resists uncapped (lowest 50%); Spirit over-reserved; Comet at its own cast rate (PoB 0.23.1 applies no Cast on Critical rate) |
| B | [gemling legionnaire twister](https://maxroll.gg/poe2/build-guides/gemling-legionnaire-twister-build-guide) | goratha | Gemling Legionnaire | Twister | Minmax | 19k | 2129/591 | 16k | 80/80/61 | planner gear leaves resists uncapped (lowest 61%); Spirit over-reserved; PoB skill options at default raise DPS: twisterCold ×1.7, twisterFire ×1.7, twisterLightning ×1.7, whirlwindStages ×1.9 |
| B | [glacial lance deadeye](https://maxroll.gg/poe2/build-guides/glacial-lance-deadeye) | aer0 | Deadeye | Glacial Lance | Endgame | 106k | 2479/913 | 5k | 10/-30/-30 | planner gear leaves resists uncapped (lowest -30%); Spirit over-reserved; PoB skill options at default raise DPS: bannerPlanted ×1.3 |
| B | [hollow focus storm wave martial artist](https://maxroll.gg/poe2/build-guides/hollow-focus-storm-wave-martial-artist-build-guide) | goratha | Martial Artist | Storm Wave | End Game | 51k | 1453/1446 | 27k | 77/75/72 | planner gear leaves resists uncapped (lowest 72%); Spirit over-reserved |
| B | [ice shot amazon](https://maxroll.gg/poe2/build-guides/ice-shot-amazon-build-guide) | aer0 | Amazon | Ice Shot | Endgame | 96k | 1896/1276 | 10k | -40/-40/-15 | planner gear leaves resists uncapped (lowest -40%) |
| B | [ice shot deadeye](https://maxroll.gg/poe2/build-guides/ice-shot-deadeye-build-guide) | aer0 | Deadeye | Ice Shot | Aspirational | 167k | 2621/0 | 12k | -50/-50/-50 | planner gear leaves resists uncapped (lowest -50%) |
| B | [lightning spear amazon](https://maxroll.gg/poe2/build-guides/lightning-spear-amazon) | Crouching_Tuna | Amazon | Lightning Spear | Aspirational | 875k | 1382/1613 | 12k | 68/-5/75 | planner gear leaves resists uncapped (lowest -5%) |
| B | [minion army infernalist](https://maxroll.gg/poe2/build-guides/minion-army-infernalist-build-guide) | helmbreaker | Infernalist | Summon Infernal Hound | Late | 93k | 2124/12177 | 19k | 20/20/25 | planner gear leaves resists uncapped (lowest 20%) |
| B | [minion army lich](https://maxroll.gg/poe2/build-guides/minion-army-lich-build-guide) | helmbreaker | Lich | Wolf Pack | Late Wasps | 75k | 1585/13414 | 23k | 20/25/20 | planner gear leaves resists uncapped (lowest 20%) |
| B | [oil barrage martial artist](https://maxroll.gg/poe2/build-guides/oil-barrage-martial-artist-build-guide) | havoc | Martial Artist | Oil Barrage | Aspirational | 408k | 1502/3902 | 21k | 75/35/40 | planner gear leaves resists uncapped (lowest 35%) |
| B | [oil grenade witchhunter](https://maxroll.gg/poe2/build-guides/oil-grenade-witchhunter-build-guide) | Crouching_Tuna | Witchhunter | Oil Grenade | Endgame | 30k | 2243/16 | 23k | 30/60/45 | planner gear leaves resists uncapped (lowest 30%); PoB skill options at default raise DPS: bannerPlanted ×1.3 |
| B | [permafrost bolt witchhunter](https://maxroll.gg/poe2/build-guides/permafrost-bolt-witchhunter-build-guide) | aer0 | Witchhunter | Permafrost Bolts | Endgame | 4k | 2106/33 | 24k | -35/-35/-35 | planner gear leaves resists uncapped (lowest -35%); Spirit over-reserved |
| B | [poisonburst arrow acolyte of chayula](https://maxroll.gg/poe2/build-guides/poisonburst-arrow-acolyte-of-chayula-build-guide) | goratha | Acolyte of Chayula | Poisonburst Arrow | Min Max | 74k | 1496/2288 | 19k | 32/11/43 | planner gear leaves resists uncapped (lowest 11%); Spirit over-reserved |
| B | [spirit walker twisters](https://maxroll.gg/poe2/build-guides/spirit-walker-twisters) | aer0 | Spirit Walker | Twister | Crit Swap | 5k | 1851/0 | 10k | -50/-50/-30 | planner gear leaves resists uncapped (lowest -50%); Spirit over-reserved; PoB skill options at default raise DPS: bannerPlanted ×1.3, twisterCold ×1.4, twisterFire ×1.4, twisterLightning ×1.4 |
| B | [supporting fire tactician](https://maxroll.gg/poe2/build-guides/supporting-fire-tactician-build-guide) | shayd | Tactician | Supporting Fire | Endgame | 8k | 1/5347 | 11k | -5/-5/-5 | 11/151 nodes need the missing jewels; planner gear leaves resists uncapped (lowest -5%) |
| B | [twister deadeye](https://maxroll.gg/poe2/build-guides/twister-deadeye-build-guide) | legi | Deadeye | Twister | Crit  Aspirational | 14k | 1318/4147 | 24k | 36/36/75 | 7/151 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 36%); Spirit over-reserved; PoB skill options at default raise DPS: twisterCold ×1.6, twisterFire ×1.6, twisterLightning ×1.6, whirlwindStages ×1.9 |
| B | [whirling assault martial artist](https://maxroll.gg/poe2/build-guides/whirling-assault-martial-artist-build-guide) | havoc | Martial Artist | Whirling Assault | Aspirational | 88k | 1557/7379 | 39k | 75/75/7 | planner gear leaves resists uncapped (lowest 7%) |

How to use them: they give the **structure** of 0.5 builds by experienced authors (which
supports go with which skill, how the tree is pathed, which uniques carry a build, how a
profile progresses from Campaign to Aspirational). For numbers, load a build with its
author's own PoB when one exists, or set the skill options `pob audit` lists under
`main_skill_options_at_default`; for example, one Twister Deadeye profile went from 14k to
110k with three Whirlwind stages and two elements set.

**Not usable as references (C):**
- [blasphemy-cursebot-lich-endgame-build-guide](https://maxroll.gg/poe2/build-guides/blasphemy-cursebot-lich-endgame-build-guide) (strafeous): a curse/aura support build for a party; its own damage is not the point and PoB shows only a small side effect
- [grenade-mercenary-leveling-guide](https://maxroll.gg/poe2/build-guides/grenade-mercenary-leveling-guide) (ZIGGYD): leveling-only guide; planner gear leaves resists uncapped (lowest 49%)
- [hollow-form-whirling-assault-martial-artist-build-guide](https://maxroll.gg/poe2/build-guides/hollow-form-whirling-assault-martial-artist-build-guide) (manni): planner gear leaves resists uncapped (lowest 15%); main skill shows no damage in PoB (support/companion/ailment setup)
- [infernal-legion-acolyte-of-chayula](https://maxroll.gg/poe2/build-guides/infernal-legion-acolyte-of-chayula) (shayd): main skill shows no damage in PoB (support/companion/ailment setup)
- [infernal-legion-lich-build-guide](https://maxroll.gg/poe2/build-guides/infernal-legion-lich-build-guide) (shayd): the damage comes from Infernal Legion burning minions; no group shows it as damage in PoB
- [lightning-minion-shaman-build-guide](https://maxroll.gg/poe2/build-guides/lightning-minion-shaman-build-guide) (helmbreaker): tree broken without jewels (125/133 nodes dropped)
- [minion-army-shaman-build-guide](https://maxroll.gg/poe2/build-guides/minion-army-shaman-build-guide) (helmbreaker): tree broken without jewels (125/133 nodes dropped)
- [spark-comet-gemling-legionnaire-build-guide](https://maxroll.gg/poe2/build-guides/spark-comet-gemling-legionnaire-build-guide) (legi): tree broken without jewels (144/152 nodes dropped); planner gear leaves resists uncapped (lowest 7%); Spirit over-reserved
- [spear-huntress-leveling-guide](https://maxroll.gg/poe2/build-guides/spear-huntress-leveling-guide) (ZIGGYD): leveling-only guide; planner gear leaves resists uncapped (lowest -12%)
- [the-shapeshift-druid-leveling-guide](https://maxroll.gg/poe2/build-guides/the-shapeshift-druid-leveling-guide) (ZIGGYD): leveling-only guide; 9/146 nodes need the missing jewels; planner gear leaves resists uncapped (lowest 61%); Spirit over-reserved; main skill shows no damage in PoB (support/companion/ailment setup)

Raw guide data is not kept with this skill. Re-check everything after 1.0 (2026-12-11): trees, supports and ascendancies change.
