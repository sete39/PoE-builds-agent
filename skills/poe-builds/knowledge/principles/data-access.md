---
scope: both games
lifetime: re-check when GGG or poe.ninja change policies
last_verified: 2026-12-05
sources:
  - https://www.pathofexile.com/developer/docs (GGG developer docs, terms)
  - https://poe.ninja/docs/api (poe.ninja API docs)
  - https://www.pathofexile.com/legal/terms-of-use-and-privacy-policy (Terms of Use §7 Restrictions, clause (i) forbids reverse engineering; re-checked 2026-12-05)
---

# Data access rules

These keep the user's account, and the tools we depend on, safe. Follow them even when
it would be convenient not to.

## Allowed and preferred

| Source | How | Notes |
|---|---|---|
| Path of Building data and calcs | `poe-agent pob ...` locally | Version-matched to the pinned PoB |
| poe.ninja **economy** API | `poe-agent market price/raw/leagues` | Documented and supported, no SLA, may change without notice. Cached by the engine; keep volume low |
| Official patch notes, forum, ladders | Web fetch / browser | Public pages |
| poedb.tw, poe2db.tw, poewiki.net, poe2wiki.net | Web fetch | Datamined/community reference |
| Guides, reddit, YouTube | Web search / fetch / browser | Opinion and signal |

## Allowed with care (human pace, on demand)

- **poe.ninja builds and character pages**: their *API* is internal and not for
  third-party use. Reading the public *pages* in a browser the way a person would is
  fine: a few pages to answer a question, no crawling, no scraping loops, cache what you
  learn in notes.
  Use the user's own browser or a browser tool the user approved. Never headless scraping,
  and never a spoofed user agent.
- **Trade site**: the trade API isn't an official API, and GGG's terms forbid
  reverse-engineering undocumented endpoints (Terms of Use §7i). We generate **search
  links** (`poe-agent market trade-url`) for the user. If the user asks you to read
  listings and a browser is available, open the link and read the results page at human
  pace. No automated price scanning, no bulk searches, no live polling.

## Not allowed

- Calling undocumented GGG endpoints directly (trade API, internal site APIs).
- Using or requesting the user's session cookie (POESESSID) or credentials. Don't ask
  for them.
- Bulk crawling of poe.ninja builds/characters or any site.
- Anything that interacts with the game client (GGG bans accounts for that).
- Commercial use of GGG's content.

## Characters

GGG's OAuth app registration is closed, so we can't import characters through the
official API ourselves. Ways in, best first:

1. The user exports a PoB code or pobb.in link (PoB can import their character itself).
2. A poe.ninja character page link (open it in a browser; it offers PoB export).
3. Pasted in-game item text (Ctrl+C on items) and a description of the tree.

## Identify politely

The engine sends a descriptive User-Agent. If a site blocks or rate-limits you, back off
and use another source or ask the user. Never work around a block.
