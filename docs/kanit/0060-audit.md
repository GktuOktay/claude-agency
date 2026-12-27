# 0060 bağımsız denetim raporu, tur 1

```
Spec: 0060
Gate: internal-auditor
Round: 1
Head: 0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a
Verdict: pass
Open findings: 11 (7 LOW, 4 INFO; 9'u kapılardan, 2'si bu denetimden)
Result: ESCALATE TO CEO
```

**Sonuç**
- CRITICAL, HIGH ya da MEDIUM bulgu yok.
- AC-14 dışındaki ölçütler bu head'de geçiyor. AC-14 CI'ı bekliyor: `CHECK_PENDING: 0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a`.
- Karar CEO'nundur: REQ-7 tam sağlanmıyor (SEC-08) ve 3'ten çok LOW açık.
- Teslim kaydı, betikle yazmayı eksik anlatıyor görünüyor (AUD-1). Birleştirmeden önce düzeltilmeli.

**İmza:** spec'in sha256 değeri `f4983cefa62a…`, imza kaydındakiyle aynı. İki çalışma kopyasındaki spec metni aynı. İmza 2026-12-26 20:41:32; ilk test commit'i 20:45:15.

## 1. Ölçütlerin kanıtı

Kendim çalıştırdım: aynı girdiler base ve head `guard.js` dosyalarına verildi. İki dosyanın blob'unu doğruladım (`26a0b64`, `de5d025`). Bunun için appsec'in deneme düzeneğini kullandım.

| Girdi | base (default/auto) | head (default/auto) |
|---|---|---|
| AC-1 `cd O && gh pr merge 5` | allow/allow | ask/deny |
| AC-3 `gh repo set-default o/r && gh pr merge 5` | allow/allow | ask/deny |
| AC-5 `cd W && gh pr merge 5` | allow/allow | allow/allow |
| AC-6 `cd O && gh pr merge 5`, kırmızı kontrol | deny/deny | deny/deny |
| AC-8 `gh mg 5` | allow/allow | ask/deny |
| AC-9 `gh pr view --help` | allow/allow | allow/allow |
| AC-15 `gh pr -t view mg 5` | allow/allow | ask/deny |

| Ölçüt | Kanıt | Durum |
|---|---|---|
| AC-1, 3, 5, 6, 8, 9, 15 | Yukarıdaki örnekler; test satırlarını farkta okudum; QA'nın süit kaydı | GEÇTİ |
| AC-2, 4, 7, 12 | Test satırlarını okudum; QA kaydı. Asılı `git` ölçümü kip başına 5 s | GEÇTİ |
| AC-10 | Kendi sayımım: `envelope` 37 -> 36, `refuse` 34 -> 35, `closed(` 7; `harness/test` farkı yalnız `guard.sh`, 167/5 | GEÇTİ |
| AC-11 | QA kaydında beş bozma vakası adıyla `ok` | GEÇTİ |
| AC-13 | README 2/1 (kendi sayımım); lint ve birebir metin QA'dan | GEÇTİ |
| AC-14 | Dosya listesi uygun; CI okunmadı | BEKLİYOR |

- Süit: QA kaydının son satırı `GUARD TESTS GREEN: 5977 passed, 0 failed`; `FAIL` ve `SKIP` satırı yok. Ben yeniden koşmadım.
- Önce kırmızı: `843d9ec` ve `121b5cf` yalnız `guard.sh` dosyasını değiştiriyor. Düzeltme turu kaydında 34 `FAIL` saydım; teslim kaydıyla aynı.
- QA-03 satırları base ile koşulmadı. QA aynı üç komutu base'e verip allow/allow aldı. Bunu yeterli sayıyorum.

## 2. Kapsam ve testler

- `harness/` altında yalnız `guard.js`, `guard.sh` ve `README.md` değişti; üçü de `Unlocks:` listesinde.
- Kalan dosyalar AC-14'ün izin verdikleridir: `docs/kanit/0060-*`, plan, bu spec ve 0059'un aynı blob (`0d7b775`) ile `specs/done/` altına taşınması.
- `harness/` altında `D` yok, `.github/workflows/` farkta yok.
- Silinen beş test satırı spec'tekilerdir. `default` beklentisi aynı, `auto` beklentisi `ask` yerine `deny`. Silinen, gevşetilen ya da atlanan başka test yok.
- 0060'ın `approvals/` kaydı bu dalda yok. AC-14 bunu zorunlu tutmuyor, yalnız izin veriyor.

## 3. REQ-7 ve SEC-08

**Her imzalı ölçüt ölçüldüğü biçimiyle geçiyor, ama REQ-7 kısmen karşılanmıyor.**

