---
game: poe2
game_version: "1.0.0 (Full Release, live 2026-12-11)"
last_verified: 2026-12-11
sources:
  - "PathOfBuilding-PoE2 dev branch src/TreeData/1_0/tree.lua (commit be5bcfb, 2026-12-11; the 1.0 passive tree data, tier 2): every node name, stat line and connection below was checked against it on 2026-12-11. Multi-choice options are not in that file."
  - "https://pathofexile2.com/news/683 (official 1.0.0 patch notes, 2026-12-08; tier 1): six screenshots of the Knight, Assassin and Infiltrator ascendancy trees. Transcribed by an agent; Knight1, Knight2 and Assassin part 1 checked by eye, and Assassin part 2 plus both Infiltrator images re-transcribed blind by a second agent with no differences in any text or number."
note: "Only the highlighted notables have text in the images; small nodes, exact connections and some granted skills (Cadigan's Forge choices) are not shown. Master at Arms has no image, and the official full-release page (pathofexile2.com/fullrelease, checked 2026-12-08) gives it only a one-line description. Values are the images' (gem level 15/18 tooltips), not PoB numbers."
topic: "PoE2 1.0.0: new ascendancies (Knight, Assassin, Infiltrator)"
---

# PoE2 1.0.0: new ascendancies (Knight, Assassin, Infiltrator)

Transcribed from the notes' images. Granted skills are shown at the level in the image. PoB-PoE2
0.23.1 has none of these: treat any build on them as theorycraft until PoB supports 1.0.

## Knight (Duelist) - Knight1.png, Knight2.png

Layout: a root node at the bottom centre fans out in many arcs upward. A left branch goes up through small nodes to Lead the Crusade (upper left), and above it is a left chain with Glorious Entrance (left middle) and Bannerlord (inside the left cluster, centre-left). A central branch climbs to Honourbound (upper centre, next to the sword) and then up-right through a small node to Oathsworn (top right). Righteous Bastion and Esteemed Mentor are two notables at the bottom centre/right, near the root. Exact edge-by-edge connections not fully determinable.

### Honourbound (notable)
Grants Skill: Honourbound Blade
Gain 4 Valour every 2 seconds while a Rare or Unique monster is in your Presence
Gain 4 Valour per 10 Glory consumed

Honourbound Blade (skill tooltip): Attack; tags Trigger, Melee, AoE. Level 15. Requires Level 64.
"Generate Valour in combat to become Honourbound, causing your Strikes to consume Valour to launch forward Waves of Justice."
 - Become Honourbound on reaching maximum Valour
 - While Honourbound, Strikes consume 5 Valour to Trigger Waves of Justice
 - Cannot gain Valour while Honourbound
 - Count as having maximum Valour while Honourbound
(Skills can be managed in the Skills Panel.)

### Oathsworn (notable)
When you become Honourbound, gain a random non-damaging Shrine buff for 20 seconds

### Righteous Bastion (notable)
Gain Guard for 4 seconds equal to 25% of Damage Blocked

### Lead the Crusade (notable, choice)
Skills which require Glory generate 3 Glory every 2 seconds
Select One:
1. 15% more Damage while a single Rare or Unique enemy is in your Presence
   15% less Damage taken while Surrounded
2. 15% more Damage while Surrounded
   15% less Damage taken while a single Rare or Unique enemy is in your Presence

### Glorious Entrance (notable)
Grants Skill: Liberator's Chariot

Liberator's Chariot (skill tooltip): Banner; tags Attack, Melee, AoE, Physical, Duration, Channelling, Travel, Conditional. Level 15. Cost: 7.2 Mana per second. Added Attack Time: +0.10s. Attack Damage: 558%. Requires Level 64.
"Build Glory by Attacking enemies. When you have maximum Glory, you may Channel to ride into battle on the Liberator's Chariot, causing significant Stun buildup, pushing through enemies and exploding when crashing into obstacles that cannot be pushed. Provides a Banner Aura while Channelling which is placed when the charge ends."
 - This skill generates 50% less Glory from Unique Monsters
 - Requires 100 Glory to use
 - This skill generates 100% of Monster Power as Glory when you Hit with an Attack
 - 400% more Stun buildup
 - Charge speed is affected by movement speed modifiers instead of Attack speed modifiers
 - 30% increased Movement Speed while Charging
 - Standards are Triggered while Charging with 100% increased Cooldown Recovery Rate

