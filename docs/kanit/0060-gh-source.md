# 0060 — `gh` alias ve komut adları: kaynak kanıtı

Erişim: 2026-12-26. Sürüm: `gh` v2.108.0 (sayfa "16 December" diyor, yıl yazmıyor), cobra v1.10.2. Hiçbir şey kurulmadı ve çalıştırılmadı.
Okuma, sayfayı özetleyen bir araçla yapıldı. "kaynaktan okundu" = v2.108.0 kodu; "çıkarım" = koddan akıl yürütme, denenmedi. Sayfalarda talimat görülmedi.

Kısaltma: `SRC` = https://github.com/cli/cli/blob/v2.108.0

## 1. Alias yerleşik bir komutun yerine geçebilir mi?

| Yol | Yerleşik komut veya yerleşik takma ad (`pr`, `cs`, `pr ls`) | `co` |
|---|---|---|
| `alias set` | Hayır | Hayır (ad dolu) |
| `alias set --clobber` | Hayır; config'de zaten `pr:` anahtarı varsa yazar, ama açılışta yine yok sayılır | **Evet** |
| `alias import` (`--clobber` ile veya değil) | Aynı kurallar: Hayır | `--clobber` ile **Evet** |
| Config'i elle düzenleme | Satır yazılır ama açılışta yerleşik kazanır: Hayır | **Evet** |

- `co` yerleşik komut değil, varsayılan config'deki bir alias (`co: pr checkout`). Tek varsayılan alias. Kaynaktan okundu: `SRC/internal/config/config.go` (`defaultConfigStr`).
- Ad geçerliliği: komut ağacında bulunan ve çalıştırılabilir ad reddedilir. Kaynaktan okundu: `SRC/pkg/cmd/alias/shared/validations.go` `ValidAliasNameFunc`; `SRC/pkg/cmd/alias/set/set.go` `setRun`; `SRC/pkg/cmd/alias/imports/import.go` `importRun`.
- Açılış: komutlar, sonra eklentiler, sonra alias'lar kaydedilir; her alias aynı denetimden geçer, geçmeyen sessizce atlanır. Kaynaktan okundu: `SRC/pkg/cmd/root/root.go` `NewCmdRoot`.
- İstisna 1 (çıkarım): `help` komutunu cobra çalıştırma anında ekler. Elle yazılmış `help:` alias'ı açılış denetiminden geçer ve `findNext` ilk eşleşeni aldığı için `gh help`'in yerine geçebilir. `alias set help` reddedilir. Spec'in listesinde `help` var.
- İstisna 2 (kaynaktan okundu): resmi eklenti taslakları `aw`, `stack`, `webhook` alias'lardan sonra eklenir; aynı adlı alias onları gölgeler.

## 2. Grup altında alias

- Evet: `gh alias set 'pr mg' 'pr merge'` → `gh pr mg 5`. Kural: ebeveyn var olan ve kendisi çalıştırılamayan bir komut, altında tam bir yeni kelime. Yani `pr`, `issue`, `repo`, `run` gibi her grup ve iç gruplar. `pr view`, `pr checks` değiştirilemez. Kaynaktan okundu: `validations.go`; örnek `set.go` (`issue mine`).
- `RunE`'si olan grup (ör. `agent-task`, `SRC/pkg/cmd/agent-task/agent_task.go`) çalıştırılabilir sayılır, altına alias kurulamaz (çıkarım).

## 3. Eklentiler

- Yerleşik ad veya takma ad alan eklenti: kurulum reddeder (`SRC/pkg/cmd/extension/command.go` `checkValidExtension`), açılışta da kaydedilmez (`root.go`). Kaynaktan okundu.
- Alias adı alan eklenti: kurulum denetimi "built-in command or alias" diye reddeder. Elle yerleştirilmişse açılışta eklenti alias'tan önce kaydedilir ve kazanır. Kaynaktan okundu.
- `gh extension exec <ad>` (ve `gh ext exec`, `gh extensions exec`) eklentiyi doğrudan çalıştırır; bayrakları ayrıştırmaz, ad çakışması denetimi yoktur (`command.go`, `exec`; çakışmalı durum çıkarım).
- Grup altında eklenti: yok, yalnız köke eklenir (`root.go`).

## 4. Komuttan önceki bayraklar

