---
game: poe2
game_version: "1.0.0 (Full Release, live 2026-12-11)"
last_verified: 2026-12-11
sources:
  - "https://pathofexile2.com/news/683 (official 1.0.0 patch notes, posted 2026-12-08 with an 'Updates for 8th December' log; tier 1). Lines are paraphrases written by extraction agents. A script checked that each one comes with an exact quote from the notes and that its numbers appear in that quote; a sample was also read by hand. When wording matters, read the notes."
  - "https://poe2db.tw/us/Keywords (in-game keyword text, 1.0 data, read 2026-12-11; tier 2): the Shadow mechanics section only"
  - "https://pathofexile2.com/internal-api/content/game-passive-skill-tree (official 1.0 tree data, read 2026-12-11; tier 1): class start overrides and Shade notables"
note: "Patch-note text only: no PoB numbers (PoB-PoE2 has no 1.0 release yet). GGG may amend the notes before or after launch; re-check against the page when it matters."
topic: "PoE2 1.0.0: core mechanics and passive tree changes"
---

# PoE2 1.0.0: core mechanics and passive tree changes

Systemic changes (ailments, debuffs, flasks, charms, Spirit buffs, hazards) and the passive tree overhaul. The new tree's data is not in these notes: GGG said it would publish the tree JSON shortly before release. `current.md` summarises what matters most for builds.

## Player Changes

