# 0060 appsec kod incelemesi, tur 1, 2 ve 3

- Spec: `specs/active/0060-merge-guard-folder-and-alias.md` (Lane 3)
- Durak: B (kod). Tur: 3 (performans düzeltmesi için ek tur, CEO onayı 2026-12-27; yalnız fark incelendi)
- Head: 65366e3b10527777d0f16abd7bddb99bb57fb2e9 (kod commit'i `ddc0d92f4c9763b1993f851e946757533701a129`)
- Base: `c8c7e738ce03b5284371419b80ddba63b671135b`. Tur 1 head: `9bfa05e1e8e7529c2210fd47d6c6432f26d683dd`. Tur 2 head: `0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a`
- Karar: PASS WITH FINDINGS. Tur 3'te yeni bulgu yok. Açık: CRITICAL 0, HIGH 0, MEDIUM 0, LOW 7 (kabul edilen altısı ve QA-09), INFO 3 (SEC-10, QA-04, QA-05).
- Önemli: "hiçbir karar zayıflamaz" (REQ-7) bu head'de de tam sağlanmıyor: SEC-08 olduğu gibi duruyor.

## Tur 3 (2026-12-27)

Sınanan iddia: `0ad05b1`'e göre hiçbir girdide karar, gerekçe ya da durum değişmiyor. **Sonuç: aksini gösteren girdi bulunamadı.**

### Sorular
1. **`joined` hangi `full`'dan?** `full`, `bashBranch` başında bir kez kurulan bir `const` (`harness/guard.js:1332`). Eski `commented` da aynı değişkeni okuyordu. Komut değiştirme, betik metni ve heredoc `full`'u değiştirmez, bu yüzden değer her derinlikte aynıdır. `joined` (`:1971`) ilk `judgeText` çağrısından önce hesaplanır. Aşağıdaki masa bloğunun kendi `joined`'ı (`:2134`) kendi kapsamındadır (`:2128`-`:2398`), dışarıdan kullanan yok.
   Satır devamı yalnız iç metinde doğduğunda (`bash -c $'echo a\\\n#b & cd O && gh pr merge 5'`) `full` onu görmez; bu eski kodda da böyleydi. Çalıştırıldı: dört sürümde de deny/deny (başka bir kural), yani sessiz değil.
2. **`i <= hash` eskisiyle aynı mı?** Evet. İşaretin kendisi dahil, ilk `#`'e kadar "yorum değil", sonrası "yorum". 14 sözcüğe kadar bütün işaret dizilimleri, satır devamı var ve yok: 851.972 konum, fark 0. Döngü sırasında sözcük listesi değişmiyor (işaret yalnız `:667`'de, okuyucuda konuyor).
3. **`follow` içindeki erken dönüş.** Eski sonuç da liste bilinmiyorsa ya da klasör göreliyse `null` idi; `realpathSync` sonucu o durumda kullanılmıyordu ve hatası yutuluyordu. Klasör ne düşüyor ne ekleniyor. Tek etki, dosya sistemine daha az bakılması.
4. **Değişen satırlar.** +7 / -4, hepsi açıklanıyor: `joined` ve `hashAt` (`:1971`-`:1972`), erken dönüş ve sadeleşen atama (`:1982`, `:1984`), `hash` (`:1989`), iki kullanım (`:1992`, `:2000`). Kod commit'i yalnız `guard.js`'e dokunuyor. Yalnız `Edit` aracının kullanıldığı mühendisin beyanıdır; farktan kanıtlanamaz.
5. **SEC-10:** aşağıda.

### Karşılaştırma (`0ad05b1` ile bu head)
Çıkış kodu, stdout, stderr (gerekçe metni dahil) ve her parçadan sonraki iç durum (dal, klasör listesi, işaretler, `GH_*` atamaları, derinlik) karşılaştırıldı. Durum, dosya değiştirilmeden bellekte eklenen bir izle okundu.

| Küme | Girdi | Karar farkı | Çıktı farkı | Durum farkı | Hata |
|---|---|---|---|---|---|
| Tur 2 kümesi (A ve B) | 14.196 | 0 | 0 | 0 | 0 |
| Yeni karışık küme | 9.000 | 0 | 0 | 0 | 0 |

Yeni kümede: `#` 8.904, satır devamı 5.972 (CRLF dahil), `cd`/`pushd`/`popd` 7.437, `git -C` 2.331, `GIT_*` 3.624, sembolik bağlı klasör 2.411, bunlardan en az üçü birlikte 7.153. Klasör listesi 6.010 girdide "bilinmiyor", 2.877 girdide dolu. Kararlar: deny 4.680, ask 3.362, allow 958.

### SEC-10 [INFO], küçüldü, açık
Medyan (3 koşu, ms, `auto`; makinede başka testler koştuğu için gürültülü):

