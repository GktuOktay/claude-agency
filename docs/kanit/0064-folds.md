# Spec 0064 - folds

Folds only add; on conflict the signed spec wins. Gate round 1.
S-18 and S-22 (appsec round 1) are answered in the spec text by delta 1. S-25 is answered only in part by the edit of `docs/kanit/0064-probe.md`; the rest is under "Accepted residual risk".

Fold: S-19 — docs/kanit/0064-appsec.md — LOW: `publish.sh` sets `export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=/dev/null/none`; a test with a graft; a refusal still prints exactly one line on standard error — section 7, AC-4
Fold: S-20 — docs/kanit/0064-appsec.md — INFO: a bare `docs` in the path list is refused, and only list lines matching `^#(publish|private) [^ ]+$` are accepted; one test each — section 7 (Path list), AC-4
Fold: S-21 — docs/kanit/0064-appsec.md — INFO: an empty keep list is refused — section 7 (Path list), AC-4
Fold: S-23 — docs/kanit/0064-appsec.md — INFO: the temporary index is built with `git -c core.splitIndex=false update-index` — section 7 (Build), AC-3
Fold: S-24 — docs/kanit/0064-appsec.md — INFO: the Ruling on quoted names in `docs/kanit/0064-teslim.md` is corrected: such a name is refused, not passed on — REQ-4, section 7
Fold: Q-3 — docs/kanit/0064-qa.md — LOW: a test row that fails when the check that the `<id>` of `Publish <id>` is in `origin/main` is removed — section 7 (Direct change), AC-4

## Accepted residual risk after gate round 2

Head 587ef497fbfce5776d0751f63bc0f38042ee7306. All are INFO except S-25, which counts as LOW (AppSec: INFO; `internal-auditor` round 1, finding A-3: LOW; the higher rating wins). Accepted under the LOW and INFO rule of `.claude/rules/routing.md` ("Fix rounds"). No code or spec change follows from them.

| Id | Raised by | What stays open | Why it is accepted |
|---|---|---|---|
| Q-8 = S-23 | S-23: AppSec round 1, `docs/kanit/0064-appsec.md`; Q-8: QA round 2, `docs/kanit/0064-qa.md` | With `core.splitIndex=true`, `publish.sh` still leaves one local `.git/sharedindex.<id>` file. The S-23 fold above is in place, but `git write-tree` writes the temporary index again without the option. | The published tree is correct and the file stays local. Fix only if the script is opened for another reason: `git -c core.splitIndex=false write-tree`. |
| S-25 | AppSec round 1, `docs/kanit/0064-appsec.md`; partly closed in round 2 | The probe file and the signed spec say that the private repository has no branch protection. The details removed from the probe file remain readable in earlier commits of this branch. | Already public. No secret is exposed, and outsiders cannot write to that repository. |
| Q-5 | QA round 1, `docs/kanit/0064-qa.md` | Four guards of `publish.sh` had no test row of their own: hex, known commit, quoting, replace refs. The first two are redundant with each other. In round 2 only replace refs has gained one. | Action in the report: none. Round 2 found that the three others do not matter. |
| Q-6 | QA round 1, `docs/kanit/0064-qa.md` | Publishing the same source twice gives an empty commit instead of a refusal. | Action in the report: none. The spec does not ask for a refusal; the empty diff shows in step 4. |
| Q-7 | QA round 1, `docs/kanit/0064-qa.md` | Beyond the packet files the branch holds the spec, `0064-gates-r1.md`, `0064-probe.md` and the move of spec 0060 from `active` to `done`. | Action in the report: none. Records only, no code. |
