# Spec 0060 — Merge guard: folder and alias

- Status: Draft
- Tier: full, Lane 3
- Previous spec: 0059 (S-01, S-02 of `docs/kanit/0059-gates-r1.md`; its later `appsec` finding on `auto`), 0034, 0032. "Notes" is `docs/kanit/0060-notes.md`.
- Depends on: 0059 (same function, same test file). This spec is not signed and no code is written before 0059 is on `main` and in `specs/done/`. Line numbers are those of `main` at 2d96668, without 0059, unless marked; the function names count. `<base>` is the merge base of the delivery branch with `dev`, taken after 0059; its sha is recorded in `docs/kanit/0060-teslim.md` before the first commit; if `dev` is merged in later, the new one is recorded and used.
- Self-critique: done
- Unlocks: `harness/guard.js`, `harness/test/guard.sh`, `harness/README.md`

## Summary
**Problem.** The guard decides whether an agent may merge a pull request without asking. It has two blind spots, shown by a run (probe):
1. Folder. It always looks from the session's folder. After `cd` into another repository it checks the pull request with the same number in the wrong one. In a subfolder it misses "no check has reported yet".
2. Alias. `gh` lets a user rename a command. A merge under such a name passes without a word, into `main` too.

**Change, five parts.**
1. A merge asks unless every folder it may run in belongs to the project's repository; also when it is not certain which pull request is meant, or when the same call changed the base, the default repository or a remote. The "no check yet" refusal works in subfolders too.
2. Making a `gh` alias asks. So does a `gh` command name the guard does not know.
3. `gh repo sync` and `gh pr update-branch` ask, because they can move `main`.
4. In `auto` mode, where sessions run and no dialog is proven to open, these questions are refusals that give the reason. So is the question of 0059 about an unread CI state.
5. The known gaps in `harness/README.md` are updated.

**What does not change.** No decision becomes weaker. A merge into `main` that meets no new rule stays a question in every mode. Normal work passes, a merge by number into `dev` with green checks from the project, a subfolder or a linked worktree included.

**Delivery.** One packet, three files and its record, then verification. Five existing test lines become stricter (AC-10), so the CEO approves the merge into `main` himself (`CLAUDE.md` rule 4).

**Risk.** Low: a needless refusal in `auto`, for a rare `gh` command or a relative `cd` before a merge.

**Facts.** `docs/kanit/0060-probe.md`; `docs/kanit/0060-gh-source.md`: a built-in `gh` command wins over an alias, so known names are enough.

## 1. Intent
On 2026-12-26 the CEO approved starting this draft ("Taslağı başlat"). Interpretation: close the two gaps 0059 recorded. Success: a merge is judged by the pull request it really merges, or it is held; daily work is not slowed down.

## 2. Market summary (Product)
None: internal tooling.

## 3. Requirements (EARS)
"Ask" is subject to REQ-12.
- REQ-1 — If a folder in which a pull request merge may run does not belong to the project's repository, the guard shall ask for the CEO's approval.
- REQ-2 — If the guard cannot determine such a folder or its repository, it shall ask.
- REQ-3 — When a merge names no pull request after `merge`, and either another command stands before it in the call or a word stands between `pr` and `merge`, the guard shall ask.
- REQ-4 — While no check has reported yet in a repository with workflows, the guard shall refuse the merge from every folder of that repository.
- REQ-5 — When a command defines or imports a `gh` alias, the guard shall ask.
- REQ-6 — When the guard does not know a `gh` command name, or cannot tell which word is the name, it shall ask and name the word.
- REQ-7 — The guard shall keep every refusal and every question it gives today; a question may only become a refusal, by REQ-12.
- REQ-8 — The guard shall give no opinion on the daily commands of AC-5 and AC-9.
- REQ-9 — The guard shall not read the configuration of `gh`.
- REQ-10 — When a command runs `gh repo sync` or `gh pr update-branch`, the guard shall ask.
- REQ-11 — When a call changed the base of a pull request, the default repository of `gh` or a remote before a merge, the guard shall ask.
- REQ-12 — While the permission mode is not one the guard counts as proven to show the CEO's dialog, the guard shall refuse, with the same reason text, what this spec makes a question and a merge whose CI state is unread.

## 4. User experience
None: no screen. Texts: 7.3.

