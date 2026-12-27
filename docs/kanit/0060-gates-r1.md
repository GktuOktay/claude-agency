# 0060 - gates before signature, round 1 (2026-12-26)

Draft: `specs/draft/0060-merge-guard-folder-and-alias.md`. Written by `business-analyst` from the fold list, verdicts and severities the main session passed on; the gate reports themselves were not passed on. The draft is untracked, so it has no head of its own: all three gates read the draft of 25,231 bytes on `main` 2d96668. The line numbers of the draft are those of `main` at 2d96668.

| Gate | Verdict | Findings | Head |
|---|---|---|---|
| `spec-critic` | PASS | SC-1 to SC-8 | 2d96668 |
| `appsec` | PASS WITH FINDINGS | S-01 to S-09 | 2d96668; it ran the guard of `.claude/worktrees/0059-delivery` at 096719e |
| `architecture-board` | CONDITIONAL APPROVE | A-01 to A-07 | 2d96668 |

24 findings: 0 HIGH+, 5 MEDIUM, 14 LOW, 5 INFO.

| Id | Severity | What | Changed, or accepted why |
|---|---|---|---|
| A-01 | MEDIUM | No way out when a refused name is a real `gh` command | 7.3: the agent stops, the next signed spec adds the word |
| A-02 | LOW | The special restore for `$(...)` is not worth its cost; relative paths too | 7.1; pass row and break case removed (AC-5, AC-11); a relative `cd` asks (AC-2, Assumptions) |
| A-03 | LOW | The folder list must be replaced, not mutated | 7.1; pass row in AC-5 |
| A-04 | LOW | A hanging `git` was not tested; slow `gh` uses up the `git` deadline | AC-2, AC-4; 7.1, Workflows |
| A-05, SC-6 | LOW | A project root that is not a git repository | Assumptions |
| A-06 | LOW | The `repo` word list stood twice | 7.2 |
| A-07 | INFO | The installed `gh` version and existing aliases were not checked | Section 8, residual risk; blocks nothing |
| S-01 | MEDIUM | `gh pr update-branch` can move `main` | REQ-10, 7.2, 7.3 (BRANCH), AC-7, AC-9; AC-6 keeps a merge read as a merge |
| S-02 | MEDIUM | The same call can change base, default repository or remote before the merge | REQ-11, 6, 7.1 (mark, test 4), AC-3, AC-11 |
| S-03 | MEDIUM | The list of branch switches before a merge without a number has gaps | REQ-3, 7.1 (test 3), AC-3: any earlier command asks |
| S-04 | LOW | Folder options in clusters, `sudo -D`, other `GIT_` variables | 7.1 (test 2), AC-2 |
| S-05 | LOW | `GIT_*=` set earlier in the call | 7.1, AC-2; phrase removed from G-45 |
| S-06 | LOW | `--version` below `pr` swallows the next word | 7.2, AC-15 |
| S-07 | LOW | Forms that stay silent were not listed | 7.4, G-45 |
| S-08 | INFO | An empty argument is not a number | 7.1 (test 3), AC-3 |
| S-09 | INFO | Forms that stay silent were not listed | 7.4, G-45 |
| S-10 | MEDIUM | `gh pr --squash 7 merge` is judged by the current branch's pull request while `gh` merges 7 (source: `business-analyst`'s consistency read, after round 1; not in the count above) | REQ-3, 6 (diagram), 7.1 (test 3), AC-3, G-45 |
| SC-1 | MEDIUM | `command -v gh jq` would ask | 7.2, AC-9 |
| SC-2 | LOW | `env -C O bash -c '...'` and `GIT_DIR=... sh -c '...'` | 7.1 (state of the call), AC-2: closed, not listed as a gap |
| SC-3 | LOW | Unnamed options before the first name ask | Assumptions |
| SC-4 | LOW | "The list" was ambiguous | 7.1, Workflows |
| SC-5 | LOW | Which list goes with which `--help` form | AC-9 |
| SC-7 | INFO | How the red commit is run and where its lines go | Section 5, Proof |
| SC-8 | INFO | `--name-status` does not show an unchanged move | AC-14 |

Added by the author while folding, not asked for by a gate:
- Test 2 of 7.1 is off while the quote-less text is read; otherwise the `-c` of `bash -c 'gh pr merge 5'` would make every such merge ask (pass row in AC-5). Cost, by reading: a text that only the quote-less reading sees stays silent, as it is today: `\eval 'env -C O gh pr merge 5'`, `xargs fish -c 'env -C O gh pr merge 5'`, a fourth nested `bash -c`. `scriptsOf` skips an escaped `eval`, a shell outside `SHELL_WORDS` and level 3 and deeper. Now listed in G-45.
- `merge` is looked for before `update-branch`. By reading, no hole: `ghSub` stops at the first word that follows no option, so `gh pr update-branch merge` stays an `update-branch`.
- `CDPATH` left G-45: a relative `cd` now asks, and an absolute one does not use it.
- The FOLDER text now covers a changed target and says to run the merge alone.

## Consistency read after the folds

| Contradiction | Edit |
|---|---|
| Section 10 let an existing test expectation change; AC-10 and the Summary allow added lines only | Section 10: no existing line changes, else stop |
| The diagram and its text said "today's rules only"; REQ-4 adds a refusal in subfolders | Section 6 names REQ-4 |
| 7.2: an ambiguous option asks, but a call without a name has no opinion (`gh -h`) | 7.2: no opinion only without such an option |
| G-45 did not list what test 2 and the name test miss in the quote-less reading | 7.1 (test 2), 7.4 |
| Section 14 said "passed"; one verdict is conditional | Section 14: "done" |

