# Planner converter (PoE2)

Turns PoE2 build-planner profiles (maxroll-style JSON that a person extracted by hand) into
Path of Building builds and measures them with the engine. Used on 2026-12-07 for 43 maxroll
0.5.4/0.5.5 planners; the results are in
`skills/poe-builds/knowledge/poe2/reference-builds.md`.

Raw guide data is third-party content: keep it out of this repository.

## Run

```
# base item names (RePoE fork, PoE2): base metadata path -> name, item class
curl -sL https://repoe-fork.github.io/poe2/base_items.json -o base_items.json
python3 -I scripts/planner-convert/run.py <guides_dir> <work_dir> base_items.json [main_overrides.json]
```

`<guides_dir>` holds one JSON file per guide. Only `guide_type: "planner"` guides are converted.
`main_overrides.json` is optional: `{"guide-slug": "Active skill name"}` picks the main skill
when the guide name doesn't, for example `"Comet"` for a Cast on Critical group.

Output in `<work_dir>`: `specs/` (one compact spec per profile), `xml/` (PoB builds, load with
`poe-agent pob load`), `results.jsonl` (convert report, `pob audit`, `pob stats`,
`pob validate` per profile). Re-running skips profiles already in `results.jsonl`.

## What it converts

- Class and ascendancy from the ascendancy internal id (`tree.internalAscendNameMap`).
- Passives: the last variant's history replayed (add/remove steps or a flat list), weapon-set
  passives (`set` 1/2), attribute choices (0/1/2 = Str/Dex/Int).
- Attribute nodes the planner left unchosen (no entry, or an all-zero set, which is how some
  planners store "unset") are filled greedily towards the largest attribute requirement gap,
  5 per node; the rest go to the highest requirement (`attributes_assumed`,
  `attribute_choices_ignored` in the report).
- Level: raised when the tree has more points than the planner's level allows (from
  `pob validate`; `level_raised_from` in the report).
- Gems by metadata id (PoB's `gameId`), names as fallback.
- Items: base name from RePoE; every stat block (implicit, explicit, rune, enchant, crafted,
  fractured, desecrated) turned into text with PoB's own `describeStats`; "Allocates <id>"
  becomes the notable's name; uniques named by matching base and mod lines against PoB's
  unique list.
- Main skill: override, else the active skill named in the guide slug (with damage), else the
  highest DPS; every active skill in every group is tried.

## Known gaps (report them with any number)

- **No jewels.** The extract has jewel sockets but not the jewel items, so sockets are empty and
  nodes reached only through a jewel are dropped (`dropped_nodes` in the report). A few trees
  start from another class through a unique jewel and lose most nodes: those are unusable.
- **Default config.** No charges, buffs, ailments or skill options. `pob audit` lists the
  skill options left at default (`main_skill_options_at_default`).
- Stats with no PoB description are reported as `dropped_stats`, and lines PoB doesn't
  support as `unsupported` per item.
- Planner gear is a template: resistances are often uncapped on the planned items (checked
  against the raw stats: the items carry few resist mods, and every item loads). Attribute
  shortfalls were partly the converter until unchosen attribute nodes were filled; 29 of 40
  endgame profiles still miss one.

## Grading and the knowledge tables

`grade/` regenerates the planner tables in `reference-builds.md` and the 2026-12-07
research README. Run from `<work_dir>` after `run.py`:

```
GUIDES_DIR=<guides_dir> python3 -I ../grade/table.py   # per-profile table.json
python3 -I ../grade/top_audit.py                         # skill options of each endgame-most profile
GUIDES_DIR=<guides_dir> python3 -I ../grade/grade.py     # grades.json
python3 -I ../grade/gen_md.py                            # rewrites the tables in the repo
```

(adjust the paths to where `grade/` is.) `main_overrides.json` here is the set used on
2026-12-07.