## 5. Acceptance criteria
Every row runs through `gb` of `guard.sh` in the modes `default` and `auto`, base `dev`, checks green, project root `P`, unless it says otherwise. `P` is `$R0`, `W` its linked worktree (`$WT`), `O` a separate clone (`$CL`), `P/sub` a new subfolder, all absolute paths. Results of `gb`:
- "asks": `ask` in `default`, `deny` in `auto`, both with the text of 7.3 (`has` reads the question, `errhas` the refusal);
- "is refused": `deny` in both; "stays a question": `ask` in both; "passes": `allow` in both.

Proof of AC-1 to AC-9, AC-12 and AC-15: rows in `guard.sh` named `0060 AC-<n>`; every row that asks is red first. "Red" means: the first commit holds only the test changes; `sh harness/test/guard.sh`, run in a detached worktree of that commit, reports the row as `FAIL`; its sha and `FAIL` lines are recorded in `docs/kanit/0060-teslim.md`. Every other proof is one plain command per call, with the sha or number typed in for `<base>` and `<pr>`: no loop, variable, glob or pipe.

- [ ] AC-1 — A merge in another repository asks. From `P`: `cd O && gh pr merge 5`; `pushd O; gh pr merge 5`; `(cd O && gh pr merge 5)`; `bash -c 'cd O && gh pr merge 5'`; `gh pr merge 5; cd O && gh pr merge 5`. With the session folder in `O` and the project root `P`: `gh pr merge 5`.
- [ ] AC-2 — An unreadable folder asks. From `P`, before `gh pr merge 5`: `cd "$D" &&`; `cd $(cat f) &&`; `cd &&`; `cd - &&`; `cd a b &&`; `cd sub &&`; `popd;`; `cd <missing folder> &&`; `GIT_DIR=O/.git`; `GIT_COMMON_DIR=O/.git`; `export GIT_DIR=O/.git;`; `env -C O`; `env -CO`; `env -iC O`; `env --chdir=O`; `sudo -D O`. Also `env -C O bash -c 'gh pr merge 5'` and `GIT_DIR=O/.git sh -c 'gh pr merge 5'`. `cd W && gh pr merge 5` asks when a stub `git` fails at `rev-parse`, and within 40 s when it hangs there.
- [ ] AC-3 — A merge whose target is not certain asks. Without a pull request: `gh pr merge --merge` after `cd W &&`, `git switch feat/y &&`, `git co feat/x &&`, `gh pr checkout 7 &&`, `gh pr co 7 &&` and `bash -c 'git switch feat/x' &&`; `git status && gh pr merge "" --merge`; `gh pr --squash 7 merge`. Alone, with the session folder in `P` or in `W`, `gh pr merge --merge` passes. With a number: `gh pr merge 5` after `gh pr edit 5 -B main &&`, `gh repo set-default o/r &&`, `git remote add github <url> &&` and `bash -c 'gh repo set-default o/r' &&`.
- [ ] AC-4 — With an empty check list and the repository as project root, `gh pr merge 5` is refused from a subfolder (red first) of a repository with `.github/workflows` and from its root; it passes from `P/sub`; from `P` it asks when the stub `git` hangs at `rev-parse --show-toplevel`.
- [ ] AC-5 — Daily folder use passes: `gh pr merge 5 --merge --match-head-commit abc` from `P`, `P/sub` and `W`; from `P`: `cd W && gh pr merge 5 --merge --match-head-commit abc`; `cd P/sub && gh pr merge 5`; `cd W && git status && gh pr merge 5`; `bash -c 'cd O'; gh pr merge 5`; `bash -c 'gh pr merge 5'`; `cd W && git status`; `cd O && gh pr view 5`; `cd "$D" && gh pr checks 5`; `gh pr checkout 7 && gh pr merge 5`.
- [ ] AC-6 — No decision becomes weaker. From `P`: `cd O && gh pr merge 5`, `cd W && gh pr merge 5` and `gh pr -t update-branch merge 5` with a red check are refused. With base `main`, `gh pr merge 5` and `cd W && gh pr merge 5` stay a question with the text `main'e giden PR birleştirme.`, and `cd O && gh pr merge 5` asks (in `auto` the refusal wins).
- [ ] AC-7 — `gh alias set mg 'pr merge'`, `gh alias set --clobber mg 'pr merge'`, `gh alias import f.yml`, `bash -c "gh alias set mg 'pr merge'"`, `gh repo sync`, `gh repo sync o/r --force` and `gh pr update-branch 5` ask; `gh alias list`, `gh alias delete mg` and `gh repo view` pass.
- [ ] AC-8 — `gh mg 5`, `gh pr mg 5`, `gh "$X" 5`, `gh mg --help`, `gh co 5`, `gh help`, `gh extension exec mg 5`, `time gh mg 5`, `cd W && gh mg 5` and `bash -c 'gh mg 5'` ask, and the reason of the first two names `"mg"`.
- [ ] AC-9 — Known commands pass: `gh <word> --help` for each word of the `gh` list in 7.2 except `release`, `auth`, `secret`, `ssh-key` and `gpg-key`, and `gh pr <word> --help` for each word of the `gh pr` list except `merge` and `update-branch`. Also passing: `gh`, `gh --version & echo x`, `gh --version # it's x`, `gh pr checks 5 --watch | tail -1`, `if gh pr checks 5; then echo x; fi`, `N=$(gh run list --limit 1)`, `echo gh mg 5`, `which gh jq`, `command -v gh jq`, `git commit -m "gh mg 5"`.
- [ ] AC-10 — Nothing is lost. `git diff --numstat <base> -- harness/test` lists only `guard.sh`, with 5 deleted lines. `git diff <base> -- harness/test/guard.sh` shows that they are these (lines of the 0059 branch at 096719e); of each only the result in `auto` changes, from `ask` to `deny`, red first:
  - unread CI state: 2205 (`0034 AC-4 (c)`), 3051, 3052 and 3053 (`0059 AC-1`: oversized; checks query fails; the same with base `main`). In `auto` the last two find the CI text with `errhas`; the refusal of 3053 does not name `main`;
  - UNKNOWN beside the `gh api` question: 1732 (`gh -X DELETE api repos/o/r/issues/1`), moved into the new block as one row per mode.

  `git grep -c envelope HEAD -- harness/guard.js` prints one less than `git grep -c envelope <base> -- harness/guard.js` (the CI line moves); the same pair with `refuse` does not get lower; `git grep -cF "closed(" HEAD -- harness/guard.js` prints at least 6. `sh harness/test/guard.sh` ends with `GUARD TESTS GREEN`, 0 failed and more than 5595 passed (the count with 0059). That no other row changes was only read (notes, section 5).
