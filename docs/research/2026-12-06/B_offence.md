# B: PoE2 offence mechanics (research, 2026-12-06)

Scope: PoE2 0.5.x (official forum lists 0.5.5h on 2026-11-17 as latest patch-note thread). Tiers per RULES.md: 1 official GGG, 2 datamined poe2db, 3 curated guide, 4 news/forum opinion.
Not used: poe2wiki.net, poewiki.net, poe-vault.com, maxroll.gg, poe.ninja (blocked). mobalytics.gg 0-3-support-changes and 0-5-patch-notes returned HTTP 403 and were skipped. poe2db /us/Critical_Strike returned the Critical Strike passive, not a mechanic page. poe2db /us/Frenzy_Charge returned 404.
Gaps: no official GGG statement found on shotgunning in PoE2. No 0.5 patch-note text on projectiles, crit, or ailments was retrieved.

Note: several WebSearch summaries cited poe2wiki.net. Those claims were dropped and are not used below.

---

## 1. Multi-hit rules (highest priority)

### 1a. General projectile rule
- "only one Projectile in the group can hit each target unless otherwise specified." Tier 2. poe2db /us/Projectile (reference section). Date: not shown. Version: not stated; site banner shows "Runes of Aldur v0.5" (site-wide, not page-specific).
- Projectiles fired in sequence (not in the same group) are not covered by that rule. Tier 4, unverified: forum/search summaries only. Not confirmed on an allowed source, so treat as unknown.
- Official GGG staff statement on shotgunning in PoE2: **Not found.** The forum thread "Spark - Shotgunning or Shared Memory?" (https://www.pathofexile.com/forum/view-thread/3680756) has no staff reply. Its community answers say Spark projectiles could theoretically all hit one target, that this is unlikely, and that PoE1 hitbox-memory rules probably apply unless a skill says otherwise. Tier 4. No version given.

### 1b. Skills that state multi-hit explicitly (poe2db gem text, tier 2)
- Freezing Shards: "Multiple Projectiles can hit the same enemy." Source: https://poe2db.tw/us/Projectile (quoted in the same page). Version: not stated.
- Ethereal Knives: "multiple of which can Hit the same target". Source: https://poe2db.tw/us/Projectile. Version: not stated.
- Whirling Blades: "Multiple knives can hit the same target." Source: https://poe2db.tw/us/Projectile. Version: not stated.
- Fragmentation Rounds (crossbow): fragments "can hit the same target" and combine damage when they hit at the same time. Source: a search summary only (tier 4). Not verified on poe2db. Treat as unconfirmed.

### 1c. Skills that state one hit per target (poe2db gem text, tier 2)
- Spiral Volley: "Each target can only be Hit once." Source: https://poe2db.tw/us/Spiral_Volley. Version: not stated on the text. Patch notes on the page: 0.4.0 damage change, 0.2.0 "30% more Damage per Frenzy Charge Consumed (previously 20%)". No date shown.

### 1d. Pierce, Chain, Fork (poe2db mechanic pages, tier 2)
- Chain: "Enemies cannot be targeted more than once in the same Chain." Source: https://poe2db.tw/us/Chain. Date: not shown.
- Chain priority: "Projectiles Splitting, Piercing or Forking take priority over Chaining." Source: https://poe2db.tw/us/Chain.
- Fork: "Projectiles that Fork split into two the first time they collide with an enemy and do not Split from it or Pierce it." Source: https://poe2db.tw/us/Fork (Fork Ref). Date: not shown.
- Fork damage: "30% less Damage after Forking" (previously 50%, changed in 0.2.0). Source: https://poe2db.tw/us/Fork.
- Pierce: the mechanic page only says "Projectiles that Pierce can pass through a target while still damaging them." Whether a pierced target can be hit again by the same projectile is **not stated**. Source: https://poe2db.tw/us/Pierce.
- Pierce III: "Pierce an unlimited number of enemies, losing damage as they do so." Source: https://poe2db.tw/us/Pierce.
- Return: Breachlord's Amalgam: "making the Projectiles return, piercing through targets as they do so." Source: https://poe2db.tw/us/Projectile. Soaring Midnight: "Hurl your Shield as a Projectile which Returns to you at the end of its flight." Source: same page. Hit-once-per-return rule: not stated on allowed sources.

### 1e. Other multi-hit notes
- Glacial Lance (tier 2, https://poe2db.tw/us/Glacial_Lance): the page does NOT say each target is hit once. It is a "Piercing lance". Version 0.5.0: "can now benefit from effects that cause projectile count modifiers to apply to something else instead". Earlier search claim that it is hit-once was wrong and is dropped.
- Area skills and AoE hits: no allowed source found for a general rule. Tier 4 forum post (Steam) claims AoE is not limited by the single-projectile rule. Unverified.
- Tornado Shot / secondary-projectile hit memory and Path of Building "Count" input for projectiles: only PoE1-era forum sources were found. **Not verified for PoE2.** PoB2 behaviour not found.

---

## 2. Damage pipeline

- Critical Damage Bonus: "Multiplies the damage dealt by Critical Hits. Default value is +100% (i.e. twice as much damage)." Source: https://poe2db.tw/us/Critical_Damage_Bonus (tier 2). Page version: not shown. Passive "(6—10)% increased Critical Damage Bonus" appears on the same page.
- "Critical Strike Multiplier" is not defined as a separate stat on allowed sources. Whether it was renamed to Critical Damage Bonus, and when, is **not found**. The term appears in 0.2.x item and passive text per search summaries (tier 4, unverified).
- Critical Hit chance (passive, tier 2, https://poe2db.tw/us/Critical_Strike): "Chance to Hit with Attacks can exceed 100%" and "Gain additional Critical Hit Chance equal to 25% of excess chance to Hit with Attacks". Page version: not shown.
- Accuracy and distance falloff (tier 2, https://poe2db.tw/us/Accuracy): "Player Attacks incur an Accuracy penalty based on distance from the origin of the damage to the target, with no penalty for targets within 2 metres and up to 90% less Accuracy for targets further than 9 metres away." Accuracy is "checked against the targets Evasion". No hit-chance formula on the page. Version: not shown.
- Base damage, added damage, increased vs more, conversion, penetration, and resistance rules: **not researched in this pass** (the poe2db Damage page was not fetched).

---

## 3. Ailments

### Ignite (tier 2, https://poe2db.tw/us/Ignite, date and version not shown)
- "Ignite is an Ailment that deals Fire damage over time, and lasts for 4 seconds by default."
- "The base Magnitude of Ignite is Fire damage per second equal to 20% of the Fire damage dealt by the Hit that inflicted it."
- "This is calculated using the final damage dealt by the Hit, but not any modifiers on the target"
- "This Magnitude is not further affected by any modifiers to the damage you deal."
- Compounding: "When Igniting a target which has already been Ignited by the same use of this Skill, the existing Ignite is removed".
- Aggravated: "Ignite that has been Aggravated deals 100% extra damage."

### Bleeding (tier 2, https://poe2db.tw/us/Bleeding)
- "The base Magnitude of Bleeding is Physical damage per second equal to 15% of the Pre-mitigation Physical damage"
- "Bleeding is an Ailment that deals Physical damage over time, and lasts 5 seconds by default."
- "Bleeding deals an extra 100% damage while the target is moving, or if the Bleeding is Aggravated."
- Each Bleeding debuff is tracked separately. No explicit stacking limit stated.

### Poison (tier 2, https://poe2db.tw/us/Poison)
- "Poison is an Ailment that deals Chaos damage over time, and lasts 2 seconds by default."
- "Damage from Poison bypasses Energy Shield."
- "The base Magnitude of Poison is Chaos damage per second equal to 20% of the Pre-mitigation Physical"
- "Physical and Chaos damage from Hits Contribute to Poison Magnitude."
- "Damage does not Contribute to Poison chance, so it cannot be inflicted without an explicit source of Poison chance."
- Simultaneous limit is item/passive-based: "Targets can be affected by +1 of your Poisons at the same time".

### Shock (tier 2)
- Mechanic page not found on poe2db. /us/Shock is the support gem page. /us/Shocked: "Debuff inflicts increased damage taken." Magnitude, cap, and duration **not found**. Source: https://poe2db.tw/us/Shocked.
- Shock support gem version notes (https://poe2db.tw/us/Shock): 0.3.0 "Shock now lasts 8 seconds on non-players by default (previously 4 seconds). It still lasts 4 seconds on players."; 0.5.0 "20-30% increased Magnitude of Shock you inflict (previously 15-25%)"; 0.5.2 "15% increased Magnitude of Shock you inflict" and "15% reduced Effect of Shock on you".

### Freeze / Chill (tier 2, https://poe2db.tw/us/Freeze)
- Freeze support: "Supported Skills cause 50% more Freeze Buildup".
- 0.2.0: "Freeze now builds up roughly 48% slower on enemies."
- 0.2.0: Icebreaker: "additional Freeze Threshold equal to 50% of Maximum Energy Shield (previously 100%)".
- 0.2.0: Frost Nexus "Chilled Ground for 8 seconds when they Freeze an Enemy (previously 4)".
- 0.4.0: Chill "Now has equal Magnitude of Chill inflicted as Freeze Buildup." (several skills)
- Base freeze buildup and threshold numbers: **not found**.

### Electrocute (tier 2, https://poe2db.tw/us/Electrocute)
- Support gem: "Lightning Damage from Supported Skills can inflict Electrocute, but Supported Skills cannot inflict Shock."
- "Lightning Damage from Supported Skills Contributes to Electrocution Buildup"
- 0.4.0 Voltaic Mark: "No longer makes the target susceptible to Shock or causes an explosion."
- Damage-taken effect of Electrocute: **not found**.

### Exposure (tier 2, https://poe2db.tw/us/Exposure)
- "Exposure is a type of Debuff that lowers the affected enemy's Total Elemental Resistances."
- "By default it lowers Resistances by -20% and lasts for 4 seconds"
- "this can cause the enemy's Resistance to become negative."

### Heavy Stun (tier 2, https://poe2db.tw/us/Heavy_Stun)
- "Physical damage, and player (but not monster) Melee Damage, each cause 50% more Heavy Stun buildup."
- "prevent them from taking actions for a few seconds." Stunned enemies count as Immobilised. Harder to Heavy Stun again for a short time.
- Players and their Minions usually cannot be Heavy Stunned.
- Heavy Stun damage bonuses (e.g. "20% increased Melee Damage against Heavy Stunned enemies"): search summary only, tier 4. Not verified on the page.
- Crushing Blows cause Heavy Stun on Primed enemies (poe2db /us/Crush, search summary only). Not verified.

---

## 4. Curses, exposure, marks, debuffs

- Curse limit: the mechanic page does not state a base number of curses an enemy can have. It is mentioned only in item/passive text (https://poe2db.tw/us/Curse): "Curses you inflict ignore Curse limit" (Liminal Coil); "Only applies to restrictions that use the word "Limit"." (Overabundance III). Base limit: **not found**.
- Exposure: see section 3.
- Armour break ("Fully Broken Armour"): **not researched in this pass**.

---

## 5. Attack mechanics

- Heavy Stun: see section 3. Buildup is "based on damage dealt". Monsters have a Heavy Stun Threshold that varies by type.
- Frenzy charges: Spiral Volley consumes Frenzy Charges for damage (tier 2, https://poe2db.tw/us/Spiral_Volley). Glacial Lance "Consumes a Frenzy Charge if possible" (tier 2, https://poe2db.tw/us/Glacial_Lance). Frenzy charge per-charge effect: page fetch returned 404, **not found**.
- Combo/stance, weapon swap, Spirit-reserved buffs/heralds, meta/trigger gems (Cast on Critical), and energy: **not researched in this pass**.

---

## 6. Support gem system

- 0.3.0 (official, tier 1, Content Update 0.3.0 "The Third Edict", https://www.pathofexile.com/forum/view-thread/3826682; post date not shown, infographic URL contains 2025-08-20): "One of the major issues is the limitation of only having one support gem of each type on your character." / "We've removed the restriction of having one of each support gem per character." / "You can use as many copies as you like." Also: "We've also introduced 40 Lineage Supports, much more powerful Supports that are only available in Endgame." 
- So the old one-copy-per-character rule is removed as of 0.3.0. The earlier idea that lineage supports are single-copy is **superseded** for 0.3+ by this official text. Lineage-specific copy limits (if any) in 0.5: **not verified**.
- Supports per skill (count limit): **not found** in the 0.3.0 official text.
- Attribute-requirement change (0.3.0, official): "Having a Skill with socketed Support Gems you do not meet the attribute requirements for now disables just those Supports instead of disabling the entire Skill."
- Uncut gems: **not researched**.

---

## Open items for follow-up
1. Official GGG answer on projectile re-hit (shotgunning) for PoE2; check 0.5 patch notes official thread text (only the forum index was retrieved; the 0.5.0 thread URL was not found).
2. PoB2 "Count"/projectile hit config behaviour.
3. Damage pipeline (poe2db Damage page), penetration, more vs increased.
4. Shock magnitude and cap, Freeze base numbers, Electrocute damage-taken, curse limit base value.
5. Frenzy/Power/Endurance charge effects, combo/stance, weapon sets, heralds, Cast on Critical.
