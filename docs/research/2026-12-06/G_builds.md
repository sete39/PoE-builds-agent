# G: PoE2 build collection and engine measurements (collected 2026-12-06)

## Shortfall (read first)

Only 4 new pobb.in builds were collected, against the 12-20 requested. Cause: the www.pathofexile.com fetch budget (~25 pages) was used on forum listing pages 1-3 and 21 thread pages. Most 0.5 / 0.5.x threads opened had no pobb.in link. Three pobb.in codes were already saved, so the total measured is 7 builds (3 saved + 4 new). The 14 codes in refs/poe2 were skipped as instructed.

## Method and caveats

- Forum listing: https://www.pathofexile.com/forum/view-forum/2216 pages 1, 2, 3. Thread pages fetched: 21 (list in section 3).
- Link detection: the fetcher caps body `text` at 12,000 characters but returns every anchor in `links` (no cap, checked in refs/tools/fetch.js). A pobb.in link is counted as found if it appears in `links` or in the text. A pobb URL written as plain text after the 12,000-character cap could be missed; this applies to 4006674 and 3973497 only.
- Engine: PoB 0.5 pinned. `calc_validity` says: "pinned PoB targets game version 0.5: Last release 2026-07-28. Likely incomplete for 0.5.5". The info block reports `target_version: 0_1` and `tree_version: 0_5` for every build. Unresolved.
- Engine numbers are measurements of each pobb's as-published config (not author claims). The percentages in the assumption column are relative to that config, not to the Pinnacle figure.
- Tier key: 1 official GGG, 2 datamined, 3 creator guide or pobb page, 4 forum post. Author posts are tier 3 or 4 (noted per row).

## 1. Identity of measured builds

| # | pobb.in | Thread (URL) | Author | Title / version | Class / ascendancy, level | Main skill (engine) |
|---|---|---|---|---|---|---|
| 1 | https://pobb.in/FCdSECCXM5c5 | not recorded in my inputs | not recorded | pobb title "Level 90 Incinerate Pathfinder" (name from D_buildmakers.md, not re-checked) | Ranger / Pathfinder, L90 | Incinerate |
| 2 | https://pobb.in/ruAPuhKJHU0H | not recorded | not recorded | pobb title "Level 100 Hybrid Crit Gas Grenade Pathfinder" (D_buildmakers.md, not re-checked) | Ranger / Pathfinder, L100 | Gas Grenade |
| 3 | https://pobb.in/8ngEet2hsbpP | not recorded | not recorded | pobb title "Level 93 Tawhoa's Tending Gemling Legionnaire" (D_buildmakers.md, not re-checked) | Mercenary / Gemling Legionnaire, L93 | Tawhoa's Vengeance (triggered); see section 2 for other groups |
| 4 | https://pobb.in/YLvAnRmhzG94 | https://www.pathofexile.com/forum/view-thread/4000687 | SanaviEronaile#4603 (first post header; last edited Sep 1, 2026) | "[0.5.5] SPIN 2 WIN Whirling Assault Smith of Kitava Build Guide/UPDATE"; pobb "Level 90 Crit Whirling Assault Smith of Kitava [PoE 2]", pobb version 0.5 | Warrior / Smith of Kitava, L90 | Whirling Assault |
| 5 | https://pobb.in/4jDkDH35t_XG | https://www.pathofexile.com/forum/view-thread/4005038 | Albertyto#4396 (header with the Sep 13, 2026 timestamp; not fully verified) | "[0.5.5] Iron Ward Chronomancer - Build guide"; pobb "Level 93 Temporal Rift Chronomancer [PoE 2]", pobb version 0.5 | Sorceress / Chronomancer, L93 | Temporal Rift (pobb); guide describes Entangle/Ignite and Iron Ward |
| 6 | https://pobb.in/wn89rpZVGhsL | https://www.pathofexile.com/forum/view-thread/3964088 | Kelvynn#6607 (thread author) | "[0.5.5] Whispering Ice Invoker - Viable For Everything"; pobb "Level 93 Hybrid Crit Comet Invoker [PoE 2]", pobb version 0.5 | Monk / Invoker, L93 | Comet |
| 7 | https://pobb.in/c2oP9ShIWk2A | same thread as 6 (comparison build) | Kelvynn#6607 | pobb "Level 96 Hybrid Crit Comet Stormweaver [PoE 2]", pobb version 0.5 | Sorceress / Stormweaver, L96 | Comet |

