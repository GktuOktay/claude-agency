# Spec 0064 - internal audit, round 1

findings[]: 5 total (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2, INFO 2). All five concern records; no code change is needed. The two known gate INFOs (Q-8 = S-23, S-25) are handled in A-2 and A-3 and not counted again.

```
Spec: 0064
Gate: internal-auditor
Round: 1
Head: 587ef497fbfce5776d0751f63bc0f38042ee7306
Verdict: FIX REQUIRED (records only; the code is clean on this head)
Open findings: 5
```

## Evidence I took myself
- **PR and CI:** PR 180 is open into `dev` with head 587ef49. `dev` on the remote is still ce99a7c. Run 52250825776 has headSha 587ef49 and all four jobs are success.
- **CI log:** it has the `ok` PB-1 line. All 38 lines with `0064 AC-3` or `0064 AC-4` are `ok` (13 + 25). `TOOLS TESTS GREEN: 161 passed, 0 failed`.
- **Local AC-5 log:** it ends `CHECK GREEN (full)`, `check exit 0`. The built commit 3e24c319148f1cbe643e3ee72bf5130aa266fc6f has the subject `Publish 587ef49...` and the parent 22c0037, which is still the public `main`. So this evidence belongs to this head.
- **Lint, run by me in the worktree:** `LINT GREEN: 106 ok, 0 failed`, no `index-budget` WARN. The one WARN, `fixture-sanitized`, was there before.
- **Not rerun by me:** the full suites and QA's 50 broken versions of `publish.sh`; I rely on the QA report for those.

## 1. Does the diff match the spec?

| AC | Test / evidence | Status |
|---|---|---|
| AC-1 | `check.yml` diff read line by line; it equals section 7 | proven |
| AC-2 | CI run above | proven on 587ef49; needed again on the final PR head |
| AC-3, AC-4 | `tools.sh` rows in CI, plus my reading of `publish.sh` | proven |
| AC-5 | local log above; README links from the QA report | proven |
| AC-6 | `CLAUDE.md` line identical to the spec's line, one line added; `lint.js` two lines; lint run | proven |
| AC-7 | four lines changed; the `site-data.js` result is from the QA report | proven |
| AC-8, AC-9 | after the merge | open by design |

- **Scope:** every code file is in `Unlocks:` or the F1-T1 row. The one path outside is the move of spec 0060 from `active` to `done` (A-4).
- **Extras:** none in the code. The added guards in `publish.sh` come from folds S-19, S-20, S-21 and S-23.

## 2. Tests, secrets, personal data
- `harness/test/tools.sh`: 81 lines added, 0 removed. No other test file is touched, and no 0064 row is skipped.
- The SKIPs in CI are three Linux rows that need `sandbox-exec`. The local run has one file-system SKIP. None is a 0064 row.
- I scanned the added lines of all six commits for common token formats, private keys, home paths and email addresses. The only hits are the fixed no-reply identity, `t@example.invalid`, and a `/Users/...` placeholder in a report.

## 3. Rules and lane
- **Signature order:** the signature file is dated 2026-12-28 09:47:30. The re-signed spec was committed at 09:48:11 and the fix at 10:00:17. I did not check the signature's validity (yours).
- **Rounds:** both code gates used their two rounds. No HIGH+ is open, so a third round is not allowed and Q-8 must not be fixed in code now.
- **Folds:** all six only tighten; none changes scope. They were committed before the fix.
- **Not provable from files:** who wrote the folds file. All commits carry the same git identity and the file names no author.

## 4. AC-8 and AC-9 after the merge
The spec says so in section 9 ("after merge"), section 10 and packet F2-T1. This is acceptable, because both describe the state after the switch, and S2 and S3 stop the switch if CI is red. Two conditions:
- Report 0064 as "7 of 9 criteria proven" until `docs/kanit/0064-switch.md` exists and `qa-engineer` has re-read it. The closing audit comes before the switch, so it cannot call the spec done.
- Keep the spec in `specs/active/` until then.

## Findings

| # | Severity | Place | Finding | Triage | Action |
|---|---|---|---|---|---|
| A-1 | MEDIUM | `docs/kanit/0064-qa.md`, `docs/kanit/0064-appsec.md` | On 587ef49 both files hold only round 1, on the old head 4c748d7, and QA's verdict there is `fail` with 1 HIGH. QA round 2 is uncommitted (97 lines). AppSec round 2 is in no file I found, so I could not verify its pass. Merged like this, `main` would record a failed, void chain. | real | Commit QA round 2 and append the full AppSec round 2 report before the merge. |
| A-2 | LOW | `docs/kanit/0064-folds.md` | Findings still open after round 2 are not recorded as accepted residual risk, as `routing.md` requires: Q-8 = S-23 and S-25. Q-5, Q-6 and Q-7 (INFO, action "none") have no entry either. Line 4 says S-25 is answered in the probe file; it is not. | real | `business-analyst` or the gate unit adds a residual-risk section and corrects line 4. |
| A-3 | LOW, security area | `docs/kanit/0064-probe.md:5`, `docs/kanit/0064-appsec.md` | (a) The probe file says the private run ids and the branch-protection answer "were removed". They are still readable in commit f0b780d, which is on the public remote and will be in the history of `dev` and `main`. The file and the signed spec also still state that protection is missing. (b) The committed AppSec round 1 text differs from the original: phrases were replaced by "(removed)" with no note of who changed it or why. | real; to the CEO | Accept (a) as residual: no secret is exposed, and removal needs a forced push. Correct the sentence in the probe file and add one line on the edits to the AppSec file. |
| A-4 | INFO | `specs/done/0060-...md` | The move is outside `Unlocks:` and the packets (also Q-7). It is a 100% rename, `main` carries `Delivers: 0060`, and earlier deliveries did the same. | noise as a defect | Name it in the approval request. |
| A-5 | INFO | `docs/kanit/0064-teslim.md`, last section | It still lists the budget as a blocker and AC-2 and AC-5 as not run. | real | Update it in the same commit. |

