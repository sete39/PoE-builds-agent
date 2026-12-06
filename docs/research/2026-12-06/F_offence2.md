# PoE2 offence mechanics research (F_offence2)

Scope: 0.5.x (current 0.5.5h per official forum, latest reply 2026-12-06) plus anything stated for 1.0 (Conquerors of Wraeclast, launch 2026-12-11).
Not redone (covered by earlier pass): ailment magnitudes, projectile/chain/fork, crit damage bonus, accuracy falloff, exposure.
Blocked sites not used: poe2wiki.net (search snippets that quote it were ignored). Mobalytics pages returned HTTP 403 on fetch (all four tried); mobalytics content below is from search snippets only and is marked as such.

Tier key: 1 = official GGG; 2 = datamined poe2db; 3 = curated guide/creator; 4 = forum/news opinion.

---

## 1. Damage pipeline

- **Not found (poe2db):** the "Damage Effectiveness" and "Penetration" pages returned HTTP 404 on poe2db.tw/us. No primary source for added-damage effectiveness or penetration rules was retrieved.
- Snippet only (tier 3, mobalytics.gg/poe-2/guides/damage-defence-calc-order, updated Jan 2026, NOT fetched, 403): "Added Damage from various sources such as Skill or Support Gems and equipment is added directly to the base Damage." Unverified.
- Snippet only (tier 4, forum post, Feb 2025, 0.2-era): increased damage happens after conversion, so converted physical gets elemental increases only. Unverified, old.
- Snippet only (tier 4, forum): increased is calculated from base, more is multiplicative. Unverified.
- Not PoE2 sources, ignored: Maxroll (Last Epoch), poewiki (PoE1), glama.ai research doc (unofficial, contradictory).
- **Not found:** how attack damage uses weapon vs skill, for 0.5.x, in any fetched official or poe2db source.

## 2. Charges (Frenzy / Power / Endurance)

- Tier 4, official forum thread "Difference between Power, Frenzy and Endurance charges in POE2", https://www.pathofexile.com/forum/view-thread/3777498, dated May 5, 2025 (reply by Lord Pinkleton), version not shown:
  - "Endurance is red, frenzy is green, and power is blue. They all just get used as a resource to spend on skills."
  - "Certain passive nodes add effects on consumption, such as healing a small amount of life for Endurance charges."
  - "Charge Infusion gives each charge type a separate benefit when its charges are consumed."
  - Generation: not found.
