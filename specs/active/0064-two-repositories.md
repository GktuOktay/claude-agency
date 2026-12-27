# Spec 0064 — Two repositories: public product, private development

- Status: Draft
- Tier: full, Lane 3
- Previous spec: 0023 and 0024 (merge rules), 0058 (CI parts and reuse)
- Self-critique: done; gate rounds 1 and 2 folded (`docs/kanit/0064-gates-r1.md`)
- Unlocks: `CLAUDE.md`, `.github/workflows/check.yml`, `harness/bin/publish.sh`, `harness/test/tools.sh`

## Summary
**Problem.** The product and the notes about developing it live in one public repository, `claude-agency-v2`. The CEO wants the public repository to be called `claude-agency`, with only `main`, and development to happen in the private `claude-agency-dev`. That repository exists, but CI fails there (probe).

**Change (four files and one page).**
1. `check.yml`: the checkout fetches the full history itself; the step that fetches `main` without credentials is deleted. This works in a public and in a private repository.
2. `harness/bin/publish.sh` (new, local only): builds one commit from a tested `main` without the development notes, on top of the public `main`. It never pushes.
3. `CLAUDE.md` rule 4: one added line. After the switch the usual freedoms hold only in the private repository, and every write to the public one is a public release that the CEO approves.
4. `site/index.html`: the repository name in four lines.
5. `harness/test/tools.sh`: tests for item 2.

**Delivery.** In the current repository, where CI works, before specs 0063, 0062 and 0061. Then the switch (section 10).

**Lane 3 because** it changes `CLAUDE.md` and a workflow file, and sets the boundary between private and public content.

**Not done.** No publication: the public `main` keeps its content until the CEO orders the release. No history rewrite: notes already in the public history stay readable there.

**Main risks.** The private repository has no branch protection on the present plan (probe), and its CI minutes are limited. The CEO decides about GitHub Pro before the rename (section 10).

## 1. Intent
CEO, 2026-12-27 (translated): "The notes we take for developing the agency are separate, the developed structure is separate. Let this structure be called claude agency, drop the 2. The public one stays as claude agency directly and has only the main branch. The development one becomes claude agency dev."

Interpretation: a visitor sees the product, not the working notes. All work, including specs, evidence and the `dev` -> `test` -> `main` path, happens in the private repository. The public one receives a finished state only when the CEO says so.

## 2. Market summary (Product)
None: internal repository layout, no product decision.

## 3. Requirements (EARS)
- REQ-1 — When a pull request or a push to `dev`, `test` or `main` occurs in a private repository, the CI check shall run to completion without a stored credential.
- REQ-2 — When given a commit of the tested `main`, the publish tool shall build a commit whose only parent is the public `main` and whose files are the published paths of section 7.
- REQ-3 — The publish tool shall produce the same file tree for the same source commit every time.
- REQ-4 — If the input is wrong, the public `main` is unknown or was changed directly, or the source holds an entry the path list does not allow, then the publish tool shall refuse and create no commit.
- REQ-5 — The published tree shall pass its own full check.
- REQ-6 — After the switch, the constitution shall treat every write to the public repository as a public release that needs the CEO's approval.
- REQ-7 — The intro page shall name and link the repository as `claude-agency`.
- REQ-8 — After the switch, the public repository shall have only the branch `main`, and `origin` shall be the private repository.

## 4. User experience
No UI change. Only the repository name in the links and the install command of the intro page changes.

