# Probe 0064: the two repositories, CI and the guard

Date: 2026-12-27. Before signature. Read-only, except P-5, which reports write commands observed in the same session. `<owner>` stands for the account name. The facts were handed over by the main session; `business-analyst` wrote them down and ran nothing. Where no command was handed over, the table says so.

Details of the private repository (run ids, the quoted answer on branch protection) were removed from the current text on 2026-12-28, because this file becomes public. They remain readable in earlier commits of this branch. That branch protection is missing there is still stated below and in the signed spec. This is accepted as residual risk (S-25, `docs/kanit/0064-folds.md`); no secret is exposed.

## P-1: Public repository `claude-agency-v2`

`git ls-remote --heads --tags origin`

| Ref | Commit |
|---|---|
| `dev` | ce99a7c7b5827f71cce0199ad8d4ac092caf79ed |
| `main` | 22c0037759f5dd84c03ec96c7c177ba89f5559d3 |
| `test` | 3f0c3659e363e58eaa641cb371d126a96e45dd5c |
| tags | `v0.1.0`, `v0.2.0`, `v0.3.0` |

- No other head. Ten old branches were deleted earlier the same day on the CEO's instruction.
- No open PR (command not recorded).
- Protection of `main`: required check `check`, no forced push, no deletion, admins included (command not recorded).

## P-2: Private repository `claude-agency-dev`

| Command | Result |
|---|---|
| `gh repo view` | `PRIVATE`, default branch `main` |
| anonymous HTTP request | 404 |
| read of the branches (command not recorded) | `main`, `test`, `dev` at the commits of P-1, and an unrelated branch `notes` |

- The present plan offers no branch protection for a private repository.
- The three check runs there (`main`, `test`, `dev`) failed. On `main` the failing step was "Fetch main": "could not read Username". For the other two the step was not recorded.

## P-3: CI minutes

- Billing usage: 404 with the present token; it needs the "user" scope. The figure of 2,000 minutes a month stays unverified.
- One full run: the parts took about 5.5, 8.4 and 4.4 minutes, plus the final job. That is about 21 billed minutes.
- At least 300 runs since 2026-12-01 (the limit of the list was reached).

## P-4: First version

An archived public repository holds the name `claude-agency`. Its rename to `claude-agency-v1` waits for the CEO. Superseded by P-6.

## P-5: Guard in `auto` mode (observed, not read-only)

| Command | Host guard |
|---|---|
| single plain `git push https://github.com/<owner>/claude-agency-dev.git <sha>:refs/heads/<branch>` | passed |
| `gh repo create ... --private` | passed |

## P-6: After the rename of the first version (2026-12-27, later the same day)

The first version was renamed `claude-agency-old` on the CEO's instruction (a write, command not recorded). It is archived again and public.

| Command | Result |
|---|---|
| `gh repo view https://github.com/<owner>/claude-agency.git --json name` | `claude-agency-old`: the old address reports the new name |
| `git remote get-url --push --all origin` | every push address, one today |

## Not probed

- Whether the guard lets the other switch commands pass (rename, protection settings, branch deletion).
- The price and the minutes of GitHub Pro.
