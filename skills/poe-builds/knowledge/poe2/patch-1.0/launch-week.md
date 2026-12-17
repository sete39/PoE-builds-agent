---
game: poe2
game_version: "1.0.0b Hotfix 3 (live 2026-12-16)"
last_verified: 2026-12-16
sources:
  - "Official patch posts on pathofexile2.com/community/post/<id>, rendered in a headless browser and read 2026-12-16 (tier 1): 2301, 2591, 2895 (1.0.0 Hotfix 4), 2941, 4349, 4505, 6360, 7232, 8442 (1.0.0b), 8957, 9380, 10735 (1.0.0b Hotfix 3)"
  - "Official 'What We Are Working On' post, pathofexile2.com/community/post/11223 (2026-12-15), read 2026-12-16 (tier 1). Announced, not yet live"
  - "poe2db.tw skill, keyword and ascendancy pages re-rendered 2026-12-16 (tier 2)"
  - "PoB-PoE2 0.26.0 source (2026-12-14) for what PoB can and cannot calculate"
  - "Community and creator signals (tier 4, launch-week noise): YouTube titles via oEmbed, arpgmeta.com and pathofexile2guide.com tier lists relaying poe.ninja shares, arpgcentral.com and kami-labs.fr build write-ups, pacestat.com build summary"
expires: "When the announced Shadow changes ship, when Shroud's temporary restriction is lifted, or at the next balance patch"
---

# PoE2 1.0: launch week (2026-12-11 to 2026-12-16)

## Patches since launch (official posts)

Latest live patch: **1.0.0b Hotfix 3**. No 1.0.0c or 1.0.1 yet.

Build-relevant lines, quoted:
- 1.0.0 Hotfix 4 (2026-12-12): "Shroud is temporarily not able to kill enemies with Hits, and cannot
  inflict damaging ailments." No later post lifts this (checked to 1.0.0b Hotfix 3).
- Known issue (2026-12-12 10:20 PM, GGG live updates, pathofexile2.com/news/1758): increases to maximum Darkness show wrong in the UI; you
  can exceed the displayed maximum up to your real maximum. No fix posted yet.
- 1.0.0b (2026-12-14):
  - Festering Wounds from extracting Impale on poisoned enemies now last 8 s (was 4 s).
  - Viper's Bite had no mana cost (fixed).
  - Assassin's Dark Fortune Darkness regeneration now builds Eclipse Glory (fixed).
  - Atsak's Sight: "Critical Hits Poison the enemy" will become "Ambushing Hits Poison the enemy" in
    a future patch.
  - Returning projectiles copied from Blazing Vortex or Tornado Shot tornados deal no damage.
- 1.0.0 Hotfix 7: Gemling Mage's Lightning Slam deals 75% less damage.
- 1.0.0b Hotfix 2: passives assigned to weapon set III could stop working or unallocate (fixed).
- 1.0.0b Hotfix: The Mutable Star granted too much effective armour (fixed).

No balance change after launch to Acolyte of Chayula, poison, Viper Strike, Cobra Lash, Blade of
Night, Shadow Assault, Duplicity or Shadow Extraction (poe2db version histories show only "1.0.0").

## Announced, not live yet ("What We Are Working On", 2026-12-15)

Shadow clear-speed changes:
- Cobra Lash "now spreads the non-necrotic Poisons that were on the enemy, without consuming the
  poison on that enemy. It also prioritises chaining to enemies that are not poisoned."
- Shadow Extraction: "The Backstab performed by the Shades ... has had its damage significantly
  increased."
- Herald of Plague will spread to more targets again. New support Toxic Residue (projectiles that
  pass through poison clouds poison, plus poison magnitude).
- Blade Vortex: movement penalty while channelling halved; blades disintegrate much slower against
  normal and magic monsters.
- Traps: Multiple Traps throws 3 traps; new Scattered Fragments support; Concussive Trap fireballs on
  ignited enemies; Electrified Impales fire Arcs; Detonate targets an area.
- Assassin ascendancy: "a significant number of balance changes ... especially to the bonuses on
  coins", not yet detailed.

## Names: Darkness and Nightguard

- **Darkness** is still Shadow's Ambush resource (30 max, 2% more damage per point expended; feeds
  Eclipse Glory). PoB 0.26's changelog line "Rename Darkness to Nightguard" is about the keystone's
  pool, not this resource.
- **Nightguard** is the pool from the keystone **Embrace the Night** (14 points from the Monk start):
  "You have no Spirit", base 100 Nightguard +10 per level, damage taken is reserved from Nightguard
  first for 5 s. GGG's notes call Herald of Chayula a "Reservation Skill" (poe2db shows no Spirit
  figure), so our reading is that no Spirit means no Herald of Chayula.

## What PoB 0.26 can and cannot calculate here

