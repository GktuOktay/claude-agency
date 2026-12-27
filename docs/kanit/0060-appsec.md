# 0060 appsec kod incelemesi, tur 1 ve 2

- Spec: `specs/active/0060-merge-guard-folder-and-alias.md` (Lane 3)
- Durak: B (kod). Tur: 2 (son)
- Head: 0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a
- Base: `c8c7e738ce03b5284371419b80ddba63b671135b`. Tur 1 head: `9bfa05e1e8e7529c2210fd47d6c6432f26d683dd`
- Karar: PASS WITH FINDINGS. Açık: CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3 (SEC-04, SEC-08, SEC-11), INFO 2 (SEC-09, SEC-10).
- Önemli: "hiçbir karar zayıflamaz" (REQ-7) bu head'de tam sağlanmıyor. SEC-08'de kırmızı kontrol reddi soruya dönüyor; bunu tur 1 düzeltmesi getirdi.

## Tur 2 (2026-12-27)

Yöntem: base, tur 1 head ve bu head aynı girdilerle, `default` ve `auto` kipinde çalıştırıldı. Geçici depolar: P (proje), W (P'nin worktree'si), O (ayrı klon). Gerçek `gh` çağrısı ya da birleştirme yok; kontrol ve taban ortam değişkeninden ya da sahte `gh`'den ("stub": kontrol kırmızı, taban `dev`).

### Tur 1 bulguları

| Bulgu | Durum | Kendi girdimle kanıt (tur 1 head, sonra bu head; default/auto) |
|---|---|---|
| SEC-01 LOW | Kapandı | 32 ve 200 tekrar, 40 farklı klasör, iç içe `dash -c`; ardından kırmızı kontrollü birleştirme: ask/ask, sonra deny/deny (base gibi) |
| SEC-02 LOW | Kapandı (fold kapsamında) | `declare -x`, `declare -gx`, `typeset -x`, `readonly`, `GIT_DIR+=`, `builtin declare -x "GIT_DIR=..."`: `GIT_DIR+=` öneki dışında allow/allow, hepsi ask/deny. `local -x` dışarıda kaldı: SEC-11 |
| SEC-03 LOW | Kapandı | `env -C O bash` heredoc ve `<<<`, `sudo -u x`, `exec -a x`, `env -u X`, `env -C O command bash`: allow/allow, sonra ask/deny; kırmızı kontrolde deny/deny. Düzeltme SEC-08'i getirdi |
| SEC-04 LOW | Açık (bilerek) | İmzalı README metni (7.4, AC-13); fold dosyasında kayıtlı |
| SEC-05 INFO | Kapandı | `cd O/linkw/.. && gh pr merge 5` ve ters yön (`P/tolink/..`): allow/allow, sonra ask/deny |
| SEC-06 INFO | Kapandı | 1000 kez `cd P/sub; gh pr merge <i>`: 65 s, sonra 0,66 s |
| SEC-07 INFO | Kapandı | U+0085, U+009B, U+202E, U+2028, U+200B, U+007F ve emoji kaçışlı; Türkçe harf okunur; 200 sınırı kaçıştan sonra |
| QA-02 LOW | Kapandı | İki geçen örnek allow/allow; yorumdan sonraki satırda `cd O && ...` ve `gh mg 5` ask/deny |

### Yeni bulgular