### Esteemed Mentor (notable)
Grants Skill: Summon Squire

Summon Squire (skill tooltip): Minion; tags Companion, Persistent, Meta. Level 15. Requires Level 64.
"Summon a Reviving Companion to aid you in combat. Your Squire can be given equipment in the Skills Panel and will use socketed Skills."
 - Squire is one level lower than you
 - Squire has 90 to all Attributes
 - Squire has +25 to each Attribute per Socketed Gem which requires that Attribute, doubled for Single-Attribute Gems
 - Can only use Non-Talisman Melee Martial Weapons
 - Can only use Melee Attacks, Warcries and Marks
 - Cannot use Skills granted by Equipment
 - Squire deals 20% more Damage for each different Skill they have used in the past 8 seconds
 - Squire takes 80% less Damage
 - Increases and Reductions to Squire's maximum Life instead apply to Toughness
 - Squire has +30% to all Elemental Resistances
 Additional Effects From Quality: Squire has 0(0-20) to all Attributes
 (Place one or more Skill Gems into this Meta Gem's sockets in the Skills Panel. The socketed Skills will be incorporated into the Meta Gem's effect.)

### Bannerlord (notable, choice)
Select One:
1. Grants Skill: Maraketh Standard
2. Grants Skill: Karui Standard
3. Grants Skill: Vaal Standard
4. Grants Skill: Ezomyte Standard
5. Grants Skill: Kalguuran Standard

Maraketh Standard (Attack; Buff, Persistent, Trigger, AoE, Duration). Level 15, Requires Level 64.
"Your placed Banners periodically kick up Whirlwinds, Slowing enemies and Blinding them in its area of effect. Entering or leaving the Whirlwind collapses it, dealing damage, causing Knockback and Buffing nearby Allies."
 - Create 3 Whirlwinds when you place a Banner
 - Placed Banners create a Whirlwind every 2.2 seconds
 - Placed Banners add a stage to a Whirlwind in their area every second
 - Modifiers to Cooldown Recovery Rate also apply to Whirlwind creation and stage gain frequency

Karui Standard (Attack; Buff, Persistent, Trigger, Melee, Slam, AoE, Duration). Level 15, Requires Level 64.
"Your placed Banners periodically thrust Earthen protrusions from the ground. Warcries performed near these protrusions will cause them to shatter, Slamming surrounding enemies and Buffing nearby Allies."
 - Create 3 Earthen Protrusions when you place a Banner
 - Placed Banners create an Earthen Protrusion every 1.4 seconds
 - Modifiers to Cooldown Recovery Rate also apply to Earthen Protrusion frequency

Vaal Standard (Spell; Buff, Persistent, Trigger, AoE, Physical, Duration). Level 15, Requires Level 64.
"Your placed Banners periodically forms fields of Blood Ground, dealing damage over time to enemies in its area of effect, and Buffing Allies that enter them for a short time."
 - Create 2 Blood Fields when you place a Banner
 - Placed Banners create a Blood Field every 8 seconds
 - Modifiers to Cooldown Recovery Rate also apply to Blood Field frequency

Ezomyte Standard (Buff; Persistent, AoE, Aura, Meta). Level 15, Requires Level 64.
"Your placed Banners apply the socketed Curse Skill to any enemies within their area."
 - Banner Auras also apply socketed Curse Skills to enemies
 - Supported Curses have 20% less Magnitudes
 Additional Effects From Quality: Supported Curses have 0(0-5)% more Magnitudes

