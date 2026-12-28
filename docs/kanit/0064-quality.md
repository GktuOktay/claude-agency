# 0064 kalite ve uyum raporu, tur 1

```
Spec: 0064
Gate: quality-office
Round: 1
Head: 587ef497fbfce5776d0751f63bc0f38042ee7306
Verdict: pass (koşullar bölüm 5'te)
Open findings: 8 (2 LOW, 6 INFO; 5'i önceki kapılardan, 3'ü bu rapordan)
Result: 9 ölçütün 7'si KANITLI, AC-8 ve AC-9 AÇIK. COMPLIANCE READY (yalnız bu teslimin farkı için)
CHECK_PENDING: kayıt commit'inden sonraki head
```

- Lane 3. Taban: `main` 22c0037, `dev` ce99a7c. Tarih: 2026-12-28.
- Okunan: spec, QA, AppSec, denetim, fold, teslim, probe ve delta kayıtlarının commit edilmemiş son hâli; `harness/`, `CLAUDE.md`, iş akışı ve sayfa farkı; CI kaydı; yerel AC-5 kaydı.
- Bu kapı süit ya da lint koşmadı. "Kendim" yazmayan her sonuç adı verilen rapordan alındı. Bu rapor hukuki görüş değildir.

## 1. İzlenebilirlik: ölçütler

QA = `0064-qa.md`, AS = `0064-appsec.md`, DN = `0064-audit.md`. Üçü de bu head'i adlandırır. PR 180'in head'i de budur (kendim okudum).

| Ölçüt | Kanıt | Kanıt var mı, bu head'de mi? | Durum |
|---|---|---|---|
| AC-1 | `check.yml` farkı | Farkı kendim okudum: `fetch-depth: 0` ve yorumu eklendi, `Fetch main` adımı silindi, başka satır değişmedi | KANITLI |
| AC-2 | CI koşusu 52250825776 | Dört iş de başarılı. Kayıtta kendim gördüm: `PB-1` satırı `ok`, 13 `0064 AC-3` ve 25 `0064 AC-4` satırı `ok`, `FAIL` satırı yok, `CHECK GREEN (full)` | KANITLI; son PR head'inde yeniden gerekir |
| AC-3 | `harness/test/tools.sh`, 13 satır | CI kaydında `ok`; `TOOLS TESTS GREEN: 161 passed, 0 failed`. QA betiği bilerek bozup denedi | KANITLI |
| AC-4 | Aynı dosya, 25 satır | Aynı kayıt. Ölçütün saydığı her durumun satırı var (test farkını kendim okudum) | KANITLI |
| AC-5 | Yerel tam kontrol, üretilen commit 3e24c31 | Kayıtta kendim gördüm: ebeveyn 22c0037, `CHECK GREEN (full)`, `check exit 0`. Commit'in 587ef49'dan üretildiği DN'den, README bağlantıları QA'dan | KANITLI |
| AC-6 | `CLAUDE.md` ve `lint.js` farkı, lint | Farkı kendim okudum: bir satır eklendi; `lint.js` içinde iki satır değişti, bütçe 35900. Lint sonucu QA ve DN'den: `LINT GREEN: 106 ok, 0 failed`, `index-budget` uyarısı yok | KANITLI |
| AC-7 | `site/index.html` farkı, `site-data.js --check` | Dört satırı kendim okudum. Eski adın hiç kalmadığı ve komutun 0 ile çıktığı QA'dan | KANITLI |
| AC-8 | `docs/kanit/0064-switch.md` | Dosya henüz yok; geçiş yapılmadı | **AÇIK, geçti sayılmaz** |
| AC-9 | `docs/kanit/0064-switch.md` | Dosya henüz yok; geçiş yapılmadı | **AÇIK, geçti sayılmaz** |

İlk AC-5 denemesi (üretilen commit e0059a8) süre satırlarından kırmızı bitti. Geçerli olan, yük azken yapılan ikinci koşudur; sınır değiştirilmedi.

## 2. İzlenebilirlik: gereksinimler

