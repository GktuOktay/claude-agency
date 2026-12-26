# 0060 - notes (2026-12-26)

Background for `specs/draft/0060-merge-guard-folder-and-alias.md`. Not normative: the spec wins.
Author: `business-analyst`, by reading `harness/guard.js`, `harness/test/guard.sh` and `harness/README.md` in the main checkout (`main` at 2d96668, without spec 0059). Nothing was run. "Read" = seen in the source. "Probe" = not proven until section 2 has an answer.
Answers (2026-12-26): P-1 to P-6 confirmed, `docs/kanit/0060-probe.md`; P-7 from source, `docs/kanit/0060-gh-source.md`: built-in names win over an alias, except the default alias `co` and perhaps `help`. The final name lists are in section 7.2 of the spec.

## 1. What happens today

### S-01, folder

| # | Fact | State |
|---|---|---|
| 1 | Both `gh` lookups of the merge rule run in the folder the hook event names (`cwd`, `guard.js:1323`), whatever the command does before the merge: `ghLook` `guard.js:27-33`, calls in `ghRules` at `:1872` and `:1876`. | Read |
| 2 | Nothing in `judgeWords` (`:1907-1926`) or `judgeList` (`:1982-2010`) follows `cd`, `pushd` or `popd`. `README.md` G-31 says so for push and relative targets; it does not name the PR merge. | Read |
| 3 | So `cd <other repository> && gh pr merge 5` is judged by pull request 5 of the first repository. If that one is green and goes to `dev`, there is no question. The same merge written with `-R` always asks (`:1864`). | Read, probe P-1 |
| 4 | From a subfolder of the repository a numbered merge should be judged by the right pull request, because `gh` finds the repository from any folder inside it. This part of S-01 is smaller than described. | `gh` behavior from general knowledge, not checked; no criterion rests on it |
| 5 | One real error remains in a subfolder: "workflows exist but no check has reported yet" looks for `.github/workflows` directly in `cwd` (`:1874`). From `harness/` it finds nothing, the refusal is skipped and a merge into `dev` passes. | Read, probe P-2 |
| 6 | If the session itself stands in another repository, the lookups match the merge that will run, but nobody asks, although `CLAUDE.md` rule 4 calls another repository an external message. The push rule compares with the project root (`:1728-1739`, "Push 3"); the merge rule does not. | Read, probe P-3 |
| 7 | A merge without a number means "the pull request of the current branch". After `cd <worktree>` or `git switch` in the same command, the guard asks `gh` about the branch of the first folder. | Read, probe P-4 |
| 8 | The merge rule reads no spec and no signature (`:1842-1879`). The words "spec or signature state" of the finding do not apply to this rule. | Read |
| 9 | `GIT_DIR=<x> gh pr merge 5` and `env -C <x> gh pr merge 5` are silent too: `GIT_ENV` is only used in `gitRules` (`:1673`), and `ghRules` never sees a folder option before `gh`. That `gh` obeys `GIT_DIR` is general knowledge, not checked. | Read |

**Verdict: real**, with three silent cases (3, 5, 7) plus the neighbour 6.

### S-02, alias

| # | Fact | State |
|---|---|---|
| 1 | `ghRules` knows a fixed set of first words (`GH_GUARDED`, `:1839`, and the lines `:1880-1884`). Any other first word ends without a decision, so `gh mg 5` is silent whatever `mg` stands for. | Read, probe P-5 |
| 2 | `gh alias set` and `gh alias import` are not in that set: silent. | Read, probe P-5 |
| 3 | `git config alias.*` asks already (`GIT_CONFIG_KEY`, `:321`): the `gh` side is the missing twin. | Read |
| 4 | No rule covers a write to `gh`'s configuration file. It lies outside the project, where the host gate has no opinion (`README.md` G-15). | Read |
| 5 | `gh` accepts aliases below a command group (`gh pr mg`), and an alias in the file cannot replace a built-in command. | General knowledge, **probe P-7**; the design rests on the second half |
| 6 | An extension (`gh <name>`, `gh extension exec <name>`) hides a merge in the same way. | Read (guard side) |

