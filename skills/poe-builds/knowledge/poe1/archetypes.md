---
game: poe1
game_version: "3.30"
last_verified: 2026-12-05
sources:
  - Expert knowledge of durable archetype structures. Specific skills/uniques rise and fall per league; verify in current.md and research before recommending.
  - PoB 2.69.0 data (named gems, keystones and ascendancies exist in 3.30 data; checked 2026-12-05). The scaling descriptions are expert judgement, not checked line by line.
  - "Weapon-skill scaling" section (added 2026-12-06): gem numbers from poe-agent pob gem (Spectral Throw, Spectral Throw of Materialising, Lightning Arrow, Cyclone, Fireball) and Spectral Throw's weapon types from PoB 2.69.0 Data/Skills/act_dex.lua. The scaling advice is expert judgement.
---

# PoE1 archetypes: how each family scales and what it needs

Use these as starting templates when creating builds. Each lists the damage engine,
natural defences, typical pitfalls, and PoB settings to watch.

| Archetype | Damage engine | Natural defences / pairings | Watch out for |
|---|---|---|---|
| **Crit attack (bow/melee)** | Weapon base + added, crit chance/multi, attack speed, penetration/exposure, more-multiplier supports | Evasion/suppression (dex), or armour/block (str) | Accuracy; crit chance too low; overlap counts (Tornado Shot, Barrage); charge assumptions |
| **Non-crit elemental hit** | Conversion, +levels or flat added, Elemental Overload/Resolute Technique-style keystones, exposure | Same as above | Shock/exposure config; boss resist without penetration |
| **Crit spell** | Spell crit, +gem levels, cast speed, penetration, power charges | ES/CI or hybrid; Arcane Surge; Mind over Matter | Power charge sustain; mana; Arcane Surge uptime |
| **Ignite / burning** | Hit size for ignite, DoT multi, burning damage, faster burn | Armour/life (Elementalist/Chieftain-style), fire immunity layers | PoB `ailmentMode` (Average vs Crits Only); DoT cap |
| **Poison / chaos DoT** | Poison chance, stack count (hits/s), duration, chaos DoT multi | Evasion/suppression (Assassin/Pathfinder-style) | Ramp time; stack assumptions; chaos res of bosses |
| **Bleed / impale (phys)** | Phys hit size, impale effect/stacks, bleed multi | Armour/endurance charges/fortify (melee) | Impale stack assumptions; "enemy moving" bleed bonus |
| **Degen / RF / aura** | Righteous Fire / degens scaling with life/ES, burning, DoT multi | Huge life/regen, fire res max | Self-degen sustainability; Vaal RF uptime |
| **Minions** | +minion gem levels, minion damage/more supports, auras, offerings | Player can be tanky because minions do the work | Minion count/uptime/AI; offering assumptions; minion survivability |
| **Totems / ballistas** | Totem count, placement speed, skill scaling | Player safety at range | Placement time; totem death; overlap counts |
| **Traps / mines** | Throw speed, detonation, cooldown, count | Range | Throw/detonate overhead; mines per throw |
| **Brands** | Activation frequency, attached count | Range, defensive passives | Recall/attach uptime on moving bosses |
| **Triggers (CoC, Cast while Channelling, CwDT)** | Trigger rate caps and breakpoints, spell scaling | Varies | Breakpoints; looping not simulated; complexity |
| **Stacking (attribute, life, ES, armour→damage, charges)** | A stat converted into damage via uniques/notables | Often tanky by nature | Item dependency; nerfs; price |
| **Low life / CI / MoM / ward** | (defensive archetypes paired with any damage) | ES or mana pools, specific uniques | Recovery and failure modes when the pool drops |

## Weapon-skill scaling (self-used attacks)

Attacks you use yourself (Spectral Throw, Cyclone, Lightning Arrow, Tornado Shot, Ice Shot...)
take their base damage from **the weapon**, not from the gem. The gem gives a percentage of
the weapon's damage ("Attack Damage: X% of base") and an "Effectiveness of Added Damage" for
flat added damage from gear, supports and auras.

What that means:

- **The weapon is the biggest DPS item.** Its base damage, local % physical, local flat added
  damage and local attack speed multiply with everything else. A weak weapon caps the build
  no matter how good the tree is. Check it with `pob underbuilt` (`weapon` block) against
  `gear.md` (weapon targets), and test upgrades with `pob what-if item`.
- **Gem levels matter much less than for spells.** PoB 2.69.0 data: Spectral Throw goes from
  100% of base damage at level 1 to 150% at 20 and 152.6% at 21 (about +1.7% for the 21st
  level). Lightning Arrow: 149.5% → 177.1% → 178.6%. Cyclone: 81.6% → 150% → 153.6%.
  Fireball (a spell) goes from 1883–2825 to 2126–3190 fire damage between 20 and 21 (about
  +13%). So +1 gem level is a top upgrade for spells and minions, and a small one for attacks
  past 20. Get gems to 20 for attacks; levels past that come after weapon, flat added damage
  and multipliers. Check any gem with `pob gem "<gem>" --levels 1,20,21 --game poe1`.
- **Flat added damage scales with added-damage effectiveness.** Spectral Throw has 150% at
  level 20, so "Adds # to # Damage to Attacks" on rings, amulet, gloves and quiver, added-damage
  supports and auras/heralds count for more on it.