**How to close them.** Make one commit that touches only `docs/kanit/0064-*`.
1. Check that `git diff --name-only 587ef49 <new head>` lists nothing else.
2. Wait for green CI on the new head; AC-2 asks for the head of the delivery PR.
3. The code reports may keep naming 587ef49 as the code head; 0060 was recorded the same way.
4. I then need only that diff, not a new full audit.

## 5. What the CEO must be told before the merge into `main`
1. **Why it comes to him:** the diff changes a workflow file, which exception 1 always sends to him. It also changes `CLAUDE.md` and `lint.js`, moves spec 0060, and has INFO findings open.
2. **What is proven:** 7 of 9 criteria. AC-8 and AC-9 come with the switch, and each switch step that writes to GitHub or changes `origin` needs its own approval.
3. **What the merge does not do:** it publishes no filtered version, renames nothing and moves nothing. The two-repository line in `CLAUDE.md` changes nothing until the rename.
4. **What becomes public for good:** the 0064 spec and evidence, including the private repository's name, its missing branch protection and the old run ids. Notes already in the public history also stay readable.
5. **Broken link window:** from the merge until S4, the page link and the install command on `main` lead to the archived first version. S4 should follow soon.
6. **Decision before S4:** GitHub Pro, or accept private branches without protection. The spec recommends Pro. The remaining CI minutes could not be read with the present token.
7. **Accepted leftover:** `publish.sh` can leave one local `.git/sharedindex` file when `core.splitIndex=true`. It does not affect what is published.
8. **Later, at the first publication:** about 451 files disappear from the public `main` (AppSec dry run in round 1). That needs separate approval.

## Scorecard

| Measure | Value |
|---|---|
| Spec revisions after the first signature | 1 (delta 1, re-signed) |
| Fix rounds | 1 code round; records commit still due |
| Code-gate findings, round 1 | QA 7 (HIGH 1, MEDIUM 1, LOW 2, INFO 3); AppSec 8 (LOW 2, INFO 6); Q-2 and S-18 are the same |
| Open after round 2 | Q-8 = S-23 and S-25, all INFO |
| This audit | real 4, noise 1, deferred 0 |
| Regressions | 0 found |
| Escaped defects | 0 known; measurable only after the switch |
| Tokens used | not measured; belongs to the closing audit |

**Resource notes:** no new dependency. AC-5 needed a repeat because other suites ran on the same machine; run it without parallel load next time.

**Not checked:** signature validity, the live settings of the private repository, and AppSec round 2 beyond your summary. One `find` command failed on shell quoting. The loop hook refused one repeat read of the PR as its budget warning, and I did not repeat it. I wrote no files.

## Round 2 (records), head a0775779cce0f56c227995ead6f6f34fc02cc94a

```
Spec: 0064
Gate: internal-auditor
Round: 2
Head: a0775779cce0f56c227995ead6f6f34fc02cc94a (code head 587ef497fbfce5776d0751f63bc0f38042ee7306)
Verdict: CLEAN, with the conditions below
Open findings: 2 (INFO 2: A-4, A-6); accepted residual: S-25 (LOW), Q-8 = S-23, Q-5, Q-6, Q-7 (INFO)
```
The diff 587ef49..a077577 is one commit and touches seven files, all `docs/kanit/0064-*`. The code is unchanged. The spec's sha256 still starts with 3364989888aa.

| Id | State | Evidence |
|---|---|---|
| A-1 MEDIUM | closed | QA round 2 with its final `pass` is committed. The AppSec round 2 text equals the original report. I saw `CHECK GREEN (full)` and `check exit 0` in the second AC-5 log. |
| A-2 LOW | closed | The folds file records Q-8 = S-23, S-25, Q-5, Q-6 and Q-7 as accepted residual risk; line 4 is corrected. |
| A-3 LOW | closed as a record | The probe note now says what stays readable in earlier commits. The remaining risk is S-25 (LOW), which the CEO must be told about. The AppSec file has a note on the edits, see A-6. |
| A-4 INFO | open until the merge request | The request must name the move of spec 0060; I have not seen that request. |
| A-5 INFO | closed | `0064-teslim.md` line 7 and its last section are up to date. |
| A-6 INFO, new | real | Line 1 of `0064-appsec.md` says only private repository details were replaced by "(removed)". Two of the four edited lines hid a test address and the commit identity instead. Findings and verdict are not affected. Correct the sentence in the commit that adds this text. |

Pattern scan of the added lines: no secret, home path or personal e-mail; the only hits are `t@example.invalid` and a `/Users/...` placeholder. QO-01 is answered by this section.
Conditions before the merge: (1) the next commit touches only `docs/kanit/0064-audit.md` and line 1 of `0064-appsec.md`; (2) all CI checks succeed on the final PR head (AC-2); (3) the CEO decides on `main`, and the request names the 0060 move, S-25 and the open AC-8 and AC-9.
Not checked: signature validity, QA's AC-40 figures, and who wrote the residual-risk section. No suite was rerun, because the code did not change.
