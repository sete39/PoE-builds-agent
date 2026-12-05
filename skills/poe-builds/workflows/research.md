# Research

Research whenever your knowledge might be missing or stale: a new patch or league, an
unfamiliar unique or mechanic, a "is X still good?" question, prices, meta, or a
knowledge file whose `game_version` is older than the live game.

Read: `knowledge/principles/source-reliability.md` (tiers) and
`knowledge/principles/data-access.md` (what we may access and how).

## Tools, in order of preference

1. **Local, version-matched data**: `poe-agent pob data "<x>" --full` (PoB's own
   gem/unique/base data), PoB calculations, and `poe-agent notes show`.
2. **Web search + fetch** for official patch notes, the forum, poedb/poe2db, the wiki,
   guides, reddit.
3. **Browser** (Playwright, Claude in Chrome, or the agent's built-in browser) for
   JavaScript-heavy or bot-blocked pages: poe.ninja build pages, some guide sites, the
   trade site when the user wants listings read. Human pace, a handful of pages, no crawling.
4. **Ask the user** for anything behind their login (their character, stash) or when
   sources conflict and they might know (e.g. "did you see the hotfix?").

## Method

1. **Frame the question precisely** with game + version: "PoE1 3.30: was Winter Orb
   nerfed, and by how much?", not "is Winter Orb good".
2. **Start from tier 1–2 sources** (official notes, poedb `Version_x.y.z` mirrors, PoB
   data). Then use tier 3–4 for opinion and meta.
3. **Check the date and version on everything.** A 3.25 guide is a hypothesis in 3.30.
   Pre-release content (datamines, previews, "leaks") is speculation until notes ship.
4. **Cross-check** anything you'll rely on with a second independent source, or verify it
   with PoB (does the unique's mod text in `pob data --full` match the claim? does PoB's
   calculation agree?).
5. **Watch for SEO/gold-seller sites** (see `source-reliability.md`): they rank high and
   mix speculation with fact. Never cite them as fact.
6. **Separate in your answer**: verified facts (with source and date), well-supported
   consensus, and opinion or speculation.

## Save what you learn

Facts worth keeping go into the user-local notes so the next session doesn't redo the work:

```
poe-agent notes add --game poe1 --version 3.30 --tier 1 \
  --source "https://www.pathofexile.com/forum/view-thread/XXXX (2026-11-10)" \
  --topic "Winter Orb" "Winter Orb: base damage -20%, stage gain unchanged."
```

Tier 3–4 notes are stored as unverified. If you're working inside the skill's repository
and the fact is tier 1–2 and durable for the league, also propose an edit to
`knowledge/<game>/current.md` (keep its header's `last_verified` honest).