Rows 1-3 thread metadata: the inputs do not link these codes to a thread. D_buildmakers.md does not either. Left as "not recorded" rather than guessed.

## 2. Engine table

Pinnacle = `audit.boss_presets` row "Pinnacle" (Guardian/Pinnacle Boss). Current config = the as-published config in the file (main group as saved). Assumption % = the largest DPS effect in `assumptions[].effect_when_reset` (TotalDPS or CombinedDPS key shown), relative to the as-published config.

| pobb | Pinnacle TotalDPS | Pinnacle CombinedDPS | Current config TotalDPS / CombinedDPS | TotalEHP | Life / ES | Resists F/C/L/Chaos | Top 3 assumptions (% DPS if reset) | Other audit notes |
|---|---|---|---|---|---|---|---|---|
| FCdSECCXM5c5 | 49,031 | 7,045 | 49,031 / 7,045 | 49,965 | 1946 / 574 | 75/75/75/60 (max 75) | 1 with DPS effect: Arcane Surge on, -6.9% (TotalDPS). 18 assumptions total | 13 unsupported item lines. Warnings: none |
| ruAPuhKJHU0H | 8,177 | 43,399 | 8,177 / 43,399 | 28,931 | 1791 / 3667 | 75/75/75/69 (max 75) | None of 8 assumptions moves DPS | 11 unsupported item lines. Warnings: none |
| 8ngEet2hsbpP | 0 | 0 | 0 / 0 (main group 1 only) | 13,107 | 3325 / 154 | 75/75/75/75 | None (main group does no damage in engine) | 8 unsupported lines. Warning: 12 gem groups, max 9 |
| YLvAnRmhzG94 | 47,674 | 86,570 | 47,674 / 86,570 | 19,943 | 2856 / 0 | 75/75/75/75 | Surrounded -46.4% (TotalDPS); Rage 45 -36.4% (CombinedDPS); enemy Armour Broken -15.4% (CombinedDPS) | 1 unsupported line. Warnings: none |
| 4jDkDH35t_XG | 0 | 0 | 0 / 0 (main group 1 only) | 21,709 | 2150 / 36 | F -32 / C 75 / L 75 / Chaos 75 | None | Warnings: "Your unreserved Spirit is negative"; 11 gem groups, max 9. 14 unsupported lines. 1 empty jewel socket |
| wn89rpZVGhsL | 902,680 | 902,680 | 1,045,962 (Boss preset) / 1,045,962 | 24,810 | 1 / 9576 | 75/75/75/0 (max 75) | Stages: 4 (sigil of power) -28.1%; Enemy Shocked -28.1%; Boss preset (vs Pinnacle) -13.7% (CombinedDPS) | 27 unsupported item lines. Warnings: "You do not meet the Strength requirement of your total Strength support gems."; "You have too many gem groups allocated. Max allowed is 9. You have 11 non-item/non-granted gem groups allocated." |
| c2oP9ShIWk2A | 506,171 | 506,171 | 585,261 (Boss preset) / 585,261 | 23,216 | 1 / 8772 | 75/75/75/0 (max 75) | Enemy Shocked -36.7%; Stages: 4 -28.1%; Shock Stacks 2 -18.4% (CombinedDPS) | 15 unsupported item lines. Warning: Strength requirement not met |