- Campaign experience: adjusted to reduce players being underlevelled relative to monsters
- Corrupted Blood: reworked into a debuff causing additional Life Loss when taking damage
- Corrupted Blood: can be inflicted up to half maximum Life by default
- Corrupted Blood: Life lost to damage removes an equal amount of Corrupted Blood, doubling the Life loss
- Corrupted Blood: Life loss beyond the removable Corrupted Blood is not doubled
- Corrupted Blood: excess Life Recovery harmlessly removes it
- Corrupted Blood: hits that inflict it cannot also remove it
- Decay: new debuff applied by a number of Chaos skills
- Decay: applied by Contagion, Essence Drain and Profane Ritual; removable by Soul Extraction
- Opening Blows: new keyword for hits against enemies above a Life threshold
- Opening Blows: Life threshold is 65% for Normal, 80% Magic, 90% Rare, 95% Unique enemies
- Marohi Erqi: now Opening Blows Heavy Stun enemies (was Heavy Stuns enemies on Full Life)
- Decimating Strike: now removes between 5% and 30% of Life via Opening Blows
- Poison: base duration now 4 seconds (was 2)
- Necrotic Poison: new Poison type that does not count toward the maximum Poisons on a target
- Gas Clouds: now always inflict a single Necrotic Poison while targets remain in the cloud
- Gas Clouds: no longer repeatedly inflict new poisons while targets stay in the cloud
- Gas Clouds: a target cannot be affected by multiple Gas Cloud poisons at once
- Bleeding: base Magnitude now 30% of pre-mitigation Physical damage per second (was 15%)
- Bleeding: base duration on Monsters now 8 seconds (was 5 seconds)
- Ignite: base duration now 5 seconds (was 4 seconds)
- Ignite spread from Wildfire and similar effects: now every 0.5 seconds (was 1 second)
- Arcane Surge: buff now lasts 8 seconds (was 4)
- Volatility buff: removed from the game; related support gems deleted on login
- Exposure: now -30% to Elemental Resistances by default (was -20%)
- Trial of the Sekhemas: damage dealt to Ward now causes Honour loss
- Charm Slots: maximum now 6 (was 3)
- Critical Weakness: now +1% Total Critical Hit Chance, no longer scaling with Hit crit modifiers (was Base Critical Hit Chance)
- Critical Weakness: duration now 8 seconds by default (was 4)
- Critical Weakness: maximum stacks now 10 (was 20)
- Armour Break and Fully Broken Armour: base duration on Enemies now 15 seconds (was 12)
- Fully Broken Armour: now 25% increased Physical Damage taken (was 20%)
- Sundered Armour: now an additional 25% increased Physical Damage taken (was 20%)
- Impale: now easier to apply, with new Passive Skill Tree options to invest in it
- Impale: default stack limit now 20 (was 60)
- Impale: extracting from a Poisoned target causes an explosion dealing 20% of the stored damage within 1.5 metres and inflicting Festering Wounds (+2% Poison effect per stack, 4 s, max 20); 10/12/26 update, was 100% in the 8 December text
- Impale: hits that can inflict Impale are now always prevented from extracting it
- Dreadfist: no longer has the Critical Hits cannot Extract Impale modifier, now automatic from its Critical Hits inflict Impale modifier
- Freeze and Pin: can now be Consumed on enemies multiple times before immobilisation is removed
- Freeze and Pin: consumable once on Normal and Magic enemies, twice on Rare, three times on Unique by default
- Freeze and Pin: enemies become immune only after enough consumes to fully remove the debuff
- Freeze and Pin: additional methods now exist to increase the consume count
- Flasks: potency significantly enhanced for much better sustain, aiming for parity with Life or Mana Leech
- Withered: now 5% increased Damage over time Taken (was 5% increased Chaos Damage Taken)
- Withered: can now be inflicted up to 10 times
- Jagged Ground: base duration now 4 seconds
- Jagged Ground: now slows enemies' movement speed by 40% by default
- Archon of Undeath: now 25% more Undead Minion Damage (was Minion Damage)
- Archon of Undeath: Undead Minion Command Skills now 100% increased Cooldown recovery (was 200% more Cooldown Recovery Rate)
- Combo falloff: now always occurs after 6 seconds, not set per Skill and Support gem
- Dual wielding: attacks hitting with both weapons in one use now always use average attack speed of both weapons
- Dual wielding: triggered attacks from a weapon hit now consistently use that weapon's damage
- Dual wielding: other triggered attacks now consistently alternate weapons
- Spirit buffs: effects granted by Rite of the Passage and other sources changed; details follow
- Spirit Of The Owl: 25% increased Energy Shield Recharge Rate, 30% increased Damage, 20% of Damage as Extra Cold Damage
- Spirit Of The Owl: periodically summons a spiritual Owl that conjures a Freezing and Chilling Cold tornado
- Spirit Of The Serpent: 20% of Damage as Extra Chaos Damage, 50% increased Poison Magnitude, 30% increased Damage
- Spirit Of The Serpent: accompanied by Spiritual Snakes that periodically strike with Poisoning Chaos Damage
- Spirit Of The Primate: 30% increased Minion Damage, +23% Chaos Resistance, +3% Maximum Chaos Resistance
- Spirit Of The Primate: periodically summons a group of spiritual Primates
- Spirit Of The Bear: 30% increased Life Regeneration Rate, 60% increased Stun Threshold and Stun Buildup, 8% reduced damage taken
- Spirit Of The Bear: periodically summons a spiritual Bear whose slams deal extra Stun Damage
- Spirit Of The Boar: 20% of Damage as Extra Physical Damage, 50% increased Bleeding Magnitude, 8% reduced damage taken
- Spirit Of The Boar: periodically summons spiritual Boars that explode, dealing Physical Damage and Aggravating Bleeding
- Spirit Of The Ox: 50% reduced Slowing Potency of Debuffs on you, 60% increased Elemental Ailment Threshold and Armour, 8% reduced damage taken
- Spirit Of The Ox: periodically summons a stampede of Oxen that tramples and crushes enemies
- Spirit Of The Wolf: 10% increased Skill Speed, 5% increased Movement Speed, Break Armour equal to 10% of Hit Damage
- Spirit Of The Wolf: periodically summons a spiritual Wolf that uses a Maiming dash attack
- Spirit Of The Stag: +3% to all Maximum Elemental Resistances, 10% increased Skill Speed, 5% increased Movement Speed, 20% of Damage as Extra Lightning Damage
- Spirit Of The Stag: periodically summons a spiritual Stag that calls down Shocking Lightning bolts
- Spirit Of The Cat: 60% increased Evasion Rating, 30% increased Critical Hit chance, 10% increased Skill Speed, 5% increased Movement Speed
- Spirit Of The Cat: periodically summons a flurry of spiritual Cats that deal heavy damage to low Life enemies
- Channelled skills: after ending or interruption, reuse needs input released and re-pressed, not as soon as possible; Parry excepted
- Power: players now have 1 Power where relevant (was 5)
- Companions: separate Revival Timer, reviving after 15 seconds
- Hazards: can now only be triggered while armed
- Hazards: duration only ticks down while armed
- Hazards: end-of-duration triggers no longer ignore arming time
- Hazards: end-of-duration triggers no longer reset duration on rearming, so they fire as soon as rearmed
- Player Minions: no longer occasionally move around while idle
- Seven Pillar landmark in Qimah: bonus removed for existing characters due to Interludes being removed

