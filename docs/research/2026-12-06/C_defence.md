# C: Defence and resource mechanics (PoE2)

Research date: 2026-12-06. Latest PoE2 patch note thread seen on the official forum: 0.5.5h (posted 2026-11-17, https://www.pathofexile.com/forum/view-thread/4016665). 1.0 launches 2026-12-11.

Tier key: 1 = official GGG, 2 = datamined poe2db, 3 = curated guide/creator, 4 = news/forum/Steam opinion.

## Key corrections and gaps (read first)
- The 0.5.0 deflect formula is confirmed at tier 1: "with a cap of 95% chance to Deflect" (new formula: "150*(1 - A/(A + 0.12*D))"). Source: https://www.pathofexile.com/forum/view-thread/3932540 (0.5.0 "Content Update" thread, first page; date inferred as 2026-05-22 from the infographic path, unverified; 0.5.0 coverage elsewhere says launch late May 2026). Version: 0.5.0.
- Armour formula, evasion hit-chance formula, block cap, flask rates, stun thresholds (numbers), ailment thresholds and dodge-roll frame counts: NOT found on official or poe2db sources. Only secondary sources (tier 3/4) below.
- Death penalty at 0.5: no official 0.5 statement found. Community-reported 10% XP per map death (tier 4).
- poe2db /us/Flask is a community-wiki stub describing a planned rework; do not treat its content as current rules.
- The poe2db /us/Charm URL returned 404 (not used).

## 1. Defence

### Armour
- Tier 2, poe2db: "Armour reduces Damage taken from Hits." "By default, Armour only applies to Physical Damage." "Damage reduction from Armour is proportional to the amount of Damage, and is more effective at reducing smaller hits." Formula and general cap: not shown. Source: https://poe2db.tw/us/Armour (no date/version shown; nav shows "Runes of Aldur v0.5" only as site banner).
- Elemental extension (tier 2, item-specific): Doryani's Prototype "+100% of Armour also applies to Lightning Damage"; Blackbraid "+(100—150)% of Armour also applies to Elemental Damage." Same URL.
- Goregirdle "Maximum Physical Damage Reduction is 50%" is an item modifier, not a general cap. Same URL.
- Tier 1, 0.5.0: "+75% of Armour also applies to Chaos Damage while on full Energy Shield (previously +50%)." Soul Core change, dated 25/5/26 in the notes. Source: https://www.pathofexile.com/forum/view-thread/3932540 (later page, Updates to Patch Notes 25/5/26), version 0.5.0.
- Tier 1, 0.5.0: "The amount of Armour granted by items and modifiers has been increased as you get to higher levels." Source: same thread.
- Tier 1, 0.5.0: Barkskin "Now provides 50% of Energy Shield Lost as Armour at level 8 (previously 32%)." Iron Slippers "2 Armour per 1 Energy Shield on equipped Boots (previously 3)." Same thread.

### Evasion and hit chance
- Tier 2: "Evasion Rating grants a chance to Evade enemy Hits, preventing them from Hitting you at all." "Exact chance to Evade also depends on the attacker's Accuracy." Random vs entropy not stated. Source: https://poe2db.tw/us/Evasion (no date). Item cap only: Vigilant View "Maximum Chance to Evade is 50%."
- Tier 3 (Mobalytics, via search snippet; not fetched directly): Chance to Hit = AA × 1.25 × 100 / (AA + DE × 0.3). Source: https://mobalytics.gg/poe-2/guides/accuracy (and evasion guide). Treat as unverified.
- Tier 1, 0.5.0: Subterfuge Mask "now grants 1 Evasion per 1 Energy Shield on equipped Helmet (previously 2)"; Hyrri's Ire "100-150% Increased Evasion Rating (previously 200-250%)"; Defiance "80% increased Armour and Evasion Rating when on Low Life (previously 120%)" (0.5.0 thread, first page). A later 0.5.0 update dated 26/5/26 says "20% increased Armour and Evasion Rating" for Defiance (same thread, later page). Two values appear for Defiance; the later update is the one stated second in the notes. Treat as conflicting, verify in-game.
- Tier 1, 0.5.0: "The amount of Evasion granted by items and modifiers has been increased as you get to higher levels."

### Deflect (Deflection Rating)
- Tier 1, 0.5.0 (confirmed): "with a cap of 95% chance to Deflect" and new formula "150*(1 - A/(A + 0.12*D))" (A = attacker Accuracy, D = defender Deflection Rating, per the third-party reading). Source: https://www.pathofexile.com/forum/view-thread/3932540. Version 0.5.0. Note: the notes give the formula; the variable meanings are from tier 3 readings.
- Tier 1, 0.5.0: Wild Cat "now provides 12% Evasion as Deflection Rating (previously 10%)"; The Quick Fox "20% increased Deflection Rating while moving" (replacing Cunning Fox); small passives "Gain Deflection Rating equal to a percentage of Evasion" now 8% (previously 6%). Same thread.
- Tier 2, poe2db: "Deflection Rating provides a chance to Deflect damage from Hits, preventing 40% of the damage from those Hits." "Exact chance to Deflect also depends on the attacker's Accuracy." Source: https://poe2db.tw/us/Deflect (no date). This is the 40% reduction on a deflected hit.
- Tier 4 (MMOSO, search snippet): deflected hits "40% less damage", some uniques/passives about 43%. Unverified.
- Tier 3 (Mobalytics, search snippet): deflect-related notables grant bleed and slow immunity on deflected hits (cited through search; not verified on the page).

### Energy Shield (recharge)
- Tier 2, poe2db: core text "Rapidly Recharges if you don't lose Energy Shield for a short time." No base delay or rate given on the visible page. Modifiers seen: Gloamgown "Your base Energy Shield Recharge Delay is 10 seconds"; Luminous Pace "(20—30)% reduced Energy Shield Recharge Rate". Source: https://poe2db.tw/us/Energy_Shield (page truncated after 100k chars).
- Tier 1, 0.5.0 nerfs (confirmed in notes): passive "10% faster start of Energy Shield Recharge (previously 15%)" (Bastion of the Forest); small passives "faster start of Energy Shield Recharge now have values of 6% (previously 15%)"; Essence of Hysteria on Foci "20-23% increased Energy Shield Recharge Rate (previously 41-45%)"; Sierran Inheritance "15-30% increased Energy Shield Recharge Rate instead of 30-50% faster start"; suffix mods granting faster start of recharge "can no longer roll on Foci, Intelligence Body Armours, or Jewels." Several notables (Quick Response, Mystic Stance, Convalescence) had start-of-recharge values reduced. Source: https://www.pathofexile.com/forum/view-thread/3932540. Version 0.5.0.
- Tier 3 (search snippet only): Mystic Stance threshold 30% to 12%, Quick Response 20% to 10%. Not verified on the official page; the official notes say only "reduced". Use the official text.
- Tier 1, 0.5.0: "Fixed a bug where having the Eternal Youth allocated while having 0 Energy Shield would result in..." (bug fix, truncated). Source: 0.5.0 thread, later page.
- Delay after 0.5 (current numeric value): NOT FOUND in any source. Do not write numbers.

### Runic Ward (new in 0.5.0, Runes of Aldur league)
- Tier 1, 0.5.0 notes: "This defence kicks in once you reach 1 life allowing you to continue to survive while your Runic Ward takes damage." "Armours above this level trade some of their regular base defences for Runic Ward." "Your maximum Runic Ward is now added to your starting Honour when beginning a Trial of the Sekhemas." Source: https://www.pathofexile.com/forum/view-thread/3932540. Version 0.5.0 (Runes of Aldur).
- Tier 2, poe2db: "a last line of protection, absorbing fatal damage instead of your Life." If damage would reduce Life to 0 with Ward, you drop to 1 Life and Ward takes the remainder; if Ward cannot cover it, you still die. "Runic Ward does not protect against Life loss that is not caused by taking damage." "Runic Ward constantly regenerates at a default rate of 5% per second." Monsters can have Ward; a monster with Ward cannot be Culled. Source: https://poe2db.tw/us/Runic_Ward (no version shown).
- Gain: tier 2 item modifiers such as "+(50—100) to maximum Runic Ward" (Svalinn) and "(15—20)% increased maximum Runic Ward" (Runemastered Veridical Chain). Tier 3 search snippet: Runeforging adds Runic Ward to armour using Verisium; Ezomyte Remnants offer "Warding Rune of Reinforcement" (+20% increased Runic Ward on armour). Unverified on page.
- Tier 1, 0.5.x hotfix (22/5/26): "Upgraded Armours will have increased base defences as well as Runic Ward."

### Block
- Tier 2, poe2db: "Blocking completely prevents the damage of an incoming Hit." "You will still take any Stun from the Blocked hit." "You can't Block while Stunned or Frozen." Some boss skills cannot be blocked. Source: https://poe2db.tw/us/Block (no date). Block chance cap: NOT found (item mods: The Anvil "+(5—10)% to maximum Block chance"; Saffell's Frame converts max block mods to max resistance mods).
- Tier 1, 0.5.0: Core of the Guardian "30% increased Block chance and 20% reduced maximum Energy Shield"; Wide Barrier "30% increased Block chance and 20% reduced Armour (previously 25% reduced Defences)"; Covering Ward "Gain 25 Energy Shield when you block (previously 20)". Source: 0.5.0 thread.
- Tier 1, 0.5.0: "Parry, Shield Block and Resonating Shield no longer delay Heavy Stun buildup from decaying longer than expected." Same thread.

## 2. Resistances
- Default max: tier 3 search snippets say 75% by default; one source says hard cap 90%. Mobalytics/Maxroll/Lootlore differ. NOT confirmed on a tier 1/2 source. Maximum-resistance item mods are listed on https://poe2db.tw/us/Resistances (tier 2, no date): Geofri's Sanctuary "+1% to all Maximum Elemental Resistances", Snakebite "+1% to Maximum Chaos Resistance", Kaltenhalt "+5% to Maximum Cold Resistance" etc. Glimpse of Chaos: "Chaos Resistance is zero".
- Campaign penalty: CONFLICTING (tier 3/4 only). Maxroll: -10% per Act completed. Wiki progression table (via search snippet): Act 2 −10%, Act 3 −20%, Act 4 −30%, to −60% in endgame areas. Mobalytics: campaign penalty not applied to Chaos Resistance. Steam user: no penalty through acts (anecdotal). Not verified for 0.5 or 1.0.
- Tier 1, 0.5.x notes (25/5/26): "reduced the Players Maximum Resistances have had their values reduced across the board." This is a real 0.5 change but the exact new values are NOT stated in the text read. Source: https://www.pathofexile.com/forum/view-thread/3932540 (later page).
- Tier 1, 0.5.0: Dependable Ward "+8% to Chaos Resistance"; Ox Idol "+12% to all Elemental Resistances when socketed in Sceptres (previously 8%)"; Desert Runes "+10/14/18% to Fire Resistance when socketed in Armour items (previously +10/12/14%)".
- Chaos damage vs ES: the 0.5.0 Soul Core note above (Armour applies to Chaos damage while on full ES). No official ES-vs-chaos rule found.

## 3. Stun and ailments
- Tier 3 (search snippets, mostly early access sources; not fetched): stun threshold is a defensive stat from flat sources and percentage of Life. Stun buildup scales with hit damage relative to the target's threshold. Heavy stun is a separate meter; "Physical damage gives 50% more heavy stun buildup" (game8). Primed states at 40% (normal) / 60% (magic), and 70/80% for rare/unique per game8 (conflicting with mobalytics). Sources: https://mobalytics.gg/poe-2/guides/stun, https://game8.co/games/Path-of-Exile-2/archives/498737, https://www.poe2wiki.net/wiki/Heavy_Stunned (not fetched).
- Tier 1, 0.5.0: Stone Runes "+50/75/100 to Stun Threshold when socketed in Armour items (previously +40/60/80)"; "Cause 20/30/40% increased Stun Buildup when socketed in a Martial Weapon (previously 20/25/30%)". Source: 0.5.0 thread.
- Tier 1, 0.5.0 bug fix: "Fixed a bug where Chaos Inoculation overriding maximum life to one incorrectly affected calculation of stun."
- Tier 4 (gamewatcher headline, search snippet): a 0.5.1 update "removes heavy stun logout exploit". Not verified on the official 0.5.1 notes (not read).
- Tier 1 ailment changes, 0.5.0: Blackflame "80-100% increased Ignite Magnitude (previously 50%)"; Bonded "30% increased Ignite Magnitude (previously 25%)"; Voltfang/Thunder Talismans "20-30% increased Magnitude of Shock you inflict (previously 15-25%)"; "Ignites that are reflected onto a player can no longer spread to other enemies from the player" (25/5/26). Source: 0.5.0 thread.
- Ailment thresholds on the player, "cannot be frozen", Electrocute: NOT FOUND in any source read. Electrocute had no 0.5 changes in the notes.

## 4. Recovery

### Flasks
- Tier 1, 0.5.0: Blood Mage "Flasks do not recover Life (previously 50% less Life Recovery from Flasks)"; "Gain 1 Life Flask Charge per 2% Life spent (previously per 4%)" (28/5/26 update). Reverie "no longer has 20-30% increased Flask Charges gained, or 50% less Flask Charges used." Zerphi's Genesis "50% of Charges consumed by used Life Flasks are granted to your Charms." Idol of Maxarius "0.2 Flask Charges per second when socketed into a Sceptre." Source: 0.5.0 thread.
- Tier 2 (poe2db /us/Flask, community-wiki stub): "Normal monster have a small chance to give one flask charge. Flask charge depends on 'monster effectiveness'." Page describes a planned flask rework; not authoritative.
- Charge rate per second, per hit, recharge speed and duration: NOT FOUND.

### Charms
- Tier 1, 0.5.0: Elevore "Charms gain 1 Charge per second (previously 0.5), and now provides +1-2 Charm Slots (previously +1)." Cat Idol "30% increased Charm Charges gained when socketed in Gloves (previously 20%)." Zerphi's Genesis "no longer has 10-30% increased Charm Charges used." Source: 0.5.0 thread.
- Tier 3 (search snippets, not fetched): charms are not manually activated; triggered by conditions (damage type taken, Stunned, Ignited); spend Charges; charges come mainly from kills; belts give 1-3 charm slots; cap of 3 slots; no rare charms. Sources: https://mobalytics.gg/poe-2/guides/charms, https://poe2wiki.net/wiki/Charm. Charge costs vary (20-80 quoted); unverified.
- Tier 1 0.5.0: Azmeri Spirit Possessions bug fixes only; no stat change to Charms stated.

### Leech (0.5.0, tier 1, confirmed)
- "Only a single Leech instance per resource (Life, Mana, or Energy Shield) can apply at a time." Confirmed.
- "Hits that deal less than 40,000 total damage are unaffected." The notes say higher hits are capped at 40,000 for Leech. Confirmed (wording is "unaffected", read as the leech cap per hit; check wording in-game).
- Vaal Pact "now grants 50% more amount of Life Leeched, 67% less Life Leech speed"; Fortifying Blood "15% increased amount of Life Leeched (previously 20%)". Source: 0.5.0 thread.
- Monster leech resistance now starts at a later level and is lower at each level. Source: 0.5.0 later page.

### Life on hit and Recoup
- No direct Life-on-hit change found in the 0.5.0 notes read.
- Tier 1, 0.5.0: "Added 9 new Life Recoup Speed Passive Skills to the Passive Tree." Source: 0.5.0 thread.
- Regeneration: not found as a 0.5 item.

## 5. Resources, movement, dodge

### Spirit
- Tier 2, poe2db: "Spirit is a reserve of power used to activate and maintain skills with permanent effects." Sources: items (flat/percent, e.g. Enfolding Dawn "+100 to Spirit"; Idol of Uldurn "10-15% increased Spirit"); passives (Spirit Walker "+10 to Spirit"); sceptres grant base Spirit (community wiki). Reservation: minions reserve Spirit; "Totems reserve 75 Spirit each" (Ancestral Bond; confirmed tier 1, 0.5.0/28/5/26 update); Cloak of Darkness and Grim Bargain 60 Spirit each. Source: https://poe2db.tw/us/Spirit (no version shown).
- Tier 1, 0.5.0: Soul Mantle "+75 to Spirit"; Rabbit Idol "15% increased Spirit when socketed in Sceptres (previously 10%)"; Idol of Uldurn "10-15% increased Spirit" (26/5/26); a Spirit-granting item changed to "20-26% increased Spirit (previously 30 to 36)" (26/5/26). Source: 0.5.0 thread.
- Attribute sources of Spirit: not found.

### Mana cost scaling and attribute requirements
- Tier 1, 0.5.0: "Many Skills which had no cost now cost 0 Mana"; Oil Barrage "Mana cost has been reduced by 18%"; Cull the Weak "8-42 at Gem levels 3-20 (previously 9-46)". Source: 0.5.0 thread.
- Attribute requirement changes: none found in the 0.5.0 notes read.

### Movement and dodge roll
- Tier 1, 0.5.0: "Added a dedicated keybind to perform a dodge roll, which will not cause the player to sprint when held down." Source: 0.5.0 thread (UI changes).
- Tier 3 (search snippet, unverified): a hotfix changed player size during dodge rolls to "Zero units ... instead of One unit". Check official notes.
- Tier 1, 0.5.0: Ab Aeterno "no longer grant 10% less Movement and Skill Speed per Dodge Roll in the past 20 seconds"; "Gain Overencumbrance for 4 seconds when you Dodge Roll." Source: 0.5.0 thread.
- Tier 3 (search snippets): dodge roll gives a few invulnerability frames at the start of the animation, single-target only, not area damage; roll lasts a bit over a second. Bulwark keystone removes the dodge invincibility frames and grants damage reduction while rolling (wiki). Exact frame count: NOT FOUND. Developers declined phasing dodge rolls (tier 4 coverage). Sources: https://www.sportskeeda.com/mmo/path-exile-2-poe2-dodge-roll-system-iframes, https://poe2wiki.net/wiki/Dodge_roll (not fetched).

## 6. Death costs (endgame)
- Tier 4 (Game8 via search snippet, not fetched): the most detrimental death penalty in an endgame or Atlas map is a straight 10% reduction to the total experience bar; no XP deduction in the regular campaign. Source: https://game8.co/games/Path-of-Exile-2/archives/494914. Version not stated; treat as unverified for 0.5.
- Tier 4 (Sportskeeda, search snippet): dying on an Atlas map costs 10% of the XP bar; first three Normal chapters have no XP death penalty. Source: https://sportskeeda.com/mmo/path-exile-2-poe2-death-penalty-dying-effect (not fetched).
- Tier 4 (Steam, forum): penalty starts at level 71 and is the same to 100; no XP loss on Pinnacle bosses. Anecdotal.
- Map portal rule (tier 4, 2025 article, 0.2.0 era): "The game will let us enter and exit maps as often as we want, as long as we don't die"; "when we return to the map after dying, we reappear at the last checkpoint." Source: https://www.gamepressure.com/newsroom/poe-2-devs-clarified-the-issue-of-penalties-for-death-on-maps-the/zd7c30 (article dated 2025-03-31, Dawn of the Hunt 0.2.0). Historical; not 0.5.
- Tier 1, 0.5.0: "Fixed a bug where you could be placed at an incorrect checkpoint when respawning after dying to some bosses." No penalty change found in the 0.5.0 notes read.
- 0.5.x: no death-penalty change found in the 0.5.5h notes (tier 1, 2026-11-17, bug fixes only).

## 1.0 (Conquerors of Wraeclast, launch 2026-12-11)
- Tier 4 (Dot Esports, Gamerch, IGGM, AOEAH via search): 1.0 leaves early access, free-to-play, 10 playable classes including Shadow and Duelist, Acts 5 and 6, 24 new areas, 18 unique bosses, PvP-like Atlas faction mechanic. Official 1.0 patch notes were not found in search (Gamerch says unpublished as of its writing).
- Tier 4 (criticalhits.com.br, 2026-12-11 article, citing Exilecon 2026 presentation by Rogers and Roberts): a Death Summary screen will show who or what killed the character; it cannot yet trace all damage taken over time. Quoted (translated from Portuguese): "O recurso detalha quem ou o que matou o personagem" ("The feature shows who or what killed the character"). Source: https://criticalhits.com.br/games/path-of-exile-2-tera-resumo-de-mortes-e-itens-unicos-reformulados-na-versao-1-0/. Not an official GGG source; check 1.0 notes.
- Tier 4: 1.0 death penalty changes beyond the Death Summary: not confirmed.

## Sources read (official)
- https://www.pathofexile.com/forum/view-forum/2212 (patch thread list; latest 0.5.5h)
- https://www.pathofexile.com/forum/view-thread/3932540 (0.5.0 patch notes; first and two later pages)
- https://www.pathofexile.com/forum/view-thread/4016665 (0.5.5h notes, bug fixes only)

## Not found (do not fill from memory)
- Armour damage-reduction formula and cap; evasion hit-chance formula (official); block cap; ES recharge delay/rate numbers after 0.5; resistance cap and campaign penalty values in 0.5/1.0; stun threshold formula and player ailment thresholds; flask charge rates; charm charge rules beyond tier 3; dodge roll frame count; 0.5 death penalty official statement; attribute requirement changes; Spirit attribute sources.