- Tier 2 (poe2db passive-tree listings, not a charge page; poe2db.tw/us Spell Totem entry, version not shown): "Consume any combination of 3 Power and/or Endurance Charges to raise a Totem." Ancestral Bond entry: "No Charge requirement for placing Totems." Shows charges as a skill cost, not a passive stat.
- Snippet only (tier 3, mobalytics.gg/poe-2/profile/dreamcore/guides/poe-2-charges-explained, NOT fetched, 403): Power tied to Intelligence, Frenzy to Dexterity, Endurance to Strength; default duration 15 s; default maximum 3 per type; gaining a charge refreshes timers of that type. Unverified.
- Tier 4 forum thread https://www.pathofexile.com/forum/view-thread/3932512 (title only seen in search): "Endurance Charges cannot be reliably generated like Power and Frenzy charges". Not fetched; opinion.
- Patch note 0.1.1 (official, Jan 15, 2025, https://www.pathofexile.com/forum/view-thread/3695606 per search result, fetched text was the 0.1.1 preview thread): charm and flask charge lines only; no Power/Frenzy/Endurance generation text found.
- Not found: a poe2db page for frenzy/power/endurance charges (poe2db.tw/us/Frenzy_Charge returned 404); the 0.5.5h official patch notes (https://www.pathofexile.com/forum/view-thread/4016665) do not mention charges.
- Not found: any statement of what each charge type does by itself in 0.5.x (the forum post above says only "used as a resource").

## 3. Weapon sets / weapon swap

- Tier 1 (0.1.1 official patch preview, Jan 15, 2025, https://www.pathofexile.com/forum/view-thread/3695606 as fetched): "could cause the player to lose life if item stat requirements weren't met in both weapon sets." and "when the gem was set to be used with your currently inactive weapon set." (Gems tied to a set; relevant to swap behaviour.)
- Tier 3 snippet only (mobalytics.gg/poe-2/guides/dual-specialisation, NOT fetched, 403; also beginner-guide snippet): up to 24 Weapon Set passive points per set by end of campaign, "after collecting all Permanent Buffs and Bonuses". Unverified.
- Tier 4 forum (search snippets only, early-access 2024 threads, e.g. https://www.pathofexile.com/forum/view-thread/3626513, /3610245): Weapon Set points "still count as normal skill points"; "You cannot allocate Jewel Sockets or Keystones using Weapon Set Passive Skill Points"; choosing a set first is required, otherwise points go to both sets. Old early-access; treat as unverified.
- Snippet only (tier 3 search summary): linking a skill to only one set triggers an automatic weapon swap before activation. Unverified.
- **Swap cost / delay:** not found in any fetched source.
- Conflict: early-access threads call the system confusing and report a bug; later guides say it works. Current 0.5.x rules not confirmed.

## 4. Meta / trigger gems and Energy

- Tier 2 poe2db, https://poe2db.tw/us/Cast_on_Critical (no version date; version history shows "0.1.0d"; copyright 2014-2026):
  - "Gains 1 Energy per Power of enemies you Critically Hit with Skills"
  - "modified by the percentage of the enemy's Ailment Threshold the Critical Hit will deal"
  - "(39—57)% increased Energy gained" (varies by gem level, 14 to 20 per the page)
  - "Has 10 maximum Energy per 0.1 seconds of base cast time of Socketed Spells"
  - "Triggers all Socketed Spells and loses all Energy on reaching maximum Energy"
  - "Socketed Skills deal 20% less Damage"
- Tier 2 poe2db, https://poe2db.tw/us/Cast_on_Elemental_Ailment (Cast on Freeze/Shock/Ignite merged in 0.3.0):
  - "Gains 10 Energy per Power of enemies you Freeze with"
  - "Gains 1 Energy per Power of enemies you Ignite with Hits from Skills"
  - "Gains 1 Energy per Power of enemies you Shock with"
  - "modified by the percentage of the enemy's Ailment Threshold the Ignite will deal"
  - Version history: "Version 0.3.0: "Cast on Freeze, Cast on Shock and Cast on Ignite have been combined into a single gem""
- Tier 2 poe2db, https://poe2db.tw/us/Monster_Power (copyright 2014-2026, no version date):
  - "Monster Power is a number that approximately reflects how strong and dangerous a monster is."
  - Rarity: "Normal: 1", "Magic: 2", "Rare: 5", "Unique monsters always have 20 Power."
  - Glory: "actions taken against enemies will generate Glory equal to the monster's Power."
  - Power used by: flasks (normal enemies give half their Power), charms ("half of the monster's Power"), warcries ("count enemy Power within their area"), Runefather's Challenge ("raises the Power of affected targets by 5").
- Tier 2 poe2db Cast on Critical: "Power" itself is not defined on that page; it is defined on Monster Power above.
- Tier 1 0.1.1 preview (https://www.pathofexile.com/forum/view-thread/3695606, Jan 15, 2025): "Skills socketed in a Meta Gem's sockets can no longer gain energy." and "(and could therefore generate energy)." (Mana Flare, Elemental Discharge).
- Energy is spent: Cast on Critical "loses all Energy on reaching maximum Energy".
- Not found: Cast on Melee Kill; Ailment Threshold definition (only referenced).

## 5. Spirit, heralds, auras, persistent buffs, minions

- Tier 2 poe2db, https://poe2db.tw/us/Spirit (copyright 2014-2026; version not shown):
  - "Spirit is a reserve of power used to activate and maintain skills with permanent effects."
  - Heralds: "Supports Herald Skills, making their triggered effects deal more damage at the expense of higher Spirit cost." (Deadly Herald).
  - Persistent skills: "Persistent Skills are toggled in the Skills Panel instead of being used normally." Cloak of Darkness reserves 60 Spirit.
  - Persistent minions: "Persistent Minions will reserve a portion of Spirit while active."
  - Ancestral Bond: "Totems reserve 75 Spirit each."
  - Tier 3-ish (community wiki quoted on poe2db, unverified as primary): "Reservations do not deactivate on death."
  - Auras: no standalone aura reservation rule found on the page.
- Tier 2 poe2db, https://poe2db.tw/us/Minion (page truncated after ~100k chars; version not shown):
  - Familial Talisman: "Minions deal (30—50)% increased Damage"; The Raven's Flock: "Minions deal (80—120)% increased Damage"; Demon Magus: "Minion deals 15% more Damage per different socketed Skill".
  - Skeletal Warrior: "First 2 minions summoned have no base spirit reservation".
  - Revive: Necromantle "Minions Revive 50% faster"; Heartbound Loop "Minions Revive (10—15)% faster"; Sacrifice "but your Minions Revive more slowly."
  - Eternal March: "Spend Runic Ward to instantly Revive your Minions."
- Tier 1 0.1.1 preview: Carrion Call Focus "now causes Minions to have 20-30% increased Damage"; "Reviving Minions that died from being out-of-range of you now instead immediately revive near you."
- Not found: a poe2db Herald page or aura page.

## 6. Combo / stance, armour break, Heavy Stun payoffs

- **Monk combo and Duelist stances: not found** in any fetched source. The 1.0 press release (below) names a Duelist class, but no stance text was found.
- Tier 1 (official press release, https://www.pathofexile.com/forum/view-thread/4013917/page/1, posted Nov 11, 2026 by Kelly_GGG, for 1.0):
  - "The Duelists' second ascendancy, Master of Arms, will arrive at a later date."
  - "the Knight can wield powerful War Banners, each granting unique bonuses"
  - "the Knight can unleash a thunderous Mounted Charge"
  - "Never go into a battle alone, as this Ascendancy allows you to recruit a loyal Squire"
  - Shadow class: "the Shadow, a deadly new class specialising in daggers, traps, and the art of stealth."; "Harness a new resource, Darkness, that empowers strikes while in stealth."
  - "The Passive Skill Tree has also undergone a massive overhaul, introducing hundreds of new stats"
  - "The Atlas Passive Tree has been reforged into 70 more impactful nodes"
  - "Soul Extraction lets wielders of Chaos magic consume accumulated Decay to deliver devastating bursts of damage."
  - Forum note: the thread has no clear official answer on whether Master of Arms ships with 1.0.
- Tier 2 poe2db, https://poe2db.tw/us/Fully_Broken_Armour (version not shown):
  - "Debuff negates all Armour, and causes increased Physical damage taken from Hits except on players."
  - Stat: "fully broken armor physical damage taken +% from hits."
  - Players: "fully broken armour on you also increases fire damage taken" (and cold/lightning variants; "increases all damage taken" on player form).
  - Imploding Impacts (ascendancy): changes the effect to "increases all Damage Taken from Hits instead."
  - Duration: not found on poe2db.
- Tier 2 poe2db, https://poe2db.tw/us/Heavy_Stun (version not shown):
  - "Heavy Stuns occur when a target's Stun bar is filled, interrupts the target's current action"; "enemies are Immobilised while stunned."
  - "Hits cause Heavy Stun buildup based on the damage dealt."
  - "Physical damage, and player (but not monster) Melee Damage, each cause 50% more Heavy Stun buildup."
  - Syzygy (support): "Hits from Supported Skills are considered Crushing Blows against Enemies which are both Ignited and Fully Armour Broken." Hits that Heavy Stun such enemies also "Intimidate them."
- Tier 2 poe2db, https://poe2db.tw/us/Crushing_Blows (version not shown): "Crushing Blows cause a Heavy Stun on enemies that are Primed for Stun."; Crushing Impacts (Titan): "Your Hits are Crushing Blows."
- Primed for Stun thresholds: **CONFLICT, not verified.** poe2db Heavy Stun page gives no thresholds ("Not found"). Search snippets (not fetched) gave two different sets: Normal 40% / Magic 50% / Rare 60% / Unique 70% (the blocked-site snippet, excluded), and Normal 40% / Magic 60% / Rare 70% / Unique 80% (mobalytics.gg/poe-2/guides/stun and titan guide snippets, not fetched). Do NOT write thresholds as fact until a fetchable source is found.
- Forum bug report (early access, https://www.pathofexile.com/forum/view-thread/3620531) says Crushing Impacts disables keystone Heavy Contact. Dated Dec 2024; unresolved in what was read.

## 7. Curses

- Tier 2 poe2db, https://poe2db.tw/us/Curse (version not shown):
  - Base curse limit: **not found.**
  - Modifiers only: "You can apply an additional Curse" (Whispers of Doom); "Curses you inflict ignore Curse limit" (Liminal Coil); "30% reduced effect of Curses on you" (Warding Fetish); "20% increased Area of Effect of Curses" (Zone of Control).
  - How curse effect works (general): not found.
  - Marks: not found on this page.
- Tier 1 0.1.1 preview: Windscream Boots "causes Curse Skills to have 10-20% increased Cast Speed."

## 8. Totems, Ballistas, Infusion

- Tier 2 poe2db, https://poe2db.tw/us/Totem (version not shown; header badge "Runes of Aldur v0.5"):
  - Base totem limit: **not found.** Modifiers: "Ancestral Bond: Your Totem Limit is doubled."; Cumbrous Crossbow "+1 to maximum number of Summoned Ballista Totems".
  - Single-instance: Cirel's Cultivation prevents "having more than one of that Totem"; Splinter Totem "having more than one active Totem".
  - Ballista: "Attack Skills have +1 to maximum number of Summoned Ballista Totems" (Artillery Strike, tree node); Ripwire Ballista gem lists max 1 totem and 16 s duration (poe2db ru page, search snippet only).
  - Tactician: "Totems only use Skills when you fire an Attack Projectile" (Cannons, Ready!).
  - Spirit: totems reserve 75 Spirit each under Ancestral Bond.
- Tier 3 snippet only (mobalytics.gg/poe-2/guides/elemental-infusions, NOT fetched, 403): three infusion types (Fire, Cold, Lightning); default 20 s duration; re-picking refreshes duration; Ice Nova can consume a Cold Infusion. Unverified.
- Archmage: snippets describe it as a mana-based mechanic (lightning damage from maximum mana). Not verified; no poe2db page retrieved.
- **Not found:** any combined Ballista/Archmage/Infused mechanic; poe2db Elemental_Infusion page returned 404.

## Sources (fetched successfully)
- https://poe2db.tw/us/Cast_on_Critical
- https://poe2db.tw/us/Cast_on_Elemental_Ailment
- https://poe2db.tw/us/Monster_Power
- https://poe2db.tw/us/Fully_Broken_Armour
- https://poe2db.tw/us/Heavy_Stun
- https://poe2db.tw/us/Crushing_Blows
- https://poe2db.tw/us/Curse
- https://poe2db.tw/us/Minion
- https://poe2db.tw/us/Spirit
- https://poe2db.tw/us/Totem
- https://www.pathofexile.com/forum/view-thread/3695606 (0.1.1 preview, Jan 15, 2025, tier 1)
- https://www.pathofexile.com/forum/view-thread/3777498 (May 5, 2025, tier 4)
- https://www.pathofexile.com/forum/view-thread/4013917/page/1 (1.0 press release, Nov 11, 2026, tier 1)
- https://www.pathofexile.com/forum/view-thread/4016665 (0.5.5h patch notes thread; keyword check, no hits, tier 1)
- https://www.pathofexile.com/forum/view-forum/2212 (patch-note index; 0.5.5h latest, Dec 6, 2026 bump)

## Gaps for next pass
- Damage Effectiveness, Penetration, Herald, Aura, Elemental Infusion, Cast on Melee Kill, Combo, Stance: poe2db URLs 404 or not present; find via search on poe2db tree pages or official dev posts.
- Mobalytics guides (charges, weapon set, stun, infusions, damage order) returned 403; do not retry per RULES.
- Official 0.5.0 full patch notes (not fetched) and gggtracker dev posts not yet checked.
