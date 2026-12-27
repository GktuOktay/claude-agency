# Spec 0060 - folds

Folds only add; on conflict the signed spec wins.

Read from `docs/kanit/0060-appsec.md` and `docs/kanit/0060-qa.md`, gate round 1, head `9bfa05e1e8e7529c2210fd47d6c6432f26d683dd`. `P`, `O`, "asks" and "is refused" as in section 5 of the spec.

## Tightened in this delivery

Fold: SEC-01, SEC-06 — docs/kanit/0060-appsec.md — LOW, INFO: the cap on script reads counts with the key of `<base>` (without the new marks), and a folder already in the list is not added again. No refusal of `<base>` becomes a question because of the cap; the script bodies SEC-03 adds are no exception. Only the count changes: a cached result still depends on the folder list and the marks. Row: with a red check, 32 times `cd P/sub; dash -c 'make';` and then `dash -c 'gh pr merge 5'` is refused — REQ-7, AC-6

Fold: SEC-02, QA-01 — docs/kanit/0060-appsec.md, docs/kanit/0060-qa.md — LOW: `GIT_*=` and `GIT_*+=` after `declare`, `typeset` or `readonly` (options such as `-x` and `-gx` included) count as after `export`; a later `gh pr merge 5` asks — section 7.1, AC-2

Fold: SEC-03 — docs/kanit/0060-appsec.md — LOW: a shell behind a wrapper option that is fed by a heredoc or `<<<` has its body read, with the folder list "unknown": `env -C O bash <<< 'gh pr merge 5'` and its heredoc form ask, and are refused with a red check — section 7.1 (script text, test 2), AC-2, AC-6

Fold: SEC-05 — docs/kanit/0060-appsec.md — INFO: `<symlink>/..` in a readable `cd` is resolved as the shell does: `cd O/linkw/.. && gh pr merge 5`, where `O/linkw` links into a worktree of the project, asks — REQ-1, AC-1

Fold: SEC-07 — docs/kanit/0060-appsec.md — INFO: `quote` escapes everything outside printable ASCII (U+0085, U+009B, U+202E and U+2028 included); Turkish letters stay readable where today's reasons show them. The limit of 200 characters holds after escaping — sections 7.3 and 8

Fold: QA-02 — docs/kanit/0060-qa.md — LOW: after a `#` mark there is no name test and no folder tracking; a merge behind `#` is judged as before. This ends with the comment: on the next line both run again, so a comment line followed by `cd O && gh pr merge 5` or by `gh mg 5` still asks. Passing rows: `gh pr view 5 # gh cli is slow`; the line `# cd /tmp` followed by the line `gh pr merge 5 --merge` — REQ-8, AC-1, AC-5, AC-8, AC-9

Fold: QA-03 — docs/kanit/0060-qa.md — LOW: one row each, all asking: `git remote rename x github; gh pr merge 5`, `chdir O && gh pr merge 5`, `git switch feat/y & gh pr merge --merge` — section 7.1, AC-1, AC-3

Red first (section 5) for the rows above that ask or are refused: they come after the first commit, so each is shown as `FAIL` with the `guard.js` of 9bfa05e, those of QA-03 with the one of `<base>`; recorded in `docs/kanit/0060-teslim.md`. All new rows stand in the block of 0060 (AC-10).

## Open, for the next signed spec that unlocks `harness/README.md`

Fold: SEC-04 — docs/kanit/0060-appsec.md — LOW, open: row G-45 does not name every silent route. Its text is signed (7.4, AC-13), so it stays as it is in this delivery. The class to name there: a wrapper or shell prefix the guard does not know, before `cd`, `git remote` or a `gh` alias (examples: `noglob cd O`, `caffeinate gh mg 5`, `... | xargs git remote`). Outside that class, to be named beside it: an option formed at run time, `gh pr --"$X" mg view 5` — section 7.4, section 8 (residual risk)

- These routes were silent before 0060 too; until then nobody may read G-45 as the full list.

## No action

Fold: QA-04 — docs/kanit/0060-qa.md — INFO: harmless variables such as `GIT_PAGER=` hold a later merge too; the spec says `GIT_*=`, nothing tightens — section 7.1

Fold: QA-05 — docs/kanit/0060-qa.md — INFO: carrying the mark "a command was read" out of a script text is redundant and harmless; nothing tightens — section 7.1

## Findings

CRITICAL 0, HIGH 0, MEDIUM 0, LOW 6 (SEC-01, SEC-02 = QA-01, SEC-03, SEC-04, QA-02, QA-03), INFO 5 (SEC-05, SEC-06, SEC-07, QA-04, QA-05). SEC-04 stays open after this delivery; the tightened ones are closed only when gate round 2 confirms them on the new head.

## Accepted residual risk after gate round 2

Read from `docs/kanit/0060-appsec.md` and `docs/kanit/0060-qa.md`, gate round 2, and `docs/kanit/0060-audit.md`, round 1, all on head `0ad05b10a5b0c9c088ab7b0a6d1486238a6dd43a`. Results are written `default`/`auto`; `<base>` is `c8c7e738ce03b5284371419b80ddba63b671135b`.

Decision: 6 LOW are open after round 2. More than 3 go to the CEO (`.claude/rules/routing.md`, Fix rounds). Asked whether they are accepted as residual risk, the CEO answered "Kabul, devam et" on 2026-12-27; the main session passed the answer on for this record.

These entries accept risk. They loosen no criterion and do not change the spec.