- [ ] AC-11 — The new rules bite. Five break cases, built like those of 0059 AC-3: every folder counted as the project's repository; the repository root not searched for workflows; the mark "target changed" never set; every `gh` name counted as known; `closed` asking in every mode. Each makes one named row of AC-1, AC-4, AC-3, AC-8 and, in `auto`, AC-1 give the wrong result, and fails if the text to replace is not found exactly once. Proof: the `guard.sh` output names the five cases, none failed.
- [ ] AC-12 — The guard and its tests stay away from the configuration of `gh`: `guard.js` contains neither `GH_CONFIG_DIR` nor `.config/gh` (a row too); with a stub `gh` that logs its arguments, `gh mg 5` and `gh alias set mg 'pr merge'` leave the log empty.
- [ ] AC-13 — `git diff --numstat <base> -- harness/README.md` prints 2 added and 1 deleted line; `git diff <base> -- harness/README.md` shows exactly the two edits of 7.4; `node harness/bin/lint.js` exits 0.
- [ ] AC-14 — `gh pr checks <pr>` shows the full check green on the head of the pull request, and `git diff --raw --no-renames <base>` lists only the Work packet files, `docs/kanit/0060-*`, `plans/0060-plan.md`, this spec, its `approvals/` record and moves of finished specs to `specs/done/` with the same blob, with no status `D` under `harness/` and nothing under `.github/workflows/`.
- [ ] AC-15 — Options do not hide the name. `gh -R o/r mg 5`, `gh --repo=o/r mg 5`, `gh --help mg`, `gh --version mg`, `gh pr --help mg 5`, `gh pr --version view mg 5` and `gh pr -t view mg 5` ask and name `"mg"`; `gh --foo mg pr view 5`, `gh -h pr view 5` and `gh --x=1 pr merge` ask and name the option. `gh --help`, `gh --version`, `gh pr --help`, `gh -R o/r pr view 5` and `gh pr -t x view 5` pass.

## 6. Architecture and technology decision
No new dependency. Reasons: notes, sections 4 and 5.
- **Folder.** (a) Follow `cd`; (b) ask at every `cd`; (c, chosen) ask unless every possible folder is in the project's repository: a numbered pull request is the same from all of them.
- **Same repository.** (a, chosen) The same shared git folder (probe); (b) the same origin address.
- **Alias.** (a, chosen) Known names; (b) expand `gh alias list`: reads the user's configuration; (c, chosen too) ask when an alias is made.
- **Mode.** (a) `envelope`: not proven to stop anything in `auto` (G-9); (b) `pathless`: hides the reason; (c, chosen) a one-line helper that keeps it.