#### SEC-08 [LOW] Yeni okunan gövdedeki `GH_*` ataması dışarı taşıyor: ret soruya dönüyor
- Yer: `harness/guard.js:2101` ve `:2092` (`asg`, yalnız SEC-03'ün okuduğu `extra` gövde için de dışarı veriliyor); etkisi `:1917` ve `:2087`.
- Girdi 1 (sahte `gh`, kontrol kırmızı): `env -C O bash <<< 'export GH_HOST=h.example'; gh pr merge 5`. Base deny/deny, tur 1 head deny/deny, bu head ask/ask.
- Girdi 2 (kontrol kırmızı): `env -u A bash <<< 'export GH_REPO=$x'; gh pr merge 5` (aynısı `sudo -u x`). Base deny/deny, bu head ask/ask.
- Girdi 3 (kontrol kırmızı): 34 kez `env -C O bash <<< 'GH_REPO=a/b<n>'; dash -c 'make';`, sonra `dash -c 'gh pr merge 5'`. Base deny/deny, bu head ask/deny: her atama sayacın anahtarını değiştiriyor, 32 sınırı doluyor.
- Neden: alt kabuktaki `export` üst kabuğa geçmez; guard geçmiş sayıyor ve kontrolü başka sunucuda sanıp sorgulamıyor. Düz `bash <<<` base'de de böyleydi (ask/ask); yeni olan, sarmalayıcılı biçimin de buna katılması.
- Etki: REQ-7'ye aykırı. Sonuç hiçbir girdide sessiz değil, hep soru; ama `auto`'da sorunun durdurduğu kanıtlı değil (G-9). Aynı çağrıda sarmalayıcı seçeneği, `<<<`, `GH_*` ataması ve kırmızı PR gerekir; bu yüzden SEC-01 gibi LOW.
- Neden kalabilir: tur 2 son tur, üçüncüsü yalnız HIGH+ için; kazayla oluşması çok düşük.
- En küçük düzeltme (denenmedi): `extra` gövdeden sonra `ghAsg`'yi `g0` uzunluğuna geri al ve `asg`'yi boş sakla.

#### SEC-11 [LOW] `GIT_DIR` ve `cd` için iki sessiz biçim daha
- Yer: `harness/guard.js:1968` (`DECLARES` içinde `local` yok) ve `:499` (`isAssign` `+=` tanımıyor, `:501` `atCommand` da öyle).
- Girdi: `f() { local -x GIT_DIR=O/.git; gh pr merge 5; }; f`; `A+=1 cd O && gh pr merge 5`; `A+=1 gh mg 5`. Üçü de base'de ve bu head'de allow/allow.
- Kabukta doğrulandı (bash): `local -x` ile alt süreç O'nun deposunu görüyor; `A+=1 cd O` O'ya geçiyor.
- Etki: SEC-02 ve SEC-04 ile aynı tür (REQ-1, REQ-2). Gerileme değil.
- Neden kalabilir: base'de de sessizdi, biçimler seyrek. SEC-04 ile birlikte sonraki spec'te kapatılabilir ya da G-45'e yazılabilir.
- En küçük düzeltme (denenmedi): `DECLARES`'e `local` ekle; `isAssign` `\+?=` kabul etsin (bu ortak yardımcıdır, başka kuralları da etkiler).

#### SEC-09 [INFO] `#` yorum olmadığı halde yorum sayılabiliyor
- Yer: `harness/guard.js:667`, `:1971`.
- Girdi: `(( 1 # 2 )) & cd O`, alt satırda `gh pr merge 5`. Tur 1 head ask/deny, bu head allow/allow. Aynı sonuç: `& gh mg 5`, `& export GIT_DIR=O/.git`, sözcük içinde CR (`echo a<CR># & cd O`) ve `[[ a =~ # ]] & cd O`.
- Kabukta: aritmetik biçimde bash ve zsh O'ya geçiyor; CR biçimi zsh'de doğrulandı, bash çıktısı belirsizdi; `[[ =~ # ]]` doğrulanamadı.
- Sınır: yalnız aynı satırda tek `&` varsa. `;`, `&&`, `|` ve yeni satır işareti bitiriyor (`(( x # 2 )) && cd O` ask/deny).
- Neden kalabilir: base'de de sessizdi ve bu metinleri kimse kazayla yazmaz.
- En küçük düzeltme (denenmedi): açık `((` içinde ve CR'den hemen sonra `hash` işareti koyma.

#### SEC-10 [INFO] Çok sözcüklü komutta süre karesel artıyor
- Yer: `harness/guard.js:1971` (`commented` her sözcükte bütün metni ve önceki sözcükleri tarıyor).
- Ölçüm: 20.000 sözcük 0,75 s (tur 1 head 0,15 s); 40.000 sözcük 3,3-3,6 s (tur 1 head 0,3 s).
- Neden kalabilir: tırnaklı metin ve heredoc gövdesi tek parçadır, günlük komut bu boya gelmez. Hook süresi dolarsa ne olduğu denenmedi.
- En küçük düzeltme (denenmedi): düzenli ifadeyi çağrı başına, ilk `#` yerini parça başına bir kez hesapla.

### Yorum kuralı: `#` arkasına ne saklanabilir?
Birleştirme, push, sürüm ve korunan dosyaya yazma `#` arkasında da base'deki gibi yargılanıyor (çalıştırıldı: `true # & git push origin main` ask/ask, korunan dosyaya yönlendirme ask/deny, kırmızı kontrollü birleştirme deny/deny). Askıya alınan yalnız klasör izleme ve ad sınaması. Yorum sayılmayanlar doğru: `'#'`, `"#"`, `\#`, `$'#'`, `$'\''`, `$#`, `${x#y}`, `${#x}`, `${x# y}`, `a#b`, `{#,b}`, `>#f`. Doğru tutulanlar: satır devamı, yorumdaki `<<E`, heredoc gövdesindeki yorum, `$(... # )`, ters tırnak, `case`. `zsh -ic` yorumları açık çalıştırdı; `zsh -ic` girdisi zaten ask/deny.

### Base ile karşılaştırma
14.196 girdi (komut, ortam ve kip birleşimi), hata 0.

| Küme | Girdi | Zayıflayan |
|---|---|---|
| A: tur 1 kümesi, sahte `gh` ortamı eklendi | 5.616 | 0 |
| B: düzeltmelere yönelik önek ve sarmalar | 8.580 | 52 (hepsi deny, sonra ask) |

52 girdinin tek nedeni SEC-08: önek `env -C O bash <<< 'export GH_HOST=h.example';` ya da `sudo -u x bash <<< 'export GH_REPO=$x';`, ardından reddedilmesi gereken bir birleştirme. Hiçbir girdi sessize düşmedi. B kümesinin dışında, elle denenen girdi 3 de (sınır dolması) bu bulguya girer.

### `guard.js` farkının satır satır okunması (base'den bu head'e, +122 / -24)
İlk düzeltme yaması Bash'ten bir `node` betiğiyle uygulandığı için farkın tamamı okundu. Açıklanamayan satır yok; ek `require`, ağ çağrısı, dosya yazma ya da `gh` ayar yolu yok; çalışma ağacı commit ile aynı.

| Satırlar | Dayanak |
|---|---|
| `quote` | SEC-07 |
| `hash` işareti, `commented` | QA-02 |
| `GH_NAMES`, `GH_PR_NAMES`, `ghName`, `looksUp` | 7.2, AC-9, AC-15; iki liste spec ile birebir (betikle karşılaştırıldı) |
| `GH_FOLDER` ve öbür metinler, `closed`, CI satırı | 7.3 |
| `GH_EDIT_ARGS`, `moveTarget`, `git remote`, `set-default` | 7.1, REQ-11 |
| `fresh`, `restore`, `st.ran`, `judgeText` | 7.1 |
| `inProject`, FOLDER sınaması, `ghAt`, `cmdOf`, `optioned` | 7.1 sınama 1-5 |
| Boş kontrol listesi, `--show-toplevel` | 7.1 Workflows, REQ-4 |
| `GH_GUARDED`, `mi`, alias, sync, update-branch | 7.2, REQ-5, REQ-10 |
| `GIT_SET`, `DECLARES` | 7.1, SEC-02 |
| `follow` | 7.1, SEC-05, SEC-06 |
| `odd`, `extra`, `wrapped` | 7.1, SEC-03 |
| `seen`, `base`, `apart`, `r` | SEC-01 |

Yalnız teslim kaydındaki Ruling'e dayanan iki yer (spec ya da fold metninde yok, ikisi de yalnız sıkılaştırır):
1. `again` sayacı ve `closed(READWHY)` (`:2091`): yeniden okumalar için ayrı 32 sınırı. Metni push'tan söz ediyor; push olmayan komutta yanıltıcı.
2. `commented` içindeki satır devamı istisnası (`:1971`).

Süreç notu: canlı guard betikle yazmayı durdurmadı. Bu yeni bir açık değil; G-3 ve G-44 bunu yazıyor.

Test ve README: `guard.sh` +167 / -5, silinen beş satır AC-10'da sayılanlar; README +2 / -1 (G-31 ve G-45). `.github/workflows/` altında değişiklik, sır kalıbı ya da kişisel yol yok.

### Taranmadı
- `guard.sh` bu turda da çalıştırılmadı; teslim kaydındaki 5977/0 sonucu QA ve CI işi.
- SEC-08 ile SEC-11 arasındaki düzeltme önerileri denenmedi.
- Bağımlılık taraması ve DAST uygulanmaz: yeni paket ya da çalışan servis yok.
- Kurulu `gh`'nin takma adları okunmadı. Yavaş `gh` ya da `git` sorgusunda gövde okumasının süre payını tüketmesi denenmedi.

## Açık bulgular (birleştirme anında)

| Bulgu | Önem | Neden kalabilir |
|---|---|---|
| SEC-04 | LOW | İmzalı metin; sonraki spec'e yazıldı, yollar base'de de sessiz |
| SEC-08 | LOW | Son tur bitti; sonuç hep soru, girdi çok seyrek. REQ-7'ye aykırı olduğu için CEO'ya söylenmeli |
| SEC-11 | LOW | Base'de de sessiz, seyrek biçim |
| SEC-09 | INFO | Base'de de sessiz, anlamsız girdi ister |
| SEC-10 | INFO | Günlük komut bu boya gelmez |

Hiçbiri `Accepted` olarak işaretlenmedi. LOW sayısı tam 3: başka bir kapıdan bir LOW daha açık kalırsa kural gereği karar CEO'nundur.

## Tur 1 (2026-12-26, head `9bfa05e1e8e7529c2210fd47d6c6432f26d683dd`)

Karar: PASS WITH FINDINGS. LOW 4, INFO 3. 4.608 birleşik girdide zayıflayan 0; bu kümenin dışında tek zayıflama SEC-01.

- SEC-01 [LOW] Betik okuma sınırı erken doluyordu. Kırmızı kontrolde 32 kez `cd P/sub; dash -c 'make';`, sonra `dash -c 'gh pr merge 5'`: base deny, head ask.
- SEC-02 [LOW] `declare -x`, `typeset -x`, `readonly` ve `GIT_DIR+=` ile verilen `GIT_DIR` görülmüyordu.
- SEC-03 [LOW] `env -C O bash`, heredoc ya da `<<<` ile beslenince gövde okunmuyordu.
- SEC-04 [LOW] G-45'te yazmayan sessiz yollar. Klasör: `noglob cd O`, `nocorrect cd O`, `repeat 1 cd O`, `trap 'cd O' DEBUG`, `fish -c`. Takma ad: `caffeinate`, `find -exec`, `stdbuf`, `noglob`, `coproc`, `watch`, `parallel`, `su -c` arkasında `gh mg 5`; `gh pr --"$X" mg view 5`. Hedef: `... | xargs git remote`.
- SEC-05 [INFO] `cd <bağ>/..` yanlış depoya çözülüyordu.
- SEC-06 [INFO] Süre birleştirme sayısının karesiyle artıyordu.
- SEC-07 [INFO] Gerekçede ASCII dışı denetim karakterleri ham çıkıyordu.

Tur 1'de bakılan, bulgu çıkmayan: REQ-12 ve `closed` her kipte doğru; işaretler betik, `foreach`, `&`, `$(...)` ve önbellekten taşınıyor; `inProject` eksik klasörü, iç depoyu ve git olmayan kökü tutuyor; alt süreçler yalnız `git rev-parse`, fsmonitor ve kanca tuzakları çalışmadı; çıktı gerekçeye girmiyor; kurulu `gh` 2.105.0'ın `pr` altında listede olmayan adı yok.