## Passive Skill Tree Changes

- Passive Tree: existing characters granted a free Passive Tree refund
- Jewel Sockets: no longer appear on the main attribute highways
- Jewel Sockets: now 63 across the tree, placed behind Notables and connecting tree parts
- Jewels: missing socketed Jewels can be reclaimed to main inventory with /reclaimjewels
- Duelist and Mercenary section: 140 new Duelist-themed Passive Skills added
- Shadow and Monk section: 166 new Shadow-themed Passive Skills added
- Huntress and Ranger section: 31 new Huntress-themed Passive Skills added
- Warrior section: 22 new Fissure-themed Passive Skills added
- Fragment Skills: 20 new Passive Skills interacting with them added
- Warrior and Druid section: 37 new Totem Passive Skills added
- Witch and Sorceress section: 23 new Physical Spell and Pin Passive Skills added
- Witch and Sorcerer section: 23 new Mana Flask Passive Skills added
- Huntress and Ranger section: 35 new Flask Passive Skills added
- Witch and Sorceress section: 12 new Decay Passive Skills added
- Druid section: 5 new Recoup Speed Passive Skills added
- Small Passives granting Recoup: now 4% (was 3%)
- Mercenary section: 8 new Ignite Speed and Fire Damage Passive Skills added
- Emergency Aid keystone: Companions use your Life Flasks when reaching Low Life
- Trarthan Ingenuity keystone: Grenade Skills usable with any Main Hand Martial Weapon
- Trarthan Ingenuity keystone: Grenade Skills require consuming 10 Mana Flask charges
- Arcane Archery keystone: a Wand can be equipped while wielding a Bow
- Arcane Archery keystone: bonuses gained from Equipped Wand are 50% reduced
- Withering Disintegration keystone: Withered you inflict also increases Chaos Hit Damage Taken
- Withering Disintegration keystone: you deal no Damage over Time
- Indomitable Will keystone: Energy Shield-based Stun or Ailment Threshold modifiers now use maximum Mana instead
- Embrace the Night keystone: you have no Spirit
- Embrace the Night keystone: Base Maximum Nightguard 100, +10 per level
- Embrace the Night keystone: damage taken reserved from Nightguard before Life or Energy Shield
- Embrace the Night keystone: Nightguard Reservation lasts 5 seconds
- Pain Attunement keystone: 20% more Damage for 8 seconds when Hit on Low Life
- Pain Attunement keystone: Hits against you have 50% more Critical Damage Bonus
- Unwavering Stance keystone: cannot be Light Stunned
- Unwavering Stance keystone: Hits taken while Sprinting build up 35% Heavy Stun instead of Heavily Stunning
- Unwavering Stance keystone: Sprint bonus is halved
- Dance with Death keystone: removed (11/12/26 update; the 8 December text said it was reworked and moved to the Duelist area)
- Passive Tree: sources of Maximum Endurance, Frenzy and Power Charges removed, except the Notables with Charge bonuses
- Notables granting Maximum Charges: now +1 Maximum of a Charge (was +2)
- Notables that had +1 Maximum Charge: now higher values of the paired stats instead
- Slam Aftershock: all sources of its chance are now Surpassing
- Slam Aftershock: the amount of these stats available has been increased
- Passive Tree: almost all sources of increased Critical Hit chance removed
- Critical Hit chance nodes: generally replaced with conditional damage from Critically Hitting or Critical Damage Bonus
- Passive Tree: sources of Bleeding and Poison removed
- Incision: sources removed from the Passive Skill Tree
- Passive Tree: sources of Armour Break, Blind, Daze and Impale removed
- Flask Passive Skills: bonuses during Flask Effects now granted for a fixed duration
- Mana Flask Recovery Rate passives: values multiplied about 2.5 times, most now 25% (was 10%)
- Life Recovery from Flasks passives: values multiplied about 2 times, most now 20% (was 10%)
- Flask charges per Second passives: values multiplied about 2.5 times, most now 0.25 per Second (was 0.1)
- Notables granting Maximum Charges: now +1 Maximum of a Charge (was +2)
- Growing Peril: now 1% increased Chaos Damage over Time per Capped Chaos Resistance (was per Volatility)
- Crystal Immunities: requires more support gems of one colour than any other, not over half (clarified)