## 5. Acceptance criteria
- [ ] AC-1 — In `check.yml` the checkout step has `fetch-depth: 0` and `persist-credentials: false`, the step `Fetch main` is gone, and the diff changes no `permissions`, no `on` block, no action version and no other step.
- [ ] AC-2 — On the head of the delivery PR `check` ends with success. The log of part 2 has the `ok` line of `PB-1 approval.js diff only adds (no removed line)`. In the log of part 3 every line with `0064 AC-3` or `0064 AC-4` is `ok`, and both occur.
- [ ] AC-3 — In a throwaway repository with `refs/remotes/origin/main` and `refs/remotes/public/main` set, `publish.sh <source>` prints one commit id. Its only parent is the public `main`; author and committer are the fixed no-reply identity; excluded paths and a file in a new `docs/` folder are absent; every kept file has the content and mode it has in `<source>`; a second run gives the same tree id; index, working tree, branches and `HEAD` are unchanged. It also works on top of an earlier publication. The same test builds the published tree from the current `HEAD` of the repository under test; its root entries and `docs/` files are exactly those of section 7; in a checkout of it `lint.js` and `site-data.js --check` exit 0.
- [ ] AC-4 — `publish.sh` exits non-zero, prints no commit id and creates no commit for each of: no argument; an extra argument; a short or non-hex id; an unknown id; a source outside `origin/main`; a source that exists only in the public history; `refs/remotes/public/main` missing; a public `main` equal to `<source>`; a direct change on the public `main`; an unknown root file; an unknown root folder (both named in the message); a published entry of mode 120000; one of mode 160000. Outside comments the script has no `push`, `fetch`, `gh`, `curl` or `wget`.
- [ ] AC-5 — In a fresh clone with `origin/main` at the delivery head and `public/main` at the current public `main`, the built commit is checked out and `origin/main` is then set to the current public `main`. `CI=true ./harness/bin/check` ends with `CHECK GREEN (full)`, and every relative link in `README.md` points to an existing file.
- [ ] AC-6 — `CLAUDE.md` contains the line of section 7 exactly once, directly after the "Not asked either" paragraph of rule 4; no other line of the file changes; `node harness/bin/lint.js` exits 0.
- [ ] AC-7 — `site/index.html` contains no `claude-agency-v2`; the four changed lines name `claude-agency`; `node harness/bin/site-data.js --check` exits 0.
- [ ] AC-8 — In the private repository the `main` push run of S2 and the `dev` push run of S3 are successful, the `test` push run of S3 prints `CHECK REUSED: run <id>`, and the PR run of S7 is successful.
- [ ] AC-9 — After the switch, `git ls-remote --heads` on the public repository lists only `main`, at the commit recorded in S1. Every other head recorded there is an ancestor of the public `main` or of a private branch. `git remote get-url --push --all origin` and `gh repo view` name the private repository, `git remote get-url --push public` prints `DISABLED`, and an anonymous request for the private repository answers 404.

Empty, loading and error states of a screen: none, no screen changes. Unauthorized: AC-9 (anonymous request).

## 6. Architecture and technology decision
**CI fetch.**

| Option | Result |
|---|---|
| A. `fetch-depth: 0` in the pinned checkout action, delete our fetch step (**chosen**) | One line added, one step removed. Only the action handles the token for fetching, and `persist-credentials: false` removes it afterwards. |
| B. Give our fetch step the token | Not enough: `harness/test/fixtures/desk/core.test.js` runs its own `git fetch --unshallow` when it finds no merge base, so part 2 would still fail. |
| C. Keep the credential in the checkout | Every later step, including tests, could read the token. Rejected. |

`harness/bin/ci-reuse.js` needs no change: it already sends the token, and any refusal by the API yields `full`: a slower run, not a false green.

**From private `main` to public `main`.**

| Option | Result |
|---|---|
| A. A small script builds a filtered commit locally; the push stays a separate, approved act (**chosen**) | Reproducible from a commit; no dependency; no token; private history is not published. |
| B. Push the private `main` as it is | Publishes every spec and note again. Contradicts the request. |
| C. A workflow pushes to the public repository | Needs a stored write token and publishes without an approval in front. Rejected. |
| D. Remove the notes from the private `main` too | The signature, lint and merge rules read them on `main`. Rejected. |

New dependency: none.