```mermaid
%% Question: what does the guard add to its decision for a pull request merge?
flowchart TD
  M[gh pr merge] --> F{Every folder readable and in the project's repository?}
  F -->|no| A{{ask; in auto refuse}}
  F -->|yes| N{Target certain by REQ-3 and REQ-11?}
  N -->|no| A
  N -->|yes| T[today's rules and REQ-4]
```
Description: the new tests only add a hold. Text equivalent: REQ-1 to REQ-3 and REQ-11 hold the merge as REQ-12 says; otherwise today's decision plus REQ-4.

## 7. Data and API contract
Code texts are contracts of behavior; the engineer chooses names and exact form, except `closed`. In 7.1 and 7.2 "asks" and "question" mean: through `closed` (7.3). Behavior today: notes, section 1.

### 7.1 Folder and target (`harness/guard.js`)
**State of the call.** The state `st` (`:1622`) also carries the list of folders the command changed to, or "unknown", the mark "target changed" and whether a command was read (test 3). `judgeText` resets all three. `st` is copied flat, so the list is replaced, never mutated. `judgeWords` records in reading order, not while the quote-less text is read (`flatRead`):
- `cd`, `chdir`, `pushd` or `popd` where a command name stands (`atCommand`). Readable is only exactly one word after it, up to the next mark, that is literal (`litWord`) and an absolute path or `~/...` (`expand`); it is added. Everything else makes the list "unknown", which stays.
- An assignment `GIT_*=`, also after `export`: "unknown" for the commands after it.
- "Target changed": `gh pr edit` with `-B` or `--base` in any spelling `readArgs` knows, `gh repo set-default`, `git remote` with `add`, `rename`, `remove`, `rm` or `set-url`. Wherever `st` is restored (script text, `foreach`, end mark), this mark stays.

A script text restores the list. Inside it the list is "unknown" if test 2 below holds for the shell that runs it (`env -C O bash -c '...'`). Otherwise folders are only collected: a `cd` in `( ... )`, in `$(...)` or before `&` counts for the rest of the call.

**Test.** In `ghRules`, directly after the `-R` question (`:1864`) and so before the early returns, a merge adds the question FOLDER if one of these holds:
1. The list is "unknown".
2. In its own command a word before `gh` starts with `-` or is an assignment `GIT_*=`. Not while `flatRead`, where the `-c` of `bash -c` would count; text only that reading sees stays silent (G-45). `GIT_ENV` stays as it is.
3. No pull request is named after `merge` (an empty argument names none), and either any command was read before it in the call, in a substitution or script text too, or a word stands between `pr` and `merge` (`gh pr --squash 7 merge` merges 7).
4. "Target changed" is set.
5. The session folder or a listed folder is not in the project's repository. Project root: `CLAUDE_PROJECT_DIR`, else the session folder, as in Push 3 (`:1728`). The real path of the root needs no lookup. For any other, `git rev-parse --git-common-dir` runs through `qgit` in that folder and in the root; each answer (relative or absolute, probe P-6) is resolved against its folder and compared by real path. A lookup that fails, is late or finds no repository counts as "not in it".

Checks and base are still looked up in the session folder (`:1872`, `:1876`).

**Workflows.** The refusal for an empty check list (`:1874`) also looks for `.github/workflows` in the root of the session folder's working tree: `git rev-parse --show-toplevel` through `qgit`, only when the check list is empty and the session folder has none. If `git` answers with an error (no repository), the result is the one of today; if it did not run or was late (`rc` -1), the merge asks with FOLDER.

