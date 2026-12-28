# Spec 0064 - AppSec, round 1

findings[]: 8 total (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2, INFO 6). One needs a spec change (S-18). One is an optional spec wording (S-22). The rest are code or evidence only. The known budget overrun is not counted.

```
Spec: 0064
Gate: appsec
Round: 1
Head: 4c748d7b3d2aed7b649a3291f5744cc1d1c596cd
Verdict: pass
Open findings: 8
Result: PASS, no HIGH+. Fold S-18 into the re-signature; one small code commit covers S-19, S-20, S-21, S-23
```
Stop: B (code). Base: ce99a7c. All experiments ran in throwaway repositories in the scratchpad. The worktree is clean and its head unchanged. No guard refusal.

| AC / threat area | Evidence | Status |
|---|---|---|
| Private path published through an odd name | Quote, newline or tab in a path, `specs /p`, `Specs/p` and `specs\377/x` are all refused. A space or a non-UTF-8 byte inside `harness/` is kept correctly. `docs/kararlar.md` and `docs/ğ.md` are left out. | ok |
| Path list in the source | `#publish specs` next to `#private specs`: private wins. `#publish docs/kanit` publishes nothing extra. `#publish docs` widens (S-20). | S-20 |
| Personal identity | Hostile `GIT_AUTHOR_*`, `GIT_COMMITTER_*`, `GIT_CONFIG_*` (`user.email`, `commit.gpgsign=true`): the fixed no-reply identity stays and there is no signature. | ok |
| `GIT_DIR`, `GIT_INDEX_FILE`, subfolder | Correct tree each time. The caller's index file is not created or touched. | ok |
| Replace ref, shallow clone | The replace ref is ignored. The shallow clone is refused. | ok |
| Grafts | Bypass both ancestry checks. | S-19 |
| Private parent | There is no parent argument. If `refs/remotes/public/main` itself holds a private ancestor, the script accepts it. The control is Publication steps 2 and 3 (`git ls-remote` at the full public address, exactly one new commit), as signed. | ok, by procedure |
| Fail closed | Missing private tree, missing public blob, missing list, read-only object store, failing `mktemp`, failing `awk`: all non-zero, no id printed. | ok |
| Leftovers | Temp folder removed. Index, tree and refs unchanged. Unreachable tree objects may remain after a refusal; `git gc` removes them. | S-23 |
| Dry run: head on public main 22c0037 | One new commit; 451 D, 4 M, 1 A (`harness/bin/publish.sh`). | ok |
| `check.yml` | Only `fetch-depth: 0` and a comment added, `Fetch main` removed. `persist-credentials: false`, permissions, triggers and the action pin are unchanged. The token still goes to checkout and the `ci-reuse.js` step only. | ok, read only |
| `CLAUDE.md` line | Byte-identical to section 7, present once, right after "Not asked either"; no other line changed. | ok |
| Secrets and personal data in the diff | No token, key or home path. Email-like text is only the no-reply address and (removed). The three commits use (removed), already on 468 commits. | ok |
| Dependencies | None added. | n/a |

| Id | Severity | file:line | Finding | Action |
|---|---|---|---|---|
| S-18 | LOW | `specs/active/0064-two-repositories.md:198`, `harness/bin/publish.sh:14-16` | Publication step 3 cannot pass as written. | **Needs a spec change** |
| S-19 | LOW | `harness/bin/publish.sh:55,59,93` | A graft bypasses "source is in `origin/main`" and "public main changed directly". | Code only |
| S-20 | INFO | `harness/bin/publish.sh:31,67` | A `#publish docs` line publishes all of `docs/`. | Code only |
| S-21 | INFO | `harness/bin/publish.sh:78,91` | A relative `TMPDIR` containing `=` can give an empty published tree. | Code only |
| S-22 | INFO | `harness/bin/publish.sh:12-13`, spec line 197 | The filter logic comes from the running copy, only the list from the source. | Optional spec wording |
| S-23 | INFO | `harness/bin/publish.sh:80` | `core.splitIndex=true` leaves a file in `.git`. | Code only |
| S-24 | INFO | `docs/kanit/0064-teslim.md:5` | One Ruling describes behavior the script does not have. | Evidence text only |
| S-25 | INFO | `docs/kanit/0064-probe.md:20-34` | The evidence describes the private repository and will be in the public history. | Decide before it reaches the public remote |