| Gereksinim | Ölçüt | Durum |
|---|---|---|
| REQ-1 özel depoda CI, saklı kimlik bilgisi olmadan | AC-1, AC-2, AC-8 | **KISMEN KANITLI**: AC-2 bugünkü herkese açık depoda koştu; özel depodaki davranışı yalnız AC-8 gösterir (QO-02) |
| REQ-2 süzülmüş commit, tek ebeveyn | AC-3 | KANITLI |
| REQ-3 aynı kaynak, aynı ağaç | AC-3 | KANITLI |
| REQ-4 hatalı girdide ret | AC-4 | KANITLI |
| REQ-5 yayımlanan ağaç kendi kontrolünü geçer | AC-3, AC-5 | KANITLI |
| REQ-6 herkese açık depoya her yazma CEO onayı ister | AC-6 | Metin KANITLI; geçişten sonra uygulanır |
| REQ-7 sayfa yeni adı gösterir | AC-7 | KANITLI; S4'e kadar bağlantı arşivdeki ilk sürüme gider (spec, varsayımlar) |
| REQ-8 herkese açık depoda yalnız `main` | AC-9 | **AÇIK** |

Kopuklar:
- **Ölçütsüz gereksinim:** yok. **Gereksinimsiz ölçüt:** yok.
- **Sahipsiz test:** yok. Eklenen testlerin hepsi `0064 AC-3` ya da `0064 AC-4` adını taşıyor. `harness/test/` farkı 81 ekleme, 0 silme.
- **Bayat kanıt:** kod için yok; 587ef49'dan sonra yalnız kayıtlar değişti.
- **Commit izi:** `main` üzerindeki altı commit'in hepsi 0064'ü adlandırıyor.
- **Fold izi:** altı fold'un hepsi rapor yolu ve bulgu numarası taşıyor; hepsi sıkılaştırıyor. S-23 fold'u yazıldığı gibi uygulandı ama amacına tam ulaşmadı (Q-8).
- **İmza:** spec dosyasının sha256 değeri `3364989888aa` ile başlıyor (kendim hesapladım). İmzayı bugün ana oturum doğruladı (`APPROVED`); ben doğrulama komutunu koşmadım.

## 3. Kapı zinciri

| Kapı | Sonuç | Açık bulgu |
|---|---|---|
| `qa-engineer` | pass, tur 2 tamamlama | Q-8 (INFO) |
| `appsec` | pass, tur 2 | S-23, S-25 (kendi derecesi INFO) |
| `internal-auditor` | FIX REQUIRED, yalnız kayıtlar, tur 1 | A-1 - A-5, aşağıda |

Denetim bulgularının dosyalardaki hâli:

| Bulgu | Dosyada ne var | Durum |
|---|---|---|
| A-1 MEDIUM | QA tur 2 ve son `pass` kararı, AppSec tur 2'nin tam metni dosyalarda | İçerik kapandı; **commit edilince** geçerli olur |
| A-2 LOW | Fold dosyasında "Accepted residual risk" bölümü var: Q-8 = S-23, S-25, Q-5, Q-6, Q-7. 4. satır düzeltildi | İçerik kapandı |
| A-3 LOW | Probe notu bilgilerin eski commit'lerde okunabildiğini söylüyor; AppSec dosyasının başında kısaltma notu var. S-25 LOW olarak kabul edildi | İçerik kapandı; kalan risk S-25. CEO'ya bildirilmeli |
| A-4 INFO | 0060'ın `active` klasöründen `done` klasörüne taşınması Q-7 olarak kayıtlı | Onay isteğinde adı geçmeli |
| A-5 INFO | Teslim kaydının son bölümü güncel | Kapandı |

Bu tablo denetçinin kararının yerine geçmez (QO-01).

## 4. Uyum kontrolü

**Sonuç: COMPLIANCE READY**, yalnız bu teslimin farkı için. Karşılanmayan ya da avukat gerektiren madde görmedim.