### How does a change reach the public?
```mermaid
flowchart LR
  F[Feature branch] --> D[dev]
  D --> T[test]
  T --> M[main, private]
  M --> P[publish.sh: commit without notes]
  P --> C{CEO approval}
  C --> R[PR and check in public repo]
  R --> U[main, public]
```
Description: the first five steps are private; nothing passes the CEO approval on its own. Text equivalent: feature -> `dev` -> `test` -> private `main` -> local filtered commit -> CEO approval -> PR with a green check in the public repository -> public `main`.

## 7. Data and API contract
**`sh harness/bin/publish.sh <source>`**, run in the development checkout. `<source>` is the full 40-character id of a commit in `refs/remotes/origin/main`. It is the only argument. The parent is always `refs/remotes/public/main`; this ref need not be in `origin/main`, because after the first publication it is not.

- **Build.** A temporary index, `git write-tree`, `git commit-tree`, message `Publish <source>`. Output: the new commit id only. On refusal: non-zero exit and one line on standard error.
- **Path list.** It stands in the script as marked comment lines, exact names without patterns, and the script reads it from the script file in the commit it builds. So an old source gives the same tree later, even if the list has changed since.
- **Direct change on the public `main`.** The script accepts the public `main` in two cases only. Either it is an ancestor of `<source>`, not `<source>` itself, or its subject is `Publish <id>`, `<id>` is in `origin/main`, and rebuilding `<id>` gives exactly its tree. Otherwise it refuses: apply the change privately, then `git merge -s ours <public main>` (a plain merge deletes the notes).
- **Modes.** Only 100644 and 100755 are published.
- **Identity.** Author and committer are the account name and its GitHub no-reply address, as in the existing merge commits; the engineer reads them there. No personal address.

The header comment holds the publication steps of section 10. Expected size: about 50 lines without comments.

**Published paths.** A top-level entry that this table does not name is refused.

| Path | Public | Why |
|---|---|---|
| `.agency`, `.claude`, `.github`, `.gitignore`, `CLAUDE.md`, `LICENSE`, `README.md`, `evals`, `harness`, `profiles`, `site`, `templates` | yes | The product and its checks. |
| `STATE.md`, `docs/ACIK-ISLER.md` | yes | Frozen files. Lint (`md-freeze`) fails if one disappears while the previous `main` has it. |
| `docs/GEREKSINIM-ANALIZI.md`, `docs/KARARLAR.md` | yes | Linked from `README.md`; `site-data.js` requires the second. |
| `docs/architecture/STACK.md` | yes | `site-data.js` requires it; four playbooks read it. |
| `docs/desk/README.md` | yes | Named by `harness/README.md`. |
| `docs/kanit/0016-ekler.md` | yes | Read by `harness/test/fixtures/agency/helper.js`. |
| `docs/`, everything else | no | Notes, evidence, designs. A new kind of note stays private by default. |
| `specs`, `plans`, `approvals` | no | Development record; lint accepts their absence. |

If AC-3 or AC-5 shows that one more `docs/` file is needed, the engineer adds that exact file and records a Ruling. A later spec that adds a top-level entry must also change this list; AC-3 fails until it does.
**`check.yml`**, the checkout step. The step `Fetch main` and its comment are deleted:
```yaml
      # pinned to a commit (actions/checkout v7.0.1); update deliberately, not by floating tag
      # full history (spec 0064): md-freeze (appsec S-02) and PB-1 need origin/main; only this action uses the token to fetch
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1
        with:
          fetch-depth: 0
          persist-credentials: false
```

**`CLAUDE.md`**, one new line, indented like its neighbours:
```
   Two repositories (spec 0064): this rule applies to `origin` as written above only while `gh repo view <push address of origin> --json name` prints `claude-agency-v2`. Otherwise the branches, both exceptions and the actions not asked hold only where `git remote get-url --push --all origin` prints only the address of the private `claude-agency-dev`; with any other `origin` every push, merge and PR needs the CEO. Otherwise, whatever `origin` is, every write to the public repository (push, branch, PR, issue, comment, setting) is a public release: the CEO approves each publication once, for one commit id (its branch, PR, merge and branch deletion), and its content comes only from `harness/bin/publish.sh`.
```
The line only narrows the rule. Before the rename it changes nothing, so 0064 itself is delivered as usual. `.claude/rules/routing.md` and the delivery-management playbook name no repository and stay correct.