### 7.2 Alias, unknown names, moving `main` (`harness/guard.js`)
- `GH_GUARDED` gets `alias` with `set` and `import`; such a call asks with ALIAS.
- `sync` joins the `repo` words of `GH_GUARDED`, and `:1881` uses `GH_GUARDED.get("repo")`, so the list exists once. Every `gh repo sync`, with or without `--force`, also asks with SYNC: it moves a branch, and that can be `main` (source).
- `update-branch` joins the `pr` words and asks with BRANCH: it merges the base into the head, and the head of a `main` -> `dev` pull request is `main`. `merge` is looked for first, so no merge is read as `update-branch` (AC-6).
- **Command word.** `gh` finds a name behind options, and an option it does not know swallows the next word (source). The guard reads the raw words, `-R` included, from the left in the same way: an option with `=`, a short option longer than two characters, `--help` and, before the first name only, `--version` are skipped alone, every other option together with the next word. The first word left is the name; after `pr` the reading goes on for the name below it. `ghSub` stays as it is.
- **Ambiguous.** Before the first name only `--help`, `--version`, `-R`, `--repo`, `--repo=` and `-R<value>` are certain; any other asks with UNKNOWN and is named. Below `pr` it does not: `gh pr -t x view 5` passes today (`guard.sh:2081`).
- **Unknown.** A name that is not literal or not in its list asks with UNKNOWN; `--help` and `--version` excuse nothing. A call without a name and without an ambiguous option has no opinion.
- The name test runs only where `gh` stands as a command name (`atCommand`), on the words of its own command (`run(own)`, not `run(after)`), not while `flatRead`, and not after `command` with `-v` or `-V`.

```names
gh: a11y accessibility actions alias api at attestation auth browse cache codespace completion config cs discussion event gist gpg-key issue label org pr project release repo rs ruleset run search secret ssh-key status variable version workflow
gh pr: checkout checks close co comment create diff edit list lock ls merge new ready reopen revert review status unlock update-branch view
```
The lists (source gh v2.108.0) are one constant. Every other name asks, on purpose (notes, section 5).

### 7.3 Question texts and mode
Beside `pathless` (`:1335`) stands `const closed = (why) => note(modeAsks ? "ask" : "deny", why);`: a question in the modes of `modeAsks` (`default`, `plan`, `acceptEdits` or none given), a refusal with the same text in every other, `auto` included. Everything in this table goes through it.

