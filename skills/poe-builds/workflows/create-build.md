# Create a build

From an idea ("a cold DoT totem build"), a skill, an item ("build around Mageblood"),
an ascendancy, an archetype, or "what should I play this league?".

Writing valid PoB XML by hand doesn't work: tree nodes must connect, items need parseable
text, gems must exist. **Start from a reference build and adapt it, or build up in PoB
through the engine.** Never hand over a build that hasn't passed the gear, validation and
benchmark steps below (6–8).

Read: `knowledge/<game>/benchmarks.md`, `knowledge/<game>/gear.md`,
`knowledge/<game>/archetypes.md`, `knowledge/principles/item-text.md`. They are short; read
them before you start, not after.

## 1. Intake and concept

Run `workflows/intake.md`. Then pin down the concept in a few lines:

- **Damage**: main skill, damage type, hit or DoT, how it scales (see
  `knowledge/principles/damage-scaling.md` and `knowledge/<game>/archetypes.md`). For
  self-used attacks, the weapon is the main damage source (archetypes, "Weapon-skill scaling").
- **Defence plan**: which layers this class/tree/gear naturally supports (see
  `knowledge/principles/defence-layers.md`). Decide this *now*, not after DPS.
- **Engine of the build**: what makes it work (key unique, keystone, ascendancy notable,
  support interaction). Is it available in the user's league and budget?
- **Clear and single target**: one skill for both, or a pair? Movement skill?
- **Fit to the user**: buttons, playstyle, content goal, SSF/trade.
- **Targets**: level, content goal and budget give the benchmark row you must reach (step 8).
  Write it down now: "level 90, red maps + main pinnacles, mid budget → Pinnacle DPS target
  from benchmarks.md".

If the user only gave a vague idea, offer 2–3 concepts with one-line trade-offs and let them pick.

## 2. Check that it's current

- Skill and key items exist and work as you think **in the current version**:
  `poe-agent pob gem "<skill>" --game <g>` (stats per level, requirements, transfigured
  variants), `poe-agent pob unique "<item>" --game <g>` (variants, legacy lines),
  `poe-agent pob ascendancy "<name>" --game <g>`, plus `knowledge/<game>/current.md`. If the
  patch is newer than PoB or the knowledge file, research recent nerfs/buffs (`workflows/research.md`).

## 3. Find a reference build

A reference shows what a working version of the idea looks like and what its numbers are.
Look for one in this order:

1. **Exact reference**: same main skill (and ideally same ascendancy), current or last patch.
2. **Similar-archetype reference**: same scaling, different skill. `reference-builds.md` groups
   its builds by archetype; pick by damage route, not by name: for a physical crit Spectral
   Throw, a physical crit attack such as the Cyclone or Smite Slayer; for a crit Arc, another
   self-cast crit spell; for a new ignite skill, another ignite build. Same damage type, hit or DoT, attack or spell, and
   weapon class where it matters.
3. **None found.** That's allowed: new and off-meta ideas are welcome. Say "no reference
   found" in the delivery and lean on `benchmarks.md` and the engine alone.

Where to look (`workflows/market-and-meta.md`, `knowledge/principles/ladder-data.md`):

- **`knowledge/<game>/reference-builds.md` first**: community builds already loaded and
  checked by the engine, grouped by archetype, with their realistic numbers and pobb.in links.
  Load the one or two closest to the idea.
- **poe.ninja builds pages**: filter by skill and ascendancy, open a few characters, take their
  PoB export. Only at human pace, through the user's own browser or a browser tool the user
  approved. Never headless scraping, never with a spoofed user agent, never the internal API.
- **Guides** (maxroll, mobalytics, poe-vault, known creators) with a PoB link; check the patch tag.
- **The user**: ask if they have a PoB they like. Example builds from the user beat anything else.

Load and audit it like any other build:

```
poe-agent pob load <reference code|pobb.in link|file> -s ref
poe-agent pob audit -s ref
poe-agent pob underbuilt -s ref
poe-agent pob config enemyIsBoss=Pinnacle <unrealistic assumptions reset, e.g. conditionEnemyShocked=false> -s ref
poe-agent pob stats --fields CombinedDPS,FullDPS,Life,EnergyShield,TotalEHP,PhysicalMaximumHitTaken,FireMaximumHitTaken,ColdMaximumHitTaken,LightningMaximumHitTaken,ChaosMaximumHitTaken -s ref
```

