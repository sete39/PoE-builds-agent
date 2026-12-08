# Patch digest

Turns official patch notes into per-topic knowledge files (`skills/poe-builds/knowledge/<game>/patch-<v>/`).
Used for PoE2 1.0.0 on 2026-12-08.

1. Save the notes as plain text (the PoE2 site renders with JavaScript: load the page in a
   browser, e.g. Playwright, and save `document.body.innerText`; expand spoilers such as the
   update log). Keep the raw text out of the repository.
2. Split it by section into `<work>/parts/NN_name.txt`.
3. Extract each part to `<work>/out/NN.jsonl` following `BRIEF.md` (subagents work well: one
   per part).
4. `python3 -I check.py <work>`: every quote must be an exact substring of its part and every
   number in the condensed line must appear in the quote. It writes `NN.fixed.json` and a report
   of part lines no change cites (skim those for omissions).
   `NN.fixed.json` is rebuilt from `NN.jsonl` on every run: add or fix objects in the `.jsonl`.
5. `python3 -I digest.py <work>/out <knowledge dir>/patch-<v> <config.json>` (`poe2-1.0.0.json` is
   the example). Lines whose "was" numbers don't sit in the quote's "previously" clause fall back
   to the official wording.
   `python3 -I review.py <work>` then flags now/was swaps, subjects or headings that differ from
   the text, and long lines whose quotes cover under 60%; read each flag.
6. Hand-write the summary in `current.md` and check the durable knowledge files against the
   notes (`workflows/patch-sync.md`).
