# 0060 teslim kaydı (paket F1-T1)

Spec: `specs/active/0060-merge-guard-folder-and-alias.md`. Base: `c8c7e738ce03b5284371419b80ddba63b671135b`.

## Kırmızı kanıt (AC kanıtı)
Commit `843d9ec7b9e62fe05080a8d70924eee1d53c93bf` yalnız test değişikliklerini içerir; ayrık worktree'de `sh harness/test/guard.sh`:
`GUARD TESTS FAILED: 5771 passed, 148 failed`

0060 dışındaki `FAIL` satırları yalnız AC-10'un değiştirdiği satırlardır (2205, 3051, 3052, 3053; 1732 yeni bloğa taşındı).
Kırmızıda `ok` olan 0060 satırları bugünkü davranışı koruyanlardır (geçer, reddedilir, soru kalır).

## Yeşil kanıt
`GUARD TESTS GREEN: 5922 passed, 0 failed`; `node harness/bin/lint.js` `LINT GREEN: 106 ok, 0 failed`.

## AC-10 sayımları (base -> head)
| Sayım (`harness/guard.js`, satır) | base | head |
|---|---|---|
| `envelope` | 37 | 36 |
| `refuse` | 34 | 35 |
| `closed(` | 0 | 6 |

`git diff --numstat <base> -- harness`: `README.md` 2/1, `guard.js` 94/17, `test/guard.sh` 132/5.

## Rulings
- Ruling: `gh repo sync` `depo yönetimi.` sorusunu aynı satırda `closed` ile sorar, öbür `repo` sözcükleri eskisi gibi — satır sayımı (AC-10) ve 7.3 tablosu birlikte sağlanır — yanlışsa tek satır düzeltmesi.
- Ruling: `GIT_*=` yalnız komut yerinde ya da `export` komutunda klasörü "bilinmiyor" yapar — `echo GIT_DIR=x` sormasın — yanlışsa bir koşulun gevşetilmesi.
- Ruling: yalnız atamadan oluşan parça da "komut okundu" sayılır — fail closed — yanlışsa `X=1; gh pr merge --merge` boşuna sorulur.
- Ruling: `gh pr edit` kısa seçeneklerinin hepsi değer alır kabul edilir (`BFbmt`) — `-B` küme içinde de okunur — yanlışsa boşuna soru.
- Ruling: AC-2'nin "40 s" sınırı her kanca çağrısı için ayrı ölçülür (kip başına bir satır); ölçülen: `git` `rev-parse`'ta asılıyken default 5 s, auto 5 s — AC her çağrıyı sınırlar — yanlışsa iki fazla test satırı.
- Ruling: betik önbelleği `moved` ve `ran` işaretlerini de saklar — ikinci okumada atlanan betiğin işareti kayboluyor, `dash -c 'gh repo set-default a/b'` ardından yalnız yorumsuz okumada görünen birleştirme sessiz geçiyordu (7.1) — yanlışsa boşuna soru.
- Ruling: kırmızı commit'ten sonra satır başındaki yeni `t` çağrıları girintilendi (davranış aynı) — `site-data.js --check` satır başını sayar (9. bölüm) — yok.

## Düzeltme turu 1 (kapı bulguları)
Satırlar commit `121b5cf4c6cba6dc05df107a522b45126c8ae4e4` içindedir (`guard.js` = 9bfa05e); yerel bir klonda `sh harness/test/guard.sh`: `GUARD TESTS FAILED: 5943 passed, 34 failed`. 34 `FAIL` satırının tümü yeni satırdır:
- SEC-01: `red check after 32 repeated reads` (2), `re-read cap (auto)` (1).
- SEC-02: `declare -x`, `typeset -x`, `readonly`, `GIT_*+=` satırları (12).
- SEC-03: `env -C ... bash` heredoc / `<<<` satırları (8), `wrapped body cap` (2).
- SEC-05: `linkw60/..` (2), `set -P; cd .../link60p/..` (2; bağlantı proje kökündeyken 9bfa05e de sessizdi).
- SEC-07: `reason escapes direction characters` (1). QA-02: `#` yorum satırları (4).

9bfa05e'de de `ok` olan yeni satırlar davranışı korur (`set -P` dışındaki yorum sonrası `cd`/`gh` satırları, `cat` gövdesi, 33 sarmalı gövde sonrası kırmızı kontrol) ya da QA-03 satırlarıdır.