Accepted: SEC-08 — docs/kanit/0060-appsec.md, docs/kanit/0060-audit.md — LOW — REQ-7, AC-6, fold SEC-01 above
- REQ-7 is partly unmet: in rare inputs a refusal of `<base>` becomes a question. The sentence "No decision becomes weaker" in the Summary of the spec is not true for these inputs.
- The fold SEC-01 above is not fully met either. Its test row passes, but the third input below breaks its general sentence on the cap.
- Every signed criterion still passes as measured, except AC-14, which waits for CI.
- Inputs, all with a red check; `<base>` gives deny/deny for each:
  - `env -C O bash <<< 'export GH_HOST=h.example'; gh pr merge 5`: now ask/ask.
  - `env -u A bash <<< 'export GH_REPO=$x'; gh pr merge 5`, the same with `sudo -u x`: now ask/ask.
  - 34 times `env -C O bash <<< 'GH_REPO=a/b<n>'; dash -c 'make';` and then `dash -c 'gh pr merge 5'`: now ask/deny.
- The first two forms are questions in `auto` too, where a question is not proven to stop the command (G-9).
- Comparison with `<base>`: a regression, the only one known, brought in by the fix for SEC-03. No tried input became silent. The form without a wrapper (`bash <<< ...`) was a question in `<base>` too.

Accepted: SEC-11 = QA-08 — docs/kanit/0060-appsec.md, docs/kanit/0060-qa.md, docs/kanit/0060-audit.md — LOW (`appsec` LOW, QA INFO; the higher rating wins) — REQ-1, REQ-2, section 7.1
- Silent: `f() { local -x GIT_DIR=O/.git; gh pr merge 5; }; f`, `A+=1 cd O && gh pr merge 5` and `A+=1 gh mg 5`. QA-08 covers only the `local -x` form.
- Comparison with `<base>`: no regression, allow/allow in both.

Accepted: SEC-04 — docs/kanit/0060-appsec.md, docs/kanit/0060-qa.md, docs/kanit/0060-audit.md — LOW — section 7.4, AC-13, section 8 (residual risk)
- Row G-45 in `harness/README.md` does not name every silent route; the class and the examples stand in the fold SEC-04 above. The text is signed.
- Comparison with `<base>`: no regression, these routes were silent there too.

Accepted: QA-02 (remainder) — docs/kanit/0060-qa.md, docs/kanit/0060-audit.md — LOW — REQ-8, AC-9, fold QA-02 above
- The three rows of the fold hold, but the code ends the comment at the first separator (`;`, `|`, `&&`) and not at the end of the line. False alarms remain, ask/deny: `true # x; gh is slow`, `true # x | gh is slow`, the line `# build && gh later` followed by `make`, the line `true # x; cd /tmp` followed by `gh pr merge 5 --merge`.
- With a line continuation anywhere in the command the comment rule does not run at all (Ruling in `docs/kanit/0060-teslim.md`).
- `appsec` calls QA-02 closed, QA calls it partly closed; the audit sides with QA.
- Comparison with `<base>`: stricter, allow there. The direction is safe.

Accepted: QA-06 = SEC-09 — docs/kanit/0060-qa.md, docs/kanit/0060-appsec.md, docs/kanit/0060-audit.md — LOW (QA LOW, `appsec` INFO; the higher rating wins) — REQ-1, REQ-6, AC-1, AC-2, AC-8, fold QA-02 above
- A `#` that starts no comment can be taken for one, and a merge after it is silent: `echo a<CR>#b & cd O && gh pr merge 5` (`<CR>` is U+000D), `echo a<CR>#b & gh mg 5`, and the line `(( 1 # 2 )) & cd O` followed by the line `gh pr merge 5`.
- For the CR form in bash the reports differ: QA saw the `cd` run, `appsec` calls its output unclear, the audit did not try it.
- Comparison with `<base>`: no regression, allow/allow in both. It is one against the head of round 1, which gave ask/deny.

Accepted: QA-07 — docs/kanit/0060-qa.md, docs/kanit/0060-audit.md — LOW — AC-1, AC-8, fold QA-02 above
- Two safety limits of the comment rule have no test: only a real `#` mark counts (not every `&` or `)`), and the rule does not run with a line continuation. With either one broken the suite stays green, while `true & cd O && gh pr merge 5` and `true & gh mg 5`, or `echo a \` followed by the line `# b & cd O && gh pr merge 5`, become silent.
- Comparison with `<base>`: the comment rule is new in this delivery. Today's code holds all three inputs; only the tests are missing.

INFO, open, no action in this delivery:
- SEC-10 — docs/kanit/0060-appsec.md: time grows with the square of the number of words, 20,000 words take 0.75 s (0.15 s on the head of round 1; `<base>` not measured); what happens when the hook runs out of time was not tried — section 7.1
- QA-04 — docs/kanit/0060-qa.md: harmless `GIT_*=` variables hold a later merge too, as recorded above — section 7.1
- QA-05 — docs/kanit/0060-qa.md: the mark "a command was read" carried out of a script text is redundant, as recorded above — section 7.1

Follow-up: SEC-08, SEC-11, QA-02 (remainder), QA-06, QA-07 and the README text of SEC-04 go into the next signed spec that opens `harness/guard.js`. For SEC-04 its `Unlocks:` must name `harness/README.md` too.

AUD-1 (LOW) and AUD-2 (INFO) of `docs/kanit/0060-audit.md` are closed in `docs/kanit/0060-teslim.md` and are not residual risk.

Open after round 2: CRITICAL 0, HIGH 0, MEDIUM 0, LOW 6 (SEC-04, SEC-08, SEC-11 = QA-08, QA-02 remainder, QA-06 = SEC-09, QA-07), INFO 3 (SEC-10, QA-04, QA-05).
