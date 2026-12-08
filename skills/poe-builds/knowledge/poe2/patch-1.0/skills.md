---
game: poe2
game_version: "1.0.0 (Full Release, live 2026-12-11)"
last_verified: 2026-12-08
sources:
  - "https://pathofexile2.com/news/683 (official 1.0.0 patch notes, posted 2026-12-08 with an 'Updates for 8th December' log; tier 1). Lines are paraphrases written by extraction agents. A script checked that each one comes with an exact quote from the notes and that its numbers appear in that quote; a sample was also read by hand. When wording matters, read the notes."
note: "Patch-note text only: no PoB numbers (PoB-PoE2 has no 1.0 release yet). GGG may amend the notes before or after launch; re-check against the page when it matters."
topic: "PoE2 1.0.0: skill gem changes"
---

# PoE2 1.0.0: skill gem changes

Changes to existing skills, by weapon or skill family. The new Duelist and Shadow skills are only named in the notes (list in `current.md`). Player skill cooldowns also changed how they work (first section).


## Skill Changes

- **Hooded One**: can now reshape skill and support gems into uncut gems for gold
- **Total Attack Time**: Skills: Total Attack Time replaced with Added Attack Time, so global attack speed applies fully (was Total Attack Time)
- **Travel skills**: now have a minimum attack time that normal builds should not reach
- **Skill cooldowns**: now start when the effect begins, so interruption no longer triggers them (was on use); bypassing a cooldown now also restarts it
- **Player skill movement**: animation-driven steps and leaps reworked; can now pathfind around obstacles, reducing getting stuck; distance scales up with movement speed modifiers when moving in a similar direction, reducing momentum loss; distance scales down with use speed, limiting fast spam of mobile attacks
- **Wind skills**: Elemental Ground Surface benefits from all three elements at once
- **Spirit Strikes**: always created without needing a target, and attack shortly after the player (was same moment)
- **Ancestral Boost**: strikes now create 2 Ancestors with much improved behaviour; skills with usage conditions, such as Glory requirements, can no longer be used by Ancestors
- **Ancestors**: deal damage as the player does, but 50% less
- **Channelled strikes**: can now be Ancestrally Boosted, channelled for as long as the player did, capped by sustain time
- **Energy generation**: Ailment Threshold percentage capped at 100%, so max Energy per instance equals target Monster Power; no longer rises with damage beyond a point relative to Ailment Threshold
- **Totems**: skill costs for totem uses are now spent by the player on each use; Totems and similar objects: use your skill's cooldowns and can consume your charges or infusions (was own cooldowns)
- **Triggered Skills and Supports with 0 Mana Cost**: no longer pick up added Mana, Life or Rage costs (previously did)
- **Molten Fissure aftershocks**: can now hit the same target multiple times when several fissures aftershock together; minimum interval now 0.5 seconds (was 0.2 seconds)
- **Molten Fissure skills**: aftershocks now deal 70% less damage
- **Undead minion skills**: Minion skills: new Undead type added to Undead-category minion skills such as Raise Zombie and Unearth
- **Spectres and Tamed Beasts**: Minion damage: calculations unified, fixing Spectre and Tamed Beast bugs; much less Spell damage and flat added Attack damage, about 25% less at level 10, 55% at 20, 70% at 30; the flat-added-damage fix largely offsets the damage nerf for high-power attack Spectres and Tamed Beasts
- **Quadrillas and Mighty Silverfist**: High-power minion flat Attack damage bonus now applies to Spectres and Tamed Beasts: Quadrillas +100%, Mighty Silverfist +363%
- **Summon skills**: level-up text now states that minion base stats improve
- **Persistent Minion gems**: Quality now also applies to skills minions use when commanded (was only the summon skill)
- **Parry and Raise Shield**: now scale with gem levels 1 to 20 (was one level)
- **Item-granted Persistent buffs**: no longer allow a duplicate copy of the skill to be active
- **Limit skills**: over-limit use removes only as many objects as created, not down to the Limit
- **Poison clouds**: no longer detonate when touching an Ignited enemy
- **Sundered Armour and Riven Armour**: Sundered and Riven Armour: refresh and inherit Fully Broken Armour duration (was expiring with it or after 6 seconds)
- **Broken Stance**: refreshes and inherits existing Daze duration (was 60 seconds or until Daze ended, no refresh)

