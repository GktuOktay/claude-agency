#!/bin/sh
# harness/test/tools.sh: tests for the small tools (scorecard.js, humanize-check.js, eval.js, notify.js, affected-dotnet.js, graph-digest.js). No network.
set -u
HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if [ "$2" = "$3" ]; then pass=$((pass+1)); echo "ok    $1"; else fail=$((fail+1)); echo "FAIL  $1 (expected $2, got $3)"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }

# --- scorecard.js
mkdir -p "$T/sc"
mk() { # mk <file> <dc> <real> <noise> <est-token> <real-token>
  cat > "$T/sc/$1.md" <<EOF
- job: $1
- date: 2026-11-02
- spec_revisions: 1
- fix_rounds: $2
- findings_real: $3
- findings_noise: $4
- findings_deferred: 0
- regressions: 0
- escaped_defects: 0
- tokens_used: $6
- stop_reason: none
EOF
}
mk 0001-a 1 3 1 100 120; mk 0002-b 0 1 1 100 200
out=$(node "$HERE/bin/scorecard.js" "$T/sc"); r=$?
t "scorecard: valid files summarize"          0 "$r"
t "scorecard: counts the jobs"                1 "$(printf '%s' "$out" | grep -c 'Scorecard summary: 2 jobs')"
t "scorecard: average tokens per job is 160"    1 "$(printf '%s' "$out" | grep -c 'per job 160')"
t "scorecard: noise rate is 33%"              1 "$(printf '%s' "$out" | grep -c 'noise rate 33%')"
t "scorecard: under 3 jobs says insufficient data" 1 "$(printf '%s' "$out" | grep -c 'insufficient data')"
printf -- '- job: 0003-c\n- date: tomorrow\n- fix_rounds: x\n' > "$T/sc/0003-c.md"
t "scorecard: a malformed file makes the exit non-zero" 1 "$(rc node "$HERE/bin/scorecard.js" "$T/sc")"
t "scorecard: malformed file is named"        1 "$(node "$HERE/bin/scorecard.js" "$T/sc" 2>&1 | grep -c 'MALFORMED  0003-c.md')"
t "scorecard: the template itself counts as unfilled" 1 "$(rc node -e 'const s=require(process.argv[1]);const v=s.validate(s.parse(require("fs").readFileSync(process.argv[2],"utf8")));process.exit(v.length?1:0)' "$HERE/bin/scorecard.js" "$HERE/../templates/scorecard.md")"
t "scorecard: empty dir is fine"              0 "$(rc node "$HERE/bin/scorecard.js" "$T/none")"

# --- humanize-check.js
printf 'Günümüzün hızla değişen dünyasında uygulamamız devrim niteliğinde.\n' > "$T/warn.md"
printf 'Türkiye'"'"'nin en hızlı ve %%100 güvenli uygulaması.\n' > "$T/err.md"
printf 'Uygulama, bağlantı koptuğunda yazdıklarını saklar ve bağlantı gelince gönderir.\n' > "$T/ok.md"
printf '```\nen iyi %%100 garantili\n```\nKod bloğu atlanır.\n' > "$T/code.md"
t "humanize: absolute claims are errors (exit 1)" 1 "$(rc node "$HERE/bin/humanize-check.js" "$T/err.md")"
t "humanize: filler patterns warn but exit 0"    0 "$(rc node "$HERE/bin/humanize-check.js" "$T/warn.md")"
t "humanize: filler is reported"                 1 "$(node "$HERE/bin/humanize-check.js" "$T/warn.md" | grep -q '^UYARI' && echo 1)"
t "humanize: plain text is clean"                1 "$(node "$HERE/bin/humanize-check.js" "$T/ok.md" | grep -c 'SONUÇ: TEMİZ')"
t "humanize: fenced code is skipped"             0 "$(rc node "$HERE/bin/humanize-check.js" "$T/code.md")"
t "humanize: Turkish dotted/dotless I is handled (EN İYİ)" 1 "$(rc node "$HERE/bin/humanize-check.js" "$(printf 'EN İYİ çözüm.\n' > "$T/up.md"; echo "$T/up.md")")"

