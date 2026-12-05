# Create a build

From an idea ("a cold DoT totem build"), a skill, an item ("build around Mageblood"),
an ascendancy, an archetype, or "what should I play this league?".

Writing valid PoB XML by hand doesn't work: tree nodes must connect, items need parseable
text, gems must exist. **Start from a reference build and mutate it, or build up in PoB
through the engine.** Never hand the user a build that hasn't passed `validate` and `audit`.

## 1. Intake and concept

Run `workflows/intake.md`. Then pin down the concept in a few lines:

- **Damage**: main skill, damage type, hit or DoT, how it scales (see
  `knowledge/principles/damage-scaling.md` and `knowledge/<game>/archetypes.md`).
- **Defence plan**: which layers this class/tree/gear naturally supports (see
  `knowledge/principles/defence-layers.md`). Decide this *now*, not after DPS.
- **Engine of the build**: what makes it work (key unique, keystone, ascendancy notable,
  support interaction). Is it available in the user's league and budget?
- **Clear and single target**: one skill for both, or a pair? Movement skill?
- **Fit to the user**: buttons, playstyle, content goal, SSF/trade.

If the user only gave a vague idea, offer 2–3 concepts with one-line trade-offs and let them pick.

## 2. Check that it's current

- Skill and key items exist and work as you think **in the current version**:
  `poe-agent pob data "<skill or unique>" --game <g> --full` (PoB's data matches its pinned
  version), plus `knowledge/<game>/current.md` for recent changes. If the patch is newer
  than PoB or the knowledge file, research recent nerfs/buffs (`workflows/research.md`).
- Find reference builds for the skill/ascendancy (`workflows/market-and-meta.md`): guides
  (tier 3) and ladder characters (read with `knowledge/principles/ladder-data.md`).
  Prefer references with a PoB link.

## 3. Assemble in PoB

Preferred: load a reference and adapt it.

```
poe-agent pob load <reference pob link> -s draft
poe-agent pob audit -s draft          # know what the reference's numbers are hiding
```

From scratch (or to rebuild pieces):

```
poe-agent pob new --game <g> --class <Class> --ascendancy <Asc> -s draft
poe-agent pob level 90 -s draft
poe-agent pob add-skill skill.txt --main -s draft     # "Skill Name 20/20 1" per line, then supports
poe-agent pob find-nodes "<keystone / notable / stat>" -s draft
poe-agent pob alloc "<Notable Name>" "<Keystone>" -s draft   # pathing is automatic (shortest path)
poe-agent pob add-item item.txt --slot "Weapon 1" -s draft   # in-game item text; uniques via `pob data --kind unique --full`
```

Iterate on the tree with PoB numbers: allocate candidates, compare `pob stats` before and
after, deallocate what doesn't pay off. Prioritise notables that serve the scaling
plan and the defence plan, and keep points within the level's budget (`validate` shows
points used).

For gear on a new build, specify **targets** instead of mirror-tier rares: required stats
(resists, attributes, life/ES, key damage mods) and realistic tiers for the budget. Put a
plausible rare in PoB (in-game item text format) so numbers are honest.

## 4. Validate and reality-check

```
poe-agent pob validate -s draft
poe-agent pob audit -s draft
```

Fix every `high` issue (uncapped resists, attribute shortfalls, reservation over cap,
mana not sustained). Then run the full `workflows/review-build.md` checks on your own
build: realistic config, defences against benchmarks, playability. **Hold your own
build to the same standard as anyone else's.**

## 5. Progression

Most players need a path, not just an endgame snapshot:

- **League start / levelling**: levelling skills and when to switch, tree order (what to
  take first: life/defence vs damage), key levelling uniques, labs or ascendancy trials.
  Use extra tree specs if useful (`pob lua` can add specs; otherwise describe the order).
- **Budget stages**: starter (cheap uniques, basic rares), mid (core uniques, decent
  rares), endgame (chase items). Say what each stage unlocks and costs
  (`market price`; `market trade-url` for rare targets).

## 6. Deliver

- Concept summary, playstyle, strengths/weaknesses (honest).
- Realistic numbers at each stage (Pinnacle preset, realistic config), not inflated ones.
- Gem links, tree priorities, gear targets with costs, levelling notes.
- `poe-agent pob save --code -s draft`: the PoB code to import.
- Confidence and anything unverified (new patch, unsupported mechanics).
- Offer the live UI or a report page with your findings posted (`workflows/build-ui.md`).
