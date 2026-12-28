# Spec 0064 - delta 1 (2026-12-28)

**Why.** Gate round 1 on the delivery found two points the signed text cannot meet: the session files exceed the lint budget (Q-1, HIGH), and the scan before a publication always hits (Q-2, MEDIUM). Q-4 (spec 0062 would exceed the budget again) is settled with them. `Unlocks:` grows, so the signature bd2fc7d2e4ea is void and the CEO signs again.

## Changes

1. **Budget** (header, Summary, AC-6, section 7, section 12, Work packets).
   - Old: `harness/bin/lint.js` not named; AC-6 ended "`node harness/bin/lint.js` exits 0."
   - New: `harness/bin/lint.js` is in `Unlocks:` and in packet F1-T1. `SESSION_BUDGET` goes from 34060 to 35900; the comment above it ends "plus 521 at spec 0055, plus 1,840 at spec 0064 (0062 included)." AC-6 adds: the diff of `lint.js` is only these two lines, and lint prints no `index-budget` WARN.
   - Sizes: 34,761 bytes with 0064, plus 1,078 from 0062 = 35,839; 61 bytes stay free.
2. **Scan** (section 10, Publication, step 3).
   - Old: "a scan of the added lines finds no token, key, home path or email address."
   - New: "A scan of the added lines finds no token or key, and no home path or email address except the no-reply identity of section 7, `*.invalid` addresses, `~/` and `$HOME` paths without a person's name, and invented paths or addresses under `harness/test/`; the approval request lists every hit."
3. **Checkout** (section 10, Publication, step 2; first line of section 7).
   - Old: "Run `publish.sh <source>`."; "run in the development checkout".
   - New: "Run `publish.sh <source>` from a clean checkout of `<source>`; for a rollback, of the private `main`."; "run in a clean checkout (section 10)".
4. **Evidence files** (Work packets, row F1-T2): the six named files under `docs/kanit/` become the single entry `docs/kanit/0064-*`.

Other wording was only shortened, to stay under the size limit; no requirement, criterion or refusal was dropped.

## What the engineer does next (after the signature)

1. `harness/bin/lint.js`: the two lines of change 1, nothing else.
2. `harness/bin/publish.sh`: steps 2 and 3 of the header comment as in section 10.
3. The folds of `docs/kanit/0064-folds.md`: code, tests, and the Ruling in `docs/kanit/0064-teslim.md`.
4. `harness/bin/check --fast`; then gate round 2 on the new head, with AC-2 and AC-5.