- Has the 1.0 skills (Viper's Bite, Cobra Lash, Shroud, Eclipse, Duplicity, Herald/Archon of Chayula).
- Does not model Shade echoes, Lethal Venom cycling, or Necrotic Poison stacking.
- Models Decay only as a debuff some damage-over-time skills spend; Herald of Chayula's
  "Decay on hit, explode on kill / Dreamer's Wrath" is not calculated. Judge Decay builds from the
  skill text and in-game tests.

## Herald of Chayula and Decay (poe2db 1.0 text)

- Herald of Chayula (Attack, Persistent, AoE, Chaos, Herald, Payoff; needs a martial weapon):
  "Non-Herald Attack Hits inflict (4–108) Decay" (4 at gem level 1, 108 at 20, 194 at 25, 346 at 30); attack killing blows
  on Decayed targets cause an explosion that "Deals 1 Chaos damage per Decay Consumed", is "not based
  on Weapon Damage", can't be evaded, 2 m radius.
- Dreamer's Wrath (from Herald of the Dreamer): makes the Herald explode on a living Decayed target;
  explosions chain to other Decayed targets they hit, up to 20 times.
- So the explosion grows with the number of non-Herald attack hits and with Herald's gem level, not
  with weapon damage. The Attack tag means "+level to attack skills" should raise it (our reading).
- Tree: "17% increased Decay inflicted" small nodes 10–20 points from the Monk start, Apostle of Decay
  (41% increased Decay inflicted, 10% reduced maximum Life and ES; 20 points), Necrolyte (kills pass
  20% of their Decay to an enemy within 3 m; 13 points). Items: "(31–57)% increased Decay inflicted"
  mods exist (PoB data), and "3% increased Decay inflicted per 100 maximum Life".
- Keyword: Decay "does not inherently affect the target". Unknown: any cap on Decay per target,
  whether Shade echo hits inflict Decay, and which damage modifiers apply to the explosion.
- The "Decay" support gem (T3: 25% less damage, 100% more Decay) lists only Essence Drain and
  Profane Ritual on poe2db; PoB 0.26 does not offer it for Herald of Chayula.

## Impales without Archon of Chayula (checked 2026-12-16/17, poe2db text + PoB 0.26 supports-for)

Why it matters: impaling an Engulfed in Darkness target grants the impaler 1 Darkness (up to 50/s).
Archon's Chayula's Will is the hands-free source late; before it:

- Impale support (T4 Dex, cost x120%): "Supported Skills Impale 1 times on Hit" but the supported skill
  "cannot Extract Impales". PoB lets it support Blade of Night, Shadow Assault and Herald of Chayula,
  and the Engulf in Darkness skill that Blade of Night triggers (PoB lists that skill as a separate
  group skill that accepts Impale). Whether one Impale gem in the Blade of Night socket group covers
  the triggered skill in game is untested.
- Impaling Blade I/II/III (T1/T3/T5, cost x110%): Strikes you use yourself periodically raise a giant
  sword at a target in front (5 s cooldown); II and III add "Impales 1 times on Hit". PoB allows it
  on Blade of Night and Shadow Assault; not on Wind Dancer.
- Ethereal Knives used from Stealth: no hit, "Impales targets 1 times as though Hitting", Spectral,
  does not break Stealth. Manual, but many Impales per cast (projectile count).
- Wind Dancer accepts neither support in PoB 0.26.
- Rule of thumb: put Impale on the clear/apply skill, keep it off the skill that should extract.

## Community signals for Acolyte of Chayula (tier 4, launch week, low confidence)

- Chayula is about 11% of the Trade league ladder, third most played (poe.ninja shares relayed by
  arpgmeta 2026-12-16 and pathofexile2guide 2026-12-15; not checked against poe.ninja here).
- Main families: Poisonburst Arrow bows, chaos traps (Null Trap), and dual daggers.
- The loudest launch-week dagger trend is **Herald of Chayula Decay stacking**: many-hit skills apply
  Decay, then Dreamer's Wrath detonates it. At least six creators posted videos on it (Moxsy,
  Korihor, Life and Lifestyle, SlayerWins, jungroan, Forefinger404). One-shot claims are the
  creators' own; nothing independent.
- Shade / Eclipse daggers (CaptainLance9, MisoxShiru, KOSX_01, Firkz Gaming) work but are described
  as high-APM, with a multi-step boss rotation, and rated mid by one aggregator.

### CaptainLance9 "[1.0] Chayula Chaos Dagger Master of Shades" (as read 2026-12-16)

From the pacestat summary (checked by them 2026-12-13), arpgcentral's write-up and video titles.
The Mobalytics guide itself blocks us, and its third-party copies were not used.
- Loop: Shroud into Stealth, Ambush from Stealth, Blade of Night for clear, Shadow Assault for
  bosses (Shades repeat its dash). Eclipse for burst (every attack counts as an Ambush, Shades don't
  expire).
- Levelling: Shroud, then Viper Strike, Ethereal Knives, Blade of Night, Shadow Assault. Early boss
  rotation: Blade of Night, Shroud away, Ethereal Knives for Impales, then a Viper Strike Ambush.
- Ascendancy: Waking Dream, Lucid Dreaming (chaos Remnants only), Herald of the Dreamer, Archon.
- Keystone choice not confirmed from an allowed source (the sources that list one were excluded).
  Withering Disintegration (poe2db: "Withered you inflict also increases Chaos Hit Damage Taken;
  You deal no Damage over Time") fits a chaos-hit build but rules out poison; ask the player.
- Defence: life with evasion/ES early, then ES/evasion hybrid; Chaos Inoculation later with gear.
- Caveats from the summaries: hard boss rotation, crit depends on gear, endgame untested at guide
  time; Archon's Breach questline reportedly bugged (unverified).