## Shadow mechanics, from the in-game keyword text (poe2db Keywords, 1.0, read 2026-12-11)

Any class can use these; they are not Shadow-only.
- **Shade**: a spectral clone of you; enemies target it as if it were you. Shades don't move or act on
  their own, but **Ambushing with a Melee Attack makes each Shade in range Echo that attack**. Default
  duration 6 s (affected by Skill Effect Duration), default **Shade Limit 3**. Shades follow your
  current weapon set.
- **Echo** (clones such as Shades): 50% less damage, otherwise identical, part of the same skill use;
  the damage is dealt by you.
- **Spectral Shade**: 100% of physical damage converted to chaos. The tree notable **Veil Beyond Death**
  ("Your Shades are Spectral") grants it.
- **Ambushing**: an attack used from Stealth that breaks Stealth. It expends all your Darkness for 2%
  more damage per Darkness. **Default maximum Darkness is 30 for every character**; it decays only
  after 30 s without gaining any. Darkness and Rage push each other out; Valour blocks both.
- **Engulfed in Darkness**: Blinds; impaling an Engulfed target grants 1 Darkness (up to 50/s).
- **Glory**: each skill gains and loses its own Glory separately (Eclipse, Archon of Chayula and
  Nightmare don't share a pool).
- Shade notables on the tree that a Monk can reach (official tree, distance from the Shadow/Monk
  start): Veil Beyond Death (19 nodes), Deceptive Coin and Dissimulation (+1 Shade Limit each, 17),
  A Debt to Darkness (+5 max Darkness, 16), Substitution (Shade life, recoup, 15), Whispers from the
  Dark (enemies near Shades are Haunted, 15), Prospero's Due (Power Charges into extra Shades).
- **Shared start, different nodes**: Shadow and Monk share a start, and 35 nodes around it change by
  class (`overridePairs` in the tree data). Shadow-only versions near the start include From the
  Shadows (30% Ambush damage), Assassinate, Careful Planning, Weak Points, Shadewalk and Nimble Hands;
  a Monk sees Mystic Stance, Crashing Wave, Flow State, Essence of the Storm, Step Like Mist and
  Flow Like Water there instead. Nodes further out are the same for both.
- **Shroud** (poe2db, re-read 2026-12-11; an earlier render showed a 25 Spirit buff instead): tier 1
  dagger Attack, 9 s cooldown; dash in a direction, enter Stealth, leave a Shade that hits and Blinds
  within 2.5 m (Uniques within 8 m). A kill resets the cooldown if it has no uses left and you are
  not in Stealth. Usable while using other skills.

## Poison speed and Necrotic Poison (keyword text and official tree, read 2026-12-11)

- **Poison** lasts 4 s by default (keyword text). **Necrotic Poison** behaves like regular poison but
  does not count toward the poison limit (any number can stack) and can never spread.
- "Poisons deal damage X% faster" shortens the poison and raises its damage per second, total
  unchanged (PoB 0.24 divides duration by the faster rate; PoB has no Necrotic Poison or Lethal Venom).
- Assassin's **Lethal Venom**: 30% faster; no new regular poison while one is on the target; an
  expiring regular poison has a 50% chance to come back as Necrotic for an unscalable 16 s. So the
  shorter the regular poison and the sooner you re-poison after it expires, the more Necrotic
  stacks build up (estimate: 0.5 × 16 / cycle time). Unverified: whether the Necrotic copy keeps the
  original magnitude and the faster rate.
- Shortening sources on the official tree (distance in nodes from the Shadow/Monk start): 8 × Faster
  Poison small nodes (5% each, 12–19), Fast Acting Toxins (damaging ailments 12% faster, 23), 2 ×
  Faster Ailments (5%, 21–22), Building Toxins (20% reduced poison duration, 20). Supports: Escalating
  Poison (20% less duration), Tacati's Ire (2% faster per Rage; Rage pushes out Darkness). Slower:
  Idol of Thruldana in martial weapons (10% slower on poe2db; see the conflict below). Many poison notables add duration (Lasting
  Toxins, Infused Edge, Instilled Venom, Festering Wounds), which works against this plan.
- **Cobra Lash**: its first hit on a target with regular poison removes it and inflicts Necrotic
  Poison based on Cobra Lash's damage, on that target and on targets it chains to.

### How short can the regular poison get for Lethal Venom (research 2026-12-11)

Sources (poe2db 1.0 gem, keyword and rune pages, official tree; PoB 0.25.0 data where marked).

- **Supports.** Swift Affliction I: 30% more damaging ailment magnitude (new in 1.0) and 20% less
  duration of the skill and its damaging ailments. Swift Affliction II: same with 10% less. Acute
  Affliction (renamed Swift III, same category, so only one of them): 30% less duration, and its 50%
  more is for non-ailment damage only, so it does nothing for poison. Swift I beats Acute on
  stacks × magnitude. Escalating Poison (own category, stacks with Swift): 20% less poison duration.
  Tacati's Ire (lineage, level 65): 2% faster per Rage. Compressed Duration is Skill Effect Duration
  only, not poison.
- **Under Lethal Venom only one regular poison is on a target at a time**, so every "+1 poison" line
  (Building Toxins, Escalating Poison, Viper Strike's dual-wield extra, the idol) does nothing there.
  Only the duration part counts. Viper Strike's two dual-wield hits land together and the second
  is blocked, so count poisoning attacks per second, not hits.
- **Idol of Thruldana conflict:** poe2db 1.0 says martial weapon "Poisons you inflict deal Damage 10%
  slower, +1 poison"; PoB 0.25.0 data says "25% reduced Poison Duration, +1 poison". Check in game.
- **Items:** Emerald jewels "Damaging Ailments deal damage (4–6)% faster" (poe2db). "(14–20)% faster"
  ailments mods exist only in PoB data (not found on poe2db ring, amulet, glove or dagger pages).
  "50% less Poison Duration": Pathfinder's Overwhelming Toxicity (not Shadow), and a
  `VolkuurLessPoisonDurationUnique__1` / "Volkuur's Clutch" stat in game data with no poe2db item
  page (treat as not obtainable).
- **Cycle model:** a new regular poison lands only on the first poisoning attack after the old one
  expires, so cycle = attack interval × ceil(duration / attack interval) and Necrotic stacks ≈ 8 /
  cycle. Shortening the poison below the attack interval gains nothing: the cap is 8 stacks per
  poisoning attack per second (0.2 s only pays at 5 attacks/s, 0.1 s at 10).

Estimate (our arithmetic; PoB cannot model Lethal Venom): duration D = 4 × (1 − reduced) × less ÷
(1 + faster). Stacks shown as the range between perfect timing and a full attack interval of waiting.

| Setup | Faster | D | Necrotic stacks at 4 attacks/s |
|---|---|---|---|
| Lethal Venom only | 30% | 3.08 s | 2.4–2.6 |
| + tree faster (8 small, 2 ailment, Fast Acting Toxins) + 2 jewels at 6% | 104% | 1.96 s | about 4 |
| + Building Toxins | 104% | 1.57 s | 4.4–5.1 |
| + Escalating Poison | 104% | 1.25 s | 5.3–6.4 |
| + Swift Affliction I (also 30% more magnitude) | 104% | 1.00 s | 6.4–8.0 |
| + Tacati's Ire at 30 Rage held | 164% | 0.78 s | 7.8–10.3 |
| + PoB-only mods (20% faster ailments, idol as 25% reduced) | 184% | 0.50 s | 10.7–16 |
| + "50% less" unique (not obtainable) | 184% | 0.25 s | 16–32 |

So with sources poe2db confirms, the floor is about 1.0 s (0.75–0.8 s with Tacati's Ire and 30
Rage); 0.1–0.2 s is not reachable. Unknown, test in game first: whether the 16 s Necrotic copy keeps
the regular poison's damage per second (if yes, "less duration" costs nothing), whether faster
applies to it, and any minimum duration or server-tick floor.

**Fast Rot (Undying Hate).** An Abyssal notable that Undying Hate (Timeless jewel, Very Large
radius, in 1.0 data with 4 Desecrations) can put on a conquered notable, depending on the seed:
"2% increased Magnitude of Damaging Ailments per 10 Tribute; 1% reduced Duration of Damaging
Ailments per 10 Tribute" (poe2db). Each allocated small passive in the radius becomes "+5 to
Tribute" and loses its own stat; attribute nodes keep theirs and add +3 (PoB 0.25 PassiveSpec).
Notables in the radius are replaced too. So the jewel must sit away from the Faster Poison nodes
and Building Toxins (socket 53779 covers two Faster Poison nodes and Building Toxins; 51396 covers
none). Estimate: about 100 Tribute gives 10% reduced, which is additive with Building Toxins, so
1.00 s becomes about 0.88 s (roughly one more Necrotic stack). PoB 0.25 has no seed table, so it
cannot show which seed gives Fast Rot on which notable.

### Conversion skills: Viper's Bite and Cobra Lash (new in 1.0, poe2db 2026-12-11)

> **Announced 2026-12-15, not live yet:** Cobra Lash will spread the target's non-Necrotic poisons
> without consuming them and prefer chaining to unpoisoned enemies (GGG "What We Are Working On").
> The Cobra Lash lines below describe the live 1.0.0b text. See `launch-week.md`.

- **Viper's Bite** (tier 9 dagger Strike, Dex/Int, 70% attack speed, 182–312% damage; dual wield:
  each weapon hits separately at 35% less): if the target is poisoned, all regular poison on it
  becomes Necrotic and its duration is refreshed. Inflicting Necrotic Poison whose total predicted
  damage is at least 10% of the target's Ailment Threshold lures a serpent (two hits, Necrotic poison,
  50% more magnitude, 1.8 m bite). Quality: up to 20% more poison magnitude and up to 30% chance for
  a second serpent.