Kalguuran Standard (Attack; Buff, Persistent, Trigger, AoE, Lightning, Duration, Hazard). Level 15, Requires Level 64.
"Your placed Banners periodically mark the ground with runes. These Runemarks explode when enemies approach dealing Attack damage that is not based on your Weapon's damage, applying Electrocution Buildup, and Buffing nearby Allies."
 - Create 6 Runemarks when you place a Banner
 - Placed Banners creates a Runemark every 0.75 seconds
 - Modifiers to Cooldown Recovery Rate also apply to Runemark frequency

---
## Assassin (Shadow) - Assassin_Tree_Part1.png, Assassin_Tree_Part2.png

Layout: a root at the right of the ring fans out in many arcs to the left. Upper arcs lead to Soul Collector (top left, small chain of nodes) and Reaper's Touch (top, just left of centre) and Lethal Venom (top right, start of the right arcs). Middle: Prospero's Blade (left of centre, on a branch below the two empty socket-like slots). Lower: First Blood (lower middle, red icon), Dark Fortune (lower, at the bottom end of a chain) and Marked for Death (lower right of centre). Veil of Night is a multi-choice node on the right (lower) side, and Elusive Shade is its second option (see below). Exact edge-by-edge connections not fully determinable.

### Soul Collector (notable)
Gain 1 Killstreak per Power of slain enemies
Flavour: The debt is not what drives you. A hunger for death fuels you now, feeding some dark urge within...

Killstreak (keyword tooltip): "Killstreak causes you to become stronger the more monsters you kill within an area, unlocking bonuses at the milestones below.
Milestone rewards are permanent within each area. If you go 8 seconds without killing an enemy, your Killstreak resets to the highest milestone you've achieved.
Milestones:
 - 25: 15% More Evasion and Energy Shield
 - 60: Gain 20 Reapers Touch (once per area)
 - 100: Gain 5 life on Opening Blow
 - 150: Enemies in your Presence are Haunted
 - 250: 8% increased Skill Speed
 - 400: Intimidate enemies in your Presence on kill
 - 600: Gain 5% increased Critical Hit chance per second up to 40%, resetting when you Critically Hit
 - 800: 50% increased Opening Blow Threshold
 - 1000: Culling Strike against Unique Enemies, with 100% increased Culling Strike Threshold"

### Reaper's Touch (notable)
Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies
15% more Damage against Unique enemies
Flavour: A worthy mark holds sway over its lessers. Cut through that root, and watch the field wither as one.

Reaper's Touch (keyword tooltip): "You can have up to 100 Reaper's Touch.
You lose 1 Reaper's Touch if able when Hitting a Normal or Magic target to give that Hit Culling Strike and infinite Culling Strike threshold.
All Reaper's Touch is lost if you go 10 seconds without gaining any."

### Lethal Venom (notable)
Poisons you inflict deal Damage 30% faster
Cannot inflict non-Necrotic Poison on targets already inflicted with non-Necrotic Poison
Non-Necrotic Poison you inflict has 20% chance to be re-inflicted as Necrotic Poison after expiring, with an unscalable duration of 20 seconds
Flavour: The viper need only strike once.

Necrotic Poison (keyword tooltip): "Necrotic Poison behaves identically to regular Poison, except that Necrotic Poison does not count towards the maximum number of Poisons that can affect a target. This means that any number of Necrotic Poisons can affect a target at the same time, in addition to regular Poisons. Necrotic Poison also cannot be Spread.
A target can only be affected by a single Necrotic Poison from gas clouds at a time."

### Prospero's Blade (notable)
Unlocks: Soul Contracts
Unique Bosses drop Prospero's Coins when slain
You can equip up to 2 Prospero's Coins
Flavour: As I lay at death's door, I reached for the coin. Prospero's deal bound my life to his will, for a price.

### Elusive Shade (option 2 of the Veil of Night choice node)
Grants Skill: Into The Shadows
Deflect all Hits while in Stealth
Flavour: I am but a shade, ephemeral and fleeting.

