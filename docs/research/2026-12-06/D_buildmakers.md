# D: How PoE2 build makers design and evaluate builds (collected 2026-12-06)

Scope notes
- mobalytics.gg guide pages returned HTTP 403 to WebFetch. Per RULES, not retried or worked around. Mobalytics guide bodies are NOT read. Only search-result snippets are used, marked "snippet".
- poe2wiki.net, poewiki.net, maxroll.gg, poe-vault.com are blocked or not used. Maxroll claims appear only second-hand (via Geeky Inc).
- pobarchives.com is not on the fetcher allowlist. Its content appears only as search snippets.
- Tier key: 1 official GGG, 2 datamined poe2db/poedb, 3 creator or curated guide, 4 news or forum opinion.

## 1. Guides and builds (PoE2)

### 1a. Forum guides (official builds forum, fetched)

**Shiverhood: Freezing Ball Lightning CI Ritualist | 220k tooltip DPS [0.5]**
- Author: nikkofromchico#5235. Thread created Nov 8 2026. Version: 0.5 (title). Tier 3.
- URL: https://www.pathofexile.com/forum/view-thread/4013318 (fetched)
- Damage engine: "The identity of the build is a conversion and chill loop around Heatshiver." Heatshiver "grants extra Fire damage per 1% Chill magnitude on the enemy." Fire-infused Ball Lightning is the boss spike. Cold-infused Spark is the clear spike.
- Defence: "The build is Chaos Inoculation with Immaculate Adherence, so my life is 1, damage is taken from mana first."
- Key uniques: "Core uniques are Heatshiver, Blueflame Bracers, Call of the Brotherhood, Icefang Orbit, and Immaculate Adherence." Also Eagle Chant, Wrath Chant, Ming's Heart.
- Budget tiers: not stated.
- DPS statement: "These are standing in Mana Tempest, with conditionals off. Heatshiver, Elemental Weakness, Frost Bomb exposure, Flame Wall, and similar on-hit effects do not show in the tooltip, so real fight damage is higher than these numbers." Figures: "Spark (cold-infused): 68,958 DPS, 19 projectiles", "Ball Lightning (fire-infused): 223,939 DPS, 144,477 average hit". Level 89.
- Hit/overlap statement: none about overlap. The author mentions "gained-as-extra damage is not converted again."
- PoB: author says "The PoB is not correct... Trust in-game tooltips for damage, not the export." Export is https://poe.ninja/poe2/pob/2c35d (not pobb.in).

