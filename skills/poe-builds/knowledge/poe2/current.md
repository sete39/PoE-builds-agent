---
game: poe2
game_version: "0.5.5 (1.0 launches 2026-12-11)"
leagues: "Runes of Aldur (0.5 league), Forbidden Rites (0.5.5 event); next: Conquerors of Wraeclast (1.0)"
pob_support: "PoB-PoE2 0.23.1 (2026-07-28), the latest release; likely partial for 0.5.5; no 1.0 support yet"
last_verified: 2026-12-05
expires: 2026-12-11
sources:
  - https://poe2db.tw/us/Version_0.5.0 (mirror of official 0.5.0 notes; tier 2; re-fetched 2026-12-05 to confirm the 0.5 bullets)
  - PoB-PoE2 0.23.1 data (CHANGELOG.md release date; TreeData/0_5 ascendancies; Mageblood unique exists) and poe-agent version-check 2026-12-05 (v0.23.1 is the latest tag)
  - https://www.notebookcheck.net/Path-of-Exile-2-Return-of-the-Ancients-brings-forth-complete-endgame-overhaul-and-the-iconic-Mageblood-belt.1291769.0.html (tier 3/4)
  - https://vulkk.com/2026/06/12/path-of-exile-2-update-0-5-2-changes-overview/ (tier 3/4)
  - https://gamertagmythras.com/blog/path-of-exile-2/path-of-exile-2-1-0-whats-new (2026-12-01; tier 4)
  - https://mein-mmo.de/path-of-exile-2-1-0-release-hub/ (2026-11-24; tier 4)
  - https://www.pcgamesn.com/path-of-exile-2/1-0-interview-melee-duelist-swords (2026-08-27; tier 3)
---

# PoE2: current state (0.5.5, days before 1.0)

> **On or after 2026-12-11, treat this whole file as outdated.** Run
> `workflows/patch-sync.md` from the official 1.0 notes. Until PoB-PoE2 ships a 1.0
> release, PoB numbers for 1.0 builds are unreliable; advise qualitatively and say so.

## 0.5 "Return of the Ancients" (patch, 2026-05-29), league "Runes of Aldur"

[unverified: the patch name and date come from tier 3/4 sources; the notes mirror confirms
the league name and the bullets below]

- New defence **Runic Ward**; **Deflect** formula changed (150 × (1 − A / (A + 0.12 × D)),
  cap 95%); armour/evasion from items and modifiers increased at higher levels.
- Broad **ES recharge nerf** (e.g. small faster-start passives 6%, previously 15%).
- **Leech** limited to one instance per resource; hits over 40,000 damage count as 40,000.
- Weapon **+skill-level** mods reduced (e.g. two-hander +melee levels +5 at tier 1, previously +7).
- New ascendancies: **Martial Artist** (Monk), **Spirit Walker** (Huntress).
- Atlas rework. **Mageblood added to PoE2**.

## 0.5.x

[unverified: 0.5.x items are from tier 3/4 sources; not re-checked against official notes]

- 0.5.2 (2026-06-12): reduced monster lethality and boss one-shots; Delirium nerfed.
- 0.5.4: reportedly no skill or ascendancy balance changes.
- 0.5.5 **Forbidden Rites** event (2026-09-04): Ritual in the campaign, Trial of Chaos
  overhaul, Wildwood. poe.ninja indexes both Forbidden Rites and Runes of Aldur
  economies (both returned data on 2026-12-05).

## 1.0 "Conquerors of Wraeclast" (2026-12-11), as reported before launch (tier 4 unless noted)

- Full release, **free-to-play**, Acts 5–6.
- **10 classes, 26 ascendancies**; new **Shadow** (Assassin, Infiltrator) and **Duelist**
  (Knight; sources conflict on whether Master-at-Arms ships at launch).
- **Passive tree overhaul** with jewel sockets moved into clusters; **support gem rebalance**;
  40+ new and 70+ reworked uniques; 200+ new base types.
- Atlas tree reduced from 300+ nodes to ~70.
- Reworks to Mercenary, Infernalist, Blood Mage and Acolyte of Chayula.
- **Death Recap** added (useful for death diagnosis).
- Early Access characters reportedly move to a separate league (2024 FAQ, not reconfirmed).
- Reported bleed/poison number changes are **unconfirmed speculation**.

## Meta

Not verified for the current event. After 1.0, use the poe.ninja PoE2 builds page
(browser) from the first days, with the caveats in `knowledge/principles/ladder-data.md`.
Early-1.0 meta will be driven by guides and streamers, not proven power.