| Girdi | base | tur 1 | 0ad05b1 | bu head |
|---|---|---|---|---|
| 40.000 sözcük (78 KB) | 689 | 707 | 7.117 | 585 |
| 80.000 sözcük (156 KB) | 1.238 | 1.250 | 25.625 | 434 |
| `cd a;` x 13.000 (63 KB) | 411 | 400 | 848 | 397 |
| `command ` x 16.200 + `gh` (127 KB) | 296 | 2.786 | 3.566 | 2.518 |
| `GIT_A=1 ` x 10.000 + `true` (78 KB) | 835 | 5.511 | 7.664 | 5.799 |
| `echo` + `GIT_A=1 ` x 20.000 (156 KB) | 859 | 6.671 | 16.207 | 9.800 |
| `git ` x 8.000 (31 KB) | 9.954 | 9.981 | 10.391 | 11.062 |

- Kapanan: tur 2'de bildirilen neden (her sözcükte bütün metnin taranması). Süre bu girdilerde base düzeyinde.
- Kalan, bu teslimin getirdiği: çok sayıda `GIT_*=` sözcüğü (`:1976`, her biri komutun başına kadar bakıyor) ve `gh` önünde çok sayıda `command` (`:1999`). Teslim kaydı yalnız ikincisini yazıyor.
- Kalan, base'de de olan: yüzlerce `git` ya da `gh` sözcüğü.
- **Süre dolması sessiz bir yol mu? Kanıtlanmadı.** Hook `.claude/settings.json` içinde `node ... guard.js || exit 2` olarak kayıtlı ve süre sınırı verilmemiş. `docs/kanit/0045-folds.md:135` (IA-4), resmi belgeye dayanarak varsayılanı 600 s sayıyor ve süresi dolan hook'un komutu durdurmadığını yazıyor, ama "ifade doğrulanmadı" diyor. Doğruysa süre dolması sessiz olurdu. Ölçülen en uzun süre bu head'de yaklaşık 16 s (`gh ` x 8.000, 23 KB, yük altında; base 11 s). 600 s'ye ancak yüzlerce KB'lık anlamsız bir komutla varılır; bu bir tahmindir, denenmedi. Yol base'de de var, bu düzeltme onu daraltıyor.
- En küçük düzeltme (denenmedi): komut başını sözcük başına değil, parça başına bir kez hesapla. IA-4 ile aynı işe yazılabilir.

### Taranmadı (tur 3)
- `guard.sh` çalıştırılmadı (QA paralelde koşuyor); CI sonucu okunmadı.
- Karşılaştırma aracının farkı yakaladığını gösterecek pozitif kontrol (tur 1 sürümüne karşı) koşulmadı: canlı guard komutu reddetti, dolaşılmadı.
- Teslim kaydındaki belge farkı okundu, kişisel yol görülmedi. Öbür beş kapı raporu için desen taraması canlı guard tarafından reddedildi, yapılmadı.
- Host'un hook süresi dolunca ne yaptığı, Linux, gerçek `gh` sorgusu.

### Açık bulgular (bu head)

| Bulgu | Önem | Durum |
|---|---|---|
| SEC-04 | LOW | Kabul edildi (`docs/kanit/0060-folds.md`) |
| SEC-08 | LOW | Kabul edildi; REQ-7'ye aykırı tek bilinen gerileme |
| SEC-09 (= QA-06) | LOW | Kabul edildi; QA'nın yüksek notu geçerli |
| SEC-11 (= QA-08) | LOW | Kabul edildi |
| SEC-10 | INFO | Açık, küçüldü |

`harness/` altındaki bir teslimde kabul edilen LOW ve INFO da açık sayılır.

### Tur 3 eki: QA-09 ve zaman aşımı

Bu ek yeni bir tur değildir; yalnız QA-09'un önemini değerlendirir. Head: `65366e3b10527777d0f16abd7bddb99bb57fb2e9`, base: `c8c7e738`.

**Karar: QA-09 LOW kalır. Teslimin kararı değişmez (PASS WITH FINDINGS).**

**Yeni bilgi.** Claude Code hook belgesine göre komut hook'unun varsayılan süresi 600 s'dir. Süresi dolan bir PreToolUse hook'u komutu durdurmaz, komut olağan izin akışıyla sürer. Bilgi bir özet üzerinden okundu, ifade kelimesi kelimesine doğrulanmadı ve denenmedi. `.claude/settings.json:75` guard'ı `|| exit 2` ile, süre vermeden kaydediyor. Bilgi doğruysa yeterince uzun bir komut guard'ı sessizce aşar; `docs/kanit/0045-folds.md:135` (IA-4) aynı şeyi söylüyor.