## Bow Skill Changes

- **Detonating Arrow**: base Mana cost reduced by 20%
- **Electrocuting Arrow**: by default, hits on Targets with Attached Rods gain 20% of damage as extra Lightning damage
- **Escape Shot**: 0.4 seconds Added Attack Time (was Total Attack Time); travel distance reduced by 15%; minimum use time of 0.5 seconds; Ice Fragments deal 60-245% damage (was 60-187%)
- **Gas Arrow**: Gas Cloud now applies a Necrotic Poison; Explosion deals 307-876% Attack Damage at levels 7-20 (was 147-281%); Gas Cloud deals 273-779% Attack Damage (was 115-218%)
- **Ice Shot**: now offered as a Tier 5 Skill Gem; Shards projectile count can no longer be modified; Shards fire 7 Projectiles at all levels (was 8-11 at levels 9-20)
- **Ice Tipped Arrows**: now offered as a Tier 9 Skill Gem; Ice Fragments trigger only once per enemy per skill use
- **Lightning Arrow**: attack speed 100% of base (was 90%)
- **Poisonburst Arrow**: Poison duration 4 seconds (was 3)
- **Pustules**: Pustules (Toxic Domain, Poison Spores): grow from Poison damage actually taken, not predicted damage at application; Poison damage respects the target's maximum Poison count (previously effectively bypassed it)
- **Rain of Arrows**: fires more frequently when consuming a Frenzy Charge; improved targeting for where arrows land
- **Snipe**: does not break Stealth until released; base Mana cost reduced by 50%; Icy Blast Explosions deal 484-2337% Attack Damage at levels 3-20 (was 764-3067%); no longer has 33-50% More damage for Explosions from Unique Enemies; can consume Freezes multiple times on Rare and Unique Enemies
- **Sniper's Mark**: grants 1 Frenzy Charge on Normal or Magic, 2 on Rare, 3 on Unique when consumed
- **Spiral Volley**: +0.4 seconds Added Attack Time instead of Total Attack Time; 60% more Damage per Frenzy Charge consumed (was 30%); chains 2 times per Frenzy Charge consumed (was 1)
- **Stormcaller Arrow**: attack speed 90% of base (was 80%); Bolt deals 110-367% damage at levels 3-20 (was 109-281%)
- **Toxic Domain**: plant skills are overgrown when performed from within Toxic Bloom; Toxic Pustule explosion deals 89-138% damage at levels 13-20 (was 84-119%); life regeneration in the domain 52.87-81.67 per second (was 27.27-41.67); Pustule Explosion smoother progression when gaining gem levels
- **Toxic Growth**: fires 4 Pustules (was 5) with a limit of 12 (was 5); mana cost 16-64 (was 24-98); Pustule Explosion deals 45-93% Attack Damage at levels 5-20 (was 46-100%); Quality grants 0-20% more Poison magnitude, plus up to +1 Pustule fired and +1 limit; Pustule Explosion changed for smoother progression when gaining gem levels
- **Vine Arrow**: Vines duration 12 seconds (was 8); Chaos damage from Poisoned Plant scales to 67% of Poison damage per second at level 20 (was 50%)

## Crossbow Skill Changes