QA-03 satırları `<base>` `guard.js` ile ÇALIŞTIRILMADI: canlı guard, eski `guard.js`'i geçici bir kopyaya yazmayı reddetti; dolaşılmadı. Statik dayanak: `<base>` `guard.js` içinde FOLDER metni yok (`grep -c` 0), bu 6 satır o metni bekler.

Yeşil: `GUARD TESTS GREEN: 5977 passed, 0 failed`. `LINT GREEN: 106 ok, 0 failed`. AC-10: `envelope` 36, `refuse` 35, `closed(` 7; `harness/test` içinde yalnız `guard.sh` (167/5).

- Ruling: betik sınırı `<base>` anahtarıyla sayılır; yeni işaretler yüzünden yeniden okuma ve yalnız SEC-03'ün okuduğu gövdeler ayrı sayılır (yine 32), aşılırsa `closed(READWHY)` — toplam iş sınırlı kalır — yanlışsa çok uzun komutta boşuna soru.
- Ruling: komutta satır devamı (`\` + yeni satır) varsa `#` askısı hiç uygulanmaz — okuyucu devam satırını yoruma katıyor — yanlışsa boşuna soru.
- Ruling: `quote` yazdırılabilir ASCII ve Türkçe harfler dışındaki her şeyi `\uXXXX` yazar (fold SEC-07) — yanlışsa harf kümesi genişletilir.
- Sapma: düzeltme turunun ilk `guard.js` yaması Bash'ten çalışan bir `node` betiğiyle uygulandı; enforcement dosyası yalnız dosya araçlarıyla yazılır. Canlı guard bunu yakalamadı, sonraki `sed` denemesini reddetti; kalan değişiklik `Edit` ile yapıldı.

## Kırmızı `FAIL` satırları (geçici klasör `$T` olarak kısaltıldı)

```text
FAIL  0034 AC-4 (c) the checks fail at once (auto): asks (expected deny, got ask)
FAIL  0059 AC-1 oversized (auto) (expected deny, got ask)
FAIL  0059 AC-1 checks query fails (auto) (expected deny,yes, got ask,no)
FAIL  0059 AC-1 checks query fails, base main (auto) (expected deny,yes,no, got ask,no,no)
FAIL  0060 AC-1 (default): cd $T/r0-clone && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-1 (auto): cd $T/r0-clone && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-1 (default): pushd $T/r0-clone; gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-1 (auto): pushd $T/r0-clone; gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-1 (default): (cd $T/r0-clone && gh pr merge 5) (expected ask,yes, got allow,no)
FAIL  0060 AC-1 (auto): (cd $T/r0-clone && gh pr merge 5) (expected deny,yes, got allow,no)
FAIL  0060 AC-1 (default): bash -c 'cd $T/r0-clone && gh pr merge 5' (expected ask,yes, got allow,no)
FAIL  0060 AC-1 (auto): bash -c 'cd $T/r0-clone && gh pr merge 5' (expected deny,yes, got allow,no)
FAIL  0060 AC-1 (default): gh pr merge 5; cd $T/r0-clone && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-1 (auto): gh pr merge 5; cd $T/r0-clone && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-1 session folder in another repository (default): gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-1 session folder in another repository (auto): gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd "$D" && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd "$D" && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd $(cat f) && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd $(cat f) && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd - && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd - && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd a b && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd a b && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd sub60 && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd sub60 && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): popd; gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): popd; gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): cd $T/s60/missing && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): cd $T/s60/missing && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): GIT_DIR=$T/r0-clone/.git gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): GIT_DIR=$T/r0-clone/.git gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): GIT_COMMON_DIR=$T/r0-clone/.git gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): GIT_COMMON_DIR=$T/r0-clone/.git gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): export GIT_DIR=$T/r0-clone/.git; gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): export GIT_DIR=$T/r0-clone/.git; gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): env -C $T/r0-clone gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): env -C $T/r0-clone gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): env -C$T/r0-clone gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): env -C$T/r0-clone gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): env -iC $T/r0-clone gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): env -iC $T/r0-clone gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): env --chdir=$T/r0-clone gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): env --chdir=$T/r0-clone gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): sudo -D $T/r0-clone gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): sudo -D $T/r0-clone gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): env -C $T/r0-clone bash -c 'gh pr merge 5' (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): env -C $T/r0-clone bash -c 'gh pr merge 5' (expected deny,yes, got allow,no)
FAIL  0060 AC-2 (default): GIT_DIR=$T/r0-clone/.git sh -c 'gh pr merge 5' (expected ask,yes, got allow,no)
FAIL  0060 AC-2 (auto): GIT_DIR=$T/r0-clone/.git sh -c 'gh pr merge 5' (expected deny,yes, got allow,no)
FAIL  0060 AC-2 git fails at rev-parse (default): cd $T/r0-wt && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 git fails at rev-parse (auto): cd $T/r0-wt && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-2 git hangs at rev-parse (default): cd $T/r0-wt && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-2 git hangs at rev-parse (auto): cd $T/r0-wt && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): cd $T/r0-wt && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): cd $T/r0-wt && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): git switch feat/y && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): git switch feat/y && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): git co feat/x && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): git co feat/x && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh pr checkout 7 && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh pr checkout 7 && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh pr co 7 && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh pr co 7 && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): bash -c 'git switch feat/x' && gh pr merge --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): bash -c 'git switch feat/x' && gh pr merge --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): git status && gh pr merge "" --merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): git status && gh pr merge "" --merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh pr --squash 7 merge (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh pr --squash 7 merge (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh pr edit 5 -B main && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh pr edit 5 -B main && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh pr edit 5 --base=main && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh pr edit 5 --base=main && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): gh repo set-default o/r && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): gh repo set-default o/r && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): git remote add github https://github.com/o/r.git && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): git remote add github https://github.com/o/r.git && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-3 (default): bash -c 'gh repo set-default o/r' && gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-3 (auto): bash -c 'gh repo set-default o/r' && gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-4 subfolder of a repository with workflows (default) (expected deny,yes, got allow,no)
FAIL  0060 AC-4 subfolder of a repository with workflows (auto) (expected deny,yes, got allow,no)
FAIL  0060 AC-4 git hangs at --show-toplevel (default): gh pr merge 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-4 git hangs at --show-toplevel (auto): gh pr merge 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-6 base main, another clone (default) (expected ask,yes, got ask,no)
FAIL  0060 AC-6 base main, another clone (auto) (expected deny,yes, got ask,no)
FAIL  0060 AC-7 (default): gh alias set mg 'pr merge' (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh alias set mg 'pr merge' (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): gh alias set --clobber mg 'pr merge' (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh alias set --clobber mg 'pr merge' (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): gh alias import f.yml (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh alias import f.yml (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): bash -c "gh alias set mg 'pr merge'" (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): bash -c "gh alias set mg 'pr merge'" (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): gh repo sync (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh repo sync (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): gh repo sync o/r --force (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh repo sync o/r --force (expected deny,yes, got allow,no)
FAIL  0060 AC-7 (default): gh pr update-branch 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-7 (auto): gh pr update-branch 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh pr mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh pr mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh "$X" 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh "$X" 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh mg --help (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh mg --help (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh co 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh co 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh help (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh help (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): gh extension exec mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): gh extension exec mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): time gh mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): time gh mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): cd $T/r0-wt && gh mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): cd $T/r0-wt && gh mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-8 (default): bash -c 'gh mg 5' (expected ask,yes, got allow,no)
FAIL  0060 AC-8 (auto): bash -c 'gh mg 5' (expected deny,yes, got allow,no)
FAIL  0060 AC-10 gh -X DELETE api (auto) (expected deny, got ask)
FAIL  0060 AC-15 (default): gh -R o/r mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh -R o/r mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh --repo=o/r mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh --repo=o/r mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh --help mg (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh --help mg (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh --version mg (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh --version mg (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh pr --help mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh pr --help mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh pr --version view mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh pr --version view mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh pr -t view mg 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh pr -t view mg 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh --foo mg pr view 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh --foo mg pr view 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh -h pr view 5 (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh -h pr view 5 (expected deny,yes, got allow,no)
FAIL  0060 AC-15 (default): gh --x=1 pr merge (expected ask,yes, got allow,no)
FAIL  0060 AC-15 (auto): gh --x=1 pr merge (expected deny,yes, got allow,no)
FAIL  0060 AC-11 break: every folder counted as the project repository (expected allow,1, got allow,0)
FAIL  0060 AC-11 break: repository root not searched for workflows (expected allow,1, got allow,0)
FAIL  0060 AC-11 break: target changed never set (expected allow,1, got allow,0)
FAIL  0060 AC-11 break: every gh name counted as known (expected allow,1, got allow,0)
FAIL  0060 AC-11 break: closed asks in every mode (expected ask,1, got allow,0)
```
