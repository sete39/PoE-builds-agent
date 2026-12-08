---
game: poe2
game_version: "1.0.0 (Full Release, live 2026-12-11)"
last_verified: 2026-12-08
sources:
  - "https://pathofexile2.com/news/683 (official 1.0.0 patch notes, posted 2026-12-08 with an 'Updates for 8th December' log; tier 1). Lines are paraphrases written by extraction agents. A script checked that each one comes with an exact quote from the notes and that its numbers appear in that quote; a sample was also read by hand. When wording matters, read the notes."
note: "Patch-note text only: no PoB numbers (PoB-PoE2 has no 1.0 release yet). GGG may amend the notes before or after launch; re-check against the page when it matters."
topic: "PoE2 1.0.0: endgame, league, monster, UI changes and build-relevant bug fixes"
---

# PoE2 1.0.0: endgame, league, monster, UI changes and build-relevant bug fixes

Atlas and endgame changes, then bug fixes that change how a build plays (crashes, visuals and text fixes left out). A fixed bug can make a build weaker than its 0.5 numbers suggested.

## Endgame Changes

- Core Atlas Tree: recreated with far fewer nodes, 75 points now needed to fully allocate; some difficulty nodes made optional
- Core Atlas Tree points: now only from maps with fortress or quest icons; fortress maps no longer completed for you
- League Pinnacle bosses: Atlas Passive Points awarded now 3 (was 6)
- Crisis Fragments, Origin Cradle, Origin Spark: no longer scale with Area Tablet waystone-quantity modifier; still scale with Waystone chance
- Listed maps can now be failed, so they cannot be repeated on death
- Ancient Modifiers: no longer appear in City Biomes
- Doryani's Dam: River option now also lets Azmeri Spirits influence Rare Monsters
- Doryani's Archaic Corruption: adds 13% chance when Corrupting Essences to Corrupt them an additional time
- Secrets of the Azmeri (replaces Eastern Knowledge): Possession for 0.5 seconds per 10 empowerment, max empowerment 50% reduced
- Jado's Stolen Relics: Strongbox now an Ornate Strongbox that Intriguing Designs cannot disable
- Azmeri Bloodline: Rogue Exiles Possessed by an additional random Spirit, plus 2 additional Azmeri Spirits
- Spirit-releasing Atlas Passives: now give a bonus per empowerment, spawning the Spirit if released
- Sacred Sap: Monsters Possessed by Sacred Spirits now have 20% reduced chance to Release Spirits on death
- Twilight Reliquary: 2259 more foiled Unique Item options added
- Corrupted Precursor Beacon: 48 new Unique item reward options added
- Corrupted Precursor Beacon: Swords, Daggers and Traps added as reward options
- All weapon types can roll the guaranteed "of Unmaking" modifier

## League Changes

- Ruins of Kingsmarch: quick-travel button back to the ship after defeating The Aberration
- Dormant Burrower objects: collision removed, no longer block access in Sloughed Gully
- Simulacrum Splinter: drops no longer withheld until end of Delirium Encounters
- Amanamu's Void Omens: now only have a chance to drop, rather than 100% chance
- Abyssal Omens: now scale with quantity modifiers but have a lower base drop chance
- Rogue Exiles: can be found near an Abyss without becoming Lichborn
- Four Omens of Chaotic (Rarity, Quantity, Monsters, Effectiveness) no longer obtainable
- Lament, Portent, Absent amulets: Lament most common, Portent rarer, Absent rarest
- Summoning Circle Runes: spawn a checkpoint only if the Summoning Circle checkpoint was activated
- Aoife quest: if Aoife not met, quest now directs player to travel to Caer Tarth

## Monster Changes

- Rattlecage (Trial of the Sekhemas): drops an Uncut Spirit Gem on first defeat
- Mighty Silverfist (tamed as beast): base Critical Hit chance now 15% (was 25%), no additional Critical Hit Damage
- Zekoa (tamed as beast): base Critical Hit chance now 15% (was 25%), no additional Critical Hit Damage
- Quadrilla Sergeant (tamed as beast): base Critical Hit chance now 15% (was 25%), no additional Critical Hit Damage
- Spark skill: can now hit flying enemies when the monster is summoned as a Spectre