- **Crossbow Ammo skills**: keep reloading in the background while another ammo skill is used; costs paid on skill use (was on reload)
- **Grenades**: consume 1 cooldown per grenade fired from the crossbow; additional grenades fire as a quick barrage rather than alongside each other
- **Artillery Ballista**: Bolts deal 29-52% of base Attack Damage at levels 7-20 (was 24-40%); 35% less Life
- **Cluster Grenade**: consumes 5 heat (was 15)
- **Fragmentation Rounds**: no longer has 50% More damage for Explosions from Unique enemies
- **Explosive Grenade**: consumes 5 heat (was 15)
- **Explosive Shot**: explodes when hitting Ignited enemies, dealing part of the Ignite damage per second in an area; can no longer Ignite
- **Galvanic Shards**: renamed to Shockburst Shards
- **Shockburst Shards**: pulses damage when hitting Shocked enemies, scaling with fragments that hit; can no longer Shock, build Electrocution or Chain; now a Tier 9 Skill (was Tier 5)
- **Gas Grenade**: base Radius 1.8 metres at all levels (was 1.4-2 metres); gains Cooldown charges with level, up to 6 at level 20 (was 3 at all levels); Poison Clouds expand quicker, to a larger Area of Effect that scales with level; Explosion deals 261-735% Attack Damage at levels 5-20 (was 218-612%); Gas Cloud deals 232-779% Attack Damage (was 218-612%)
- **High Velocity Rounds**: Riven Armour lasts as long as Broken Armour (15 seconds) and refreshes when applied
- **Ice Shards**: base duration 10 seconds (was unlimited)
- **Incendiary Shot**: Ignites deal damage 200% more rapidly (was 200% faster); 30% more Ignite duration per Fragment in a single Hit (was increased); Attack Damage 13-40% at levels 3-20 (was 11-36%); consumes 5 heat (was 15)
- **Mortar Cannon**: Cooldown equals that of the socketed Grenade Skill; duration 12 seconds (was 8); 35% less Life; costs 50% less to place; Supported Grenade Skills have 50% less Mana Cost; fixed default limit of 2 so it matches the stated limit of 1
- **Plasma Blast**: cannot be cancelled once 90% charged, then charges fully before firing; +2 seconds Added Attack Time (was Total Attack Time); click-to-move players can turn faster while channelling
- **Siege Ballista**: Artillery deals 54-87% Attack Damage at levels 9-20 (was 44-66%); Explosion deals 108-174% Attack Damage at levels 9-20 (was 88-132%); duration 12 seconds (was 8); 35% less Life
- **Rapid Shot**: no longer overheats, so shooting continues past maximum heat
- **Shockburst Rounds**: renamed to Galvanic Rounds
- **Galvanic Rounds**: no longer has Cannot Shock; emits Chaining Lightning beams when hitting enemies; deals 30-190% Attack Damage at levels 1-20 (was 10-36%); 400% more chance to Shock; beams deal the projectile's damage and chain twice; now a Tier 5 Skill (was Tier 11)
- **Stormblast Bolts**: can be detonated by arcing shots, such as Galvanic Rounds chains; Explosions deal 267-632% Attack Damage at levels 9-20 (was 222-470%); 30% more Damage when detonated by a Detonator; now a Tier 11 Skill (was Tier 9)

## Elemental Skill Changes

