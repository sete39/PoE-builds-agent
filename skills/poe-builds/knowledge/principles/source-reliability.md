---
scope: both games
lifetime: durable; review the site lists occasionally
last_verified: 2026-12-05
---

# Source reliability

Every claim about the current game needs **a version and a date**. Anything older than
the current patch is a hypothesis until you check it.

## Tiers

**Tier 1: authoritative, verifiable**
- Official patch notes and hotfix notes (pathofexile.com forum; check the letters,
  e.g. 3.30.0e), developer posts, official announcements.
- GGG staff answers on mechanics (gggtracker.com aggregates them).
- Path of Building source and data, and its calculations. This is an executable spec
  of mechanics *as PoB understands them*; PoB's issue tracker lists what's unsupported.
- GGG developer docs (API and terms).

**Tier 2: datamined or data-driven; usually right, check the version**
- poedb.tw (PoE1) and poe2db.tw (PoE2): datamined gems/mods/monsters and patch-note
  mirrors at `Version_x.y.z`.
- poewiki.net and poe2wiki.net: good on mechanics, can lag weeks after a patch.
- RePoE-style data exports; Craft of Exile (mod weights, crafting odds).
- poe.ninja prices and ladder statistics, as data at a timestamp (see `ladder-data.md`
  for how to interpret it).

**Tier 3: curated opinion; good for archetypes and complete builds**
- Maxroll, Mobalytics, poe-vault, established creators' guides and their PoB links.
- Check the patch tag: guide sites keep archived pages from older patches.
- Guide PoBs carry all the inflation patterns in `pob-pitfalls.md`.
- **Build planners** (maxroll-style profiles: Campaign → Endgame → Aspirational) are
  templates, not finished characters. In 43 maxroll PoE2 planners converted on 2026-12-07,
  25 of 40 endgame profiles left an elemental resistance under 75% on the planned items, 29
  of 40 missed some attribute requirement (after filling unchosen attribute nodes; partly because the extract had no jewels), and a few trees only work with a unique jewel
  (some start from another class's area). Use a planner for links, tree areas and item
  priorities; measure defences yourself, and do not compare its PoB DPS with a finished
  build's.

**Tier 4: signal only; never a fact source**
- Reddit (r/pathofexile, r/PathOfExileBuilds, r/PathOfExile2 and its build subs),
  YouTube, tier lists, build aggregators.
- **Gold-seller / boosting / SEO blogs** (iggm, aoeah, mmogah, u4gm, mtmmo, lolga,
  overgear, skycoach and similar): they rank high in search and mix speculation with fact.
  Observed 2026-12-05: one described a 3.30 league mechanic contrary to the official notes;
  another listed "reported" PoE2 1.0 numbers GGG had not published.

## Verifiable vs opinion

- **Verifiable**: patch-note text, datamined numbers, PoB calculations, prices at a time,
  ladder percentages at a time.
- **Opinion**: tier lists, "best starter", "feels tanky", meta predictions.

When writing to knowledge files or notes: tier 1–2 only for the main text, preferably two
independent sources (or one plus PoB verification). Everything else goes under
"Unverified" with its tier. Pre-release content is speculation until patch notes exist.