- Alias yine çözülür. Cobra komutu ararken bayrakları ayıklar: kökte tanınmayan, `=` içermeyen uzun bayrak ya da iki karakterlik kısa bayrak **sonraki kelimeyi değeri sayar**. `-Ro/r` ve `--repo=o/r` yalnız kendisi atlanır. Kaynaktan okundu: https://github.com/spf13/cobra/blob/v1.10.2/command.go `stripFlags`, `argsMinusFirstX`, `Find`.
- Kökte yalnız `--help` ve `--version` tanımlı, ikisi de bool: değer almaz (`root.go`). Komut kelimesinden önce değer alması tanımlı bayrak yoktur; `-R` kök değil `pr` gibi grupların bayrağıdır (`SRC/pkg/cmd/pr/pr.go`), ama yukarıdaki kural yüzünden kökte de sonraki kelimeyi yutar.
- `gh -R o/r mg 5`: `mg` bulunur; alias `DisableFlagParsing: true` olduğundan `-R o/r` genişletmeye aktarılır, birleştirme `o/r`'de çalışır (çıkarım; `SRC/pkg/cmd/root/alias.go`).
- `gh --help mg`, `gh --version mg`: alias bulunur ve kendi `RunE`'si çalışır; bayrak genişletmeye argüman olarak gider. `!` (shell) alias'ı argümanları `sh -c ... --` sonrasına koyar, yani `--help` birleştirmeyi durdurmayabilir (çıkarım; `alias.go`).

## 5. Komut listesi (v2.108.0)

Kaynak: `root.go`; `pr.go`; https://cli.github.com/manual/gh_help_reference (ilk 100.000 karakter okundu).

Birinci seviye (takma adlar parantezde):
`accessibility`(`a11y`) `actions` `agent-task`(`agent-tasks`,`agent`,`agents`) `alias` `api` `attestation`(`at`) `auth` `browse` `cache` `codespace`(`cs`) `completion` `config` `copilot` `credits` `discussion` `event` `extension`(`extensions`,`ext`) `gist` `gpg-key` `help` `issue` `label` `licenses` `org` `pr` `preview` `project` `release` `repo` `ruleset`(`rs`) `run` `search` `secret` `send-telemetry` `skill`(`skills`) `ssh-key` `status` `variable` `version` `workflow`

- Gizli olduğu okunan: `actions`, `accessibility`. `credits`, `licenses`, `send-telemetry` adları paket adından; `Use` dizesi okunmadı.
- Yardım konuları: `mintty` `environment` `telemetry` `reference` `formatting` `exit-codes` (`SRC/pkg/cmd/root/help_topic.go`).
- Gizli eklenti taslakları: `aw` `stack` `webhook` (`SRC/pkg/extensions/official.go`).
- Kabuk tamamlama: `completion`; cobra'nın gizli `__complete`, `__completeNoDesc` komutları (genel cobra bilgisi, bu turda okunmadı).
- Varsayılan alias: `co`.

`gh pr` (18): `checkout`(`co`) `checks` `close` `comment` `create`(`new`) `diff` `edit` `list`(`ls`) `lock` `merge` `ready` `reopen` `revert` `review` `status` `unlock` `update-branch` `view`

## 6. `gh pr merge` dışındaki birleştirme yolları

- `gh pr merge --auto` / birleştirme kuyruğu (aynı komut; bu turda `merge.go` okunmadı).
- `gh repo sync` (`--force` ile): uzak bir dalı ilerletir veya sıfırlar, `main` olabilir. Belgelenmiş: https://cli.github.com/manual/gh_repo_sync
- `gh api` (REST/GraphQL), `gh workflow run` (dolaylı), alias ve eklenti.
- `gh pr update-branch` ters yöndedir (base'i head'e). El kitabı listesinde başka `merge` alt komutu görülmedi (sayfa kesik).

## 7. Alt klasörden `gh pr merge <numara>`

- Evet: uzak depolar `git remote -v` ile alınır; `RepoDir` boşsa git süreç klasöründe çalışır ve git kapsayan klonu bulur. Kaynaktan okundu: `SRC/git/client.go` `Remotes`, `Command`. `gh`'nin factory'sinin `RepoDir`'i boş bıraktığı okunmadı (çıkarım).
- Depo her zaman `origin` değildir: sıralama `upstream` > `github` > `origin` (`SRC/context/remote.go`); `gh-resolved` config'i, `-R` ve `GH_REPO` de etkiler.

## Spec 0060 bölüm 7.2 ile karşılaştırma

- Listede olup `gh`'de olmayan ad: **yok**. `gh pr` listesi 18 alt komutla birebir aynı.
- `gh pr`'de eksik yerleşik takma adlar: `co`, `new`, `ls` (bugün sorar).
- `gh`'de eksik, bilinçli dışarıda bırakılan: `extension` `copilot` `agent-task` `preview` `skill`.
- `gh`'de eksik, spec'te anılmayan: `accessibility`/`a11y`, `actions`, `discussion`, `event`, `credits`, `licenses`, `send-telemetry`, takma adlar `at` `cs` `rs` `ext` `extensions` `agent` `agents` `agent-tasks` `skills`, altı yardım konusu, `aw` `stack` `webhook`, `co`.
- Öneri: kök `co` listeye **eklenmesin** (üzerine yazılabilen tek hazır alias).