- **Living Bomb, Frost Bomb, Orb of Storms**: Infusions auto-collected by the caster at any distance
- **Flameblast, Eye of Winter, Snap, Lightning Conduit**: Cooldown removed
- **Arc**: deals 3-59 Lightning Damage at level 5, up to 31-585 at level 20 (was 2-39 and 20-386); 100% more Damage when Lightning Infused (was 200%)
- **Ball Lightning**: deals 2-35 at level 11 and 6-119 at level 20 (was 2-33 and 6-105); 500% more chance to Shock (was 375%)
- **Comet**: Base Cast Time 2.4 seconds, no longer +1 second Total Cast Time (was 1 second)
- **Elemental Weakness**: Duration 8.4-9 seconds at levels 7-20 (was 6.4-7.4)
- **Eye of Winter**: deals 9-13 Cold at level 13, up to 22-32 at level 20 (was 16-24 and 40-59); fires 20 Shard Projectiles per second (was 30); gains 50% of damage as extra damage over Elemental Ground Effects or Orbs (was 100%); Cast Time 2 seconds (was 1.4 seconds); first Hit against each enemy deals 400% more damage (was 900%)
- **Fireball**: deals 16-24 Fire at level 3, up to 266-399 at level 20 (was 15-22 and 224-336)
- **Firestorm**: Fire deals 37-56 at level 11, up to 133-200 at level 20 (was 31-47 and 111-167); Ice Bolts deal 32-48 Cold at level 11, up to 114-171 at level 20 (was 27-40 and 95-143); Lightning Bolts deal 5-101 at level 11, up to 19-361 at level 20 (was 4-85 and 16-302); Fire Infusion grants 100% more Damage (was increased Damage)
- **Frost Wall**: one Cooldown use (was 3); Cooldown 3 seconds (was 5 seconds)
- **Incinerate**: deals 39-201.4 Fire Damage per second at levels 9-20 (was 11.2-57.6); 50% movement speed penalty during use (was 70%)
- **Lightning Conduit**: Cast Time 2.4 seconds, no longer +1 second Total Cast Time (was 1 second); deals 49-146 at level 13, up to 133-398 at level 20 (was 69-208 and 189-568); Payoff tag added, no functional change as it could not Shock anyway
- **Lightning Warp**: Debuff Duration 6 seconds (was 4 seconds)
- **Living Bomb**: Limit of 1 Active Seed now per enemy (was global)
- **Orb of Storms**: now a Tier 5 Skill Gem (was Tier 3)
- **Snap**: Cast Time 0.75 seconds (was 0.5 seconds); can Consume Freeze multiple times on Rare and Unique enemies; now a Tier 3 Skill Gem (was Tier 5); no longer has 50% More damage for Explosions from Unique Enemies
- **Spark**: same-time projectiles hit a target at most once per 1 second (was 0.66 seconds)
- **Temporal Chains**: Duration 8.4-9 seconds at levels 7-20 (was 6.4-7.4)

## Mace Skill Changes

- **Mace skills**: Attack Speed Penalty removed, replaced with Added Attack Time that scales with Attack Speed; generally faster with Two-handed Maces, similar or slightly better with One-hand Maces
- **Armour Breaker**: Attack Speed 100% of base (was 80%), 0.15 seconds Added Attack Time; 30% more Attack Speed while Dual Wielding (was 40%); no longer has +0.2 metres to Melee Strike Range; Quality grants Breaks 0-20% more Armour (was 0-20% increased)
- **Ancestral Warrior Totem**: no Mana cost to place
- **Boneshatter**: grants 1, 2 or 3 Endurance Charges when stunning Normal/Magic, Rare or Unique monsters; Quality gives 20% more Physical Damage at 20% Quality (was 20% increased Attack Speed); Attack Speed 100% of base (was 60%), 0.45 seconds Added Attack Time; no longer has +0.2 metres to Melee Strike Range
- **Earthquake**: no longer has 100% increased magnitude of Jagged Ground; Jagged Ground delay is now a detonation time, not a skill effect duration; can create Jagged Ground on top of an existing patch; Attack Speed 100% of base (was 75%), 0.2 seconds Added Attack Time
- **Earthshatter**: Spikes renamed to Earthen Pillars; maximum of 6-9 Earthen Pillars at levels 7-20 (was 6 at all levels); base Duration 8 seconds (was 6); Attack Speed 100% of base (was 80%), 0.1 seconds Added Attack Time; steps forward when attacking, similar to Volcanic Fissure
- **Forge Hammer**: Attack Speed 100% of base (was 70%), 0.3 seconds Added Attack Time
- **Hammer of the Gods**: Hammerfall duration no longer scales
- **Infernal Cry**: Combust deals 61-181% Attack Damage from Weapon Damage at levels 3-20 (was base Fire Attack Damage)
- **Leap Slam**: +0.65 seconds Added Attack Time plus up to 0.5 seconds by distance (was Total Attack Time); minimum use time 0.65 seconds
- **Molten Blast**: Attack Speed 100% of base (was 75%), 0.2 seconds Added Attack Time; inflicted Ignite also Breaks Armour equal to 50% of Ignite Damage
- **Perfect Strike**: can be charged while moving
- **Shield Wall**: base attack time 1 second (was 1.25 seconds)
- **Shockwave Totem**: Mana cost reduced by 70%
- **Stampede**: windup before running reduced by about 70%; windup no longer scales with attack speed
- **Sunder**: continues momentum when used while moving; Attack Speed 100% of base (was 40%), 0.7 seconds Added Attack Time that scales with speed
- **Supercharged Slam**: can be charged while moving
- **Volcanic Fissure**: Attack Speed 100% of base (was 80%), 0.15 seconds Added Attack Time

