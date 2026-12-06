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
- Under-built gear: `poe-agent pob underbuilt -s mine` (empty slots and jewel sockets, no
  flasks, no anoint, weapon DPS/APS/crit). Compare gear and weapon with
  `knowledge/<game>/gear.md` for their budget.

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

Measure every candidate before recommending it. The what-if commands are read-only: they
return before/after/delta and leave the build unchanged.

```
poe-agent pob power --metric both --top 15 -s mine                 # tree: best notables/keystones per point
poe-agent pob power --kind all --max-cost 4 -s mine                # cheap small nodes
poe-agent pob what-if alloc "<node>" -s mine                       # one tree change (dealloc for respecs)
poe-agent pob supports-for "<main skill>" --top 10 -s mine         # links: legal supports ranked by DPS
poe-agent pob what-if gem --group G --gem N --name "<support>" -s mine   # or --level / --quality
poe-agent pob what-if item candidate.txt --slot "Helmet" -s mine   # an item (text: knowledge/principles/item-text.md)
poe-agent pob what-if config key=value -s mine                     # e.g. a buff they'd actually keep up
```

Then price it:

```
poe-agent market price "<unique>" --game <g>                       # dated poe.ninja price
poe-agent pob trade-query --slot "Gloves" --max-price 10 -s mine   # rare upgrade: PoB-weighted trade search URL
poe-agent pob mods --base "<base>" --ilvl 86 --craft --game <g>    # crafting targets: tiers, bench crafts, essences
```

`trade-query` only builds a URL from PoB's own stat weights; it never contacts the trade site.
Its `weights` list shows which stats PoB values in that slot for this build. For PoE1 the URL
format is not yet confirmed against the site: present it as "a starting search, check it opens".
To keep several changes for a combined check, apply them in a scratch session
(`pob load <mine> -s trial`, then `add-item` / `alloc` / `set-gem`, then `pob stats`).

Rank by **gain per divine (or per chaos/exalt)**, counting defence as well as damage.
Fixing a single point of failure outranks +10% DPS at almost any price. Free changes
come first: tree respecs, gem swaps and levels, flask/charm choices, config of the
character's own setup, pantheon, crafting bench, quality.

Also consider:
- **Order and dependencies**: some upgrades only pay off after another (e.g. a crit
  jewel before crit chance is adequate).
- **Resale**: expensive uniques hold value; consumables and crafts don't.
- **Craft or buy**: for rares, the `pob trade-query` URL at the target budget (or
  `market trade-url --query '<json>'`) vs a crafting method with expected cost, using the tiers
  and crafts from `pob mods`. Say when crafting odds are uncertain.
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