| Madde | Durum |
|---|---|
| Yeni bağımlılık | UYGULANMAZ: farkta paket dosyası yok, depoda izlenen paket dosyası da yok. `actions/checkout` sürümü aynı |
| `LICENSE` | KARŞILANDI: farkta değişmedi. Yayım listesinde adıyla var, AC-3 kök girdileri onu arıyor, QA üretilen commit'te gördü. Betik dosyayı aynı içerikle taşır |
| Üçüncü taraf bildirimleri | KARŞILANDI: yayımlanan başlıca yollarda desen aramasıyla yalnız projenin kendi `LICENSE` metni çıktı; süzmenin düşüreceği ayrı bir bildirim dosyası yok |
| Kişisel veri | KARŞILANDI: veri toplanmıyor. `publish.sh` ve testi hesap sahibinin adını ve GitHub no-reply adresini taşır; imzalı spec bölüm 7 bunu ister. Ad `LICENSE` içinde zaten herkese açık |
| Sır, e-posta, ev yolu | KARŞILANDI: spec ve sekiz `0064-*` kaydında desen araması yaptım. Anahtar ya da kişisel adres yok; çıkanlar `...` ile biten örnek yol ve `.invalid` test adresi |
| Özel depo ayrıntısı | KABUL EDİLMİŞ RİSK (S-25): deponun adı, dal korumasının olmadığı ve eski commit'lerdeki koşu numaraları okunabilir. Sır değil |
| Herkese açık geçmiş | BİLGİ: teslim hiçbir şeyi geri çekmez. Yayımlanmış notlar geçmişte kalır; imzalı spec bunu söylüyor. Geçmişin tamamında sır taraması yapılmadı |
| İlk süzülmüş yayım | Bu teslimin parçası değil. Ayrı CEO onayı ve bölüm 10'daki tarama gerekir. AppSec denemesinde 451 dosya silindi |
| Mağaza, erişilebilirlik | UYGULANMAZ: uygulama yok, ekran değişmedi (yalnız bağlantı metni) |
| Güvenlik incelemesi | KARŞILANDI: AppSec geçti; HIGH ve MEDIUM 0 |

## 5. Bu kapının bulguları ve koşullar

| Id | Önem | Bulgu | En küçük düzeltme |
|---|---|---|---|
| QO-01 | LOW | `0064-audit.md` hâlâ `FIX REQUIRED` diyor. Böyle birleşirse `main` temiz olmayan bir zincir kaydeder | `internal-auditor` kayıt farkını yeniden okusun, kararı dosyaya eklensin |
| QO-02 | INFO | REQ-1 özel depo içindir; AC-2 onu tek başına kanıtlamaz | Raporlarda "7/9 ölçüt" yazılsın, REQ-1 AC-8'e kadar kısmen kanıtlı sayılsın |
| QO-03 | INFO | İki eski ifade: `0064-teslim.md:7` AC-5'in koşulmadığını söylüyor (aynı dosyanın son bölümü doğrusunu yazıyor); AppSec tur 2'nin S-25 metni probe notunun düzeltilmeden önceki hâlini anlatıyor | Teslim satırı aynı commit'te düzeltilsin; AppSec metni için bu satır yeter |

Önceki kapılardan açık, kabul edilmiş: S-25 (LOW), Q-8 = S-23, Q-5, Q-6, Q-7 (INFO). A-4, Q-7 ile aynıdır.

Birleştirmeden önce:
1. Kayıt commit'i yalnız `docs/kanit/0064-*` dosyalarına dokunur; `git diff --name-only 587ef49 <yeni head>` ile doğrulanır.
2. CI yeni head'de yeşil biter (AC-2).
3. Denetçinin yeniden okuması kaydedilir (QO-01).
4. `main` kararı CEO'nundur: iş akışı dosyası değişiyor. Onay isteği 0060'ın taşınmasını (A-4), S-25'i ve iki açık ölçütü adıyla yazar.

Birleştirmeden sonra spec `specs/active/` içinde kalır; `0064-switch.md` yazılıp `qa-engineer` tarafından yeniden okunmadan 0064 bitmiş sayılmaz.

## Koşulmayan ya da kanıtlanmayan

- AC-8, AC-9, özel depodaki CI ve yayımın GitHub adımları.
- Süit, lint, `site-data.js`, imza doğrulaması ve QA'nın bozma denemeleri burada koşulmadı.
- Yayımlanan ağaçta README dışındaki dosyaların, dışarıda bırakılan notlara verdiği bağlantılar denetlenmedi; ölçüt yalnız README'yi ister.
- Bildirim araması desenle yapıldı, dosyalar tek tek okunmadı.
- Araç bütçesi uyarısı `LICENSE` dosyasını okumamı bir kez durdurdu; tekrarlamadım, ilgili satırları önceden planladığım bildirim aramasında gördüm. Kabuk, tırnaksız dosya deseni olan bir komutu çalıştırmadı; tırnakla yeniden koştum. Guard reddi olmadı.