## Occult Skill Changes

- **Chaos Damage over Time skills**: Chaos damage over time skills (e.g. Essence Drain): slightly less early damage, scaling further into endgame
- **Essence Drain**: deals 16.5-454.8 Chaos Damage per second at levels 3-20 (was 19.3-443.5); 2368.1 Chaos Damage per second at level 30 (was 1955.8)
- **Soul Extraction**: Soul Extraction (new skill): deals Chaos Damage and removes Decay on the enemy for massively increased Damage
- **Soul Rend**: Soul Rend (new skill): on new base Rending Staff, removes Decay for massively increased damage
- **Bind Spectre**: Spirit cost reduced by up to 35% for low-life, low-damage monsters, none for very high
- **Bone Offering**: Explosion now correctly scales with Area modifiers; Shielded Minions absorb the first Hit over 5% of Maximum Life (was 25%); Shielded Minions take 30% less Damage for 1 second after shield is lost
- **Contagion**: spreads each Poison from the killed target to one enemy in range, not all enemies; inflicts 1-47 Decay per second at levels 1 to 20
- **Enfeeble**: Duration 8-9 seconds at levels 3-20 (was 6.2-7.4)
- **Dark Effigy**: Mana cost reduced by 70%
- **Hexblast**: no longer needs half the curse duration expired to target, but that case deals 65% less damage and 50% less Area
- **Profane Ritual**: inflicts 39-326.1 Decay per second at levels 7-20
- **Ravenous Swarm**: attacks 40% faster and no longer expires after a Duration
- **Skeletal Arsonist**: minions exploding from Explosive Demise are now detonators
- **Skeletal Brute**: deals 20% more damage in general; Shattering Roar deals 125-187 Cold at level 13, up to 326-489 at level 20 (was 79-118 and 188-282); Cooldown 3 seconds (was 8 seconds)
- **Skeletal Frost Mage**: Ice Armour Cooldown 6 seconds (was 12 seconds); Ice Armour Duration 4 seconds (was 6 seconds)
- **Skeletal Snipers**: Command: Gas Arrow Cooldown 4 seconds (was 6 seconds)
- **Vulnerability**: Duration 8.4-9 seconds at levels 7-20 (was 6.4-7.4)

## Primal Skill Changes

- **Cross Slash**: gains more damage from gem levels than before
- **Ferocious Roar**: Armour Break per Empowered Hit lowered by roughly 30%
- **Flame Breath**: 6 second cooldown (was 10 seconds); 30% movement speed penalty during use (was 40%)
- **Furious Slam**: at 20% Quality gains 20% of damage as extra physical damage (was 40% increased stun threshold)
- **Fury of the Mountain**: base Mana cost reduced by 25%; now has the Fire tag
- **Lunar Assault**: at 20% Quality gains 20% of damage as extra cold damage (was 10%)
- **Oil Barrage**: Empowered Oil Barrage: cannot gain Power Charges while using the skill
- **Pounce**: 0.35 seconds Added Attack Time (was 0.2 seconds Total Attack Time); minimum use time 0.5 seconds
- **Rampage**: costs 4 rage per second (was 5); approximately 6% more damage at all levels
- **Rolling Magma**: 100% base attack speed (was 80%); 50% movement speed penalty during use (was 70%)
- **Spell Totem**: socketed skills deal 20% more damage per Power Charge consumed (was 10%)
- **Thrashing Vines**: lock-on interval now scales with cast speed modifiers
- **Thunderstorm**: Quality grants 0-20% more Drenched magnitudes (was 0-5% Freeze Buildup and 0-10% Shock chance)
- **Tornado**: deals 50% more Physical Damage at all levels; now has Fire, Cold and Lightning tags
- **Volcano**: Eruption deals 2-6 Fire at level 1, up to 129-194 at level 20 (was 121-181 at level 20); Projectiles deal 3-5 Fire at level 1, up to 99-149 at level 20 (was 92-138 at level 20); +1 limit at level 10 and +2 limit at level 20; retargets more quickly while channelling
- **Wing Blast**: 0.3 seconds Added Attack Time (was Total Attack Time); roughly 10% more damage at all levels