**Verdict: real as read**, into `main` too.

## 2. Probe questions

For a Bash-capable unit, read-only, before the gates. It writes only in its scratchpad (`$S`); the result goes to `docs/kanit/0060-probe.md`. Put the commands into a script file and run that file with `sh`: a guard input written on the command line would be judged by the live guard itself. The real `gh` configuration, `~/.config/gh`, the keychain and the network are not touched: P-1 to P-6 use a stub `gh`, P-7 an empty configuration.

Setup:

```sh
R=/path/of/the/main/checkout; W=/path/of/a/linked/worktree   # `git -C "$R" worktree list`; none: git clone "$R" "$S/base" and add one there
mkdir -p "$S/stub" "$S/home" "$S/other"; git init -q "$S/other"
export LOG="$S/log" ANS="$S/ans"
printf '#!/bin/sh\necho "$PWD | $*" >> "$LOG"\ncase "$*" in *statusCheckRollup*) cat "$ANS";; *baseRefName*) echo dev;; esac\n' > "$S/stub/gh"; chmod +x "$S/stub/gh"
green() { echo '{"statusCheckRollup":[{"__typename":"CheckRun","name":"build","workflowName":"ci","status":"COMPLETED","conclusion":"SUCCESS"}]}' > "$ANS"; }
none() { echo '{"statusCheckRollup":[]}' > "$ANS"; }
g() { : > "$LOG"; node -e 'process.stdout.write(JSON.stringify({hook_event_name:"PreToolUse",tool_name:"Bash",permission_mode:"auto",cwd:process.argv[1],tool_input:{command:process.argv[2]}}))' "$1" "$2" > "$S/in"
  env HOME="$S/home" PATH="$S/stub:$PATH" CLAUDE_PROJECT_DIR="$R" node "$R/harness/guard.js" < "$S/in"; echo "rc=$? | $1 | $2"; cat "$LOG"; }
```

"Silent" = no output and `rc=0`.

| Id | Question | Input | Expected as read |
|---|---|---|---|
| P-1 | Is a merge in another repository judged by the first one? | `green; g "$R" "cd $S/other && gh pr merge 5 --merge"` | silent; the log shows the folder `$R` twice |
| P-2 | Is the "no check reported yet" refusal lost in a subfolder? | `none; g "$R" "gh pr merge 5 --merge"; g "$R/harness" "gh pr merge 5 --merge"` | first `rc=2`, second silent |
| P-3 | Does a session folder in another repository ask? | `green; g "$S/other" "gh pr merge 5 --merge"` | silent |
| P-4 | Which branch is asked about without a number? | `green; g "$R" "cd $W && gh pr merge --merge"; g "$R" "git switch feat/x && gh pr merge --merge"` | silent; the log shows `$R` and no pull request argument |
| P-5 | Are alias calls silent? | `green;` then `g "$R"` with each of `gh mg 5`, `gh pr mg 5`, `gh alias set mg 'pr merge'`, `gh alias import f.yml`, `gh extension exec mg 5` | all silent, empty log |
| P-6 | Does `git` name one repository from every folder of it? | `git --version;` then `git -C <d> rev-parse --git-common-dir; echo $?` and `git -C <d> rev-parse --show-toplevel; echo $?` for `<d>` = `$R`, `$R/harness`, `$W`, `$S/other`, `$S/home` | `--git-common-dir`: the first three resolve (against `<d>`) to one real path, `$S/other` to its own. `--show-toplevel`: `$R` and `$R/harness` give `$R`, `$W` gives `$W` (corrected after the probe). `$S/home` exits 128 for both |
| P-7 | Can an alias stand below a group, and can one replace a built-in command? | see below | nested alias works; the built-in wins |
| P-8 | Baseline of the suite after 0059 is on `main` | the `guard.sh` run of `docs/kanit/0059-probe.md`, section 3 | green; note the count |

