# Gates 0064, round 1 (before signature)

Date: 2026-12-27. Folded by `business-analyst` in one batch into `specs/draft/0064-two-repositories.md`. Gates: `spec-critic` (SC, fail), `appsec` (AS, fail), `architecture-board` (AB, conditional approval). The findings came as a list from the main session, not as the gate reports. Nothing was run; the code was read.

| Id | Severity | Disposition | Section / AC |
|---|---|---|---|
| SC-F3, AS S-01 | HIGH | Folded: no `<base>` argument, the parent is `refs/remotes/public/main`; one new commit checked before the approval. Added: the public `main` is also read by full address, because a remote `public` that points at the private repository would pass every other check | REQ-2, REQ-4, AC-3 to AC-5, 7, 8, 10 Publication 2 and 3 |
| SC-F1 | HIGH | Folded: every head recorded, every head except `main` deleted under a condition. The deletion is now step S6 (see SC-F12) | 10 S1, S6, AC-9 |
| SC-F2, AB A-05 | HIGH, LOW | Folded | 10 Starting state, S2, S3, AC-8 |
| SC-F4, AS S-10 | HIGH, LOW | Folded: no answer rests on the guard | 8, 10 S5 and "What the CEO does", AC-9 |
| AS S-02, AB A-04 | MEDIUM, LOW | Folded. `STATE.md` is published: `md-freeze` fails when it disappears while the previous `main` has it (`harness/bin/lint.js:476-498`). The tracked root was compared by file search | 7, 8, AC-4, 10 Publication 4 |
| AS S-03, SC-F5, SC-F10, part of AS S-06 | MEDIUM, MEDIUM, LOW, LOW | Folded with two changes (below) | 7 `CLAUDE.md`, 10 S5, REQ-6, AC-6 |
| AS S-04 | MEDIUM | Folded | 10 Publication 5 to 7 |
| AS S-05, SC-F8, AB A-03 | MEDIUM | Folded: `Type 1` assumption, plan decision before S4, numeric stop rule | 8, 10, Assumptions |
| SC-F6 | MEDIUM | Folded | AC-5 |
| SC-F7 | MEDIUM | Folded | 9, `docs/kanit/0064-probe.md` |
| AB A-01 | MEDIUM | Folded: the last source is read from the subject of the public `main` (below) | 7, AC-3, AC-4 |
| AB A-02 | MEDIUM | Folded | AC-3 |
| AS S-06 | LOW | Folded | 10 Publication 3 and 4 |
| AS S-07 | LOW | Folded | 7, AC-4 |
| AS S-08 | LOW | Folded; the address itself is not in the spec | 7, AC-3 |
| AS S-09 | LOW | Folded | 10 S4, S5, Order, Assumptions |
| SC-F9 | LOW | Folded | AC-2 |
| SC-F11 | LOW | Folded | 10 P3 |
| SC-F12 | LOW | Folded: deletion is S6, evidence is S7 | 10, AC-8 |
| AS S-11 | INFO | Folded | 7 `check.yml` |

## Parts folded differently

**When the new rule starts (AS S-03).** The brief tied it to `origin` naming `claude-agency-dev`, with today's rule "before the switch step". The spec ties it to the rename of the public repository. Otherwise a separate clone whose `origin` still has the old address could count as "before the switch" for ever and push to the public repository without a question. The old address redirects, so such a push would arrive. Until the rename nothing changes, so 0064 is delivered as usual.

**No revert (SC-F10, AB A-01).** The brief allowed a revert as a second source of public content. The spec allows only `publish.sh`; a rollback publishes an earlier source. This is stricter, and it is needed: after a revert the subject of the public `main` no longer names a source, so the check for direct changes would refuse every later publication.

**Rebuilding the last source (AB A-01).** With today's path list, a rebuild of an old source would differ as soon as the list changes, and a correct publication would be refused. The script therefore reads the list from the script file in the commit it builds.

## Round 2 (before signature)

Date: 2026-12-27. Both gates passed, no HIGH. The findings came as a list from the main session; "not given" means that the list had no severity of its own for that id. Nothing was run.

| Id | Severity | Disposition | Section / AC |
|---|---|---|---|
| S-12 | MEDIUM | Folded: a public `main` equal to `<source>` is refused; `<public main>` is defined by `git ls-remote` and shown in the approval request. Step 7 now says "read again", because the value changes with the merge | 7, AC-4, 10 Publication 2, 4, 7 |
| S-13, S-16 | MEDIUM, not given | Folded: the rule asks GitHub for the name of `origin` and reads every push address. If the name cannot be read, the strict case holds. This replaces "until the rename" in the round 1 note above; the moment of change stays the rename | 7 `CLAUDE.md`, 10 S4 |
| S-15, R2-3 | MEDIUM | Folded | 10 Rollback of a publication |
| R2-1, S-17 | MEDIUM, not given | Folded with the stricter text: `git merge -s ours`, because a plain merge deletes the notes | 7 |
| R2-2 | MEDIUM | Folded | 9, 12 |
| S-14 | LOW | Folded | AC-3, 7 |
| R2-4 | LOW | Folded | 10 Order |
| AC-9 push address | not given | Folded after round 2: `git remote get-url --push --all origin`, so that every push address is read | AC-9 |