## Spear Skill Changes

- **Lightning Spear, Twister, Glacial Lance, Explosive Spear, Whirlwind Lance, Storm Lance**: Six Spear skills: 50% movement speed penalty during use (was 70%)
- **Blood Hunt**: 0.15 seconds Added Attack Time (was Total Attack Time)
- **Cull the Weak**: strikes additional targets when culling an enemy
- **Disengage**: 0.2 seconds Added Attack Time (was Total Attack Time)
- **Elemental Sundering**: Attack Speed 80% of base (was 55%); Cold Pulse no longer has 50% More damage from Unique Enemies
- **Explosive Spear**: Frenzy Charged variant deals 200-817% damage at levels 1-20 (was 200-724%); 100% more Ignite Magnitude (was 100% increased)
- **Glacial Lance**: Explosion deals 314-755% of Attack damage at levels 7-20 (was 307-670%)
- **Rake**: no longer has 100% more Magnitude of Bleeding inflicted; 0.4 seconds Added Attack Time (was Total Attack Time); Quality grants up to an additional 40% more damage by distance travelled (was 30%)
- **Spear of Solaris**: 1.4 seconds Added Attack Time (was Total Attack Time); Pulse deals 75-122% Attack Damage at levels 13-20 (was 67-110%)
- **Storm Lance**: Frenzy Charged variant deals 36-102% Attack Damage at levels 5-20 (was 36-91%); Detonation deals 189-531% Attack Damage (was 185-405%)
- **Thunderous Leap**: 1.1 seconds Added Attack Time (was Total Attack Time); maximum travel distance reduced by 15%; minimum use time 0.7 seconds
- **Twister**: deals 65-171% Attack Damage at levels 1-20 (was 80-232%); same-time Twisters hit a target at most once per 1 second (was 0.66 seconds)
- **Whirlwind Lance**: Whirlwind deals projectile damage instead of melee damage
- **Wind Serpent's Fury**: Serpent deals 258-398% damage at levels 13-20 (was 129-199%)

## Quarterstaff Skill Changes

- **Falling Thunder**: at 20% Quality gains 30% more damage per Power Charge (was 20%)
- **Flicker Strike**: Flickers after the first find targets with 35% reduced distance
- **Frozen Locus**: at 20% Quality gains 20% more cold damage (was 20% more Chill magnitude)
- **Glacial Cascade**: Final Burst consumes Freeze for 250-345% more Damage by level (was 250% non-Unique, 425% Unique); 80% base attack speed (was 75%); at 20% Quality gains 20% of damage as extra cold damage (was 15%)
- **Hand of Chayula**: Attack Speed 100% of base (was 89%); Added Attack Time 0.5 seconds (was 0.35 Total Attack Time)
- **Gathering Storm**: 0.8 seconds Added Attack Time (was Total Attack Time)
- **Killing Palm**: Dashes and Strikes gain 2-4 additional valid targets at levels 1-20 (was no limit)
- **Mantra of Destruction**: now considered a Spell
- **Siphoning Strike**: Shock consumption damage scales more with gem levels; at 20% Quality grants 30% more stun buildup (was 50% chance to Daze)
- **Tempest Flurry**: third and fourth strikes deal 15% more damage at all levels
- **Vaulting Impact**: 1 second Added Attack Time (was Total Attack Time); Broken Stance stores 20% of the hit's physical damage (was 10%)
- **Wave of Frost**: damage increased by 12% at all levels
- **Whirling Assault**: 1.5 seconds added attack time (was 1 second total attack time); Quality grants 30% more Stun Buildup (was 20% increased Attack Speed); no longer gains more Area of Effect per level
- **Wind Blast**: deals 10% more damage at all levels

## Kalguuran Skill Changes