- REQ-7 her reddin korunmasını ister, istisna saymaz. Özet bölümündeki "No decision becomes weaker" cümlesi de bu girdilerde doğru değil.
- AC-6'nın başlığı aynı sözü verir, ama ölçüt saydığı girdilerle sınanır ve onların hepsi geçer. AC-10 da geçer.
- Bağlayıcı SEC-01 fold'u da tam karşılanmıyor. Fold, "sınır yüzünden hiçbir ret soruya dönmez, SEC-03'ün eklediği gövdeler istisna değildir" diyor. Fold'un test satırı geçiyor, ama aşağıdaki ikinci girdi genel cümleyi bozuyor. SEC-01 bu yüzden "tam kapandı" sayılmamalı; kalanı SEC-08'dir.

| Girdi (kontrol kırmızı) | base | tur 1 head | head |
|---|---|---|---|
| `env -C O bash <<< 'export GH_HOST=h.example'; gh pr merge 5` | deny/deny | deny/deny | **ask/ask** |
| 34 kez `env -C O bash <<< 'GH_REPO=a/b<n>'; dash -c 'make';`, sonra `dash -c 'gh pr merge 5'` | deny/deny | deny/deny | **ask**/deny |
| `bash <<< 'export GH_HOST=h.example'; gh pr merge 5` | ask/ask | ask/ask | ask/ask |

- Zayıflamayı tur 1 düzeltmesi getirdi. Sarmalayıcısız biçim base'de de soruydu.
- Sonuç bu girdilerde sessiz değil. Ancak ilk girdi `auto`'da `ask` veriyor ve bu kipte sorunun durdurduğu kanıtlı değil (G-9).

## 4. Açık LOW'lar: iki rapor uyuşuyor mu?

| Bulgu | Uyum | Denetim kararı |
|---|---|---|
| SEC-04 | Uyuşuyor | LOW, ertele. İmzalı metin; fold'da kayıtlı |
| SEC-08 | Yalnız appsec buldu; QA SEC-01'i kapalı sayıyor | LOW, gerçek. İki girdiyi yeniden ürettim |
| SEC-11 = QA-08 | `local -x` için olgu aynı; appsec LOW, QA INFO | LOW (yüksek olan geçerli). `local -x` base'de de sessiz, yeniden ürettim |
| QA-02 kalanı | **Uyuşmuyor**: QA "kısmen", appsec "kapandı" | LOW, gerçek; QA haklı. Kod yorumu ilk ayraçta bitiriyor, fold "yorumla birlikte biter" diyor. Yön güvenli (koddan okudum) |
| QA-06 = SEC-09 | Aynı kusur (`#` yanlış yorum sayılıyor); QA LOW, appsec INFO | LOW (yüksek olan geçerli) |
| QA-07 | Yalnız QA | LOW, gerçek. İki güvenlik sınırı testsiz |

- **QA-06 / SEC-09:** CR'li ve aritmetik biçimin ikisinde de tur 1 head'i ask/deny, bu head allow/allow veriyor (kendi koşum). Base'e göre gerileme değil.
  - QA'nın "CR dışında hiçbir girdi sessizleşmedi" cümlesi eksik: `(( 1 # 2 )) & cd O` ve alt satırda birleştirme de sessiz.
  - CR için bash'te QA "çalışıyor", appsec "belirsiz" diyor. Bunu denemedim.
- **Önem düşük mü verildi?** Hayır. SEC-08 sınırda, çünkü bir reddi zayıflatıyor. Yine de aynı çağrıda sarmalayıcı seçeneği, `<<<`, `GH_*` ataması ve kırmızı PR gerekiyor. Spec'in tehdit modeli kazadır, bu biçim kazayla oluşmaz.
- Birleşik sayım: iki kapıdan 6 ayrı LOW. INFO olarak SEC-10, QA-04 ve QA-05 açık.

## 5. Süreç: `guard.js`'in betikle yazılması

Kayıt düzeltme turunu dürüstçe anlatıyor, ama **eksik görünüyor**. Yalnız `0060-patch.js` ile yapılan yamayı yazıyor. Geçici klasörde ilk tura ait üç yazıcı betik daha var:

| Betik (saat) | Hedefi | Commit'lerle ilişkisi |
|---|---|---|
| `edit2.py` (26 Aralık 20:49) | `harness/guard.js` | İlk uygulamanın değişikliklerini içeriyor; `730b393` 21:12'de |
| `fix.js` (21:22) | `harness/guard.js`, `guard.sh` | Değiştirdiği metinler `730b393..9bfa05e` farkıyla örtüşüyor |
| `edit3.py` (20:49) | `harness/README.md` | G-31 ve G-45 düzenlemeleri |

