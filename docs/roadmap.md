# Roadmap

Status as of 2026-12-06. Items marked (A) came from the expert advisor review.

## Done

- Rust engine `poe-agent`: PoB code decode/encode and share links, offline build
  summary, poe.ninja prices (cached), trade URL builder, version check (git tags + poe.ninja
  leagues), user-local research notes with source tiers.
- Headless PoB for **both** games via a Lua bridge, kept warm by a local daemon (first load
  ~6 s, later calls ~ms). PoB's Lua dialect (`+=`, `continue`, `?.`) is transpiled to stock
  LuaJIT at setup.
- Engine-level reality check (A): `pob audit` (each non-default config option reset alone
  with the % effect, flasks off, every boss preset, Full DPS makeup, custom mods, unparsed
  item lines, PoB warnings) and `pob validate`.
- Build editing primitives (A): new build, class/ascendancy, allocate/deallocate nodes
  (PoB pathing), add items from item text, add skill groups, level, data search
  (gems/uniques/bases from PoB's data).
- `calc_validity` on load (A): old trees, unparsed mods, pinned game version.
- Build UI (`poe-agent ui`, `pob report`): PoB-like page served by the daemon with live PoB
  recalculation, a change log the agent reads (`pob changes`), notes for the agent, undo, agent
  findings in the page (`pob findings set`), and a self-contained static report. Export to
  PoB verified lossless on the fixtures (stats, gems, items, tree, gem/group edits).
- Gem editing (`pob set-gem`, `pob set-group`; `set-gem --name` swaps a gem).
- Quality checks: `pob validate` flags trigger links that can't fire (Cast when Damage Taken
  level limit, unsupported skill types such as warcries) and mana/life cost above regen + leech;
  `pob underbuilt` (also in `audit`) flags empty slots and jewel sockets, no flasks, no anoint,
  and reports weapon DPS/APS/crit.
- Node power and what-if: `pob power` (gain per point for unallocated nodes), `pob what-if
  item|alloc|dealloc|gem|config` (read-only deltas), `pob trade-query` (PoB-weighted trade URL,
  built locally).
- Game data: `pob gem`, `pob supports-for`, `pob unique`, `pob mods`, `pob ascendancy`.
- Build state: PoE1 masteries, cluster jewels, tree/item/skill/config sets, PoE2 weapon sets.
- Skill: create-build requires a reference (or says none was found), complete gear
  (`knowledge/<game>/gear.md`), validation without PoB-only effects, a benchmark gate and staged
  delivery; item-text format guide.
- Skill: router, 8 workflows, shared principles, per-game knowledge with version headers;
  PoE2 benchmarks intentionally structural until 1.0 (A).

## Next (high value)

1. **Judgment evals (A)**: 15–30 fixture builds with planted problems and expected findings
   (custom-mod DPS, 50% shock ticked, Full DPS double count, zero chaos res, magic-find swap,
   Sanctum runner, legacy item, boss-swap gear). A script runs the review workflow and
   checks the findings. Rerun on every PoB pin bump and knowledge change.
   Add create-build replays (e.g. "Spectral Throw level 90, SC trade, mid budget") that check
   the delivery against the benchmark gate, and user example builds to ground `benchmarks.md`.
2. **Named config profiles (A)**: `pob profile mapping|pinnacle|uber|burst` that apply
   realistic settings per game in one call, with the as-authored vs profile diff.
3. **`pob defence` (A)**: max hit per type with flasks/guard/charges off, recovery per second
   by source, ailment and stun coverage summary.
4. **Tree optimisation**: node power is done (`pob power`); a whole-tree optimiser is next
   (wahid/pob-mcp's integer-programming approach is a good reference).
5. **PoE2 1.0**: when PoB-PoE2 ships 1.0 support, bump the pin, run patch-sync, write
   real PoE2 benchmarks from HC medians.
6. **UI gaps**: the engine now provides cluster-jewel subgraphs, mastery choices, per-line item
   mod kinds, PoE2 class start nodes, sets and weapon sets, and `view.build_rev` (docs/ui.md); the
   page still has to use them.
7. **Swap-aware analysis**: weapon-set / item-set / skill-set switching exists (`ext/state.lua`);
   the review workflow does not use it yet.

## Later

- MCP wrapper over the same engine functions (for runtimes that prefer MCP).
- Prebuilt engine binaries per platform (GitHub releases) so users don't need Rust.
- Windows support for the daemon (currently TCP on 127.0.0.1, works cross-platform in
  principle; untested on Windows) and LuaJIT discovery on Windows.
- Leveling planner (staged trees per act/level) (A).
- Craft-or-buy helper with Craft of Exile-style odds (A).
- Death diagnosis helper using PoE2 1.0's death recap (A).
- Trade stat-id lookup table (from public trade data the site serves to browsers) so
  rare-item trade links can include stat filters automatically.

## Known limitations

- PoB-PoE2's latest release (0.23.1) predates 0.5.5 and 1.0.
- Compound-assignment transpiling evaluates the left side twice (harmless for PoB's code).
- `continue` inside `repeat … until` places the label before `until` (none in PoB today).
- The daemon exits after 30 min with no requests; an open UI keeps it alive by polling.
- Claude artifacts can't reach the local engine, so a published report can't recalculate:
  edits there become a "requested changes" list to paste back to the agent.
- PoE2 unique/rare prices: not in poe.ninja's economy API; trade links only.
- The bridge's `lua` command runs arbitrary Lua inside PoB (local only; for advanced use).