## Quest Changes

- Early Access characters from removed Interludes moved to Kingsmarch to continue Acts 5 and 6
- Early Access characters keep Endgame Town access and can return to Kingsmarch for Acts 5 and 6
- Interlude quests disabled due to Interlude removal
- Finding the Forge quest now starts from Renly after healing the Hooded One in Clearfell

## User Interface Changes

- Repeat-applied Currency: drains each stack fully before the next, in reverse order added
- Cast on Self targeting on controller: uses player facing direction instead of walking direction
- Controller skill targeting options further adjusted

## General Changes and Improvements

- Una: summonable in Grim Tangle right after freeing the Hooded One, no return to Clearfell needed
- Gemcutting menu for Skills defaults to the equipped Martial Weapon type
- Higher-tier Support gem crafted while a Skill tab is selected now upgrades in place
- Some Skill Gems now show recommended Support Gems based on other equipped Skill Gems
- Hold Shift when selecting a character to log directly into town

## Bug Fixes — Character

- Temporal Bubble, Quicksand, Paralysing Touch and Drowning slows now affected by Slow Potency modifiers
- Ward loss from damage over time: rates corrected
- Ancestrally Boosted Slams: now considered Empowered
- Critical Damage Bonus: no longer scales unscalable damage, removing double-dipping
- Crossbow merged hits with unscalable damage: now carry enough unscalable damage for every hit
- Dual mace basic attack: base attack speed now 130% (previously a stat giving 30% more attack speed while dual wielding)

## Bug Fixes — Skill Gems

- Reservation skills no longer permanently disabled when in a valid state
- One reservation skill that cannot be enabled no longer blocks later reservations
- Cancelling a Barrage-empowered skill no longer blocks skill use for a few seconds
- Multiple Damage from Hits taken from Supported Companion's Life now split across companions, not added together
- Grim Pillars cast by Spell Totem now appear around the totem, not enemies
- Whirling Slash movement distance corrected when used while moving near target
- Supercharged Slam: stage gain was three times intended speed, now corrected
- Skills that are neither Attacks nor Spells now scale with Skill Speed modifiers
- Shockburst Shards: fragments now merge on enemies as described
- Channelled Attack costs now scale with Attack Speed modifiers
- Base Attack speed no longer applies to Mana cost per second of Channelling skills
- Mortar Cannon: increased cooldown recovery rate for socketed skills now functions
- Voltaic Barrier hits can now be evaded
- Magma Barrier and Fortifying Cry now count as Shield Skills
- Seismic Cry no longer uses its cooldown twice for one use in specific circumstances
- Skills that empower others and gain cooldown from them now have correct cooldowns
- Herald of Blood now works with source of increased damage while affected by a Herald
- Forge Hammer can now be empowered by skills that previously could not
- Glory generation modifiers now apply to Walking Calamity
- Fire Infusion consumed by Comet or Ball Lightning no longer makes Raging Spirits spawn spirits
- Echoed warcries can now explode Earthshatter's spikes
- Sigil of Power gains stages only from mana, not other resources
- Falling Thunder can now cause Aftershocks
- Staggering Palm now treated as a Wind Skill in cases where it was not
- Companion base Maximum Resistances now 75% (was 90%); base Maximum Block chance now 50% (was 100%)
- Dashing skills no longer fail to dash or hit very large enemies
- Flame Breath and Charged Staff no longer scale with melee damage modifiers
- Predator's Mark now affected by limit modifiers
- Multiplicative skill effect duration modifiers now apply to Parried debuff duration
- Dark Effigy now targets faraway enemies without also needing closer targets
- Ice Armour from Skeletal Frost Mages now makes targets Frozen for other effects
- Ferocious Roar no longer consumes multiple Charges to skip cooldown with a socketed Warcry
- Attacks empowered by Mantra of Destruction can now grant combo
- Tempest Bell now explodes from Gathering Storm while using Hollow Palm Technique
- Animus Splinters cost now updates when socketed skill cost changes
- Surpassing chance for additional projectiles now applies to Freezing Shards
- Hazards now trigger at correct distance from larger enemies
- Mirage Archer and Mirage Deadeye now reuse Rain of Arrows instead of idling after one use
- Vasa's minions no longer apply the player's own Contagion back to them
- Shield Charge and Resonating Shield no longer cancel other skills
- Conductive Runes now affected by Delayed Reaction hazard duration modifier
- Weapon swapping no longer makes Time of Need's timer extremely slow
- Companions from skills bound to a weapon set now spawn
- Overlapping Gas Clouds no longer hit the same target multiple times
- Persistent skills can no longer be enabled with insufficient spirit
- Twister cancelled near animation start no longer creates projectiles
- Elemental Conflux no longer removes Support Gem buffs when changing elements
- Grim Feast Remnants: increased effect now scales the stored minion maximum health percent
- Rapid Assault now affected by limit modifiers
- Leap Slam can now leap over objects created by other skills
- Channelled skills no longer socketable into Animus Splinters despite incompatibility