Found in this read, now folded as S-10: `gh pr --squash 7 merge`. By the option rule of `gh` (`docs/kanit/0060-gh-source.md`, section 4) this merges pull request 7, an inference that was not run. The guard looks for the number only after `merge` (`guard.js:1844`), finds none and judges the pull request of the current branch. Run alone, it passes if that one is green and goes to `dev`, even if 7 goes to `main`. It is so today; test 3 of 7.1 now asks. `gh pr -t x merge 5` (`guard.sh:2099`) names a pull request after `merge` and still passes.

## `appsec` round 2 (2026-12-26)

Head: the draft of 25,587 bytes, sha12 a34b0f8c0cc3. By reading only: the live guard refused the stub run. Verdict: PASS WITH FINDINGS. S-01 to S-10 closed. Verdict and findings as passed on by the main session.

| Id | Severity | What | Changed, or left open why |
|---|---|---|---|
| S-11 | LOW | 7.2 called every option with `=` before the first name certain; `gh --admin=true pr merge 5` hides the whole merge rule today and must ask | 7.2 (Ambiguous): of the options with `=` only `--repo=` is certain; AC-15: `gh --x=1 pr merge` asks |
| S-12 | INFO | The G-45 example `xargs fish -c '...'` | 7.4: replaced by `bash -c "$(cat f)"` |
| S-13 | INFO | `harness/README.md:392` (G-43, item 8; line 391 on `main` at 2d96668) lists `gh -t x pr merge 5` as still silent, which is stale after 0060 | Not folded: for the next README edit |

The draft after these folds has 25,598 bytes. `gh --repo=o/r mg 5` (AC-15) still asks and names `"mg"`: `--repo=` stays certain. The reading rule of 7.2 (Command word) still skips an option with `=` alone; that finds the name and calls nothing certain.

By reading (`guard.js:1929`, `:1960`), `fish` is not in `SHELL_WORDS`, so the folder in `xargs fish -c 'env -C O gh pr merge 5'` stays silent, as noted above under "Added by the author"; since S-12, G-45 no longer names that form.

## Change after the gates: questions become refusals in `auto` (2026-12-26)

Source: 0059 `appsec` S-01 (LOW, head 096719e), passed on with a decision of the main session. It came after `appsec` round 2; `spec-critic` round 2 (below) has read it, `appsec` reads it only in the code review.

The draft said its questions are "a refusal in `auto` mode", while 7.3 sent them through `envelope`, which asks in every mode; that this stops anything in `auto` is not proven (G-9; `docs/kanit/0004-t1.md`, B-1).

| What | Where |
|---|---|
| New requirement: refuse, with the reason text, in every mode not proven to show the dialog | REQ-12; REQ-7 allows a question to become a refusal |
| Helper `closed` for FOLDER, ALIAS, BRANCH, UNKNOWN, `gh repo sync` and the CI line of 0059; older questions stay on `envelope` | 7.3 |
| "Asks" is `ask` in `default` and `deny` in `auto`, with the same text | Section 5 |
| Five existing rows become stricter in `auto`: four by the CI line, one (`gh -X DELETE api ...`) by UNKNOWN | AC-10; reasons in `docs/kanit/0060-notes.md`, section 5 |
| Fifth break case: the helper asking in every mode | AC-11 |
| The changed test lines send the merge into `main` to the CEO | Summary, section 10 |
| Text only: G-45, Risk, Assumptions, section 6 (Mode); row G-31 is now given as a replacement inside the row, with the same result | 7.4, AC-13 |

Moved to the notes for space, no rule dropped: today's behavior, the reasons for names left out, the order in which `gh` picks a remote.

## `spec-critic` round 2 (2026-12-26)

Head: the draft of 25,542 bytes, sha12 4355c86a1ec6. By reading. Verdict: PASS. Verdict and findings as passed on by the main session. All six findings are folded.

| Id | Severity | What | Changed |
|---|---|---|---|
| SC2-1 | LOW | "A merge into `main` stays a question in every mode" was too broad: a new rule refuses it in `auto` | Summary |
| SC2-2 | LOW | "Within the hook run" was no measurable limit | AC-2: 40 s, the suite's limit (`guard.sh:2199`) |
| SC2-3 | LOW | Project root and folders of the rows were not fixed | AC-4 |
| SC2-4 | LOW | The state did not carry whether a command was read before the merge | 7.1 (state of the call) |
| SC2-5 | LOW | F1-T1 did not name section 10 and the delivery record | Work packets; Summary (Delivery) |
| SC2-6 | LOW | The gate status was out of date | Section 14 |

Confirmed by the gate:
- The five changed rows of AC-10 are complete, by reading.
- A merge into `main` that the CEO approved and the daily merge into `dev` still work in `auto`.

## Existing rows of `guard.sh`

Superseded for five rows by the part above. By reading at 2d96668 (without 0059), not by a run: no row changes its result. No row holds `update-branch`, a merge without a number, name or URL, or an option or `GIT_*=` before `gh pr merge` in the same command. The rows with `env GH_REPO=o/r gh pr merge 5` (`:2135`, `:2144`, `:2155`) have no option before `gh`; the merges inside `git submodule foreach` (`:2304` to `:2308`) keep their question.