- **Grim Pillars**: Eruption deals 74 to 111 Cold at level 20 (was 99 to 149); Explosion deals 128 to 191 Cold at level 20 (was 159 to 239); Cast Time 1.00 second (was 0.70 seconds); creates 5 at all levels (was 8)
- **Leylines**: grants 10-29% more Damage while on a Leyline at levels 1-20 (was Spell Damage only)
- **Refutation**: can no longer be obtained
- **Remnants of Kalguur**: 50% chance to spawn a Remnant on Immobilising an enemy (was only when Stunning); Advanced Thaumaturgy Quality benefit now applies correctly
- **Repulsion**: Runic Ward cost reduced by about 66%, now paid per Explosion; Duration 8-9 seconds at levels 3-20 (was 6.2-7.4)
- **Skyfall**: Base Cast Time 2.4 seconds, no longer +1 second Total Cast Time (was 1 second)

## Spirit Skill Changes

- **Banner skills**: limit of 1 per Banner type instead of a shared global limit; require 100 Glory to use (was 200), Banners generate half as much Glory per Hit; 10 second duration at all levels (was 6-9.8 seconds at levels 4-20); Aura radius 4.5-6.1 metres at levels 4-20 (was 6 metres at all levels); generate 50% less Glory from attacking Unique Monsters
- **Alchemist's Boon**: now a Tier 4 Persistent Buff Gem (was Tier 14); grants 0.40-0.67 Flask Charges per second at levels 4-20 (was 0.22-0.23); Quality gives +0.10 Flask Charges per second at 20% (was +0.03)
- **Arctic Armour**: no longer deals Cold Damage per Stage; 164 to 246 Cold Damage at level 20 (was 101 to 152 per Stage); 300% more Magnitude of Chill inflicted (was 100%); 200% more Freeze Buildup (was 100%)
- **Barkskin**: at 20% Quality grants Armour equal to 15% of Energy Shield lost (was 5%)
- **Cast on Critical**: removed hidden multiplier that generated more Energy than intended
- **Cast on Elemental Ailment**: Energy from Igniting now scales with the Ailment Threshold percentage dealt; changing Ignite duration and magnitude now generates more Energy
- **Charge Regulation**: 27-30% increased Critical Hit Chance with a Power Charge at levels 14-20 (was 24-26% more); 18-19% increased Skill Speed with a Frenzy Charge at levels 14-20 (was 24-25%)
- **Convalescence**: no longer available on the Witch page of the Spirit gemcutting menu
- **Herald of Ash**: ignites as if dealing 30-49% of overkill damage as Fire (was 17.67-23% of overkill per second)
- **Magma Barrier**: charge time is now a cooldown-modifiable repeat interval; fully Imbued after 4 seconds (was 8)
- **Herald of Blood**: no longer destroys corpses of enemies it causes to explode; 10-29% increased Magnitude of Bleeding at levels 4-20, no longer 43-59% Chance to Aggravate
- **Herald of Plague**: spreads all regular poisons from the killed target, each to a single enemy
- **Mirage Archer**: renamed to Projected Mirage
- **Projected Mirage**: 20% increased Reservation Efficiency (was 40%)
- **Plague Bearer**: stores Poison over time based on magnitudes of your Poisons affecting targets; damage no longer scales, as it is calculated from already-scaled Poison damage; stores 6% of Expected Poison Damage, up to 296-22886 at levels 4-20 (was 4%, 197-15257); now inflicts Necrotic Poison
- **Overwhelming Presence**: 18-24% less Elemental Ailment Threshold at levels 8-20, and 19-25% less Stun Threshold
- **Raging Spirits**: now on the Witch gemcutting page instead of the Sorceress page
- **Trail of Caltrops**: creates 3 Caltrops on Dodge or Travel Skill use (was Dodge only)
- **Wind Dancer**: Gale Force attack no longer deals melee damage, regardless of weapon type

## Item Skill Changes

- **Galvanic Field**: Orb duration 8 seconds (was 6)
- **Parry**: scales with levels, dealing 65-171% damage at levels 1-20 (was 65% at all levels); Added Physical Damage from Equipped Shield's Armour and Evasion (was Evasion only)