## Bug Fixes — Monsters

- Light Stunned enemies no longer counted as Immobilised in some circumstances

## Bug Fixes — Support Gems

- Skittering Stone supports now copy parent gem level correctly
- Socketing many Charge-generating supports no longer blocks further such supports
- Skills inherently triggered by support gems now count as triggered
- Skills with durations now supportable by duration-requiring supports
- Culmination no longer supports minions' skills, matching its description
- Supports' additional spirit reservation now applies when socketed into Purity
- Arakaali's Lust: poison damage cap now 40% more damage (was 40 poisons)
- Triggered Curses supported by Hayoxi's Fulmination now respect the intended delay

## Bug Fixes — Ascendancy Classes

- Void Illusion now scales with Area Damage modifiers
- Sorcery Ward now updates maximum Barrier amount in rare circumstances where it failed
- Modifiers to item-granted bonuses now apply to augments socketed into those items
- Ruzhan's Brand can now be detonated by Detonator skills that previously could not
- Temporal Rift no longer has no effect at extreme cast speed values
- Artillery squad from Unleash Hell no longer loses life
- Gemling Legionnaire attack speed from flask effect now works with flasks not removed at full life
- Ancestral Spirit Turtle aura now scales with area of effect modifiers
- Minion buffs from Ancestral Spirits now scale duration with skill effect duration modifiers

## Bug Fixes — Passive Skill Tree

- Agonising Calamity now grants increased Chaos Damage while affected by Herald of Plague
- Casting Cascade and Effervescent now grant increased cast speed
- Stats for Empowered Attacks no longer wrongly apply to Empowered Spells

## Bug Fixes — Items

- Sanctification value range now 78%–122% of each modifier (was 80%–120%)
- Belt: increased Lightning Damage after collecting a Lightning Infusion in past 8 seconds now works
- Twisted Empyrean: mace skill fire damage now fully converted to cold (was partial)
- Corrupting an item no longer rerolls unscalable stat values
- The Taming now applies extra elemental damage to triggered skills
- Hrimnor's Hymn extra Aftershock now stacks with other chance-for-Aftershock stats
- Yeena Soul Core overgrow now also affects Entangle roots and Briarpatch Thorny Ground
- Crossbow reload speed modifiers no longer apply twice the intended benefit

## Bug Fixes — Endgame

- Atlas passives granting increased Chest and Strongbox Item Quantity now give their stated effect
- Fate of the Vaal Atlas Passives no longer over-granted per Atziri defeat
- Contrition increased damage now applies to all skills used by Ritual Altars
- Ancient Activations and Head of the Snake now require a Powerful Map Boss

## Bug Fixes — Leagues

- Minimum empowerment of Azmeri Spirits no longer adds extra power to Released Spirits
- Spirit of the Fox no longer causes other possessing Spirits to be lost
