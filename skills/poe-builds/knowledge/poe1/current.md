---
game: poe1
game_version: "3.30"
league: "Covens of Umbra (poe.ninja id: Covens)"
league_start: 2026-11-13
pob_support: "PoB 2.68.0 (2026-11-17) added league support; pinned 2.69.0 (2026-11-25)"
last_verified: 2026-12-05
sources:
  - https://poedb.tw/us/Version_3.30.0 (mirror of official 3.30 patch notes; tier 2)
  - https://poedb.tw/us/Version_3.29.0 (mirror of official 3.29 patch notes; tier 2)
  - https://patchbot.io/games/path-of-exile/articles/2419-3300e-patch-notes (hotfix 3.30.0e)
  - poe.ninja economy API (prices, 2026-12-05)
---

# PoE1: current state (3.30 Covens of Umbra)

Volatile. Re-verify when `poe-agent version-check` shows a new league or patch.

## League mechanic

Defeat Covenites and choose a Fate for the map boss (harder fight, more reward). Bosses
drop Viscera, placed on your Wickerman for power. **Wickerman power is league-only**:
don't assume it in builds meant for later or for Standard.

## Systemic changes in 3.30 (matter for builds and budgets)

- **Scarabs removed**, replaced by **Threads** (up to 8 per map, 10 league types). Atlas
  tree reworked (150 points, centre-out). 31 maps rotated.
- **Item generation overhaul**: monster rarity gates currency pools; quantity mostly
  replaced by rarity; new Item Tiers 2–5; some bases need high tiers (e.g. Stygian Vise
  needs Tier 5); many fractured-item sources removed. **Old price and crafting intuition
  is unreliable**; check prices and research crafting methods.
- **Crafting**: cheaper single prefix/suffix locks (1–2 divine) alongside full locks;
  chance orbs rarer but stronger; Delirium orbs now reforge maps.
- **Atziri** moved into the Temple of Atzoatl; Mirage is core; Harvest is no longer a sub-area.

## Balance highlights (3.30)

Light balance patch:
- Trickster buffed (Heartstopper 75% less DoT; action speed floor 105%).
- Pathfinder flask notables reworked; Warden adjusted.
- Winter Orb and golems nerfed; Flame Link changed.
- Atziri's Acuity lost Vaal Pact; Shavronne's Wrappings and Shadowstitch buffed;
  Ralakesh's Impatience now has −1 max charges of one type.
- Mercenaries nerfed: −20% attack damage scaling, −60% resists in level 68+ areas.

## Carried over from 3.29 (Curse of the Allflame) and still relevant

- **Sockets**: any gem fits any socket; matching colour gives +10% quality.
- **Reflect map mods replaced by Thorns on rare monsters** (red tier: 800 physical /
  1,500 elemental per hit, mitigable).
- **Mercenaries core**; Luminary (Scion) ascendancy keeps up to three (one active) with
  editable gear.
- Avoid-all-hits is additive with type-specific avoidance.
- Minions no longer pause while attacking (big DPS gain for non-spectre minions).
- New single-element keystones (Bitter Frost, Roiling Tempest, Voracious Flame).
- Cast while Channelling changed; cost reduction converted to cost efficiency.
- Life-stacking pieces nerfed (Rathpith Globe and others).
- Non-unique Synthesised items no longer obtainable.
- Bench: reroll one mod (8 chaos) or three mods (3 chaos) on rares.

## Prices snapshot (poe.ninja, league Covens, 2026-12-05)

Divine ≈ 108 chaos. Mageblood by flask count: 2 ≈ 59 div, 3 ≈ 165, 4 ≈ 294, 5 ≈ 2,100
(Foulborn versions priced separately). Headhunter ≈ 107 div, Nimis ≈ 179 div.
Re-check with `poe-agent market price` before quoting.

## Meta

Not verified from poe.ninja ladder data yet (pages need a browser). Secondary sources
(tier 4) mention Luminary, Lightning Arrow Deadeye and Earthshatter Berserker as popular.
**Verify via the poe.ninja builds page before stating meta.**

## Unverified

- Exact patch that introduced Mageblood flask-count variants on poe.ninja.
- Mercenary nerf details beyond the headline numbers.