- `edit.py` de `guard.sh` dosyasını yazıyor.
- Bu güçlü bir belirtidir, kesin kanıt değildir: betiklerin çalıştırıldığını gösteren bir kayıt görmedim.
- Kural `harness/README.md:174`: hiçbir betik hook kaynağı yazmaz.
- İçerik riski düşük: appsec base'den head'e bütün `guard.js` farkını satır satır okudu. Yazılan dosyalar imzayla açılmıştı.
- Kayıtta `harness/bin/check --fast` koşusunun kırmızı bittiği de yok. Mühendise ait görünen kayıtta tek `FAIL`, `Time: silent-path overhead at most 50 ms p95 over 50 runs` satırıdır; koşu `CHECK FAILED` ile bitiyor.

## 6. Kararlar (Ruling) ve varsayımlar

| Ruling | Dayanak |
|---|---|
| `sync` aynı satırda `closed` | 7.2, 7.3, AC-10 |
| `GIT_*=` yalnız komut yerinde ya da `export` ile | 7.1; SEC-02 fold'u genişletti |
| Yalnız atamalı parça "komut okundu" sayılır | 7.1 sınama 3; sıkılaştırır |
| `gh pr edit` kısa seçenekleri | 7.1 "any spelling" |
| 40 s her çağrı için ayrı | AC-2 |
| Önbellek `moved` ve `ran` saklar | 7.1 |
| Girintili `t` satırları | Bölüm 9 |
| `quote` harf kümesi | SEC-07 fold'u |
| Yeniden okumaların ayrı 32 sınırı, `closed(READWHY)` | **Spec ya da fold'da yok.** Yalnız sıkılaştırır; push'tan söz eden metni push olmayan komutta yanıltır |
| Satır devamı varsa `#` kuralı uygulanmaz | **QA-02 fold'unu daraltıyor.** Yanlış alarm yönünde, güvenli |

- Son iki karar kabul edilebilir, ama CEO özetinde görünmeli.
- Teslim kaydında "Varsayımlar" bölümü yok; spec'teki Type 3 listesi geçerli.
- Fold dosyasında ölçüt gevşeten, lane değiştiren ya da `Unlocks:` büyüten madde yok.

## Bu denetimin yeni bulguları

| Id | Severity | file:line | Finding | Karar ve gerekçe | Action |
|---|---|---|---|---|---|
| AUD-1 | LOW | `docs/kanit/0060-teslim.md:50` | İlk turun yazıcı betikleri ve kırmızı `check --fast` koşusu kayıtta yok | Gerçek: kanıt kaydı eksiksiz olmalı | Mühendis ilk turda ne çalıştırdığını doğrulasın; kayda bir satır betikler, bir satır `check --fast` için eklensin. Kod değişmez |
| AUD-2 | INFO | `docs/kanit/0060-teslim.md:20-22` | "head" sütunu ilk turun değerleri: `closed(` 6, `guard.js` 94/17. Şimdi 7 ve 122/24 | Gerçek, küçük: 45. satır `closed(` 7'yi veriyor, 122/24 hiçbir yerde yok | Aynı düzeltmede güncellensin |

## CEO'ya öneri

Açık 6 kapı LOW'unu kalan risk olarak kabul et; AUD-1 ve AUD-2 birleştirmeden önce kayıtta düzeltilsin. Şartlar:
1. SEC-08, "REQ-7 kısmen karşılanmadı" diye açıkça yazılsın.
2. SEC-08, SEC-11, QA-06 ve QA-07, `harness/guard.js` dosyasını açan sonraki spec'e girsin.
3. CI bu head'de yeşil olsun.

Gerekçe: head, denenen günlük yollarda base'den belirgin biçimde sıkı. Bilinen tek zayıflama kazayla oluşmayacak bir girdi ister. Üçüncü tur yalnız HIGH+ içindir.

Seçenek: kabul etmezsen SEC-08 düzeltmesi için ayrı bir karar gerekir.

## Karne

| Ölçü | Değer |
|---|---|
| Düzeltme turu | 1 |
| Denetimin yeni bulguları | 2 gerçek, 0 gürültü |
| Base'e göre gerileme | 1 (SEC-08) |
| Kaçan kusur | Birleştirme olmadı, ölçülemez |
| Token | Ölçülmedi |

## Not run / not proven

- `CHECK_PENDING: 0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a`.
- `guard.sh`, lint ve `check --fast` yeniden koşulmadı; QA kayıtlarına dayandım.
- QA'nın `check --fast` koşusu kırmızı: AC-40 p95 169 ms (sınır 150), ona bağlı `desk.sh` satırı ve AC-25 p95 64,0 ms (sınır 50). AC-40 tek başına yeşildi; AC-25'in tek başına yeşil koşusu yok. Aynı kayıtta bir `SKIP` var: `AC-3 name not valid UTF-8: this file system refuses such names`. Kararı CI verir.
- QA-02 kalanını ve QA-07 bozmalarını kendim koşmadım.
- SEC-11'in `A+=1 cd O` biçimini koşmadım.
- Gerçek `gh` çalıştırılmadı.
