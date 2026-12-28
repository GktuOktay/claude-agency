# Spec 0064 - folds

Folds only add; on conflict the signed spec wins. Gate round 1.
S-18 and S-22 (appsec round 1) are answered in the spec text by delta 1, S-25 in `docs/kanit/0064-probe.md`.

Fold: S-19 — docs/kanit/0064-appsec.md — LOW: `publish.sh` sets `export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=/dev/null/none`; a test with a graft; a refusal still prints exactly one line on standard error — section 7, AC-4
Fold: S-20 — docs/kanit/0064-appsec.md — INFO: a bare `docs` in the path list is refused, and only list lines matching `^#(publish|private) [^ ]+$` are accepted; one test each — section 7 (Path list), AC-4
Fold: S-21 — docs/kanit/0064-appsec.md — INFO: an empty keep list is refused — section 7 (Path list), AC-4
Fold: S-23 — docs/kanit/0064-appsec.md — INFO: the temporary index is built with `git -c core.splitIndex=false update-index` — section 7 (Build), AC-3
Fold: S-24 — docs/kanit/0064-appsec.md — INFO: the Ruling on quoted names in `docs/kanit/0064-teslim.md` is corrected: such a name is refused, not passed on — REQ-4, section 7
Fold: Q-3 — docs/kanit/0064-qa.md — LOW: a test row that fails when the check that the `<id>` of `Publish <id>` is in `origin/main` is removed — section 7 (Direct change), AC-4