- **Local vs global.** "% increased Physical Damage" and "Adds # to # Physical Damage" on the
  weapon are local (they change the weapon's own damage, multiplied by every global modifier).
  The same lines on jewellery are global ("to Attacks") and add to the general pools.
- **Attack speed** comes from weapon base APS × local attack speed × global attack speed. It
  also raises mana cost per second; `validate` flags cost above regen + leech.
- **Accuracy** for non-"can't be evaded" attacks: hit chance under ~90% costs damage and
  crit chances (`stats --fields HitChance`).
- **Weapon type restrictions.** Spectral Throw needs a melee weapon. PoB's skill data lists
  claws, daggers, one- and two-handed axes, maces and swords, sceptres, staves and thrusting
  swords (no bows or wands). Other skills have their own lists; PoB disables the skill on the
  wrong weapon, so check that `stats` shows damage after equipping.

### Spectral Throw-type projectile attacks vs spells

| | Projectile attack (Spectral Throw, Lightning Arrow) | Self-cast spell (Fireball, Arc) |
|---|---|---|
| Base damage | Weapon (base + local mods) | Gem level |
| +1 gem level past 20 | Small (~1–3% in the gems above) | Large (~10–15% for Fireball) |
| Best gear damage | Weapon DPS, flat added to attacks, attack speed, crit multi | +levels, spell damage, cast speed, crit |
| Conversion | Phys→element via gems, supports, gear or tree to use elemental scaling | Rarely relevant |
| Common pitfalls | Weak weapon, low accuracy, mana cost from fast attacks, projectile overlap/return-hit assumptions | Mana, gem levels under 20, no penetration |

Spectral Throw specifics to check in the build: the projectile pierces by default (PoB base
mod `PierceChance 100`); quality gives "Projectiles that have Pierced deal 20% more Damage" at
20 quality. Transfigured versions exist (`pob gem "Spectral Throw" --game poe1` lists them:
of Materialising, of Trarthus). Of Materialising only hits while returning and PoB marks its
deceleration line as unmodelled. **PoB counts one hit per throw and has no setting for more.**
In game Spectral Throw can hit the same target again after 225 ms (hidden stat
`spectral_throw_forget_hit_list_time_override`, 300 ms before 3.21.0 per poedb) and can hit it
again on the way back; how many hits a boss takes per throw, and whether extra projectiles add
hits, is not documented in readable sources. PoB's number is a floor: report
it as measured and give any multi-hit figure as an estimate with its assumptions
(`knowledge/principles/hit-counts.md`). `pob audit` lists the stat under `main_skill_unmodelled`.

## Big multipliers by scaling type (check these before small upgrades)

A build far below `reference-builds.md` is usually missing one or more large, separate
multipliers, not a few % increased. `pob supports-for` ranks supports one at a time on the
current build, so it undervalues pivots that need the rest of the build around them (impale
with no impale effect, Pride with no physical damage). Test each one with `pob what-if`
before you settle for small gains, and check the gem text with `pob gem "<gem>" --game poe1`.

| Scaling | Large sources to check | What PoB 2.69 says (level 20) |
|---|---|---|
| Physical attacks | Impale (support, tree, ascendancy), Pride, Vaal version of the skill, frenzy/power charges with a generator, Onslaught; War Banner for melee skills only | Impale Support: 60% chance to impale, 28% increased impale effect. Pride: enemies take at least 19% more physical damage, rising to 39% after 4 s in the aura. War Banner: 4% more physical damage with **melee** skills, plus 10% more aura effect per Valour consumed (Spectral Throw has no Melee skill type, so no damage from it) |
| Attacks in general | Weapon (`underbuilt` weapon block), flat added damage to attacks, crit multiplier, Precision for hit chance | See weapon-skill scaling above |
| Elemental hits | Penetration supports, exposure, Wrath/Anger/Hatred, conversion into the element the tree scales | Check with `pob gem` |
| Crit | Power charges, Assassin's Mark-type curses (curse effect matters), crit multiplier on gear and jewels | Check with `pob gem` |

Use the Sustained profile (charges, Onslaught and buffs the build really generates, per
`pob-pitfalls.md`) when you compare against the references; switch each source off in the
Conservative profile only if the build has no way to keep it up.

Worked test (source: this repo's replay test, 2026-12-06, PoB 2.69; a test, not a benchmark): a
Spectral Throw built from this skill alone at 20 divines read 574k realistic DPS. Swapping
Spectral Throw into the level 98 Cyclone of Tumult Slayer in `reference-builds.md` (same six
links) gave about 4.2M, and about 9.8M with projectile links (all three figures are PoB's one hit per throw). That reference runs Pride,
Assassin's Mark (with Mark On Hit), Precision, Blood Rage, all three charge types and a strong
weapon; it has no Impale support and no banner. So the gap came from the build around the skill
(auras, curse, charges, gear), not from the skill. Do this skill-swap test (`create-build.md`,
big-gap protocol) whenever your build is 5x or more below the references for its archetype.

## Choosing an ascendancy

Look at what the ascendancy multiplies (damage engine) and what it protects (defence
layers, ailment immunity, flask sustain). The best pick is usually the one that removes
a single point of failure *and* adds a multiplier for the chosen engine. Check
`current.md` for this league's ascendancy changes before recommending.

## League-start friendliness

Strong starters: work with cheap or no uniques, level smoothly (often with the same
skill or a simple switch), have good clear, and get defences from the tree/ascendancy
rather than gear. Weak starters: need a specific expensive unique, or have weak clear
until heavily invested.