**`site/index.html`**, lines 221, 515, 516 and 517: `claude-agency-v2` becomes `claude-agency`. They are outside the generated block.

Entities: none, so no entity diagram.

## 8. Threat model and security
Sensitive area: none (no personal data, money or identity). Trust boundary: private repository to public repository.

| Threat | Answer |
|---|---|
| A private note reaches the public repository | Allowlists for the top level and for `docs/`; an unknown entry stops the build. The CEO sees the file list, added paths first. Text in a PR, issue or comment there is not stopped by any tool: titles are fixed and bodies empty. |
| Private history becomes public through a wrong parent | No parent argument. Before the approval the public `main` is read by full address, and exactly one new commit may be on top of it. |
| An untested state is published | The source is in `origin/main` and its own `check` run is successful; the full check runs on the built commit locally and again in the public PR. |
| Publication without approval | Rule 4 is the control, and the script cannot push. The guard is not a control here: a single plain push to another address passed it in `auto` mode (probe). The push address of `public` is `DISABLED`, which stops a push by mistake. |
| Unprotected private branches | The present plan offers no protection there (probe). Until that changes, rule 4 alone stops a merge without green CI, a forced push or a deletion. The CEO decides before S4. |
| Token leak in CI | No stored secret. The run's own read-only token is used by the checkout action and `ci-reuse.js` only. |
| A note is thought to be deleted from the public | It is not: what was published up to the switch stays in the public history. |
| `origin` points at the wrong repository | AC-9 checks git and `gh` separately, because `gh` keeps its own default. |

Pre-checks: Token lifetime (TTL, refresh, revocation): GitHub issues the CI token per job and it ends with the job; no other token | Idempotency of writes and retries: the script gives the same tree each time; each switch step checks its state first | Tenant isolation (for example row-level security): none, no tenants | Dev and prod secrets separate: none, no secret in either repository | Rollback: section 10.

## 9. Test and evidence plan
| Criterion | Test | Layer | Profile |
|---|---|---|---|
| AC-1 | `git diff` of the workflow file, read line by line | static | quick |
| AC-2 | `gh pr checks` and the logs of parts 2 and 3 | CI | full |
| AC-3, AC-4 | new block before the summary line of `harness/test/tools.sh` (after it, failures are masked); existing lines unchanged | integration | full |
| AC-5 | `qa-engineer` in a fresh clone in the scratchpad | end to end | full |
| AC-6 | `git diff`, `grep -c`, lint | static | quick |
| AC-7 | `grep`, `site-data.js --check` | static | quick |
| AC-8, AC-9 | read-only `gh` and `git`, recorded in `docs/kanit/0064-switch.md` by `devops-sre`, re-read by `qa-engineer` | operation | after merge |

Facts marked (probe): `docs/kanit/0064-probe.md`.

## 10. Deployment and disaster recovery
**Starting state (probe).** The private repository has `main`, `test` and `dev` at the same three commits as the public one, plus an unrelated branch `notes`. All three check runs there failed. The public repository has only these three branches.

**Preconditions.** P1: the archived first version is renamed `claude-agency-old` (done, probe). P2: no open PR in the current repository. P3: the public `dev` and `test` have the same tree at switch time.

**Order.** Sign -> deliver 0064 in the current repository -> its closing audit -> switch, soon after the merge -> 0063, 0062, 0061 in the private repository -> first publication, when the CEO orders the release.

**Switch.** `devops-sre` prepares and runs it. Each step that writes to GitHub or changes `origin` needs the CEO's approval.