Take from the reference, and write down:

- **Realistic numbers** (Pinnacle preset, unrealistic assumptions off, **flasks off**: use the
  audit's `assumptions` entry with `kind: "flasks"`, because flasks you add start inactive and
  your own gate numbers exclude them): DPS, life/ES, max hits. These are what your build is
  compared against. For a similar-archetype reference, compare
  orders of magnitude, not exact figures.
- **Damage sources**: where its damage comes from (weapon, flat added, conversion, key unique,
  ascendancy, auras/heralds, curses and exposure, and how each is applied).
- **Gear stat priorities per slot**: which mods it values on weapon, jewellery, gloves, jewels.
- **Support links** for the main skill and the auras/utility it runs.
- **Tree clusters**: which areas of the tree, keystones, masteries, anoint.
- What its gear costs (`market price` for uniques; rares by tier, see `gear.md`).

The DPS stat to quote: `FullDPS` when the build has Full DPS groups (it's non-zero), otherwise
`CombinedDPS`. Use the same one for your build and the reference.

## 4. Assemble in PoB

Preferred: start from the reference (`pob load ... -s draft`) and adapt it. From scratch:

```
poe-agent pob new --game <g> --class <Class> --ascendancy <Asc> -s draft
poe-agent pob level 90 -s draft
poe-agent pob add-skill skill.txt --main -s draft     # "Skill Name 20/20 1" per line: the skill, then its supports
poe-agent pob find-nodes "<keystone / notable / stat>" -s draft
poe-agent pob alloc "<Notable Name>" "<Keystone>" -s draft   # pathing is automatic (shortest path)
poe-agent pob mastery <mastery node> -s draft                 # PoE1: list effect ids
poe-agent pob alloc <mastery node> --effect <id> -s draft     # PoE1: take a mastery effect
poe-agent pob add-item item.txt --slot "Weapon 1" -s draft    # item text: knowledge/principles/item-text.md
```

Tree: spend **all** passive points the level gives, and all ascendancy points
(`validate` shows points used). Rank options with the engine instead of guessing:

```
poe-agent pob power --metric both --top 15 -s draft           # best notables/keystones per point
poe-agent pob power --kind all --max-cost 4 -s draft          # cheap small-node fillers
poe-agent pob what-if alloc "<Notable>" -s draft              # exact delta before you commit
poe-agent pob what-if dealloc "<Notable>" -s draft            # what you lose by dropping it
```

Rank only once the weapon and core gear are in (step 5). On a gearless skeleton the base DPS is
tiny and the rankings mislead: on a bare Spectral Throw skeleton, `power` put bleed nodes and
`supports-for` put Decay at the top. Re-run both after gear is complete.

Links: `poe-agent pob supports-for "<main skill>" --top 10 -s draft` ranks every legal support
by PoB DPS when it is added to the skill's group. Swap a support and measure with
`pob what-if gem --group G --gem N --name "<support>"`, then apply with
`pob set-gem --group G --gem N --name "<support>"`. Read the top entries before taking them:
supports that change how the skill is used (mines, traps, totems, Barrage-style single-target
changes) top the list but change the playstyle; take them only if the concept wants that.

## 5. Gear: every slot, at the stated budget

Use `knowledge/<game>/gear.md` (slot templates, mod tiers per budget, weapon targets).

- **Every slot** gets a plausible item at the stated budget: weapon(s), helmet, body, gloves,
  boots, amulet, both rings, belt, (quiver/shield/off-hand). Rares use tiers from
  `pob mods --base "<base>" --ilvl 86 --game <g>` for that budget, at most 3 prefixes and
  3 suffixes, and carry the slot's damage mods, not only life and resists.
- **Weapon** (attack builds): its numbers in `pob underbuilt` (`weapon`: physical/elemental/
  total DPS, APS, crit) must be in line with the weapon-target row for the stage and budget in
  `gear.md`. If not, test candidates with `pob what-if item weapon.txt --slot "Weapon 1"`.
- **Jewels** in every allocated jewel socket (`--slot "Jewel <nodeId>"`).
- **Anoint** on the amulet (PoE1; PoE2 too where available): pick it with the method in `gear.md`.
- **Flasks** (PoE1: five; PoE2: life and mana flasks plus charms).
- Uniques: take PoB's text (`pob data "<unique>" --kind unique --full`), never write it from
  memory; avoid legacy variants for a current league.
- For each slot you can also ask PoB what it values: `pob trade-query --slot "<slot>"` lists the
  stat weights and gives a starting trade search URL (built locally; for PoE1 the URL format is
  not yet confirmed against the site, so present it as "a starting search, check it opens").
- Price what costs real currency: `market price "<unique>" --game <g>` (date it) and a trade
  URL for rares. Add up the build's cost and check it fits the budget.

Then:

```
poe-agent pob underbuilt -s draft
```

`flags` must be empty. Also check by hand what `underbuilt` doesn't:

- Main skill group size: the skill plus 5 supports at mid budget and above (PoE1 6-link),
  plus 4 at starter [heuristic]. `underbuilt` doesn't count links. Every gem level 20
  (spells/minions: 20 or higher; `pob gem` shows what levels are worth).
- Auras/heralds/buffs the archetype normally runs are in, and reservation fits (`validate`).
- All passive and ascendancy points spent; masteries chosen (PoE1).

## 6. Validate: nothing that only works in PoB

```
poe-agent pob validate -s draft
```

- **`high`**: fix every one (uncapped resists, attribute shortfalls, reservation over cap,
  and broken triggers).
- **`medium`**: fix it, or state in the delivery how it's covered (e.g. mana: a mana flask,
  leech, a cheaper link; negative chaos res: why it's acceptable for the goal).
- **`pob`**: PoB's own warnings. Fix requirement warnings (gem or item requirements not met).
  The "missing anoint" warning is fixed in step 5. Mention any other one you leave.
- **Trigger links.** `validate` flags triggers that can't fire: a gem whose level requirement is
  above what Cast when Damage Taken allows at its level, or a skill type the trigger doesn't
  support (warcries can't be triggered). PoB still applies the curse, buff or warcry as if it
  were always up. Example of a broken setup: Cast when Damage Taken level 1 with Vulnerability
  20 and Enduring Cry. Fix the levels (lower the triggered gem to a level the trigger allows,
  check with `pob gem "<gem>" --levels ...`), self-cast it in its own group and say so, or
  remove it.
- **Never deliver a setup whose numbers rely on PoB applying a buff, curse, charge or
  condition that can't happen in game.** If you aren't sure it works, measure what it's worth
  (`pob what-if gem --group G --gem N --enabled false`) and say so.

## 7. Realistic numbers

```
poe-agent pob audit -s draft
```

Run the full `workflows/review-build.md` audit on your own build: reset every assumption the
build can't keep up on a boss, set `enemyIsBoss=Pinnacle`, and record realistic numbers.

A build made with `pob new` starts with no config at all: no charges, no exposure, no curse on
the enemy, no buffs. That reads low for a reason that isn't the build. Turn on what the build
really sustains on a boss, each with a named source in the build (a charge generator, the
exposure applicator, the curse and how it's applied, Onslaught from a flask only if you count
flasks). Options: `pob config-options`. Measure each with `pob what-if config key=value` first,
then set it with `pob config key=value`, and list every enabled option with its source in the
delivery. **Hold
your own build to the same standard as anyone else's.** Flasks added through the engine start
inactive, so your gate numbers are the flasks-off floor (the benchmarks are flasks-off too).
`pob flask --slot "Flask 1"` switches one on when you want to show with-flask numbers as well.

Record **two numbers** at each stage and compare each with the matching yardstick:

- **Conservative** (only what the build sustains on a boss, flasks off): against the
  `benchmarks.md` rows.
- **Sustained** (also flasks the build can keep up, switched on with `pob flask`, and charges
  or buffs the build generates): against the `reference-builds.md` percentiles and the
  reference build, which use their authors' configs. Comparing a zeroed config with an
  author's config overstates the gap; comparing the other way round hides it.

Both are PoB's one-hit-per-use numbers. If `pob audit` → `main_skill_unmodelled` shows re-hit,
repeat or hit-limit mechanics, add the hits-per-use estimate and its assumptions next to them
(`knowledge/principles/hit-counts.md`), and tell the person which number is which. If
`main_skill_options_at_default` lists skill options your build achieves in play (stages,
elements picked up, consumed buffs), set them before you compare, and say so.

## 8. Benchmark gate

Compare the realistic numbers with `knowledge/<game>/benchmarks.md` (and with the reference's
realistic numbers from step 3). Which row to use for a stage [heuristic, unverified]:

| Stage | Benchmark row (PoE1) |
|---|---|
| End of campaign (~level 68–70) | "Campaign comfortable" |
| Early maps (~level 75–85) | Between "Campaign" and "Red maps" |
| Level 90+ | "Red maps" at least; "Pinnacle bosses" when the goal includes pinnacle bosses. If the user gave no goal, use the Pinnacle row for bossing claims and say which row you used |
| Uber goal | "Uber bosses" (Uber preset number) |

Also compare with the observed percentiles in `knowledge/<game>/reference-builds.md` (real
community builds, authors' configs). A level 90+ build under their 25th percentile needs a
stated reason (budget, SSF, defence-first goal) or more work.

PoE2 has no rows in `benchmarks.md`: use the reference's realistic numbers and the (small)
observed sample in `poe2/reference-builds.md` as the yardstick.

**Far below** means under about half the lower bound of the row, or under about half the
reference's realistic DPS for the same budget [heuristic].

**A big gap (5x or more under the reference, or a level 90+ build under the 25th percentile)
is a structural problem; small tweaks won't close it.** Diagnose it first:

1. **Skill-swap test.** Load the reference in a second session, swap its main gem for your
   skill (`pob set-gem --group G --gem 1 --name "<your skill>"`), swap supports that don't fit
   the skill type (melee-only supports out, projectile ones in), and read the DPS.
   - Millions there but not in yours: the skill is fine and **your build is the problem**. Copy
     the reference's damage engine: its tree areas (compare allocated notables and keystones in
     `pob view`), ascendancy choices, auras/heralds/banners, curse and exposure, charge
     generation, and gear stat priorities. Then scale the gear down to the budget with
     `pob what-if item`.
   - Low there too: the skill itself is weak at this budget. Say so, and offer a stronger
     variant or skill alongside the requested one.
2. **Big multipliers before small ones.** Check the archetype's large sources in
   `archetypes.md` (for physical attacks: impale, Pride, the Vaal version, charges, War Banner for melee skills;
   for crit: power charges, a crit curse such as Assassin's Mark, crit multiplier sources; for elemental: penetration, exposure,
   conversion). `supports-for` ranks one gem at a time, so it undervalues pivots that also need
   tree points (impale is the usual example): test those with the tree change as well.
3. **Budget versus goal.** If the goal can't be reached at the stated budget even after this,
   tell the person plainly and give both options: what the build does at their budget (and the
   content it suits), and roughly what budget reaches their goal (from the reference's gear and
   `market price`/trade URLs). Don't silently re-scope the request.

Then iterate, in roughly this order of value:

1. **Weapon** (attack builds): `pob underbuilt` weapon numbers vs `gear.md`; candidates via
   `pob what-if item`.
2. **Links**: `pob supports-for "<skill>"`, then `pob what-if gem ... --name`.
3. **Tree**: `pob power --metric dps` (or `both`), then `pob what-if alloc`.
4. **Gear damage mods** per slot from `gear.md` / `pob trade-query` weights; test with
   `pob what-if item`.
5. **Jewels and anoint** (step 5). Flasks are needed for completeness and ailment cover, but
   they won't move the gate number (the gate is measured with flasks off).
6. **Masteries** (PoE1): `pob mastery <node>` lists the effects. `what-if` and `power` don't
   cover masteries, so measure in the session: `pob stats`, `pob alloc <node> --effect <id>`,
   `pob stats` again; try another effect with `pob set-mastery <node> <effect>`; `pob dealloc
   <node>` if none pays off.
7. Missing multipliers for the archetype: penetration/exposure, curses (applied in a way that
   works), auras/heralds, conversion (`damage-scaling.md`).

Defences go through the same gate (life/ES and max hits vs the row for the content). Don't buy
DPS by deleting defences below the row.

If it's still below after iterating, deliver anyway and **disclose the gap**: the numbers,
the row, why (budget, skill strength, PoB not modelling something), and what would close it.
The benchmark numbers are unverified heuristics, so this is "compare, iterate, disclose", not
pass/fail. Never present a far-below build as endgame-ready.

## 9. Stages

Deliver at least three stages, each with gear, links and realistic DPS/EHP from the engine:

1. **End of campaign** (~level 68–70): levelling-to-maps tree, starter gear, links.
2. **Early maps** (~level 75–85): starter or mid gear.
3. **Target** (level 90+ or what the user asked for) at the stated budget.

Use tree, item and skill sets so each stage is in the PoB the user imports:

```
poe-agent pob spec new --title "Early maps" -s draft        # copies the active tree and switches to it
poe-agent pob item-set new --title "Early maps" -s draft
poe-agent pob skill-set new --title "Early maps" -s draft
poe-agent pob specs -s draft                                 # list; switch with: pob spec use <index>
poe-agent pob item-sets -s draft                             # switch with: pob item-set use <index>
```

`spec new` copies the active tree with all its points, and `item-set new` / `skill-set new`
copy the active gear and gems. Character level is one value for the whole build. For each
earlier stage:

1. Switch to its sets and run `pob level <n>` for the stage.
2. Remove points with `pob dealloc <node>` (it removes dependent nodes too) until
   `points_used` ≤ `points_max` and `ascendancy_points_used` ≤ `ascendancy_points_expected` in
   `pob view`. `validate` flags too many passive points (high) and ascendancy points above the
   usual lab count (medium) for the level.
3. Set gem levels the character level allows (`pob gem "<gem>" --levels ...` shows the level
   requirement; `pob set-gem --group G --gem N --level L`). `validate` flags gems above the character level (medium).
4. Replace gear with the stage's budget (`add-item` in that item set), then `underbuilt`,
   `validate` and the realistic numbers for that stage.

Afterwards set the level back to the target and make the target's tree, item and skill sets
active before exporting (the saved code keeps every set; checked by reloading it).

Budget: also give the user a ladder when the budget is open (starter / mid / endgame): what
each step buys, what it costs (`market price`, trade URLs for rares) and what it unlocks
(`knowledge/principles/budget-progression.md`).

Levelling: most players need a path, not just an endgame snapshot. Levelling skills and when to
switch, tree order (what to take first: life/defence vs damage), key levelling uniques, labs or
ascendancy trials. For the tree order run `pob level-plan --gems-at-level` on the finished
build: it gives the passives to take by level stage (points from PoB's own budget, lab levels for
PoE1 ascendancy points) and when each gem can first be socketed. It is a greedy heuristic: say so,
and adjust it with judgement (defence before damage early, movement, key levelling uniques). Its
stage stats keep endgame gear, so don't quote them as levelling numbers. Use an extra tree spec
for a levelling tree if useful (`pob spec new`).

## 10. Claims

Every number comes from the engine (stats, audit, what-if, power, underbuilt) or a cited,
dated source (prices, patch notes). Anything else — a mechanic you remember, an interaction
you expect, a price you guess — is labelled **unverified** in the delivery. PoB applying an
effect is not proof the effect works in game (step 6).

## 11. Deliver

- Concept summary, playstyle, strengths and weaknesses (honest).
- **Reference used**: exact, similar-archetype (name it and why it's comparable), or "no
  reference found". Its realistic numbers next to yours.
- **Benchmark comparison** per stage: your realistic DPS (Pinnacle preset, flasks off),
  life/ES and max hits vs the row in `benchmarks.md`; any gap and why.
- Per stage: gem links, tree priorities, gear per slot (with tiers or the unique), jewels,
  anoint, flasks, and cost (dated prices, trade URLs for rares).
- `validate` medium issues and how they're covered.
- `poe-agent pob save --code -s draft`: the PoB code to import (all stages inside).
- Confidence and everything unverified.
- Offer the live UI or a report page with your findings posted (`workflows/build-ui.md`).

### Before you send it

- [ ] Reference found and compared, or "no reference found" stated.
- [ ] `benchmarks.md` read; realistic numbers compared per stage; gap disclosed if any.
- [ ] `pob underbuilt` flags empty; weapon in line with `gear.md`; every slot at the budget.
- [ ] No `high` from `validate`; every `medium` fixed or explained; no trigger/buff that only works in PoB.
- [ ] Three stages with engine numbers; target sets active in the export.
- [ ] Every unverified claim labelled.
