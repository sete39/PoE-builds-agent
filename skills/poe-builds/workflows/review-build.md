# Review a build (reality check)

Use for "rate my build", "is this good", "why do I die", "why is my DPS low in game",
"explain these poe.ninja numbers", or as the last step of create/improve.

Read first: `knowledge/principles/build-evaluation.md` and
`knowledge/<game>/pob-pitfalls.md`. For deaths: `knowledge/principles/defence-layers.md`.

## 1. Load and check calc validity

```
poe-agent pob load <code|link|file> -s review
```

Read `calc_validity`. If the build's tree is older than PoB's latest, or PoB targets an
older game version than the live one, or items have unparsed lines, **say so up front**:
those numbers are approximate. For PoE2 right after a major patch, PoB may be wrong for
whole mechanics. Fall back to qualitative analysis and state your confidence.

## 2. Audit the assumptions

```
poe-agent pob audit -s review
```

The audit gives:

- `assumptions`: every non-default config option, each reset alone, with the % change in
  DPS/EHP/max hits. **Sort by impact.** For each big one decide: realistic for this build
  and content? (Charges with a generator: yes. Enemy shocked at 50% with no shock source:
  no. Overlap counts: depends on skill and target size.) See `pob-pitfalls.md`.
- Flasks: an `assumptions` entry with `kind: "flasks"` gives DPS/defence with all active
  flasks/charms/tinctures off. Report both. Flask uptime on bosses is partial unless the
  build sustains it (Mageblood, flask-sustain ascendancy). No such entry means no flask is
  active in PoB.
- `boss_presets`: DPS against each enemy preset. **Quote Pinnacle (and Uber if relevant)**
  as the bossing number, not "None".
- `full_dps_groups` / `full_dps_skills`: check for double counting (same skill twice,
  weapon swap, Vaal + non-Vaal, skills that can't run together, `count` > reality).
  `pob dps-breakdown` shows each skill's share of Full DPS and, for PoE2, the numbers per weapon
  set; it flags a main skill bound to the inactive set (PoB still counts it).
- `custom_mods`: any text here is unverified power; it must be justified or removed.
- `unsupported_item_lines`: mods PoB ignores. Decide whether each matters.
- `pob_warnings`: PoB's own warnings (requirements, points, reservation).
- `underbuilt` (also `poe-agent pob underbuilt`): empty gear slots, empty allocated jewel
  sockets, no flasks, no anoint, and the weapon's physical/elemental/total DPS, APS and crit.
  Compare the weapon with the targets in `knowledge/<game>/gear.md`. A weak weapon on an
  attack build is often the main reason for low DPS.
- `main_skill_unmodelled`: gem lines and hidden stats in the main group that PoB doesn't
  calculate. Hit limits, re-hits, repeats and pulses here mean PoB's DPS is one hit per use and
  may be far too low or too high; work it out with `knowledge/principles/hit-counts.md`.
- `main_skill_options_at_default`: PoB's skill options for the main skill (and for skills in
  other groups that feed it) still at their default, with the DPS if each is turned on alone
  (`dps_if_on`; counts at 1: `dps_if_1`). Some skills only show their real damage with these
  set: a PoE2 Twister build went from 14k to 110k with three Whirlwind stages and two elements
  picked up. Set the ones the build achieves in play (say why), or call the number a floor.

Then build a **realistic profile**: switch off the assumptions you judged unrealistic
(`poe-agent pob config var=false|0|null ...`), set `enemyIsBoss` to the content target,
and record `pob stats`. Restore or reload afterwards if you need the original.

## 3. Defences

```
poe-agent pob stats --fields Life,EnergyShield,Mana,TotalEHP,PhysicalMaximumHitTaken,FireMaximumHitTaken,ColdMaximumHitTaken,LightningMaximumHitTaken,ChaosMaximumHitTaken,FireResist,ColdResist,LightningResist,ChaosResist,BlockChance,SpellBlockChance,SpellSuppressionChance,Armour,Evasion
poe-agent pob validate
```

`validate` severities: `high` must be fixed; `medium` must be fixed or explained; `pob` are
PoB's own warnings. Trigger issues (a Cast when Damage Taken link whose gem level is too high,
a warcry or other unsupported skill type on a trigger) mean PoB counts a curse/buff/warcry
that never happens in game: remove it from the realistic profile
(`pob what-if gem --group G --gem N --enabled false` shows what it was worth).

Compare **max hit by damage type with temporary buffs off** against
`knowledge/<game>/benchmarks.md` for the user's content and SC/HC. Walk the
single-point-of-failure checklist in `knowledge/principles/defence-layers.md`: ailments,
stun, chaos, recovery that works on bosses, mana sustain, what map mods brick the build.
EHP is an average; max hit and layer coverage matter more.

## 4. Playability and cost

Use `knowledge/principles/playability-qol.md`: button count, movement, clear vs single
target, positioning demands, map mods it can't run, mana/flask babysitting, ramp time.
Note the expensive or legacy items (`market price`, `knowledge/principles/ladder-data.md`).

## 5. Death diagnosis (if they're dying)

Ask what killed them (PoE2 1.0+ has a death recap; PoE1: what were they fighting, what
did it look like). Map it to a missing layer: big physical hit → phys max hit/armour;
DoT/degens → chaos res/recovery; frozen/stunned → ailment/stun avoidance; dying slowly in
juiced maps → recovery and sustain; random one-shots → max hit and conversion layers.

## 6. Measure the fixes

Every fix you recommend gets a measured effect, not a guess:

- Tree: `poe-agent pob power --metric both --top 15` ranks unallocated notables/keystones by
  gain per point; `pob what-if alloc "<node>"` / `what-if dealloc "<node>"` for a specific change.
- Links: `poe-agent pob supports-for "<main skill>" --top 10` ranks legal supports by PoB DPS;
  `pob what-if gem --group G --gem N --name "<support>"` for the swap.
- Items: `poe-agent pob what-if item <file> --slot "<slot>"` before recommending any item.
- Config claims: `pob what-if config key=value`.
- Rare upgrades: `pob trade-query --slot "<slot>"` gives PoB's stat weights for the slot and a
  starting trade search URL (built locally; PoE1 URL format unconfirmed, so check it opens);
  crafting targets come from `pob mods --base "<base>" --ilvl 86 --craft --game <g>`.

These are read-only; the build stays as it was.

## 7. Report

```
Verdict (1–2 lines): what this build is, whether it's good for the user's goal.
Realistic numbers: bossing DPS (Pinnacle preset, realistic config) and clear notes;
  max hits and key defences, next to as-authored numbers.
Inflated assumptions: the top items with their % effect and why they're unrealistic.
Weak points: ordered by how likely they are to kill you or stall progress.
Strengths: what is genuinely good.
Fixes: concrete, prioritised (link to improve-build for budget planning).
Confidence: high/medium/low, and why (PoB validity, unparsed mods, unknowns).
```

Then post the same review as findings JSON for the UI or report (`workflows/build-ui.md`):
the verdict, confidence, each weak point and inflated assumption as a finding with its
evidence, and the fixes as `upgrades`.
