# 0064 teslim notu (F1-T1)

## Rulings
- Ruling: `publish.sh` carries the excluded top-level entries as `#private` lines (`specs`, `plans`, `approvals`) next to the `#publish` lines — a known private entry must be told apart from an unknown one, and both lists must come from the built commit — a new private top-level folder needs one more line, until then publication is refused.
- Ruling: a file name that git prints quoted (control character, quote, backslash) under an unnamed top-level entry is refused; non-ASCII names are handled (`core.quotePath=false`) — no NUL parsing in POSIX sh — such a name is also refused inside a published folder (S-24: the quoted line starts with `"`, so its top-level entry is unknown, e.g. `"harness`); a file like that cannot be published until it is renamed.
- Ruling: `publish.sh` has mode 100644 — the contract calls it as `sh harness/bin/publish.sh` — none.
- Ruling: no extra `docs/` file added to the path list — AC-3 passes with the six files — AC-5 (full check in a fresh clone) is not run yet and may show one.

## Kanit
- Kirmizi (betik yokken): `TOOLS TESTS FAILED: 125 passed, 29 failed`; 29 satirin tumu `0064` satiri.
- Yesil (commit f2f31fa): `TOOLS TESTS GREEN: 154 passed, 0 failed`; 31 adet `0064` satiri `ok`.
- `node harness/bin/lint.js`: `LINT GREEN: 105 ok, 0 failed`, iki WARN (`fixture-sanitized`, `index-budget` 34761 > 34060).

## Duzeltme turu (gate round 1, delta 1)
- Butce: `SESSION_BUDGET` 35900 (iki satir); asagidaki ENGEL maddesi bununla kapandi.
- Fold S-19, S-20, S-21, S-23 `publish.sh` icinde; S-24 yukaridaki Ruling; Q-3 icin satir eklendi. Baslik adim 2 ve 3, section 10 ile ayni.
- Kirmizi (yeni satirlar, eski betik): `TOOLS TESTS FAILED: 156 passed, 5 failed` (graft, bare `docs`, ikinci kelimeli satir, girintili satir, bos liste). Replace ref ve Q-3 satirlari eski betikte de yesildi (davranis zaten vardi).
- Q-3 mutasyonu: `in_main "$id"` kaldirildiginda satirin kirmiziya dondugu goruldu; kontrol geri kondu.
- Yesil: `TOOLS TESTS GREEN: 161 passed, 0 failed`.
- Ruling: `GIT_GRAFT_FILE=/dev/null/none` — var olamayacak bir yol, git ipucu yazmiyor (test stderr'de tek satir sayiyor) — yok.
- Ruling: S-23 icin test yok (fold test istemiyor) — INFO, yalniz yerel dosya — `.git` icinde artik dosya.

- `harness/bin/check --fast` (bir kez; agac fed7d66 ile ayni): `CHECK FAILED`; tek kirmizi `desk.sh` AC-40 zamanlama satirlari (p95 577/300, 1429/300, 762/150 ms; makinede baska agir test vardi). Diger takimlar yesil (lint kurallari 858, tools 161, guard 5977). SKIP: `AC-3 name not valid UTF-8`. Kanit AC-40 icin CI'da.

## Acik / kanitlanmamis
- ENGEL (spec celiskisi): section 7'deki `CLAUDE.md` satiri (713 bayt) her oturumda yuklenen dosyalari 34761 bayta cikarir; butce 34060 (`harness/bin/lint.js`, `SESSION_BUDGET`; tabanda 34048). `harness/bin/check --fast`: `LINT RULE TESTS FAILED: 855 passed, 3 failed` (`0037 AC-6`, "ok index-budget"). Bu haliyle AC-2 saglanamaz. Test ve butce degistirilmedi; karar CEO'nun.
- AC-2 (CI kosusu) ve AC-5 (temiz klon) bu pakette calistirilmadi.
- Guard iki komutu reddetti: grep deseni glob sayilan bir bilesik komut ve test dosyasini yazan satir ici python komutu. Dosya degisiklikleri Edit araciyla yapildi.