Notes:
- FCdSECCXM5c5: do not headline 49k. TotalDPS (49,031) is the Pinnacle preset "TotalDPS"; the CombinedDPS for the same preset is 7,045, and the pobb page shows no DPS.
- ruAPuhKJHU0H: pobb "DPS 43,398" equals the engine's Pinnacle CombinedDPS (43,399). TotalDPS is 8,177.
- Engine ES for FCdSECCXM5c5 is 574. The pobb summary recorded in D_buildmakers.md says ES 215. Not resolved.
- wn89 and c2oP: Life 1 with ES only. Both pobb pages show "Life: 15%" beside the ES figure, so the engine's Life 1 is consistent with the page. Chaos resistance 0.
- Boss-preset values for Invoker and Stormweaver are above Pinnacle; the Pinnacle column is the one the task asked for.

## 3. Thread text (author statements), with sources

All quotes are verbatim from the fetched page text. Where a post header was used to assign authorship, it is stated.

**Row 4: [0.5.5] SPIN 2 WIN Whirling Assault Smith of Kitava** — https://www.pathofexile.com/forum/view-thread/4000687 — tier 3 — version 0.5.5 (title and "0.5.5" heading).
- Damage engine: "With every spin of Whirling Assault comes deadly explosions of Detonate Dead, sending tremors through the battlefield as foes are cleaved and crumpled in a symphony of destruction."
- Defence, uniques, DPS quote: not visible. Body is in collapsed "Spoiler" blocks; only the intro and headings were fetched. The title "SPIN 2 WIN" is the only performance claim.
- pobb (row 4) summary, shown on the pobb page: "Level 90 Crit Whirling Assault Smith of Kitava | 0.5 | Life: 2,856 | eHP: 19,942 | Crit Chance: 35.84% | Crit Multi: 333% | Speed: 0.55 | Hit Chance: 99%". Engine agrees on Life 2,856 and eHP 19,943.

**Row 5: [0.5.5] Iron Ward Chronomancer - Build guide** — https://www.pathofexile.com/forum/view-thread/4005038 — tier 3 — version 0.5.5.
- Damage engine: "Ignite by using a spell or attack. I choose Entangle"; "Ignited enemies trigger Fireflower so you get 100 fire damage per ignite"; "That 100 fire damage is converted to physical using The Rat Cage"; "Iron ward is charged everytime we ignite an enemy".
- Defence: "Super tanky"; "I always had an issue with the defense against Fire damage. Finally, I found the key using Chronomancer with the new Phased Form ascendecy node that helped a lot with the tankiness."; cons: "It needs to watch out for fire damage".
- Other: "Decent bosser".
- DPS quote: none. Qualitative only.
- Mismatch: the guide's chain runs through Entangle (group 11 in the pobb) and Iron Ward (group 10). The pobb's selected main group is Temporal Rift. See section 4.

**Row 6: [0.5.5] Whispering Ice Invoker - Viable For Everything** — https://www.pathofexile.com/forum/view-thread/3964088 — tier 3 (thread author) — version 0.5.5.
- Post by Kelvynn#6607, Jun 18, 2026, 3:52:50 PM (the header that precedes the body in the fetched text):
  - "Single target (boss) DPS she can dish out is quite shocking! ;) PoB shows that with my gear (~600 div) her average Comet hits for almost a million damage. She roflstomps pinnacle bosses noticeably faster than the Invoker"
  - "Stormweaver has about half of the Invoker's ES pool and almost no sustain. She cannot recharge ES in the middle of a boss fight"
  - "Stormweaver is a stronger boss killer than the Invoker BUT only with high budget gear." (conclusion, same post)
  - Note: "almost a million" is per Comet hit, not DPS. Engine: Stormweaver Boss preset 585,261, Pinnacle 506,171 (DPS, not per hit).