**S-18 [LOW], needs a spec change.**
- Step 3 demands that the scan of added lines "finds no token, key, home path or email address".
- In the dry run the added lines hold three email-like strings: the no-reply address twice (`publish.sh:103` and the new test) and (removed).
- Impact: the first publication stops at its own check, or the operator learns to wave hits through.
- Fix in section 10 step 3 and the script header: "finds no token or key, and no home path or email address except the no-reply address of `publish.sh`, `*.invalid` addresses and invented paths in `harness/test/`; every hit is listed in the approval request".
- The home-path part is for later publications: five test files already hold `/Users/...` samples, and none is in this diff's added lines.

**S-19 [LOW], code only.**
- `GIT_NO_REPLACE_OBJECTS` does not cover grafts.
- With `<src> <direct>` in `.git/info/grafts`, a directly changed public main that is refused without it was accepted: exit 0, commit printed.
- With `GIT_GRAFT_FILE`, a source outside `origin/main` passed that check and was refused only by the later public-main check.
- It needs local write access or a hostile environment, and the real parent id stays in the commit, hence LOW.
- Fix, line 55: `export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=/dev/null`. I ran the first case with that variable set and it was refused again. Add one test.

**S-20 [INFO], code only.**
- With `#publish docs` in the source's list, `docs/kanit/note.md` was published. An indented line inside a string, with trailing words, works too. The header says only named files under `docs/` are published.
- It is not silent today: the exact root and `docs/` lists in `harness/test/tools.sh` turn CI red, and changing those lines sends the PR to the CEO.
- Fix: `die` when the list has a bare `docs`, and accept only lines matching `^#(publish|private) [^ ]+$`.

**S-21 [INFO], code only.**
- `awk` reads an argument like `v=x/t/list` as a variable assignment, so it reads standard input instead of the two files.
- Shown with a stub `mktemp` returning a relative path: exit 0 and a commit with 0 files. macOS `mktemp -d` ignored `TMPDIR` in my runs; GNU `mktemp` was not run.
- Nothing private leaks, and the approval diff would show every file deleted.
- Fix after line 78: `[ -s "$tmp/keep" ] || die "nothing to publish in $1"`.

**S-22 [INFO], optional spec wording.**
- A copy from a feature branch could filter differently from the tested one.
- If the spec is re-signed anyway, add to Publication step 2: "run from a clean checkout of `<source>`; for a rollback, of the private `main`".

**S-23 [INFO], code only.**
- `.git/sharedindex.<id>` remained after a run with `core.splitIndex=true`. It is local only.
- Fix, line 80: `git -c core.splitIndex=false update-index ...`.

**S-24 [INFO], evidence text only.**
- The Ruling says a quoted name inside a published folder is passed to `git update-index`. In fact `harness/a"b` is refused with `unknown top-level entry: "harness`. The behavior is the safe one; correct the note.

**S-25 [INFO], decide before it reaches the public remote.**
- 0064 is delivered in the repository that is public today. The probe file names the private repository, its run ids and (removed), and stays in the public history.
- It holds no secret, and outsiders cannot write there. The signed `CLAUDE.md` line publishes the private name anyway.
- Smallest fix: remove the (removed) row and the run ids from the file. If the branch is already pushed, accept it as residual. I did not check the remote.

**On the known budget re-signature.**
- From the security side I prefer raising `SESSION_BUDGET` to at least 34761 over moving the line to a file that is not loaded in every session.
- That means `harness/bin/lint.js` in `Unlocks:` and in the F1-T1 files. The number appears only at `lint.js:697`, with its history in the comment at line 694. The 4,096-byte overrun test (`harness/test/lint-rules.sh:545`) still triggers at that value.
- If the line is shortened instead, four properties must survive: the strict case holds when the name cannot be read; every push address of `origin` is checked; every write to the public repository needs the CEO; content comes only from `publish.sh`.

## Not run / not proven
- CHECK_PENDING: 4c748d7b3d2aed7b649a3291f5744cc1d1c596cd. That `fetch-depth: 0` brings `origin/main` in a PR run is unproven until CI (AC-2).
- The full check on the built commit (AC-5) and the test suite: not run by me, they belong to `qa-engineer`.
- GNU `mktemp`, `dash` and Linux `awk`: not run; experiments were on macOS only.
- Secret scan of the whole repository history: not run, only this diff. Dependency scan: not run, no dependency added.
- Any fix commit makes this report void for the new head; round 2 needs only the diff from 4c748d7 and the fold table.
