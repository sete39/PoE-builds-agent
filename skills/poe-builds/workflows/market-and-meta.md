# Market and meta

Read: `knowledge/principles/data-access.md`, `knowledge/principles/ladder-data.md`.

## Prices

```
poe-agent market leagues --game poe1|poe2            # confirm the user's league id
poe-agent market price "<name>" --game <g> [--league "<id>"]
poe-agent market raw "poe1/api/economy/stash/current/item/overview?league=Covens&type=UniqueJewel"
```

- PoE1: uniques, gems, div cards, cluster jewels, currency, fragments. Values are in
  chaos with divine equivalents. **Check variant** (e.g. Mageblood flask count,
  Foulborn versions), links, gem level/quality/corruption, and **listing count**. Low
  listings mean the price is unreliable.
- PoE2: poe.ninja's economy API covers exchange categories (currency, runes, soul cores,
  essences, uncut and lineage gems, omens/fragments and so on), **not uniques or rares**.
  Price those with trade links (and, if the user wants, by reading a results page with the browser).
- Always state the date ("poe.ninja, 2026-12-05") and that prices move fast, especially
  in the first two weeks of a league.

## Trade searches

```
poe-agent market trade-url --game <g> --name "<unique>" --max-price 50 --currency divine
poe-agent market trade-url --game <g> --query '<full trade query JSON>'
```

Gives a link the user opens. Stat filters use trade stat ids (`explicit.stat_<hash>`);
if you don't know an id, give the user the filter list in words plus a name/base-only
link they can refine. We don't call the trade API ourselves. If a browser is available
and the user asks you to read listings, open the link and read the page at human pace.

## Meta and popular builds

Sources, roughly in order of reliability for *what people play*:

1. **poe.ninja builds pages** (`https://poe.ninja/poe1/builds/<league>`,
   `https://poe.ninja/poe2/builds/<league>`): skill/ascendancy/item usage percentages,
   filterable, plus individual characters with PoB export. These are JavaScript pages and
   their API is internal, so **use a browser** and read the page like a person (a few
   pages, not a crawl). Use the time machine (week 1, 2...) for league-start and budget
   views.
2. **Official ladders** (pathofexile.com/ladders) for depth/level and HC/SSF populations.
3. **Guides** (maxroll, mobalytics, poe-vault, well-known creators) for complete builds
   with reasoning. Check the patch tag.
4. **Reddit / YouTube / forum** for sentiment and new discoveries. Signal, not fact.

Interpretation rules (details in `ladder-data.md`):
- Popularity is not power; it lags and follows streamers and guides.
- Look at medians and item/keystone shares within a skill+ascendancy, not the top character.
- Compare SC with HC for the same skill to see which defences softcore players drop.
- Open several individual characters; check for swap sets, magic-find gear and party setups.

When reporting meta: give the source, date, league, which ladder (SC/HC/SSF) and
whether it's early or late league.