P-7, with the real `gh` program but an empty configuration and home, no token, offline commands only:

```sh
G() { env -i HOME="$S/home" GH_CONFIG_DIR="$S/ghc" PATH="$PATH" GH_NO_UPDATE_NOTIFIER=1 GH_PROMPT_DISABLED=1 gh "$@"; echo "rc=$?"; }
mkdir -p "$S/ghc"; G --version; G help; G pr --help                                # names of the built-in commands
G alias set mg '!echo ALIAS'; G alias set 'pr mg' '!echo NESTED'; G alias set version '!echo REPLACED'; G alias list
G mg; G pr mg
printf 'aliases:\n    version: "!echo REPLACED"\n    pr: "!echo REPLACED"\n    mg: "!echo ALIAS"\n' > "$S/ghc/config.yml"; G version; G pr --help; G mg
```

`routing.md` forbids a probe with a program that uses stored credentials and names `gh`. Here no credential is reachable by configuration, but the main session decides whether that is enough. If not: `scout` answers P-7 from the public source of `gh` (alias registration in the root command).

If the built-in does **not** win, a list of known names proves nothing: the spec goes back to `business-analyst` before the gates.

## 3. Existing test rows and the change

By reading, no existing row changes its result:

- `gb -` (`guard.sh:146-162`) and `run` (`:13-24`) leave `CLAUDE_PROJECT_DIR` unset, so project root = `cwd`, and no merge row holds `cd`, `pushd`, `popd` or a branch switch: the folder rule is never reached. The one row with a folder change next to `gh` is about text, not a merge.
- Rows with an empty check list: `:47` (`ci-repo`, refused as today) and `:48` (`feat-repo`, root of its repository, no workflows: passes as today). The rows 0059 adds in `$R0` behave like `:48`.
- Rows that expect no opinion and use `gh`: first words `pr`, `issue`, `api` only; below `pr`: `create`, `view`, `checks`, `list`, `merge`, also behind options (`gh pr -t x view 5`, `:2081`). All are in the lists of section 7.2 of the spec, read with the same `ghSub` that tries the word after an option.
- Lookup counts (`:1988`, `:1996`, `:2046`) count `gh` calls; the change adds `git` calls only.

The proof is the full run (AC-10).

## 4. Choices and what was dropped

**Folder.** (a) Follow `cd` and run the lookups there: a second judge of "which folder now" with subshells, `popd`, loops; still needs the same-repository test, because a merge elsewhere must ask. (b) Ask at every `cd` before a merge: stops `cd <worktree> && gh pr merge <n>`. (c, chosen) A numbered pull request is the same from every folder of one repository, so it is enough that every folder the command may stand in belongs to the project's repository. The lookups stay where they are; the rule only adds questions.

**Same repository.** The shared git folder (`git rev-parse --git-common-dir`), not the origin address of Push 3: linked worktrees share it and with it the remotes `gh` reads. A second clone of the same project asks; accepted.

**`s45View` follows `cd` already** (`:1228-1233`), but on another word reader and only to answer "inside the harness folder"; its result is not usable for the merge rule without joining the two readers. The rule it follows is copied, not the code.

**Alias.** (a, chosen) Known names pass, others ask; needs no configuration file. (b) Run `gh alias list` in the guard and expand: reads the user's configuration on every `gh` call, adds a process, a parser and shell aliases. (c) Ask only when an alias is made: misses aliases that exist and edits of the file.

**No rule for edits of `gh`'s configuration file.** With (a) such an alias is harmless until it is called, and the call asks (if P-7 confirms that built-ins win).

**Left out of the name list on purpose:** `extension`, `copilot`, `agent-task`, `preview`, `skill`: they run other programs or agents; the pipeline does not use them. The full list with reasons is in section 5.

## 5. Mode-aware questions and texts moved out of the spec (2026-12-26)

