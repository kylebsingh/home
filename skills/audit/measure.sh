#!/usr/bin/env bash
# Prints the audit's mechanical measurements for one repo, so audits compare
# like with like. The numbers point at where to read; they are not the verdict.
# Heuristics are grep-level and tuned for TypeScript/JavaScript.
#
# Usage: measure.sh <repo> [source-dir ...]   (source dirs default to src)
set -euo pipefail

repo=${1:?usage: measure.sh <repo> [source-dir ...]}
shift
dirs=("${@:-src}")
cd "$repo"

files=$(git ls-files -- "${dirs[@]}" | grep -E '\.(ts|tsx|js|jsx|mjs|svelte)$' | grep -vE '(\.test\.|\.spec\.|/tests?/|\.d\.ts$)' || true)
tests=$(git ls-files | grep -cE '(\.test\.|\.spec\.)' || true)
if [ -z "$files" ]; then echo "no source files under: ${dirs[*]}"; exit 1; fi

nonblank=$(echo "$files" | xargs cat | grep -cvE '^\s*$')
comments=$(echo "$files" | xargs cat | grep -cE '^\s*(//|/\*|\*)' || true)

echo "## Size"
echo "source files: $(echo "$files" | wc -l)   non-blank lines: $nonblank   test files: $tests"
echo
echo "## Largest source files (lines)"
echo "$files" | xargs wc -l | grep -v ' total$' | sort -rn | head -10
echo
echo "## Readability"
echo "comment lines: $comments ($(( comments * 100 / nonblank ))% of non-blank)"
echo "lines > 120 chars: $(echo "$files" | xargs awk 'length > 120' | wc -l)"
echo "lines > 180 chars: $(echo "$files" | xargs awk 'length > 180' | wc -l)"
echo
echo "## Unchecked assertions (non-null '!.' / '!)' / '!;')"
echo "$files" | xargs grep -cE '[A-Za-z0-9_)\]]!(\.|\)|;|,)' 2>/dev/null | awk -F: '$2>0 {t+=$2; print} END {print "total:", t+0}' | sort -t: -k2 -rn | head -11 || true
echo
echo "## Grab-bag module names"
echo "$files" | grep -iE '/(shared|utils?|common|helpers?|misc)(\.|/)' || echo "none"
echo
echo "## Repeated null guards (same 'if (!x)' 3+ times in one file)"
echo "$files" | xargs grep -oE 'if \(!\s*[A-Za-z_][A-Za-z0-9_.]*\)' 2>/dev/null | sort | uniq -c | awk '$1>=3' | sort -rn | head -15 || true
echo
echo "## Boolean parameters (check for flags passed down, and literal true/false at call sites)"
echo "$files" | xargs grep -nE '\([^)]*\b[a-zA-Z]+\??: boolean\b' 2>/dev/null | grep -vE '^\S+:\s*(//|\*)' | grep -vE 'readonly ' | cut -c1-160 | head -30 || true
echo
echo "## Entry-point exports"
for entry in $(echo "$files" | grep -E '/index\.(ts|tsx|js)$' | head -10); do
  n=$(grep -oE '^export (type )?\{[^}]*\}' "$entry" | tr ',' '\n' | grep -c . || true)
  d=$(grep -cE '^export (const|function|class|interface|type [A-Za-z]+ =|async function)' "$entry" || true)
  echo "$entry: $(( n + d ))"
done
echo
echo "## Architecture (source files per technical-layer folder name; FSA prefers domain slices)"
git ls-files -- "${dirs[@]}" | grep -oiE '(^|/)(controllers?|services?|repositor(y|ies)|models?|handlers?|views?|dao|dto)/' \
  | sed 's#^/##' | sort | uniq -c | sort -rn | head -10 || true
echo "ADR / decision files: $(git ls-files | grep -ciE '(^|/)(adrs?|decisions?)/|(^|/)adr-[0-9]' || true)"