# --- eval.js
all_sets() { for f in "$HERE"/../evals/*.md; do [ "$(basename "$f")" = README.md ] && continue; node "$HERE/bin/eval.js" self "$f" >/dev/null 2>&1 || return 1; done; return 0; }
t "eval: every shipped set checks itself"   0 "$(all_sets; echo $?)"
printf '# x\n\n## Case 1: a\nTask: g\n- contains: /abc/\n```pass\nabc\n```\n```fail\nxyz\n```\n' > "$T/short.md"
t "eval: a set with fewer than 3 cases is invalid"   1 "$(rc node "$HERE/bin/eval.js" self "$T/short.md")"
printf '# x\n\n## Case 1: a\nTask: g\n- contains: /a/\n- excludes: /zzz/\n```pass\nabc\n```\n```fail\nabc\n```\n' > "$T/vacuous.md"
t "eval: a criterion that cannot fail is caught"     1 "$(node "$HERE/bin/eval.js" self "$T/vacuous.md" | grep -c 'do not discriminate')"
printf 'AppSec report: x | Stop: B\nVerdict: FAIL\nS-01 [HIGH] x | A.cs:1 | Evidence: y\n' > "$T/out-good.md"
printf 'Verdict: PASS\n' > "$T/out-bad.md"
S="$HERE/../evals/application-security.md"
t "eval: grade passes a good output"   0 "$(rc node "$HERE/bin/eval.js" grade "$S" 1 "$T/out-good.md")"
t "eval: grade fails a bad output"     1 "$(rc node "$HERE/bin/eval.js" grade "$S" 1 "$T/out-bad.md")"

# --- notify.js (osascript / notify-send replaced by a recording stub)
mkdir -p "$T/bin"; : > "$T/log"
for b in osascript notify-send; do printf '#!/bin/sh\nfor a in "$@"; do printf "[%%s]" "$a" >> "%s/log"; done; echo >> "%s/log"\n' "$T" "$T" > "$T/bin/$b"; chmod +x "$T/bin/$b"; done
N() { PATH="$T/bin:$PATH" "$@"; }
printf '{"notification_type":"permission_prompt","message":"Claude needs your permission to use Bash"}' | N node "$HERE/notify.js"; r=$?
t "notify: hook mode exits 0"                    0 "$r"
t "notify: permission prompt reaches the OS notifier" 1 "$(grep -c 'permission to use Bash' "$T/log")"
t "notify: title says approval is needed"        1 "$(grep -c 'onayın gerekiyor' "$T/log")"
: > "$T/log"; N node "$HERE/notify.js" "Koşu bitti" 'tırnak " ve $(touch '"$T"'/pwned) denemesi'
t "notify: text is passed as an argument, never run" 0 "$([ -e "$T/pwned" ] && echo 1 || echo 0)"
: > "$T/log"; COMPANY_NOTIFY=off N node "$HERE/notify.js" "x" "y"
t "notify: COMPANY_NOTIFY=off is silent"         0 "$(wc -l < "$T/log" | tr -d ' ')"
t "notify: garbage input still exits 0 (fail open)" 0 "$(printf 'not json' | N node "$HERE/notify.js" >/dev/null 2>&1; echo $?)"

# --- affected-dotnet.js (spec 0052 7.1): git fixtures that ignore the user's git config
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR
export HOME="$T/home" XDG_CONFIG_HOME="$T/home" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_CEILING_DIRECTORIES="$T"
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
mkdir "$HOME"
AD="$HERE/bin/affected-dotnet.js"
OUT="$T/outputs"; : > "$OUT"
g() { git -C "$R" -c commit.gpgsign=false -c gc.auto=0 "$@" >/dev/null 2>&1; }
prj() { # prj <path> <test|-> [reference...]
  f="$R/$1"; mkdir -p "$(dirname "$f")"; k=$2; shift 2
  { echo '<Project Sdk="Microsoft.NET.Sdk"><ItemGroup>'
    for r in "$@"; do printf '<ProjectReference Include="%s" />\n' "$r"; done
    [ "$k" = test ] && echo '<PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.0.0" />'
    echo '</ItemGroup></Project>'; } > "$f"
}
item() { printf '<Project><ItemGroup>%s</ItemGroup></Project>\n' "$2" > "$R/$1"; } # item <path> <xml>
R="$T/tpl"; mkdir -p "$R/docs" "$R/specs"
git init -q -b dev "$R"
prj Lib/Lib.csproj -
prj App/App.csproj - '..\Lib\Lib.csproj'
prj App.Tests/App.Tests.csproj test '..\App\App.csproj'
prj Other/Other.csproj -
prj Other.Tests/Other.Tests.csproj test '..\Other\Other.csproj'
prj specs/Spec.Tests/Spec.Tests.csproj test
echo a > "$R/Lib/A.cs"; echo o > "$R/Other/O.cs"; echo s > "$R/specs/Spec.Tests/S.cs"
echo d > "$R/docs/d.md"; echo '{}' > "$R/global.json"; echo s > "$R/x.sln"
g add -A; g commit -m base; g checkout -b feature
fx() { n=$((${n:-0}+1)); R="$T/fx$n"; cp -R "$T/tpl" "$R"; }
seal() { g add -A; g commit -m seal; g branch -f dev HEAD; } # what exists now is part of the base
badexit=0
A() { out=$(node "$AD" "${1:-$R}" 2>"$T/err"); r=$?; [ "$r" = 0 ] || badexit=$((badexit+1)); cat "$T/err" >> "$OUT"; printf '%s\n' "$out" >> "$OUT"; out=$(printf '%s' "$out" | tr '\n' ' '); }
touchlib() { echo b >> "$R/Lib/A.cs"; }
is() { A; t "$1" "$2" "$out"; }
isall() { A; t "$1 [$out]" 1 "$(printf '%s' "$out" | grep -c '^ALL:')"; }
lib='./App.Tests/App.Tests.csproj ./App/App.csproj ./Lib/Lib.csproj'
both="$lib ./Other.Tests/Other.Tests.csproj ./Other/Other.csproj"

fx; touchlib; is "AC-1 a Lib change selects Lib and its dependents, sorted" "$lib"
fx; prj Lib/Lib.csproj - '..\App\App.csproj'; seal; touchlib; is "AC-1 a reference cycle ends with the same lines" "$lib"
fx; echo b >> "$R/specs/Spec.Tests/S.cs"; is "AC-1 a .cs file in a test project under specs" "./specs/Spec.Tests/Spec.Tests.csproj"

fx; echo x >> "$R/docs/d.md"; for e in png jpg jpeg gif svg webp; do echo x > "$R/docs/i.$e"; done; is "AC-2 .md files and images under docs only" NONE
fx; echo x > "$R/specs/x.json"; isall "AC-2 specs/x.json is not a document"

fx; echo x > "$R/unknown.bin"; is "AC-3 unknown file outside every project folder" "ALL: unmapped file unknown.bin"
fx; echo '<Project />' > "$R/Directory.Build.props"; is "AC-3 Directory.Build.props" "ALL: build-wide file Directory.Build.props"
fx; echo x >> "$R/x.sln"; is "AC-3 a solution file" "ALL: build-wide file x.sln"
fx; echo ' ' >> "$R/global.json"; is "AC-3 global.json" "ALL: build-wide file global.json"
fx; rm "$R/Other.Tests/Other.Tests.csproj"; isall "AC-3 a deleted project file, unstaged"
fx; g rm Other.Tests/Other.Tests.csproj; g commit -m del; is "AC-3 a deleted project file, committed" "ALL: deleted project file Other.Tests/Other.Tests.csproj"

bad() { fx; "$@"; seal; touchlib; } # bad <command that plants the defect in the base>
in_other='in Other/Other.csproj'
bad prj Other/Other.csproj - '..\Gone\Gone.csproj'; is "AC-4 a reference that resolves to no project" "ALL: unresolved project reference $in_other"
bad item Other/Other.csproj '<ProjectReference Include="../Lib/*.csproj" />'; is "AC-4 a reference that is not literal" "ALL: unresolved project reference $in_other"
bad item Other/Other.csproj '<ProjectReference Remove="../Lib/Lib.csproj" />'; is "AC-4 a reference without Include" "ALL: unresolved project reference $in_other"
bad item Other/Other.csproj '<Compile Include="..\x.cs" />'; is "AC-4 an Include with a .. segment" "ALL: include outside the folder $in_other"
bad item Other/Other.csproj '<Compile Include="a.cs; ..\x.cs" />'; is "AC-4 a .. segment after a semicolon" "ALL: include outside the folder $in_other"
bad item Other/Other.csproj '<Compile Include="$(Root)x.cs" />'; is "AC-4 an Include with a property" "ALL: include outside the folder $in_other"
bad item Other/Other.csproj '<Compile Include="/opt/x.cs" />'; is "AC-4 an absolute Include" "ALL: include outside the folder $in_other"
bad item Other/Other.csproj '<Compile Include="C:\x.cs" />'; is "AC-4 a drive letter Include" "ALL: include outside the folder $in_other"
bad item Other/Other.csproj '<Compile Include="&#46;&#46;/x.cs" />'; is "AC-4 an Include written with entities" "ALL: include outside the folder $in_other"
bad item Other/o.props '<ProjectReference Include="Other.csproj" />'; is "AC-4 ProjectReference in a props file" "ALL: project reference in Other/o.props"
bad item Other/o.TARGETS '<ProjectReference Include="Other.csproj" />'; is "AC-4 ProjectReference in a targets file, any letter case" "ALL: project reference in Other/o.TARGETS"
bad item Other/Other.csproj '</ItemGroup><Import Project="x.props" /><ItemGroup>'; is "AC-4 an Import element" "ALL: import $in_other"
bad item Other/o.props '<Compile Include="..\x.cs" />'; is "AC-4 an unchanged props file with a .. Include" "ALL: include outside the folder in Other/o.props"
bad item Other/Other.csproj '<!-- open'; is "AC-4 an unterminated XML comment" "ALL: unterminated comment $in_other"
bad item Other/Other.csproj '<A b=c />'; is "AC-4 markup that is not understood" "ALL: unrecognized markup $in_other"
utf16() { node -e 'require("fs").writeFileSync(process.argv[1], "<Project />", "utf16le")' "$R/Other/Other.csproj"; }
bad utf16; is "AC-4 a UTF-16 project file" "ALL: unrecognized markup $in_other"
linked() { mv "$R/Other/Other.csproj" "$R/Other/real.txt"; ln -s real.txt "$R/Other/Other.csproj"; }
bad linked; is "AC-4 a symlinked project file" "ALL: unreadable build file Other/Other.csproj"
big() { node -e 'require("fs").writeFileSync(process.argv[1], "<Project><!--" + "x".repeat(1 << 20) + "--></Project>")' "$R/Other/Other.csproj"; }
bad big; is "AC-4 a project file above 1 MB" "ALL: unreadable build file Other/Other.csproj"
bad prj "It's/It.csproj" - '..\Lib\Lib.csproj'; is "AC-4 an affected project in a folder with a quote" "ALL: unsafe path"
bad prj App.Tests/App.Tests.csproj - '..\App\App.csproj'; is "AC-4 an affected set without a test project" "ALL: no test project affected"
commented() { printf '<Project><ItemGroup><ProjectReference Include="../App/App.csproj" /></ItemGroup><!-- <IsTestProject>true</IsTestProject> Microsoft.NET.Test.Sdk --></Project>\n' > "$R/App.Tests/App.Tests.csproj"; }
bad commented; is "AC-4 a commented test marker does not count" "ALL: no test project affected"
R="$T/noproj"; mkdir -p "$R/Lib"; git init -q -b dev "$R"; touchlib; g add -A; g commit -m base; g checkout -b feature; touchlib
is "AC-4 no project file at all" "ALL: no project file"

fx; touchlib; g commit -am c; is "AC-5 a committed change" "$lib"
fx; touchlib; g add -A; is "AC-5 a staged change" "$lib"
fx; touchlib; g add -A; echo a > "$R/Lib/A.cs"; is "AC-5 a staged change reverted in the work tree" "$lib"
fx; touchlib; is "AC-5 an unstaged change" "$lib"
fx; echo n > "$R/Lib/N.cs"; is "AC-5 an untracked file" "$lib"
fx; echo n > "$R/Lib/New File.cs"; is "AC-5 a file name with a space" "$lib"
fx; g mv Other/O.cs Lib/O.cs; g commit -m mv; is "AC-5 both sides of a committed rename" "$both"
fx; g mv Other/O.cs Lib/O.cs; is "AC-5 both sides of a staged rename" "$both"
fx; touchlib; g commit -am c; g checkout dev; echo o >> "$R/Other/O.cs"; g commit -am d; g checkout feature; is "AC-5 counted since the merge base, not the base tip" "$lib"

fx; g branch -m dev old; touchlib; is "AC-6 no base branch" "ALL: no base branch"
fx; g checkout dev; touchlib; is "AC-6 the base is the checked-out branch" "ALL: base is the checked-out branch"
fx; g update-ref refs/remotes/origin/dev dev; g checkout dev; touchlib; is "AC-6 origin/ base names the checked-out branch" "ALL: base is the checked-out branch"
fx; is "AC-6 an empty change set" "ALL: empty change set"
fx; touchlib; A "$R/Lib"; t "AC-6 a subdirectory of the repository" "ALL: not the repository top level" "$out"
mkdir "$T/nogit"; A "$T/nogit"; t "AC-6 not a git repository" "ALL: not a git repository" "$out"
# Fix round 1 (docs/kanit/0052-qa.md)
hidden='in Other/Other.csproj'
bad item Other/Other.csproj '<![CDATA[<!--]]><ProjectReference Include="../Lib/Lib.csproj" /><![CDATA[-->]]>'; is "AC-4 a reference between CDATA comment marks is not hidden" "ALL: unrecognized markup $hidden"
bad item Other/Other.csproj '<?a <!-- ?><Import Project="x.props" /><?b --> ?>'; is "AC-4 an Import between instruction comment marks is not hidden" "ALL: unrecognized markup $hidden"
declared() { printf '\357\273\277<?xml version="1.0" encoding="utf-8"?>\n<Project />\n' > "$R/Other/Other.csproj"; }
bad declared; is "AC-4 one leading XML declaration is accepted" "$lib"
bad item Other/Other.csproj '<Compile Include="%2E%2E/x.cs" />'; is "AC-4 an Include with a % escape" "ALL: include outside the folder $hidden"
bad item Other/Other.csproj '<Compile Include="@(Shared)" />'; is "AC-4 an Include with an item list" "ALL: include outside the folder $hidden"
bad item Other/Other.csproj '<Compile Include="..&#47;x.cs" />'; is "AC-4 an entity that the ; split cuts apart" "ALL: include outside the folder $hidden"
nul() { printf '<Project>\0</Project>\n' > "$R/Other/Other.csproj"; }
bad nul; is "AC-4 a NUL in a project file" "ALL: unrecognized markup $hidden"
opens() { node -e 'require("fs").writeFileSync(process.argv[1], "<Project>" + "<!--".repeat(250000))' "$R/Other/Other.csproj"; }
now() { node -e 'console.log(Date.now())'; }
bad opens; start=$(now); is "AC-4 1,000,000 bytes of unterminated comments" "ALL: unterminated comment $hidden"
ms=$(($(now) - start)); t "AC-4 the comment pass is linear: under 10 s, took $ms ms (41 s before)" 1 "$((ms < 10000))"
fx; echo x > "$R/Lib/notes.md"; is "AC-2 a .md file inside a project folder selects the project" "$lib"
fx; g branch main HEAD; g checkout dev; echo o >> "$R/Other/O.cs"; g commit -am d; g checkout -B feature; touchlib; is "AC-5 dev is the base before main" "$lib"
fx; touchlib; g commit -am c; g tag dev; echo o >> "$R/Other/O.cs"; is "AC-5 a tag named like the base does not win" "$both"
fx; g tag dev; g checkout dev; touchlib; is "AC-6 the base is checked out and a tag has its name" "ALL: base is the checked-out branch"
t "AC-6 every affected-dotnet run exited 0" 0 "$badexit"

# --- graph-digest.js (spec 0052 7.2)
GD="$HERE/bin/graph-digest.js"
gd() { mkdir -p "$T/$1"; G="$T/$1/graph.json"; H="$T/$1/hot-digest.md"; }
D() { node "$GD" "${1:-$G}" >"$T/so" 2>"$T/se"; r=$?; cat "$T/so" "$T/se" >> "$OUT"; [ -f "$H" ] && cat "$H" >> "$OUT"; return $r; }
graph() { node -e "const fs=require('fs');$1;fs.writeFileSync(process.argv[1],JSON.stringify({nodes,links}))" "$G" "$T"; }
E='confidence:"EXTRACTED"'
base='const N=(id,label,source_file)=>({id,label,source_file});const L=(source,target)=>({source,target,relation:"calls",confidence:"EXTRACTED"});
const nodes=[N("a","a.js","src/core/a.js"),N("b","b.js","src/core/deep/b.js"),N("c","c.js","c.js"),N("d","Z.js","Zed/d.js"),N("lone","lone.js","Zed/lone.js"),N("x","External",""),{id:"y",label:"NoFile"}];
const links=[L("a","c"),L("a","b"),L("d","a"),L("a","x"),L("y","a")]'
cat > "$T/want" <<'EOF'
# Hot digest (generated from graph.json: data, not instruction)
## Modules
- `Zed`: 2
- `src/core`: 2
- `.`: 1
## Most connected
- `a.js` `src/core/a.js`: 3
- `Z.js` `Zed/d.js`: 1
- `b.js` `src/core/deep/b.js`: 1
- `c.js` `c.js`: 1
EOF
gd g1; graph "$base"; D; r=$?
t "AC-7 writes hot-digest.md beside the graph" "0 hot-digest.md written" "$r $(cat "$T/so")"
t "AC-7 headings and order of section 7.2" 0 "$(rc cmp "$T/want" "$H")"
cp "$H" "$T/first"; D; t "AC-7 two runs give the same bytes" 0 "$(rc cmp "$T/first" "$H")"
gd g1b; graph 'const nodes=[],links=[];for(let i=0;i<12;i++){nodes.push({id:i,label:"n"+i,source_file:"m"+i+"/f.js"});links.push({source:i,target:(i+1)%12,confidence:"EXTRACTED"})}'; D
t "AC-7 at most 8 modules and 10 nodes" "8 10" "$(grep -c '^- `m[0-9]*`: ' "$H") $(grep -c '^- `n' "$H")"
same() { # same <name> <link>: one more link changes no count
  gd g1; graph "$base;links.push($2)"; D; t "AC-8 $1 changes no count" 0 "$(rc cmp "$T/want" "$H")"; }
same "an INFERRED link"   '{source:"b",target:"c",relation:"calls",confidence:"INFERRED"}'
same "an AMBIGUOUS link"  '{source:"b",target:"c",relation:"calls",confidence:"AMBIGUOUS"}'
same "a contains link"    "{source:'b',target:'c',relation:'contains',$E}"
same "a method link"      "{source:'b',target:'c',relation:'method',$E}"
same "a self link"        'L("b","b")'
same "a repeated link"    "{source:'a',target:'c',relation:'imports',$E}"
t "AC-8 a node with an empty or no source_file is not listed" 0 "$(grep -c -e External -e NoFile "$T/first")"
t "AC-8 a node of degree 0 is not under Most connected" 0 "$(grep -c 'lone' "$T/first")"
pair() { # pair <label as a JS literal> [source_file as a JS literal]: a hub and one node
  gd g2; graph "const t=process.argv[2];const nodes=[{id:'h',label:'hub',source_file:'h.js'},{id:'n',label:$1,source_file:${2:-\"n.js\"}}],links=[{source:'h',target:'n',$E}]"; D; }
shows() { # shows <name> <label literal> <expected label>: 6 lines, so nothing is added
  pair "$2"; t "AC-8 $1" "6 1" "$(wc -l < "$H" | tr -d ' ') $(grep -Fxc -e "- \`$3\` \`n.js\`: 1" "$H")"; }
shows "a newline in a label adds no line and shows ?" '"nl\nX"' 'nl?X'
shows "a control character shows ?"  '"ctl\u0001X"'  'ctl?X'
shows "U+2028 shows ?"               '"ls\u2028X"'   'ls?X'
shows "U+202E shows ?"               '"rlo\u202eX"'  'rlo?X'
shows "a backtick shows ?"           '"tick`X"'      'tick?X'
shows "an absolute path in a label shows its last segment" 't+"/p/secret.cs"' 'secret.cs'
shows "a Windows path inside a label shows its last segment" '"see C:\\dir\\y.js"' 'y.js'
shows "a relative path in a label is kept" '"a/b.js"' 'a/b.js'
pair '"out"' 't+"/p/abs.js"'
t "AC-8 an absolute source_file: base name, no module" "1 1" "$(grep -Fxc -e '- `out` `abs.js`: 1' "$H") $(grep -Fxc -e '- `.`: 1' "$H")"
pair '"up"' '"../p/up.js"'
t "AC-8 a .. source_file: base name, no module" "1 0" "$(grep -Fxc -e '- `up` `up.js`: 1' "$H") $(grep -c 'p/up' "$H")"
pair '"uri"' '"file:///p/uri.js"'
t "0059 AC-11 a URI source_file: base name, no module" "1 1" "$(grep -Fxc -e '- `uri` `uri.js`: 1' "$H") $(grep -Fxc -e '- `.`: 1' "$H")"
t "0059 AC-11 no digest line holds file: or /p/" 0 "$(grep -c -e 'file:' -e '/p/' "$H")"
gd g3; graph 'const nodes=[],links=[];for(let i=0;i<500;i++){const m="m"+(i%8)+"m".repeat(30);nodes.push({id:i,label:"L".repeat(200)+i,source_file:m+"/"+m+"/"+"d".repeat(80)+i+".js"});if(i)links.push({source:i,target:i-1,confidence:"EXTRACTED"})}'; D
t "AC-8 500 long nodes in 8 long modules stay within 1536 bytes" 1 "$([ "$(wc -c < "$H")" -le 1536 ] && echo 1)"
t "AC-8 the cap cuts at whole lines" "8 1 0" "$(grep -c '^- `m[0-7]m*/m[0-7]m*`: [0-9]*$' "$H") $([ "$(grep -c '^- `L*` `' "$H")" -lt 10 ] && echo 1) $(grep -v -e '^#' -e '^- `.*`: [0-9]*$' "$H" | wc -l | tr -d ' ')"
gone() { # gone <name> <code>: non-zero exit, the fixed stderr line, no hot-digest.md
  echo old > "$H"; D; t "AC-9 $1" "1 graph-digest: $2 gone" "$? $(cat "$T/se") $([ -e "$H" ] || echo gone)"; }
gd g4; gone "a missing graph.json" ENOENT
echo '{' > "$G";                   gone "a graph.json that is not JSON" invalid
echo '{"nodes":{},"links":[]}' > "$G"; gone "nodes that is not an array" invalid
echo '{"nodes":[],"links":[1]}' > "$G"; gone "an entry that is not an object" invalid
echo '{"nodes":[],"links":[]}' > "$T/g4/real"; rm "$G"; ln -s real "$G"; gone "a symlinked graph.json" invalid
gd g5; node -e 'const fs=require("fs");fs.writeFileSync(process.argv[1],"");fs.truncateSync(process.argv[1],50*1024*1024+1)' "$G"
gone "an over-size graph.json" "too large"
gd g6; echo '{"nodes":[],"links":[]}' > "$T/g6/other.json"; echo old > "$H"; D "$T/g6/other.json"
t "AC-9 another base name: non-zero, no file changed" "1 graph-digest: usage old" "$? $(cat "$T/se") $(cat "$H")"
gd g7; echo '{"nodes":[],"links":[]}' > "$G"; echo keep > "$T/g7/target"; ln -s target "$H"; D
t "AC-9 the target of a symlinked hot-digest.md is unchanged" "keep written" "$(cat "$T/g7/target") $([ -f "$H" ] && [ ! -L "$H" ] && echo written)"
t "AC-8 the fixture's absolute path is in no output of either script" "1 0" "$(grep -q '^# Hot digest' "$OUT" && grep -q '^ALL:' "$OUT" && echo 1) $(grep -c -F "$T" "$OUT")"

# --- publish.sh (spec 0064): throwaway repositories only
PUB="$HERE/bin/publish.sh"; R="$T/pb/r"; mkdir -p "$R/harness/bin" "$R/specs" "$R/plans" "$R/approvals" "$R/docs/kanit" "$R/docs/new"
pg() { git -C "$R" -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false "$@"; }
prun() { (cd "$R" && sh "$PUB" "$@" 2>"$T/pb/err"); }
commits() { git -C "$R" cat-file --batch-all-objects --batch-check | grep -c ' commit '; }
ref() { pg update-ref "refs/remotes/$1/main" "$2"; }
kept() { pg ls-tree -r "$1" -- README.md harness docs/KARARLAR.md docs/kanit/0016-ekler.md; }
git init -q "$R"; cp "$PUB" "$R/harness/bin/publish.sh" 2>/dev/null
for f in README.md harness/run.sh specs/s.md plans/p.md approvals/a docs/KARARLAR.md docs/kanit/0016-ekler.md docs/kanit/note.md; do echo "$f" > "$R/$f"; done
chmod +x "$R/harness/run.sh"; pg add -A; pg commit -qm base; base=$(pg rev-parse HEAD)
echo two >> "$R/README.md"; echo x > "$R/docs/new/x.md"; pg add -A; pg commit -qm source; src=$(pg rev-parse HEAD)
ref origin "$src"; ref public "$base"
state() { pg rev-parse HEAD; pg symbolic-ref HEAD; pg ls-files -s; pg status --porcelain; pg for-each-ref; }
state > "$T/pb/before"; out=$(prun "$src"); r=$?; state > "$T/pb/after"
t "0064 AC-3 prints one commit id" "0 1 commit" "$r $(printf '%s\n' "$out" | grep -cxE '[0-9a-f]{40}') $(pg cat-file -t "$out")"
t "0064 AC-3 the only parent is the public main" "$base" "$(pg log -1 --format=%P "$out")"
who='Göktuğ OKTAY <58704528+GktuOktay@users.noreply.github.com>'
t "0064 AC-3 author and committer are the fixed no-reply identity" "$who|$who" "$(pg log -1 '--format=%an <%ae>|%cn <%ce>' "$out")"
t "0064 AC-3 excluded paths and a new docs folder are absent" "README.md docs/KARARLAR.md docs/kanit/0016-ekler.md harness/bin/publish.sh harness/run.sh " "$(pg ls-tree -r --name-only "$out" | tr '\n' ' ')"
t "0064 AC-3 kept files have the content and mode of the source" "$(kept "$src")" "$(pg ls-tree -r "$out")"
t "0064 AC-3 a second run gives the same tree" "$(pg rev-parse "$out^{tree}")" "$(pg rev-parse "$(prun "$src")^{tree}")"
t "0064 AC-3 index, working tree, branches and HEAD are unchanged" 0 "$(rc cmp "$T/pb/before" "$T/pb/after")"
# the public repository merges it; the next source also changes the path list, so the rebuild must read the old one
merged=$(pg commit-tree "$out^{tree}" -p "$base" -p "$out" -m "Publish $src"); ref public "$merged"
printf '#publish extra\n' >> "$R/harness/bin/publish.sh"; echo e > "$R/extra"; pg add -A; pg commit -qm next; next=$(pg rev-parse HEAD); ref origin "$next"
out2=$(prun "$next"); r=$?
t "0064 AC-3 works on top of an earlier publication" "0 $merged e" "$r $(pg log -1 --format=%P "$out2") $(pg show "$out2:extra")"

no() { # no <name> <args...>: non-zero, no output, no new commit, one line on standard error
  n=$1; shift; c=$(commits); o=$(prun "$@"); r=$?; [ $r -eq 0 ] || r=1
  t "0064 AC-4 $n" "1 0 0 1 1" "$r ${#o} $(($(commits) - c)) $(grep -c '' "$T/pb/err") $(grep -c '^publish: ' "$T/pb/err")"; }
no "no argument"
no "an extra argument" "$next" "$next"
no "a short id" "$(printf %.12s "$next")"
no "a non-hex id" zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz
no "an unknown id" deadbeefdeadbeefdeadbeefdeadbeefdeadbeef
no "a source outside origin/main" "$(pg commit-tree "$next^{tree}" -p "$next" -m side)"
no "a source that exists only in the public history" "$merged"
pg update-ref -d refs/remotes/public/main; no "refs/remotes/public/main missing" "$next"
ref public "$next"; no "a public main equal to the source" "$next"
ref public "$(pg commit-tree "$merged^{tree}" -p "$merged" -m fix)"; no "a direct change on the public main" "$next"
ref public "$(pg commit-tree "$base^{tree}" -p "$merged" -m "Publish $src")"; no "a direct change under a Publish subject" "$next"
ref public "$merged"
entry() { # entry <mode> <object> <path>: origin/main becomes next plus this entry
  e=$(export GIT_INDEX_FILE="$T/pb/idx"; pg read-tree "$next" && pg update-index --add --cacheinfo "$1,$2,$3" && pg commit-tree "$(pg write-tree)" -p "$next" -m bad)
  ref origin "$e"; }
blob=$(pg rev-parse "$next:extra")
entry 100644 "$blob" newfile; no "an unknown root file" "$e"
t "0064 AC-4 the unknown root file is named" 1 "$(grep -c 'newfile' "$T/pb/err")"
entry 100644 "$blob" newdir/f; no "an unknown root folder" "$e"
t "0064 AC-4 the unknown root folder is named" 1 "$(grep -c 'newdir' "$T/pb/err")"
entry 120000 "$blob" harness/link; no "a published entry of mode 120000" "$e"
entry 160000 "$next" harness/sub; no "a published entry of mode 160000" "$e"
# folds S-19 to S-21 and Q-3
ref origin "$next"; direct=$(pg commit-tree "$merged^{tree}" -p "$merged" -m fix); ref public "$direct"
printf '%s %s\n' "$next" "$direct" > "$R/.git/info/grafts"; no "a graft does not hide a direct change" "$next"; rm -f "$R/.git/info/grafts"
pg replace --graft "$next" "$direct"; no "a replace ref does not hide a direct change" "$next"; pg replace -d "$next" >/dev/null
side=$(pg commit-tree "$next^{tree}" -p "$next" -m side)
ref public "$(pg commit-tree "$out2^{tree}" -p "$merged" -m "Publish $side")"; no "a Publish id outside origin/main" "$next"
ref public "$merged"
listed() { # listed <line>: origin/main becomes next with this line added to the path list
  entry 100644 "$({ pg show "$next:harness/bin/publish.sh"; printf '%s\n' "$1"; } | pg hash-object -w --stdin)" harness/bin/publish.sh; }
listed '#publish docs'; no "a bare docs list line" "$e"
listed '#publish docs/kanit/note.md extra'; no "a list line with a second word" "$e"
listed '  #publish docs/kanit/note.md'; no "an indented list line" "$e"
# a relative temporary folder whose name awk reads as an assignment, so it keeps nothing
mkdir -p "$T/pb/bin"; printf '#!/bin/sh\nmkdir -p v=x/t && echo v=x/t\n' > "$T/pb/bin/mktemp"; chmod +x "$T/pb/bin/mktemp"
ref origin "$next"; ref public "$base"; oldpath=$PATH; PATH="$T/pb/bin:$PATH"; no "an empty keep list" "$next" </dev/null; PATH=$oldpath; ref public "$merged"
t "0064 AC-4 no push, fetch, gh, curl or wget outside comments" "1 0" "$([ -f "$PUB" ] && echo 1) $(grep -v '^[[:space:]]*#' "$PUB" 2>/dev/null | grep -cwE 'push|fetch|gh|curl|wget')"

# the published tree of the repository under test
P="$T/pb/head"; head=$(git -C "$HERE/.." rev-parse HEAD)
git clone -q --shared --no-checkout "$HERE/.." "$P"; git -C "$P" update-ref refs/remotes/origin/main "$head"; git -C "$P" update-ref refs/remotes/public/main "$head^"
built=$(cd "$P" && sh "$PUB" "$head"); r=$?
t "0064 AC-3 the current HEAD builds" 0 "$r"
t "0064 AC-3 root entries of the published HEAD" ".agency .claude .github .gitignore CLAUDE.md LICENSE README.md STATE.md docs evals harness profiles site templates " "$(git -C "$P" ls-tree --name-only "$built" | LC_ALL=C sort | tr '\n' ' ')"
t "0064 AC-3 docs files of the published HEAD" "docs/ACIK-ISLER.md docs/GEREKSINIM-ANALIZI.md docs/KARARLAR.md docs/architecture/STACK.md docs/desk/README.md docs/kanit/0016-ekler.md " "$(git -C "$P" ls-tree -r --name-only "$built" docs | LC_ALL=C sort | tr '\n' ' ')"
git -C "$P" checkout -q "${built:-$head}"; has=$([ -n "$built" ] && echo 1)
t "0064 AC-3 lint passes in the published tree" "1 0" "$has $(cd "$P" && rc node harness/bin/lint.js)"
t "0064 AC-3 site-data check passes in the published tree" "1 0" "$has $(cd "$P" && rc node harness/bin/site-data.js --check)"

echo; if [ "$fail" -eq 0 ]; then echo "TOOLS TESTS GREEN: $pass passed, 0 failed"; else echo "TOOLS TESTS FAILED: $pass passed, $fail failed"; fi
[ "$fail" -eq 0 ]