- **Cobra Lash** (tier 5 dagger projectile, Dex/Int; dual wield: 30% more attack speed): each
  projectile's first hit on a target with regular poison removes it and inflicts that many Necrotic
  Poisons based on Cobra Lash's damage, on that target and on later chained targets. Chains +4–6
  when Ambushing; cannot otherwise poison. Quality: up to 20% increased poison duration and extra
  chains after hitting a poisoned target.
- Base poison limit is 1 (PoB CalcSetup); Rage max 30 (keyword text).
- **They do not help the Lethal Venom fast-poison plan.** Converting the single regular poison
  before it expires gives up Lethal Venom's 50% roll at a 16 s copy, and the converted Necrotic keeps
  the shortened duration (our reading of "duration is refreshed": the poison's own scalable duration).
  Cobra Lash's Necrotic uses Cobra Lash's own hit, so it loses Viper Strike's 120% more magnitude:
  a clear tool, not a boss upgrade.
- **A separate conversion plan** would skip Lethal Venom, which caps each conversion at one regular
  poison. It would instead stack poison limit (Viper Strike's dual-wield +1, Building Toxins, Escalating
  Poison) and duration (Lasting Toxins 40%, Escalating Toxins up to 100%).
- Estimate (our arithmetic; assumes 1.5 attacks/s daggers with 50% increased attack speed, 2 poisons
  per dual-wield Viper Strike; serpent left out): with both Lasting Toxins and Escalating Toxins, about
  16–17 Necrotic stacks; with Lasting Toxins only, about 9–10. The Lethal Venom fast plan is about
  6–8 stacks at 30% more magnitude (Swift Affliction I), so about 8–10 in comparable terms.
  Comparable on paper; test before choosing.
- Test in game first: how often the serpent (Necrotic, 50% more magnitude, not limited by the poison
  cap) triggers on bosses; whether Viper's Bite's own hit poisons before or after converting; and what
  duration the converted poison gets.