### Veil of Night (option 1 of a choice node)
Grants Skill: Into The Shadows
Deflected Hits do not break Stealth
Flavour: I will remain unseen under the veil of night.

How to read the numbers: every multi-choice node in these images carries a gold numeral on its icon (Lead the Crusade, Bannerlord, The Grand Heist and Target: Cadigan's Forge all show "1"). In Assassin part 1 the Veil of Night node in the ring shows "1" and is linked to a copy of the same node drawn outside the ring showing "2", which points to Elusive Shade. Both grant Into The Shadows. Reading: one choice node, option 1 Veil of Night (Deflected Hits do not break Stealth) or option 2 Elusive Shade (Deflect all Hits while in Stealth), so you get one or the other, not both. This is inferred from the numerals; the image has no "Select One" list for it.

Into The Shadows (skill tooltip): Spell; Trigger, AoE, Duration. Level 18. Cooldown Time 8.00s. Cast Time Instant. Requires Level 78.
"Your supernaturally enhanced reflexes allow you to turn the tables on enemies. This Skill is automatically Triggered when you are Hit, causing you to enter Stealth, create a Shade, and dull the senses of enemies around you, reducing their ability to detect you as if they were Blinded."
 - Cannot be detected for 2 seconds after entering Stealth
 - Shades have 1433 maximum Life
 - Dulls the senses of enemies within 10 metre radius
 - Enemy senses are dulled for 4 seconds
 Additional Effects From Quality: 0(0-20)% increased Cooldown Recovery Rate

### First Blood (notable)
Grants Skill: Bloodstalker
Flavour: Prospero makes his choice. Their blood must be spilled. Who am I to deny his wish?

Bloodstalker (skill tooltip): Spell; Attack, Trigger, Projectile, AoE, Duration. Level 18. Cost 80 Mana. Cooldown Time 9.00s. Cast Time 0.60s. Requires Level 78. Requires: Any Martial Weapon, Unarmed.
"Single out your prey and close in for the kill, entering Stealth and creating a Shade. A random nearby enemy is chosen as your Prey, and all other nearby enemies are Deathtouched, reducing their detection range. Killing your Prey heals you and Triggers a bloodsoaked dagger that Chains between Deathtouched enemies. This Skill can be used while using other Skills to interrupt them."
 - Shades have 1433 maximum Life
 - Deathtouch radius is 10 metres
 - 10% increased movement speed while in Stealth
 - Your Prey is singled out for 8 second duration
 - Recover 15% of maximum Life when your Prey is slain
 - Killing an enemy resets this Skill's Cooldown if it has no uses available and you are not in Stealth
 Additional Effects From Quality: 0(0-20)% increased Cooldown Recovery Rate

### Marked for Death (notable)
Grants Skill: Assassin's Mark
Flavour: The mark is a brand upon your very soul. Once marked, there is no hope for escape.

Assassin's Mark (skill tooltip): Mark; Duration. Level 18. Cost 59 Mana. Cooldown Time 1.00s. Use Time 0.50s. Requires Level 78.
"Mark a target, making them more susceptible to being Immobilised. Immobilising the target Activates the Mark, inflicting potent Critical Weakness and Consuming the Mark."
 - Limit 1 Marked target
 - Hits against Marked target cause 34% increased Immobilisation buildup
 - Marked target is Frozen, Electrocuted, Stunned or Pinned when Hit while Primed for the corresponding Debuff
 - Inflict 10 Critical Weakness with 42% increased Magnitude on the target when Activated
 - Mark duration is 4 seconds
 Additional Effects From Quality: Hits against Marked target cause +0(0-20)% increased Immobilisation buildup

### Dark Fortune (notable)
Regenerate 3 Darkness per second
Darkness Remnants you create also grant 5 Shadowcloak
Flavour: Prospero, lend me your power, and I will fill your Underworld with souls.

Darkness (keyword tooltip): "Ambushing Attacks expend all of your Darkness to deal 2% more damage per Darkness expended. By default you have 30 maximum Darkness, and Darkness only decays if you do not gain any for a long time.
Darkness and Rage fight for control of your emotions. Gaining Darkness while you have Rage will cause you to lose Rage if there isn't space for both, and vice versa."

Shadowcloak (keyword tooltip): "Shadowcloak is a stacking Buff with infinite duration.
Each stack of Shadowcloak causes you to take -1 Pre-mitigation Physical Damage from Hits. You lose stacks equal to the amount of damage that was Mitigated."

---
## Infiltrator (Shadow) - Infiltrator_Part1.png, Infiltrator_Part2.png

Layout: a ring tree with a top node (Stolen Sight) and arcs running down both sides to a lower-right cluster. Upper left: Perfect Crime (upper left, small-node chain down from the top), Stolen Sight (top). Leave No Trace (upper right, near the top, orange icon) and Expert Planning (right middle, chain along the right). Lower: Target: Maligaro's Workshop (bottom centre), The Grand Heist (lower left, orange icon at far lower-left), Target: The Lord's Labyrinth and Target: Cadigan's Forge (lower right, adjacent to each other). Exact edge-by-edge connections not fully determinable.

### Stolen Sight (notable)
Enemies Blinded by you have 30% reduced Critical Hit Chance
You have Stolen Sight while a Blinded enemy is in your Presence
Flavour: They cannot catch what they cannot see.

Stolen Sight (keyword tooltip): "Vision is a valuable tool of the master thief. The Stolen Sight Buff grants:
 - 20% more Accuracy Rating
 - 20% more Evasion Rating
 - 30% increased Critical Hit Chance
Modifiers to Magnitude of Blind you inflict also apply to Stolen Sight."

### Leave No Trace (notable)
Non-Persistent Area Fire Skills are Detonators
Skills detonated by Detonators deal 20% more Damage
Flavour: Let them search through the ashes. They'll find no answers there.

### Expert Planning (notable)
30% increased Cooldown Recovery Rate
Non-Instant Skills have +1 Cooldown Use
Flavour: A good thief improvises. A great thief never has to.

### Perfect Crime (notable)
Grants Skill: Scapegoat
20% of Damage from Hits is taken from your nearest Shade's Life before you
Flavour: When the blame falls, leave them chasing shadows.

Scapegoat (skill tooltip): Buff; Persistent, Trigger, Duration. Level 18. Cooldown Time 3.00s. Requires Level 78.
"When you're caught in a sticky situation, a decoy is the perfect tool to throw pursuers off the scent. While active, being Hit Triggers the creation of a Shade near you."
 - Shades have 1433 maximum Life
 Additional Effects From Quality: Shades have 0(0-20)% increased maximum Life

### Target: Maligaro's Workshop (notable)
You discovered Maligaro's Workshop and stole the Black Venom, granting:
 - Impales inflicted are Spectral
 - Chaos area damage dealt when Extracting Impales inflicts Neurotoxin
Flavour: Inquisitor Maligaro was among the most innovative thaumaturgists of the Eternal Empire. His black venom was known to cripple with even the smallest of doses.

Neurotoxin (keyword tooltip): "Certain effects allow Chaos damage from Hits to inflict Neurotoxin. Neurotoxin accumulates until it reaches 100%, then Immobilises the target for 5 seconds, preventing them from moving or acting. Players instead have their movement speed Slowed by 70% and cannot act for 3 seconds. In all cases, the target also takes 20% increased Chaos damage for the duration.
The base Magnitude of Neurotoxin is 1% for every 5% of the target's Ailment Threshold dealt as Chaos damage. Neurotoxin from multiple Hits stacks, but all accumulated Neurotoxin on a target is lost if they do not gain any for 8 seconds.
A target that accumulates 100% Neurotoxin while already Immobilised will maintain 100% Neurotoxin until they gain more while no longer Immobilised.
Targets are immune to Neurotoxin for 12 seconds after its effects end."

Spectral Impale (keyword tooltip): "Spectral Impales behave identically to Impale, except that when Extracted they add Chaos damage instead of Physical damage, and cause an explosion that deals unscalable Chaos damage equal to 60% of the stored damage to the target and all other targets within 1.5 metres."

### The Grand Heist (notable, choice; orange icon)
Select one option to allocate
1. Grants Item: Maligaro's Perfection
2. Grants Skill: Izaro's Prototype
3. Grants Skill: Cadigan's Masterwork
Click to allocate
Flavour: Put your life on the line for the ultimate prize.

Maligaro's Perfection (item tooltip): Grants Skill: Level 1 Maligaro's Extraction. Implicit: Extract an additional Impale on Hit. Flavour: An arm grotesque, flesh filled with agony, yet the power it wields is worth the price.

Maligaro's Extraction (skill tooltip): Attack; Projectile, AoE, Physical, Channelling. Level 1. Cost 4.7 Mana per second. Attack Speed 130% of base. Attack Damage 10%. Requires: Any Martial Weapon.
"Channel Maligaro's Power, extend your arm and rip the Impales from targets in front of you, pulling the shards into your grasp. Releasing the Skill fires the shards."
 - Hits up to 4 targets per Attack time
 - Removes Impales from Corpses instead if no target was Hit
 - Cannot Impale
 - Modifiers to Attack speed also affect this Skill's cost
 - Extraction radius is 6 metres
 - Can Extract up to 50 Impales per use
 Additional Effects From Quality: Hits up to +0(0-2) targets per Attack time

Izaro's Prototype (skill tooltip): Totem; AoE, Duration, Nova. Level 18. Cost 78 Mana. Requires Level 78.
"Raise Izaro's Prototype Totem, which holds your Hazards in stasis, preventing them from being Triggered by enemies. It periodically releases a Pulse, detonating and Rearming the Hazards."
 - Totem duration is 10 seconds
 - Limit 1 Totem
 - Totem has +55% to all Elemental Resistances
 - Totem has +25% to Chaos Resistance
 - Pulse radius is 4 metres
 - Pulses every 2 seconds
 - Modifiers to Cooldown Recovery Rate also apply to Pulse frequency
 Additional Effects From Quality: +0(0-2) seconds to Totem duration

Cadigan's Masterwork (skill tooltip): Buff; Persistent. Level 18. Requires Level 78.
"You are accompanied by a Masterwork Verisium Sentry that grants you random Runic Modifiers. The Modifiers granted change randomly between areas."
 - 52% chance to grant one Runic Modifier
 - 35% chance to grant two Runic Modifiers
 - 13% chance to grant three Runic Modifiers

### Target: The Lord's Labyrinth (notable)
Grants Skill: Dart Traps
You secretly entered the Lord's Labyrinth, taking its defences for your own:
 - Trigger Dart Traps when one of your Hazards detonate
Flavour: Izaro's imperial heart sought to build the ultimate trial. His trap-laden garden must hold many forgotten tools of great challenge.

Dart Traps (skill tooltip): Attack; Trigger, Projectile, Hazard. Level 18. Cooldown Time 0.40s (5 uses). Attack Damage 120%. Requires Level 78.
"This skill is Triggered when your Hazards are activated, and fires Maiming and Poisoning darts in a cross pattern."
 - Hits inflict Poison
 - Maim on Hit
 - Fires 4 Projectiles in a circle
 Additional Effects From Quality: 0(0-20)% increased Effect of Maim

### Target: Cadigan's Forge (notable, choice)
You infiltrated the forges of Kalguur, and returned with the secrets of Runeforging:
 - +1 to maximum Runic Ward per 5 Armour and Evasion on Equipped Body Armour
 - +2 to maximum Runic Ward per 5 Energy Shield on Equipped Body Armour
 - Chosen Skill has 100% increased Runic Ward Cost Efficiency and no Reservation
Select one option to allocate
1. Grants Skill: Leylines
2. Grants Skill: Remnants of Kalguur
3. Grants Skill: Conductive Runes
4. Grants Skill: Fragments Of The Past
Flavour: The King of Kalguur's personal forge is tended by untold hammers. Legends of what they've wrought somehow have carried across the sea.
(Tooltips for the four granted skills are not shown.)

---
## Possible reading issues
- Small-node (non-highlighted) passives are never described in these images.
- Node counts read from the images: Assassin ring 8 notable-sized and 9 small nodes, plus the Elusive Shade copy outside it; Infiltrator ring 8 notable-sized and 10 small nodes. Both have a root on the right edge and Assassin has two empty socket-like slots.
- Exact tree connections cannot be reliably read; only rough positions given.
- "Remnants of Kalguur" / "Fragments Of The Past" capitalisation as shown; no [illegible] words.
- Killstreak milestone 600 line wraps ("per second up to 40%"); transcribed as read. The "1"/"2" numerals mark choice nodes (see Veil of Night).

---
## Checked against the 1.0 tree data (PoB dev, 2026-12-11)

PoB's dev branch added the 1.0 passive tree on 2026-12-11, and the official tree
(pathofexile2.com/game/passive-skill-tree, data at /internal-api/content/game-passive-skill-tree)
matches it node for node; the official data also carries the multi-choice options. Node text and
connections match the images for Knight and Infiltrator. The patch notes still show the
2026-12-08 Assassin images (20%, 20 s); the live official tree has the values below.

**Assassin: launch values differ from the images**
- Lethal Venom: Non-Necrotic Poison you inflict has **50%** chance to be re-inflicted as Necrotic
  Poison after expiring, unscalable duration **16 seconds** (images: 20%, 20 seconds). The other two
  lines are unchanged (30% faster; one non-Necrotic Poison per target).
- Reaper's Touch: 15% more Damage against **Rare and Unique** enemies (images: Unique only).
- The node shown as Veil of Night / Elusive Shade is **Into the Shadows** in the data. The official
  tree confirms it is one node with two options: "Deflected Hits do not break Stealth" or
  "Deflect all Hits while in Stealth", each also granting Into The Shadows.
- Paths (2 points each, from the start): Poison Damage (12% poison magnitude) > Lethal Venom;
  Reduced Enemy Detection Range > Into the Shadows; Movement Speed while Stealthed > Dark Fortune
  (also reachable through Darkness Effect > Ambush Damage); Critical Damage vs Uniques > Reaper's
  Touch; Damage vs Uniques > Prospero's Blade (Soul Contracts, Prospero's Coins);
  Mark Effect > Marked for Death (Assassin's Mark); Ambush Damage > First Blood (Bloodstalker);
  Reaper's Touch > Life and Mana on Kill > Soul Collector.

**Master at Arms (Duelist) is in the 1.0 tree data and the patch notes** ("New Ascendancy: The
Master at Arms", with five tree images added in the 2026-12-10 update; not transcribed here).
Main nodes:
- Manifold Master: an additional Weapon Set, 1 free Weapon Mastery per Weapon Set, martial weapons
  20% reduced attribute requirements, 6 passive points become Weapon Set points. Behind it,
  Weapon Masteries: Bombardment, Consideration, Conviction, Determination, Malice, Pinpoint, Ruin.
- Formative Years ("select a clever trick learned in your youth") and Traditions of Combat (choice of
  Karui, Maraketh or Vaal Artefacts).
- Lessons in War: "Select a Skill learned from your time with a Warband"; four Warband nodes reveal
  more passives. Skill-specific notables include Avalanche, Deadly Current, Forged in Pain,
  From the Ashes, Heat Mirage, Lightning Strikes, Molten Offering, Mountain's Favour, Myriad Flurry,
  One with Winter, The Storm Lord and Tsoatha's Blessing.
- Read `luajit` dumps of the data for exact text; these are summaries.