| Step | Action | Check | Rollback |
|---|---|---|---|
| S1 | Record every head of both repositories with `git ls-remote --heads`; read the plan and the remaining CI minutes | P1 to P3, values in `0064-switch.md` | none, read only |
| S2 | Push the delivered `main` to the private repository, fast-forward only; wait for green | default branch is `main` | leave it, or push the old id back (forced, own approval) |
| S3 | The same with `dev`; when green, with `test` | AC-8 | as S2 |
| S4 | After the plan decision below: rename `claude-agency-v2` to `claude-agency`. Never create a repository named `claude-agency-v2` again: it would break the redirect | the new address answers, `gh repo view` of the old one prints `claude-agency` | rename back |
| S5 | `origin` = private address; new remote `public` = public address, then `git remote set-url --push public DISABLED`; `gh` default = private. List the separate clones on the machine: change or retire each one; a clone of the first version points to `claude-agency-old` | AC-9 | set the addresses back |
| S6 | Delete every public branch except `main`, each only when its head is in the public `main` or in the private repository; first remove the protection of `dev` and `test` | AC-9 | push the recorded head again |
| S7 | Open the evidence PR (`docs/kanit/0064-switch.md`) against the private `dev` | its check is green | close the PR |

If S2 or S3 is red, the switch stops there and work continues in the current repository.

**Plan decision, before S4.** The approval request names, one line each, what is lost: the required check; the block on forced pushes and deletion of `main`, `test` and `dev`; a protected place for the only full copy of signatures and evidence. It offers GitHub Pro, with the price read from the billing page then, or accepting the losses. Recommendation: Pro, and then the public settings of `main` on all three branches.

**CI minutes.** One full run bills about 21 minutes (probe). A clean delivery needs two full runs and four reused ones, about 58 minutes. A free plan has about 2,000 minutes a month (unverified): about 34 clean deliveries. Stop rule: if the remaining minutes cover fewer than 8 deliveries (about 470 minutes) or cannot be read, the CEO is asked before S4. The present token cannot read them (probe). If minutes run out later, merges wait; no gate is skipped.

**Publication, later, each time.**
1. `<source>` is the head of the private `main`. The `check` run on exactly this commit completed with success.
2. Fetch both remotes. `<public main>` is the id `git ls-remote` gives for `main` at the full public address; `refs/remotes/public/main` equals it. Run `publish.sh <source>`.
3. `git rev-list <public main>..<commit>` prints exactly one id, `<commit>`. The full check passes on the built commit as in AC-5, and a scan of the added lines finds no token, key, home path or email address.
4. The approval request shows the run id, `<public main>`, `<commit>` and `git -c core.quotePath=true diff --raw --no-renames --abbrev=40 <public main> <commit>`, added paths first. It says: "Disclosure is final at the push of the temporary branch; a revert does not withdraw it."
5. After approval: push by full address to the branch `publish/<first 12 of source>`; open a PR titled `Publish <source>` with an empty body; wait for its check.
6. Just before the merge the public `main` is still the commit's parent. Merge with a merge commit and `--match-head-commit <commit>`, subject `Publish <source>`, empty body.
7. `<public main>^{tree}`, read again, equals `<commit>^{tree}`; otherwise stop and report. Delete the temporary branch.

Rollback of a publication: the same way with an earlier `main` commit whose run was green (exempt from step 1), own approval. If its check is red (`PB-1` forbids removing lines of `approval.js`), publish a corrected `main`.

### In which order does the switch run, and where can it stop?
```mermaid
flowchart LR
  A[0064 on main] --> B[Push main, dev, test to private repo]
  B --> C{CI green there?}
  C -- no --> X[Stop, stay as today]
  C -- yes --> D{CEO: plan and rename}
  D --> E[Rename and move origin]
  E --> G[Delete other public branches]
  G --> F[Evidence PR in private repo]
```
Description: the rename happens only after CI is proven in the private repository. S2, S3, S5 and S6 need approval too. Text equivalent: the table above.

**What the CEO does.** (1) Signs this spec. (2) Approves the merge into `main`: a workflow change always goes to him. (3) Approves the switch steps and decides about the plan. If the guard refuses a prepared command, he runs it in his terminal; agents read the result back. (4) Later, approves each publication.