**[0.5] (Updated) Pyro Ward Mk. II - Self-Fueling Iron Ward - ALL CONTENT**
- Author: Baumi (BaumisMagicalWorld#0673). Posted Jun 10 2026. Last reply Dec 4 2026. Version: 0.5. Tier 3.
- URL: https://www.pathofexile.com/forum/view-thread/3958663 (fetched)
- Damage engine: Iron Ward (Chronomancer) charged by self-inflicted Ignite. "Birth of Fury is used to initiate the Ignite on the enemy, which then causes Fireflower to deal Fire Damage to me." Ignite is spread by Cracklecreep. Avatar of Fire converts base Physical to Fire.
- Defence: "Every piece of gear needs Armour and flat Physical Damage Reduction where possible." Armour target: "a minimum of +2000 Armour in total to reach 90% damage reduction against the 120 self inflicted damage." Recoup, Amanamu's Sacrifice of Flesh, The Rat Cage. Weak points: "It is weak to high Fire Damage hits" and "fully Armour Broken."
- Key uniques: Birth of Fury, The Rat Cage, Avatar of Fire, Heart of the Well or Guatelitzi's Thesis Soul Core.
- Budget tiers: not stated beyond the Soul Core alternative.
- DPS statement: no number in the fetched text. The author claims "It can do all content I have tried" (T16 Rituals, Abyss, Breach, Pinnacle bosses). Author's claim, not a benchmark.
- Hit statement: Iron Ward "tracks ALL mitigated Physical Damage taken from hits."
- Gem note: "I recommend you try and get a level 25 gem at some point, as that is the efficiency breakpoint."

**[0.5.5] | Eldritch Spirit Walker Summoner Megathread**
- Author: Heroxsolbadguy#5368. Edited Sep 4 2026, bumped Nov 11 2026. Version: 0.5.5. Tier 3 (multi-guide thread, mostly collapsed spoilers).
- URL: https://www.pathofexile.com/forum/view-thread/3931901 (fetched page 1 only)
- Content: a leveling and endgame guide collection, e.g. "Phase 1 | Spirit Walker Leveling Guide – Best Minion Summoner Starter". Spoiler sections were not expanded, so no numbers were read.
- Only DPS-adjacent figure seen: Diablo minion "Uber Diablo having 500% base damage, and Diablo & Mini Diablo having 210% base damage" (base damage, not DPS).

### 1b. Search snippets only (mobalytics pages not readable)

- Ignatius, "[0.5] Comprehensive Spark Stormweaver Guide - League Start to End Game" (https://mobalytics.gg/poe-2/profile/ignatius/builds/comprehensive-spark-coc-comet-infused-stormweaver-league-start-to-uber-end-game). Snippet: "It includes a Path of Building code and a loot filter." Tier 3, version 0.5. Body not read.
- goldfarmingguide, "0.5 spark spell totem archmage infernalist witch" (https://mobalytics.gg/poe-2/profile/goldfarmingguide/builds/0-5-spark-spell-totem-archmage-infernalist-witch-by-goldfarmingguide). Snippet: "Only 4 Ascendancy Points are required." Budget claim, tier 3, snippet.
- Allie, "Oracle spell totem leaguestarter" (https://mobalytics.gg/poe-2/profile/allie/builds/allie-oracle-spell-totem-leaguestarter). Snippet: "Spell Totem can now be played as a league starter because it no longer needs Power or Endurance Charges." Version 0.5. Tier 3, snippet.
- Bigdaddy, "Arc/Spark CoC Stormweaver" (https://mobalytics.gg/poe-2/profile/bigdaddygaming/builds/bigdaddy-s-lightning-caster-leveling). Snippet: "The Best Stormweaver build from 0.4 is back for 0.5!" Tier 3, snippet.
- Fubgun, "Temporalis CoC Spark" (https://mobalytics.gg/poe-2/builds/fubgun-s-spark-blood-mage-fubgun). Snippet: author "claims it can kill any boss instantly." Tier 3, snippet. This is an author claim and was not verified.

### 1c. Pobb.in PoB codes saved (via fetch.js pobb)

Saved to /tmp/claude-0/s/448586546859/scratchpad/kb/pobb/ (`<id>.code`). Build names come from the pobb.in page titles. Authors are from the search snippets, not verified.

| pobb.in | Title (pobb page) | Version | Stated stats on pobb summary | Config | Age shown |
|---|---|---|---|---|---|
| https://pobb.in/FCdSECCXM5c5 (saved FCdSECCXM5c5.code) | Level 90 Incinerate Pathfinder | 0.5 | Life 1,946, ES 215, Res 75/75/75/60, Evade 73%, Speed 6.96, Hit chance 100%. No DPS on the summary. | None | "5 months ago" |
| https://pobb.in/ruAPuhKJHU0H (saved ruAPuhKJHU0H.code) | Level 100 Hybrid Crit Gas Grenade Pathfinder | 0.5 | DPS 43,398, Speed 0.55, Crit 25.57%, Crit multi 345%, Res 75/75/75/69, Evade 54% | None | "3 months ago" |
| https://pobb.in/8ngEet2hsbpP (saved 8ngEet2hsbpP.code) | Level 93 Tawhoa's Tending Gemling Legionnaire | 0.5 | DPS shown as 0 (totem build), Armour 6,790, Res 75 all | 10x Wither | "5 months ago" |

Note: the pobb DPS figures use the PoB default config and are not the author's stated DPS. The search snippet says Tawhoa's totems "cost no charges" with the new Ancestral Bond. Not verified on the page.

## 2. General principles (PoE2)

Verbatim, from creators (forum, fetched):
- Baumi (Pyro Ward, tier 3): "Every piece of gear needs Armour and flat Physical Damage Reduction where possible." https://www.pathofexile.com/forum/view-thread/3958663 (Jun 10 2026, v0.5)
- Baumi: "High Flammability is required to ignite enemies. If you don't ignite, the build doesn't work." Same URL.
- Baumi: "Anything that keeps spawning monsters is best." Same URL. This is about Breach, Ritual and Abyss.
- nikkofromchico (Shiverhood, tier 3): "Trust in-game tooltips for damage, not the export." https://www.pathofexile.com/forum/view-thread/4013318 (Nov 8 2026, v0.5)
- nikkofromchico: "Heatshiver, Elemental Weakness, Frost Bomb exposure, Flame Wall, and similar on-hit effects do not show in the tooltip, so real fight damage is higher than these numbers." Same URL.

Search-summary paraphrases (not verbatim, not fetched. Tier 4 because the source pages were not read):
- Game8 (https://game8.co/games/Path-of-Exile-2/archives/485788): the approach is to define "pure damage output or sustainable survivability."
- Armour: one guide notes Armour does not give "a consistent amount of physical damage resistance." Source not identified.
- Attributes: "Strength adds life, with +2 to maximum Life per 1 STR." Search summary, source not identified.

## 3. 1.0 launch build plans and starter tiers (pre-launch opinion, tier 4)

**Geeky Inc, "Path of Exile 2 best league starter builds 1.0"** (https://geekyinc.com/path-of-exile-2-best-league-starter-builds-1-0/). Published Nov 8 2026 by "Geeky Inc Editorial". The page says it was drafted with an AI teammate. Tier 4.
- Pre-launch statement: "Pre-launch guide. We'll update these picks when the 1.0 patch notes are published." Also: "The full patch notes aren't out yet."
- Picks, all with "Maxroll S tier" or "Maxroll A tier" attributed to Maxroll (blocked, unverified here):
  1. Disciple of Varashta Djinn minions (S per Maxroll). "The Disciple of Varashta Djinn summoner is the safest PoE2 1.0 league start."
  2. Hollow Form Whirling Assault, Martial Artist (S per Maxroll). "Hollow Form Whirling Assault is the best melee league starter going into 1.0."
  3. Twister Gemling Legionnaire, Mercenary (S per Maxroll). "Twister Gemling is S tier on Maxroll, but it carries the most 1.0 risk on this list."
  4. Grim Pillars Spell Totem, Oracle (S per Maxroll). "The Grim Pillars Spell Totem Oracle is the lowest-effort league starter in PoE2."
  5. Twisters Spirit Walker, Huntress (A per Maxroll).
  6. Ice Shot Deadeye, Ranger (A per Maxroll). "Ice Shot Deadeye is the classic bow league starter, A tier on Maxroll."
- Search-snippet only (not in the fetched Geeky text): "Lightning Arrow Deadeye has dropped to B tier."

**Pre-1.0 context (search summaries, not fetched, 0.5.x data, tier 4):**
- Driffle, "Path of Exile 2 Builds Tier List: Best League Starters for Patch 0.5.5" (https://driffle.com/blog/path-of-exile-2-builds-tier-list/). Judged on low-budget and SSF viability.
- Kami-labs (https://kami-labs.fr/en/path-of-exile-2/tier-list-league-start-poe2-0-5-5/): summary of Fubgun's 16-build 0.5.5 league start list. Excludes builds that need a switch at level 90 or 95 with 10 to 20 divines.

Not found: a named creator's 1.0 starter guide with a tier, on the pages I could read. Mobalytics and Maxroll 1.0 lists were not readable.

## 4. PoE1: Spectral Throw hit mechanics

**Timer value (verified, tier 2):** poedb, https://poedb.tw/us/Spectral_Throw. The stat line reads "spectral throw forget hit list time override [225]". Unit is ms per the patch notes. Date not shown.

**Patch history (tier 2):** poedb patch-note text, 3.21.0: "The timer that prevents Spectral Throw from hitting the same target again after a hit has been reduced from 300ms to 225ms." The 3.21.0 date is not shown on the fetched page.

So the 225 ms value is confirmed. Hits per projectile are not confirmed.

**Out-and-back hits (partly verified, tier 2 with caveat):** A WebFetch summary of the poedb page gives a Skills Tutorial line: "The projectile pierces enemies and returns back to the player, potentially hitting an enemy a second time." This was summarised by WebFetch, not confirmed as a verbatim quote. Treat as paraphrase.

**Unverified claims, not used as sources:**
- A WebFetch summary attributed "an enemy can be hit once per attack every 0.3 seconds" and "3-4 hits per target, or 4-5 with the helm enchantment" to a "Community Wiki." The source is a poewiki page (blocked), so these are not cited. The 0.3 s figure predates 3.21.0 by the poedb timeline.
- Search snippet from a pobarchives page (not fetched, not on allowlist): the PoB "only shows the DPS of 1 Spectral Throw hit, 1 Projectile hits 2 Times with slower projectiles 3-4 times." Tier 4, unverified.

**Cap:** Not found in any readable source.

**Guide authors and DPS vs PoB (PoE1, tier 3):**
- Ren, "[2.4] Ren's Spectral Throw - Life or Low-Life & Physical or Elemental (Uber Atziri) - 280K/470K DPS" (https://www.pathofexile.com/forum/view-thread/1692620, fetched, PoE1 2.4). Title DPS figures are the author's and no conditions are stated in the title. The fetched page (first page only) contains no statement on counting returning hits or on PoB vs in-game DPS. The fetched text says the guide is "the ultimate guide to Spectral Throw" and that the skill "returns to your character upon reaching the end of its path" when paired with "Greater Multiple Projectiles."
- Other threads and pages (PoE1 Boss Impaler on poe-vault, Frosty's Assassin forum 1803119) were seen in search results only. Not read.
- gggtracker was not searched.

Answer summary for PoE1: 225 ms hit timer verified (poedb, 3.21.0 change from 300 ms). Returning-hit count per projectile is not verified from a readable source. No cap was found. Authors' PoB-vs-tooltip treatment of Spectral Throw was not found.