Source: 0059 `appsec` S-01 (LOW) and the decision of the main session. Read in `.claude/worktrees/0059-delivery` at 096719e; nothing was run. Line numbers in this section are those of that branch.

**Why.** The draft called its questions "a refusal in `auto` mode", but `envelope` (`guard.js:1330`) records `ask` in every mode. `harness/README.md` G-9 and `docs/kanit/0004-t1.md` B-1 record that in `auto` no dialog opened and the harmless commands ran. Sessions run in `auto`, so the rules were not proven to hold there. `pathless` (`:1335`) already decides by mode, but its refusal text is fixed and hides the reason, and the agent needs the reason to know what to do next (7.3). Hence the helper `closed`. `ASK_MODES` is `default`, `plan` and `acceptEdits` (`policy.js:20`); an event without a mode counts as one of them.

**Why the older questions stay on `envelope`.** A refusal in `auto` would make the CEO-approved merge into `main` impossible from a session.

**How the tests tell the modes apart.** The fourth argument of `gb` (`guard.sh:146`) is the permission mode; `-` leaves the field out. `gb` prints `deny` for exit code 2, `ask` for a question, `allow` for no output. `has` (`:164`) reads the question from stdout, `errhas` (`:165`) the refusal from stderr. If one reason refuses, only the refusing reasons are printed (`guard.js:2341` to `:2344`), so a refused merge into `main` does not show the `main` text.

**Existing rows whose result changes.** This replaces "no existing row changes its result" in section 3. All five become stricter, only in `auto`:

| Line | Row | Why |
|---|---|---|
| 1732 | `gh -X DELETE api repos/o/r/issues/1` | `-X` before the first name is ambiguous (7.2), so UNKNOWN joins the `gh api` question. The list reader `i4` uses one letter for both modes, so the row moves to the new block, one row per mode |
| 2205 | `0034 AC-4 (c) the checks fail at once` | the stub fails for the checks and answers `test` for the base: the CI line of 0059 |
| 3051 | `0059 AC-1 oversized` | CI line |
| 3052 | `0059 AC-1 checks query fails` | CI line; the text is read with `errhas` in `auto` |
| 3053 | `0059 AC-1 checks query fails, base main` | CI line; the refusal does not name `main` |

Unchanged, by reading: 3054 (`base query fails`: the unknown base stays on `envelope`, the CI line needs a known base); 2196 to 2204 (a killed lookup is `ghLate`, no CI line); 42 and the row `gh-fails-for-checks` of `0058 AC-12` (run without a mode, so still a question); the `-R`, `GH_REPO=` and `foreach` rows (they name a pull request, the options before the name are `-R` or `--repo`, and nothing before `gh` starts with `-` or `GIT_`). Until now a new question could hide behind an old one in a row that expects `ask`; from now on it turns the row into a refusal in `auto`, which is why these rows were read again.

**Consequence.** The delivery changes lines under `harness/test/`, so the exception of `CLAUDE.md` rule 4 does not apply: the CEO approves the merge into `main` himself.

**Same repository, detail.** `gh` prefers the remote `upstream`, then `github`, then `origin` (source gh v2.108.0). Lookup and merge choose alike only while the call changes neither remotes, default repository nor base; after such a change the merge asks.

**Names left out of the lists of 7.2, so they ask.** `co` (a default alias, replaceable) and `help` (a hand-written alias may replace it, inference); `extension(s)`, `ext`, `copilot`, `agent-task(s)`, `agent(s)`, `preview`, `skill(s)`, `aw`, `stack`, `webhook` (they can run foreign code); `credits`, `licenses`, `send-telemetry` and the help topics (not read, not needed).

**Routes named in 0059 `appsec` S-02.** All are covered by 0060: another repository (AC-1); `cd <worktree>`, `git switch` and `git co` before a merge without a number, `gh pr edit --base` (AC-3); `gh mg`, `gh pr mg` (AC-8); `gh alias set`, `gh pr update-branch` (AC-7).