| Name | Text |
|---|---|
| FOLDER | `PR birleştirmenin deposu, klasörü ya da hedefi kesin değil (fail closed): tek başına, projenin klasöründen, PR numarasıyla çalıştır.` |
| ALIAS | `gh takma adı (alias) tanımlama: birleştirme kuralını gizleyebilir.` |
| BRANCH | `PR dalını güncelleme: PR'ın dalı main olabilir.` |
| UNKNOWN | `tanınmayan gh komutu (<word>): takma ad ya da eklenti olabilir, ne çalıştırdığı okunamadı (fail closed).` |
| SYNC | `depo yönetimi.` (today's text) |
| CI | the line of 0059, `PR'ın CI durumu okunamadı (fail closed): ...`; text and condition unchanged |

Older questions stay on `envelope` (merge into `main`, unknown base, `-R`, the other words of `GH_GUARDED`): a session must still be able to make the merge the CEO approved (G-9 remains). The README sentence of 0059 ("`auto` modda ret") becomes true unedited.

`<word>` goes through `quote`. After FOLDER the agent runs the merge once more, alone, from the project folder, with the number; for another repository it stops and gives the CEO number and repository. An alias is written out in full. After ALIAS, BRANCH, SYNC or UNKNOWN for a real `gh` command it stops and gives the CEO the command; the next signed spec that unlocks `harness/guard.js` adds a missing word.

### 7.4 `harness/README.md`
Table "Bilinen boşluklar". In row G-31, `push sorguları çağrının dizinini kullanır)` becomes `push sorguları çağrının dizinini kullanır; PR birleştirme için bkz. G-45)`. Directly after row G-44 this line is added:

```texts
| G-45 | Kaynak: spec 0060. `default`, `plan` ve `acceptEdits` kipinde sorar, öbür kiplerde (`auto`) aynı metinle reddeder: başka bir deponun (projenin ikinci klonu da) ya da okunamayan bir klasörde çalışabilecek `gh pr merge` (göreli `cd`, `GIT_*=`, `gh` önünde seçenek); önünde başka komut (ya da `pr` ile `merge` arasında sözcük) olup sonunda PR belirtmeyen birleştirme; aynı çağrıda PR tabanı, varsayılan depo ya da uzak depo değiştikten sonra birleştirme; CI durumu okunamayan birleştirme; `gh alias set`, `gh alias import`, `gh repo sync`, `gh pr update-branch`; tanınmayan `gh` ve `gh pr` komutları (takma ad, eklenti). Öbür `gh` soruları G-9'daki gibidir. Hâlâ sessiz: `eval`, `builtin` ya da bir betik dosyası içindeki `cd`; döngünün önceki turunda ya da işlevde (`function f { cd ...; }`) değişen klasör; `\eval '...'`, `bash -c "$(cat f)"` ya da dördüncü iç kabuk metnindeki klasör ve takma ad; `upstream` ya da `github` adlı uzak depo (`gh` onu `origin`'den önce seçer); kabuk takma adı ve işlevi; büyük harfle `GH`; `xargs`, `timeout` ya da değer alan bir sarmalayıcı seçeneği (`env -C O`, `sudo -u x`) arkasındaki `gh` takma adı; `pr` dışındaki bir grubun altına kurulmuş takma ad (`gh issue mg`); `gh` ayar dosyasının elle düzenlenmesi (takma ad çağrılınca yakalanır). | Yalnız metin kuralı; kararlı bir ajanı durdurmaz. |
```

## 8. Threat model and security
- Trust boundary: an agent's command text decides whether a merge passes unseen or reaches the CEO. The threat is a mistake, not an attacker.
- The new lookups are read-only `git rev-parse` calls through `qgit` in a folder the command names, as for push with `-C` today; their output never reaches a reason, which shows at most 200 characters of one word of the command (`quote`).
- Credentials: REQ-9. Tests use a stub `gh` and a temporary home.
- Residual risk (LOW): the open forms of G-45; the older questions in `auto` (G-9); the lists follow v2.108.0; the installed `gh` version and its aliases were not checked (A-07).

Sensitive area: merge gate (integrity). No personal data.
Pre-checks: Token lifetime: none, no token | Idempotency: none, the guard only reads | Tenant isolation: none, no tenant data | Dev and prod secrets separate: none, no secret | Rollback: section 10.

## 9. Test and evidence plan
All new rows stand in one added block before the closing summary of `guard.sh`, after the block of 0059; outside it only the five lines of AC-10 change. New `t` calls are indented (`site-data.js --check` counts those at the line start).

Integration, full profile: AC-1 to AC-12, AC-15. Static, quick: AC-13. CI: AC-14.

## 10. Deployment and disaster recovery
No server, no diagram; the normal branch path. It takes effect in a checkout once updated, in linked projects at once. If another test line would have to change, the engineer stops: spec gap. The merge into `main` and a rollback (revert the merge commit) change test lines, so the CEO decides both; no data is touched.

## 11. Legal and compliance
None: no new software, licence, personal data or store.

## 12. Task list (atomic)
- F1-T1 (AC-1 to AC-13, AC-15): `guard.sh` first, then the guard and the README.
- F2-T1 (all): [`qa-engineer` and `appsec` in parallel], then `internal-auditor`, `quality-office`.

## Work packets
Two waves, not split: the files share one behavior.

| Task | Read (sections / AC ids) | Files touched | Unit | Depends on |
|---|---|---|---|---|
| F1-T1 | 5, 7 to 10; `.claude/skills/qa-verification/refs/test-speeds.md` TST-8 to TST-10 | `harness/guard.js`, `harness/test/guard.sh`, `harness/README.md`, `docs/kanit/0060-teslim.md` | node-engineer | none (0059 on `main`) |
| F2-T1 | 5, 8, 9 | `docs/kanit/0060-*`, `plans/0060-plan.md` (by a unit that can write) | qa-engineer | F1-T1 |

## 13. Out of scope
- The forms G-45 lists as still silent, `gh api` (its own rule asks for writes), merges by script file, the mode of the older questions (G-9).
- Following `cd` for push, `git merge`, `git commit` and relative writer targets (G-31, G-8); `gh pr checkout` before a push.
- Where the lookups for checks and base run; workflows, settings.

## 14. Open questions and Spec critic findings
Open questions for the CEO: none. Not run: the real `gh`, and `GIT_DIR=` or `env -C` before `gh` (AC-2).
Gates (`docs/kanit/0060-gates-r1.md`): round 2 done, no HIGH; `appsec` reads REQ-12 and `closed` only in the code review.

---
## Signature record (CEO only)
Approved by / on:

## Assumptions (for the end-of-job report)
All Type 3. Held too, so refused in `auto`:
- a merge when the session stands in another repository (`CLAUDE.md` rule 4) or in a second clone of the project;
- a merge from another folder when the project root is not a git repository;
- a merge after a relative `cd`, or a `cd` elsewhere inside `$(...)`;
- every name and option 7.2 leaves out, `gh -X GET api` included, and every `gh repo sync`.

## Scorecard (end of job)
| Measure | Value |
|---|---|
| Spec revisions | |
| Fix rounds | |
| Findings: real / noise / deferred | |
| Regressions | |
| Escaped defects | |
| Tokens used | |