- Post by Zuzanne#5313, Jun 17, 2026, 4:43:29 PM: "Icestorm loses to Frostbolt for clearing trash. And it loses BIG TIME to Comet for killing tanky rares and bosses." This is a reply by another poster, not the thread author.
- pobb pages (not the author's words): Invoker "DPS: 1,045,962" with "Config: Boss, 15% Shock"; Stormweaver "DPS: 581,306" with the same config. Engine's Boss preset values are 1,045,962 and 585,261 respectively.

**Other threads opened, pobb links:** 4000271 (Frostbolt Loop Chronomancer, three pobb links) — all already analysed in refs/poe2 (X1fCumqZdKTo, 73I-5Npzj7Xt, c8HYI9CH5Lzi). Not repeated here.

**Threads opened, no pobb.in link (skipped):**
- 3761391 [0.5.5] POEGuy's Warbringer Grenade Totems — guide on poe-vault.com (blocked host); no pobb link.
- 4022665 [0.5.5] Grenade totem and cold caster Warbringer — no pobb link.
- 4022267 [0.5.5] Lich, chaos/fire minion/self damage — no pobb link (opening post 1,615 characters).
- 3766200 [HC SSF] Chaos Warrior; 3981270 PoE2 build check; 3993848 MA perma low life 18.6M dps — poe.ninja PoB links only.
- 3962365 [0.5] Skin of the Loyal — "Example PoBs" heading but no pobb.in anchor.
- 3623663, 3760771, 3695125, 3956196, 3980499, 3996132, 4000652, 4001096 — no pobb link.
- 4006674 [0.5.5] Arc Spell Totem Gemling Legionnaire guide and 3973497 [0.5.3] Full Ward Infernalist — no pobb anchor in `links`; body text truncated at 12,000 characters.
- Not opened (1.0 WIP, questions or 1.0 threads): 4021888, 4022742, 4021081, 4014853, 4019662, 4015435 and others.
- Not opened (fetch budget): 3931901 Eldritch Spirit Walker megathread (cached page 1: no pobb link), 3958663 Pyro Ward (cached: no pobb link).

## 4. Zero-DPS main groups: measured alternatives

The main group saved in these two pobb files does no damage in the engine. The guide's damage skill was measured by switching the main group (`pob main-skill`), with the rest of the config unchanged. TotalDPS / CombinedDPS, current config.

**8ngEet2hsbpP (Gemling Legionnaire)** — groups: 1 Ancestral Warrior Totem + Tawhoa's Tending (main) = 0 / 0; 2 Mace Strike = 1,004 / 1,078; 6 Rolling Slam = 121 / 195; 7 Boneshatter = 841 / 841; 8 Earthquake = 368 / 368; 14 (unnamed) = 305 / 305. Groups 4, 10, 15 (minion) = 0 / 0; 5 Unleash, 9 Despair, 11 Withering Presence, 12 Infernal Cry = 0 / 0. Minion DPS is not measured by the engine; the Skeletal Warrior/Sniper minions show 0.

**4jDkDH35t_XG (Chronomancer)** — groups: 1 Temporal Rift (main) = 0 / 0; 2 Power Siphon = 886 / 969; 3 Raise Shield + Rapid Attacks I + Close Combat II + Culling Strike II + Overcharge = 7,475 / 3,637; 7 = 0 / 0; 8 Leap Slam = NaN / 0 (engine returned NaN); 9 Frost Bomb = 160 / 173; 10 Iron Ward (guide's ward group) = 0 / 0; 11 Entangle + Ignite II (guide's ignite group) = 685 / 749; 14 Power Siphon = 985 / 1,082.

The Iron Ward group (10) measures 0 with this config. Iron Ward's damage, if any, is not in the engine's output. Not resolved.

## 5. Unmodelled lines (main skill, read from `main_skill_unmodelled`)

The engine's `note` field is present on every build: "No PoB stat handler for these lines/stats, so PoB probably does not calculate them ... Multi-hit, overlap or hit-limit mechanics here mean PoB's DPS counts one hit per use". No explicit "hit limit" or "repeat" line appeared in any build's output. Lines relevant to repeats or spread:

- FCdSECCXM5c5 (Incinerate): `Ignited Ground: incinerate_maximum_stages=1`, `incinerate_maximum_fuel=5000`, `incinerate_fuel_gain_per_mana_spent=2`, `incinerate_damage_+%_final_per_stage=0`. Stage and fuel mechanics not modelled.
- ruAPuhKJHU0H (Gas Grenade): `Impact: ballistic_projectiles_always_bounce=1`; `Explosion: ballistic_projectiles_always_bounce=1`; `Poison Cloud: ballistic_projectiles_always_bounce=1`; Poison Cloud ground AoE `+20% final per second`, capped at `80`; Encroaching Ground `+20% per second`, capped at `100`. Bounce count and per-second AoE growth are not calculated.
- 8ngEet2hsbpP (Tawhoa's Vengeance): `Tawhoa's Vengeance: triggered_on_death_%=100`; "Explosion deals base Physical Damage equal to 20% of Totem's maximum Life". Not calculated.
- YLvAnRmhzG94 (Whirling Assault): "Armour Break III: 20% chance to gain an Endurance Charge when Supported Skills Fully Break Armour"; "Defy II: Insufficient Mana doesn't prevent the use of Supported Skills while Surrounded". Not calculated.
- 4jDkDH35t_XG: "Second Wind III: ... Supported Skills have twice as many Cooldown Uses". Not calculated.
- wn89rpZVGhsL and c2oP9ShIWk2A (Comet): Cast on Critical "Triggers all Socketed Spells and loses all Energy on reaching maximum Energy"; "Has 10 maximum Energy per 0.1 seconds of base cast time"; Spell Cascade "Cascades from Supported Skills have 20% less Area of Effect". Not calculated.

## 6. Archetypes, by author statement (with pobb / engine evidence)

- **Melee, Whirling Assault (Warrior, Smith of Kitava).** Author: "With every spin of Whirling Assault comes deadly explosions of Detonate Dead" (tier 3, row 4). Engine: Pinnacle TotalDPS 47,674; the top three assumptions are surrounded state, Rage, and enemy Armour Broken.
- **Spell, Comet (Monk Invoker, Sorceress Stormweaver).** Author: "her average Comet hits for almost a million damage" (per hit, tier 3, row 6-7). Engine Pinnacle: Invoker 902,680; Stormweaver 506,171. Shocked and Stages assumptions each move DPS by 28-37%.
- **Ignite and ward (Chronomancer, Iron Ward).** Author: "Ignited enemies trigger Fireflower so you get 100 fire damage per ignite" (tier 3, row 5). No DPS quoted. Engine: the pobb's main group is 0 DPS; the guide's Entangle group measures 685 TotalDPS.
- **Ignite (Ranger, Incinerate, Pathfinder).** Pobb only; no guide text. Engine Pinnacle TotalDPS 49,031, the only DPS-moving assumption is Arcane Surge (-6.9%).
- **Grenade and poison (Ranger, Gas Grenade, Pathfinder).** Pobb only; no guide text. Engine Pinnacle TotalDPS 8,177; CombinedDPS 43,399 (pobb's "DPS 43,398"). Bounce and ground-AoE growth unmodelled (section 5).
- **Totem / triggered (Mercenary, Gemling).** Pobb: "DPS shown as 0 (totem build)" (paraphrase in D_buildmakers.md, not verified). Engine: main group 0. Mace Strike group 1,004 TotalDPS.
- **Not found** with a pobb.in link in the accessible threads: minions as the main damage, crossbow, bow, and pure DoT.

## 7. Provenance notes

- The D_buildmakers.md pobb summaries are another agent's paraphrase and are not quoted here as pobb text. The Pinnacle figures in this file come from my own engine runs.
- The Stormweaver quotes are from post headers "Kelvynn#6607, Jun 18, 2026, 3:52:50 PM" (verified by position in the fetched text).
- "Icestorm loses..." is from Zuzanne#5313's post (Jun 17, 2026), not the thread author.
- The first-post authors for rows 4 and 5 are inferred from the earliest post header whose timestamp equals the "Last bumped" timestamp. Treat as likely, not verified.