## 11. Legal and compliance
`LICENSE` is published unchanged. No personal data is added.

## 12. Task list (atomic)
| Code | Task | AC | Owning unit | Depends on | Blocks |
|---|---|---|---|---|---|
| F1-T1 | Workflow, script with tests, `CLAUDE.md` line, page links | AC-1 to AC-4, AC-6, AC-7 | devops-sre | none | F1-T2 |
| F1-T2 | Review and evidence, published tree included | AC-1 to AC-7 | qa-engineer, appsec | F1-T1 | F2-T1 |
| F2-T1 | Switch S1 to S7 after the merge, evidence file | AC-8, AC-9 | devops-sre | F1-T2 | none |

## Work packets
| Task | Read (sections / AC ids) | Files touched | Unit |
|---|---|---|---|
| F1-T1 build | 6, 7, 10 (Publication) / AC-1 to AC-4, AC-6, AC-7; `.claude/skills/qa-verification/refs/test-speeds.md` TST-8 to TST-10 | `.github/workflows/check.yml`, `harness/bin/publish.sh`, `harness/test/tools.sh`, `CLAUDE.md`, `site/index.html` | devops-sre |
| F1-T2 review | 5, 7, 8 / AC-1 to AC-7 | `docs/kanit/0064-qa.md`, `docs/kanit/0064-appsec.md`, `docs/kanit/0064-audit.md`, `docs/kanit/0064-quality.md`, `docs/kanit/0064-folds.md`, `docs/kanit/0064-teslim.md` | qa-engineer, appsec |
| F2-T1 switch | 10 / AC-8, AC-9 | `docs/kanit/0064-switch.md` | devops-sre |

**Overlap with unsigned specs.** 0061 also names `harness/test/tools.sh`: 0064 only adds one block, and 0061 is rebased after it. No shared file with 0062 or 0063.

## 13. Out of scope
- Publishing, tagging or releasing anything; rewriting or force-pushing public history.
- Renaming the local folder: worktrees, session records and signature paths depend on it.
- The README refresh; `README.md` on `main` does not name the repository.
- The old name in `docs/ACIK-ISLER.md:11` (frozen file) and in two sample strings of `harness/test/guard.sh`.
- An entry for `publish.sh` in `harness/README.md`: the waiting specs edit that file.
- Tags, issues and closed PRs: they stay public.
- The `notes` branch of the private repository.

## 14. Open questions and Spec critic findings
Open questions: none. The plan decision belongs to S4. Gates: round 1 folded; round 2 passed, findings folded (`docs/kanit/0064-gates-r1.md`).

---
## Signature record (CEO only)
Approved by / on: <!-- recorded under approvals/ by harness/approval.js; this line is informational, validity lives in the signature file -->

## Assumptions (for the end-of-job report)
- `Type 1` — The public tree leaves out `specs/`, `plans/`, `approvals/` and all of `docs/` except the six files of section 7 — the CEO asked for the product there and the notes in the private repository.
- `Type 1` — Notes already in the public history stay readable there — removing them needs a history rewrite and a forced push.
- `Type 1` — Every publication is one filtered commit through a PR in the public repository, one approval per commit id; a temporary branch exists there until the merge.
- `Type 1` — The public `main` keeps its content after the switch until the final release — standing instruction of the CEO.
- `Type 1` — Development moves to a private repository without branch protection unless the CEO takes GitHub Pro. Recommendation: Pro; he is asked before S4, not now.
- Type 3 — Between the delivery and S4 the page link and the install command lead to the archived first version — S4 follows soon after the merge.
- Unverified — the 2,000 minutes of a free plan.
- Unverified — that `fetch-depth: 0` of the pinned action also brings `origin/main` in a PR run; AC-2 proves it, and lint fails if it does not.

## Scorecard (end of job)
| Measure | Value |
|---|---|
| Spec revisions | |
| Fix rounds | |
| Findings: real / noise / deferred | |
| Regressions | |
| Escaped defects | |
| Tokens used | |
