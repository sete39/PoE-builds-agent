# Improve a build: gaps, targets, budget

For "what should I upgrade", "what am I missing", "compare me to this guide",
"I have X divines", "is this item worth it", "craft or buy?".

## 1. Baseline (honest)

Load the character (`-s mine`) and run the quick version of `workflows/review-build.md`:
audit, a realistic profile, defences against benchmarks, `validate`. **Improvements are
measured against realistic numbers.** Raising an inflated number is not an improvement.

## 2. Find the gaps

Two complementary lenses:

**A. Against principles and benchmarks**, no target needed:
- Single points of failure first (`knowledge/principles/defence-layers.md`): uncapped
  resists, negative chaos res, no ailment/stun answer, no boss-viable recovery, mana issues.
- Defence benchmarks for the content goal (`knowledge/<game>/benchmarks.md`).
- Missing damage multipliers for the archetype (`knowledge/principles/damage-scaling.md`,
  `knowledge/<game>/archetypes.md`): e.g. no penetration/exposure on an elemental hit
  build, low crit multi on a crit build, missing key support, under-levelled gems.
- Playability gaps (`knowledge/principles/playability-qol.md`): movement speed, buttons.

**B. Against a target build** (guide, ladder char, their own "dream" PoB):
```
poe-agent pob load <target> -s target
poe-agent pob compare <mine> <target>
poe-agent summary <mine>   /   poe-agent summary <target>
```
Diff tree keystones/notables, gems/links, uniques, key rare stats, config. **Audit the
target too.** Guides often show inflated numbers; compare realistic against realistic.
Classify each difference: *core* (the build doesn't work without it), *big multiplier*,
*defence*, *nice-to-have*, *flavour*.

## 3. Rank candidate changes by value per cost

For each candidate change, measure the effect with PoB in a scratch session, then
price it:

```
poe-agent pob load <mine> -s trial
poe-agent pob add-item candidate.txt --slot "Helmet" -s trial      # or alloc / add-skill / config
poe-agent pob stats --fields CombinedDPS,TotalEHP,PhysicalMaximumHitTaken,... -s trial
poe-agent market price "<unique>" --game <g>                       # or trade-url for rares
```

Rank by **gain per divine (or per chaos/exalt)**, counting defence as well as damage.
Fixing a single point of failure outranks +10% DPS at almost any price. Free changes
come first: tree respecs, gem swaps and levels, flask/charm choices, config of the
character's own setup, pantheon, crafting bench, quality.

Also consider:
- **Order and dependencies**: some upgrades only pay off after another (e.g. a crit
  jewel before crit chance is adequate).
- **Resale**: expensive uniques hold value; consumables and crafts don't.
- **Craft or buy**: for rares, a trade link with stat filters at the target budget
  (`market trade-url --query '<json>'`) vs a crafting method with expected cost. Say
  when crafting odds are uncertain.
- **Respec cost** (regrets/orbs/gold) when proposing tree changes.

## 4. Plan by budget tier

Present a staged plan, e.g. "free now", "under 5 div", "5–20 div", "20+ div", with each
step's measured effect (realistic numbers), cost (dated price, listing count) and why
it's in that order. Flag price traps: variants (Mageblood flask count, Foulborn),
links/corruption, low-listing/low-confidence prices, thin markets.

## 5. Deliver

Top 3 actions first. Then the staged plan, the target-diff (if any), and a PoB code with
the recommended next stage applied (`pob save --code -s trial`). If the person has the UI open,
post the plan as findings `upgrades` so they can try each step there (`workflows/build-ui.md`).
