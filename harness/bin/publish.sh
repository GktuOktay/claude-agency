#!/bin/sh
# harness/bin/publish.sh <source> (spec 0064): build the commit that publishes a tested main. Local only.
#
# <source> is the full 40-character id of a commit in refs/remotes/origin/main. The parent is always
# refs/remotes/public/main. Prints the new commit id and nothing else; on refusal: one line, non-zero exit.
# The public main is accepted only when it is an older ancestor of <source>, or an earlier publication
# whose tree can be rebuilt. After a direct change there: apply it privately, then
# `git merge -s ours <public main>` (a plain merge deletes the notes).
#
# Publication, each time, only when the CEO orders the release:
# 1. <source> is the head of the private main. The `check` run on exactly this commit completed with success.
# 2. Fetch both remotes. <public main> is the id `git ls-remote` gives for main at the full public address;
#    refs/remotes/public/main equals it. Run publish.sh <source> from a clean checkout of <source>; for a
#    rollback, of the private main.
# 3. `git rev-list <public main>..<commit>` prints exactly one id, <commit>. The full check passes on the
#    built commit (fresh clone, origin/main then set to the current public main). A scan of the added lines
#    finds no token or key, and no home path or email address except the no-reply identity below,
#    *.invalid addresses, ~/ and $HOME paths without a person's name, and invented paths or addresses under
#    harness/test/; the approval request lists every hit.
# 4. The approval request shows the run id, <public main>, <commit> and
#    `git -c core.quotePath=true diff --raw --no-renames --abbrev=40 <public main> <commit>`, added paths
#    first. It says: "Disclosure is final at the push of the temporary branch; a revert does not withdraw it."
# 5. After approval: push by full address to the branch publish/<first 12 of source>; open a PR titled
#    `Publish <source>` with an empty body; wait for its check.
# 6. Just before the merge the public main is still the commit's parent. Merge with a merge commit and
#    --match-head-commit <commit>, subject `Publish <source>`, empty body.
# 7. <public main>^{tree}, read again, equals <commit>^{tree}; otherwise stop and report. Delete the
#    temporary branch.
# Rollback of a publication: the same way with an earlier main commit whose run was green (exempt from
# step 1), own approval. If its check is red (PB-1 forbids removing lines of approval.js), publish a
# corrected main.
#
# Path list: exact names, no patterns, read from this file in the commit being built.
# A top-level entry named in neither list is refused; under docs/ only the named files are published.
#publish .agency
#publish .claude
#publish .github
#publish .gitignore
#publish CLAUDE.md
#publish LICENSE
#publish README.md
#publish evals
#publish harness
#publish profiles
#publish site
#publish templates
#publish STATE.md
#publish docs/ACIK-ISLER.md
#publish docs/GEREKSINIM-ANALIZI.md
#publish docs/KARARLAR.md
#publish docs/architecture/STACK.md
#publish docs/desk/README.md
#publish docs/kanit/0016-ekler.md
#private specs
#private plans
#private approvals
set -eu
export GIT_NO_REPLACE_OBJECTS=1 GIT_GRAFT_FILE=/dev/null/none # a path that cannot exist: no grafts, no hint
die() { echo "publish: $*" >&2; exit 1; }
hex40() { [ ${#1} -eq 40 ] || return 1; case $1 in *[!0-9a-f]*) return 1 ;; esac; }
commit() { git rev-parse -q --verify "$1^{commit}"; }
in_main() { git merge-base --is-ancestor "$1" refs/remotes/origin/main 2>/dev/null; }

# build <commit>: print the published tree of that commit
build() {
  git cat-file blob "$1:harness/bin/publish.sh" >"$tmp/list" 2>/dev/null || die "no path list in $1"
  git -c core.quotePath=false ls-tree -r --full-tree "$1" >"$tmp/all" || die "cannot read the tree of $1"
  awk '
    FILENAME == ARGV[1] {
      if (($1 == "#publish" || $1 == "#private") && ($0 !~ /^#(publish|private) [^ ]+$/ || $2 == "docs")) {
        print "publish: bad path list line: " $0 > "/dev/stderr"; exit 1 }
      if ($1 == "#publish") { pub[$2] = 1; if (split($2, a, "/") > 1) parent[a[1]] = 1 }
      else if ($1 == "#private") priv[$2] = 1
      next
    }
    { path = substr($0, index($0, "\t") + 1); split(path, a, "/"); top = a[1] }
    top in priv { next }
    !(top in pub) && !((top in parent) && path != top) { bad = "unknown top-level entry: " top }
    !bad && !(top in pub) && !(path in pub) { next }
    !bad && $1 != "100644" && $1 != "100755" { bad = "mode " $1 " is not published: " path }
    bad { print "publish: " bad > "/dev/stderr"; exit 1 }
    { print }
  ' "$tmp/list" "$tmp/all" >"$tmp/keep" || return 1
  [ -s "$tmp/keep" ] || die "nothing to publish in $1"
  rm -f "$tmp/index"
  GIT_INDEX_FILE="$tmp/index" git -c core.splitIndex=false update-index --index-info <"$tmp/keep" || die "cannot build the index"
  GIT_INDEX_FILE="$tmp/index" git write-tree
}

[ $# -eq 1 ] || die "usage: publish.sh <40-character commit id of origin/main>"
src=$1
hex40 "$src" || die "not a full 40-character commit id"
[ "$(commit "$src")" = "$src" ] || die "unknown commit: $src"
in_main "$src" || die "not in origin/main: $src"
pub=$(commit refs/remotes/public/main) || die "refs/remotes/public/main is missing"
[ "$pub" != "$src" ] || die "the public main already is $src"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT; trap 'exit 1' HUP INT TERM

if ! git merge-base --is-ancestor "$pub" "$src"; then
  direct="the public main was changed directly; apply the change privately, then git merge -s ours $pub"
  subject=$(git log -1 --no-show-signature --format=%s "$pub")
  id=${subject#Publish }
  [ "$id" != "$subject" ] && hex40 "$id" && in_main "$id" || die "$direct"
  old=$(build "$id") || exit 1
  [ "$old" = "$(git rev-parse "$pub^{tree}")" ] || die "$direct"
fi

tree=$(build "$src") || exit 1
name='Göktuğ OKTAY'; mail='58704528+GktuOktay@users.noreply.github.com'
GIT_AUTHOR_NAME=$name GIT_AUTHOR_EMAIL=$mail GIT_COMMITTER_NAME=$name GIT_COMMITTER_EMAIL=$mail \
  git -c i18n.commitEncoding=utf-8 commit-tree "$tree" -p "$pub" -m "Publish $src"
