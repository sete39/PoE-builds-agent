---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
expires: 2026-12-11
notes_checked: "2026-12-08 against the official 1.0.0 notes: 1.0 section added"
note: Intentionally no numeric defence benchmarks. 0.5 changed armour/evasion values, ES recharge and leech and added Runic Ward and Deflect; 0.5.2 reduced monster lethality; 1.0 reworks the tree and supports. Numbers written now would be wrong within days.
---

# PoE2 benchmarks: structure only (until 1.0 settles)

## 1.0.0 (official notes, 2026-12-08)

The observed sample at the end is 0.5 and void for 1.0 numbers. Things to check on 1.0 builds:
up to 6 charm slots (max was 3), flask investment much stronger, exposure −30% unless a source says
otherwise, Corrupted Blood reworked, and the maps the notes list as able to fail (no retry
after a death; `patch-1.0/endgame-and-fixes.md`). Gather fresh HC
medians after launch; until PoB-PoE2 supports 1.0, PoB defence numbers are 0.5 numbers.

## How to produce numbers when needed

1. Find comparable characters (same content tier, SC and HC) on the poe.ninja PoE2 builds
   page (browser) and import a few into PoB. Read their life/ES/ward pool, resists and max
   hits under PoB. Use **HC medians** as the defence reference.
2. State the numbers as "observed medians, <league>, <date>", not as rules.
3. Save useful findings with `poe-agent notes add --game poe2 --version <v> --tier 2 ...`.

## Checks to run (all content tiers)

- Elemental resists capped after campaign penalties; chaos resistance.
- Combined life + ES (+ Runic Ward) pool against the content tier.
- Physical mitigation source (armour, and how much applies to elemental).
- Evasion + deflection reliability; block.
- Stun threshold and ailment threshold; answers to freeze, electrocute, bleed, ignite,
  poison and slows (charms are conditional and limited).
- Recovery that works mid-fight (flasks are slow; leech is capped).
- Mana sustain; Spirit budget; attribute requirements.
- Movement speed and dodge-roll dependence (can the build survive if a roll is mistimed?).
- Honour viability for Trial of the Sekhemas if the build still needs ascendancy points.
- Endgame death costs (limited attempts, XP loss) [unverified: not in PoB data; re-check against the 1.0 notes].

## How to use in the benchmark gate

`workflows/create-build.md` step 8 compares every build you make before delivery. PoE2 has no
stored numbers, so the yardstick is the **reference build's realistic numbers** (audited,
Pinnacle preset) or observed medians gathered as above. With neither, say plainly that the
build has not been compared against anything and why. Iterate on the same levers as PoE1
(weapon and +skill levels for attacks, links, `pob power`, gear damage mods, jewels, anoint,
charms) when the build is far below the reference, and disclose any remaining gap.
`reference-builds.md` holds the collected example builds (a small sample; more are welcome).

## When the user asks "is this enough?"

Compare against observed HC medians for similar characters, check the single points of
failure above, and give a qualitative verdict with low-medium confidence. Be explicit
that PoE2 benchmarks are in flux around 1.0.

## Observed sample (2026-12-06)

`reference-builds.md` has 14 PoE2 0.5 forum builds recalculated by PoB-PoE2 0.23.1. The 8
level 90+ builds with a representative main skill reach, with their authors' configs:
Pinnacle-preset DPS 1.1M / 1.6M / 11.4M (25th / median / 75th percentile), PoB EHP
16k / 20k / 26k. The sample is small and skips minions, crossbows and DoT: use it to spot a
build that is far off, not as a target.