**Neden LOW.** Etki büyük olurdu: o komutta guard'ın bütün kuralları susar. Ama buraya kazayla varılmaz; tek bir basit komutun içinde yaklaşık 6.000 kez `command gh ` gerekir. Olağan uzun komutlar bu head'de hızlıdır: 3.000 satır `command gh pr view 5` (63 KB) 113 ms, 246 KB'lık heredoc belgesi 62 ms. Kararlı bir ajan tehdit modelinin dışındadır ve bilinen daha kolay yolları vardır (G-3, G-44).

**Notu ne değiştirir.** Şunlardan biri gösterilirse MEDIUM olur: olağan bir komut biçimi bu büyümeyi tetikler; birkaç KB yeter; tehdit modeli bilerek aşmayı da kapsar.

**600 s için gereken uzunluk** (tek koşular, makine yükü 4-6; son sütun ölçüm değil, büyümeden tahmindir):

| Girdi | Sürüm | Ölçülen en uzun koşu | Büyüme | 600 s için yaklaşık |
|---|---|---|---|---|
| `command gh ` | bu head | 22 KB, 23,1 s | küp (2,9-3,0) | 65-68 KB |
| `command gh ` | base | 176 KB, 9,6 s | kare (2,0) | 1,35-1,4 MB |
| `gh ` | base | 48 KB, 4,4 s | 1,7-1,9 | 560-870 KB |
| `gh ` | bu head | 48 KB, 6,6 s | 1,7-1,9 | 460-650 KB |
| `git ` | base ve bu head | 64 KB, 3,9 s ve 3,9 s | yaklaşık 2,0 | 740-800 KB |

- Teslim yeni bir sessiz yol açmıyor, var olanı yaklaşık 8-9 kat kısaltıyor: base'de denenen en kısa biçim yaklaşık 550-900 KB, bu head'de yaklaşık 65 KB ister. Base'de denenmemiş daha kısa bir biçim olabilir.
- Neden: `harness/guard.js:1999`, her `gh` için önceki her `command` sözcüğünden sonrasını yeniden tarıyor.
- Okumayla görülen, koşuyla denenmeyen: guard kararları not olarak biriktiriyor (`harness/guard.js:1340-1345`). Yasak bir birleştirme uzun metnin önünde dursa bile erken reddedilmiyor görünüyor.
- Düzeltme: SEC-10'daki "600 s'ye ancak yüzlerce KB'lık bir komutla varılır" cümlesi bu girdi için yanlıştı; `command gh ` o turda ölçülmemişti. SEC-10'un `:1999` ile ilgili kısmı artık QA-09'da izlenir; kalanı INFO'dur.

**Birleştirme.** `dev` ve `test` için engel değildir. `main` için güvenlik açısından engel değildir, ama teslim `harness/` altını değiştirdiği ve açık bulgu olduğu için karar CEO'nundur. Öneri: QA-09 artık risk olarak kabul edilsin, teslim birleştirilsin, takip spec'i sıradaki iş olsun. Gerekçe: 0060 gerçekten olan kazaları (yanlış klasör ya da depoda birleştirme, takma ad) kapatıyor; QA-09 ise kimsenin kazayla yazmayacağı bir metin ister.

**Takip spec'i için öneri.** `looksUp` tek geçişte hesaplansın ve guard'ın içine, dolunca soran ya da reddeden bir süre sınırı konsun (öneri: yaklaşık 30 s).
- Bayt sınırı uygun değil: uzun heredoc'lar meşru ve hızlıdır.
- Döngüler eşzamanlı olduğu için `setTimeout` araya giremez. Süre ya sözcük ve parça döngülerinin içinde ya da guard'ı durdurup 2 ile çıkan bir dış süreçte denetlenmeli; dolunca guard hemen bitmeli.
- `guard.sh` süre satırlarına 64 KB'lık `command gh `, `gh ` ve `git ` eklensin. "64 KB 2 s içinde" kuralını `gh ` ve `git ` base'de de aşıyor; takip spec'i bunları da düzeltmeli ya da başka bir sınır yazmalı.
- `"onFailure": "block"` sonradan eklenecek ikinci bir önlemdir. İfadesi ve kurulu sürümde desteklendiği doğrulanmadı; hook kaydını değiştirdiği için ayrı bir Lane 3 spec'i ister.

**Taranmadı.** 600 s'lik koşu ve host'un süre dolunca ne yaptığı denenmedi. Hook belgesi bu birim tarafından açılmadı. Tekrarlanan `git submodule foreach x & `, `$(eval ...)` içinde `gh ` ve uzun metnin önünde ya da arkasında gerçek birleştirme ölçülmedi: ölçüm betiğinin yazılmasını canlı guard reddetti, dolaşılmadı.

**Açık bulgular (bu head):** CRITICAL 0, HIGH 0, MEDIUM 0, LOW 7 (kabul edilen altısı ve QA-09), INFO 3 (SEC-10, QA-04, QA-05). QA-09 henüz kabul edilmedi.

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

## Açık bulgular (tur 2 sonunda; güncel liste Tur 3 bölümündedir)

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
