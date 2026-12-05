---
scope: both games
lifetime: durable (principles)
last_verified: 2026-12-05
---

# Reading poe.ninja builds and ladders correctly

## What the data is

- A **snapshot** of public characters' equipped gear at scan time. That may be a
  magic-find set, levelling gems in the weapon, a boss swap or a clear swap. One character
  can represent two different gear sets at different times.
- The **DPS/EHP shown is poe.ninja's own PoB run** with its own config assumptions. Some
  skills are mis-measured (for example only the initial hit of some slams). **Don't
  compare DPS across skills** using it, and check poe.ninja's PoB-configuration page for
  what it assumes.
- **Sample bias**: only public profiles on the ladder, skewed to high level and heavy
  playtime. It shows what rich, dedicated players ended up with, not what works on a budget.

## Pitfalls

- **Level 100 ≠ sturdy.** Carried XP runs, party play, safe farming, and softcore logout
  reflexes all exist. Glass cannons survive in SC by logging out.
- **Deleted defences.** Top-DPS filters surface specialists: Sanctum no-hit runners, boss
  rushers, Delve/Heist/Legion/Simulacrum specialists, magic-find builds. Their defences are
  tuned for one activity.
- **Party-dependent characters**: aurabots, carries and support builds look broken solo.
- **Popularity ≠ power.** Early-league popularity follows streamers, guides and starter
  cost. Cheap starters dominate counts. A rare, high-level build may be strong or just expensive.
- **Survivorship**: dead HC characters leave the HC ladder; abandoned characters stop
  reflecting their skill; alts are funded by mains.
- **Wrong ladder**: Standard has legacy items. Private leagues, Ruthless and events differ.
- **Unique prices aren't shown**: a "simple" build may wear a 300-divine belt.

## How to use it well

1. **Filter by skill and ascendancy first**, then read **shares**: which uniques,
   keystones, supports and anoints most of that population uses. That is consensus.
2. Look at **medians**, not the top character.
3. Use the **time machine** (week 1, week 2...) for league-start and budget versions.
4. **Exclude chase items** (Mageblood, Headhunter, mirror-tier) to see what budget
   variants look like.
5. Compare **SC vs HC** for the same skill: what HC keeps that SC drops is the defence
   the archetype actually needs.
6. Use **SSF** ladders as a reference for gear that can be self-found.
7. **Open several individual characters**: check swap sets, flasks/charms, config, and
   whether the PoB export matches the summary.
8. Import interesting characters into the engine (poe.ninja offers PoB export/links)
   and **run `pob audit`** before trusting their numbers.

## Access

poe.ninja's builds/character API is internal and not for third-party use. Read the public
pages through a browser at human pace when needed (see `data-access.md`). Ladders on
pathofexile.com are public pages.
