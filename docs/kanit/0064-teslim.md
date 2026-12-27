# 0064 teslim notu (F1-T1)

## Rulings
- Ruling: `publish.sh` carries the excluded top-level entries as `#private` lines (`specs`, `plans`, `approvals`) next to the `#publish` lines — a known private entry must be told apart from an unknown one, and both lists must come from the built commit — a new private top-level folder needs one more line, until then publication is refused.
- Ruling: a file name that git prints quoted (control character, quote, backslash) under an unnamed top-level entry is refused; non-ASCII names are handled (`core.quotePath=false`) — no NUL parsing in POSIX sh — such a name inside a published folder is passed to `git update-index`, which reads the same quoting.
- Ruling: `publish.sh` has mode 100644 — the contract calls it as `sh harness/bin/publish.sh` — none.
- Ruling: no extra `docs/` file added to the path list — AC-3 passes with the six files — AC-5 (full check in a fresh clone) is not run yet and may show one.

## Kanit
- Kirmizi (betik yokken): `TOOLS TESTS FAILED: 125 passed, 29 failed`; 29 satirin tumu `0064` satiri.
- Yesil (commit f2f31fa): `TOOLS TESTS GREEN: 154 passed, 0 failed`; 31 adet `0064` satiri `ok`.
- `node harness/bin/lint.js`: `LINT GREEN: 105 ok, 0 failed`, iki WARN (`fixture-sanitized`, `index-budget` 34761 > 34060).

## Acik / kanitlanmamis
- ENGEL (spec celiskisi): section 7'deki `CLAUDE.md` satiri (713 bayt) her oturumda yuklenen dosyalari 34761 bayta cikarir; butce 34060 (`harness/bin/lint.js`, `SESSION_BUDGET`; tabanda 34048). `harness/bin/check --fast`: `LINT RULE TESTS FAILED: 855 passed, 3 failed` (`0037 AC-6`, "ok index-budget"). Bu haliyle AC-2 saglanamaz. Test ve butce degistirilmedi; karar CEO'nun.
- AC-2 (CI kosusu) ve AC-5 (temiz klon) bu pakette calistirilmadi.
- Guard iki komutu reddetti: grep deseni glob sayilan bir bilesik komut ve test dosyasini yazan satir ici python komutu. Dosya degisiklikleri Edit araciyla yapildi.
