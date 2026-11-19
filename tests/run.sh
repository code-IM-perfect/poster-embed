#!/usr/bin/env bash
# poster-embed test suite — needs only bash and the tools poster-embed itself
# requires (curl, jq).  No network access, no video tools: the tests use
# --print-names on empty .mp4 files.
#
#   tests/run.sh [path/to/poster-embed]
set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PE="${1:-$ROOT/poster-embed}"
PE="$(cd -- "$(dirname -- "$PE")" && pwd)/$(basename -- "$PE")"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/poster-embed-test.XXXXXX")"
trap 'rm -rf -- "$TMP"' EXIT

# keep the user's real config/key out of the tests
export XDG_CONFIG_HOME="$TMP/config"
unset TMDB_API_KEY

pass=0; fail=0
check() {  # NAME EXPECTED ACTUAL
  if [ "$2" = "$3" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    printf 'FAIL: %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
  fi
}

# rows of titles.tsv as "file|title|year", padding removed
tsv_rows() {
  grep -v '^#' "$1" | while IFS=$'\t' read -r f t y; do
    f="$(printf '%s' "$f" | sed 's/[[:space:]]*$//')"
    t="$(printf '%s' "$t" | sed 's/[[:space:]]*$//')"
    printf '%s|%s|%s\n' "$f" "$t" "$y"
  done
}

# --- name parsing ---------------------------------------------------------
# file name | expected title | expected year
CASES='
Mad.Max.mp4|Mad Max|
Malcolm.X.mp4|Malcolm X|
Rocky.2.mp4|Rocky 2|
Johnny.English.mp4|Johnny English|
2012.1080p.mp4|2012|
2012.2009.1080p.BluRay.x264.mp4|2012|2009
1917.2019.1080p.WEB-DL.mp4|1917|2019
Blade.Runner.2049.2017.2160p.UHD.mp4|Blade Runner 2049|2017
0.5.mm.2014.720p.AMZN.WEB-DL.DD+5.1.H.264-Fxe.mp4|0.5 mm|2014
3.10.to.Yuma.2007.1080p.BluRay.mp4|3.10 to Yuma|2007
Movie.Name.2010.Directors.Cut.1080p.mp4|Movie Name|2010
The_Matrix_(1999)_[1080p].mp4|The Matrix|1999
Some.Film.x264-GRP.mp4|Some Film|
Another Film (2015).mp4|Another Film|2015
'
LIB="$TMP/lib"; mkdir -p "$LIB"
while IFS='|' read -r file _ _; do
  [ -n "$file" ] && : >"$LIB/$file"
done <<<"$CASES"
: >"$LIB/movie-sample.mp4"          # small "sample" files are ignored
: >"$LIB/notes.txt"                 # not a video

"$PE" -m 0 --print-names "$LIB" >/dev/null 2>&1
check "print-names exit status" 0 "$?"
rows="$(tsv_rows "$LIB/posters/titles.tsv")"

while IFS='|' read -r file title year; do
  [ -n "$file" ] || continue
  got="$(printf '%s\n' "$rows" | grep -F -- "$file|" | head -n 1)"
  check "parse: $file" "$file|$title|$year" "$got"
done <<<"$CASES"

n_expected="$(printf '%s' "$CASES" | grep -c '|')"
check "sample/non-video files excluded" "$n_expected" "$(printf '%s\n' "$rows" | grep -c '|')"

# --- titles.tsv editing ------------------------------------------------------
# a corrected title survives a re-run; a deleted row is guessed again
sed -i -e 's/^Mad\.Max\.mp4\([[:space:]]*\)\tMad Max\([[:space:]]*\)\t/Mad.Max.mp4\1\tMad Max Beyond\2\t1985/' \
       -e '/^Rocky\.2\.mp4/d' "$LIB/posters/titles.tsv"
"$PE" -m 0 --print-names "$LIB" >/dev/null 2>&1
rows="$(tsv_rows "$LIB/posters/titles.tsv")"
check "edited row kept"   "Mad.Max.mp4|Mad Max Beyond|1985" "$(printf '%s\n' "$rows" | grep -F 'Mad.Max.mp4|')"
check "deleted row re-guessed" "Rocky.2.mp4|Rocky 2|" "$(printf '%s\n' "$rows" | grep -F 'Rocky.2.mp4|')"

# --- CLI basics ------------------------------------------------------------------
ver="$("$PE" --version)"
check "--version" "poster-embed $(sed -n 's/^VERSION="\(.*\)"$/\1/p' "$PE")" "$ver"
"$PE" --help | grep -q -- '--reset-all'
check "--help lists options" 0 "$?"
"$PE" --bogus >/dev/null 2>&1
check "unknown option fails" 1 "$?"
"$PE" "$TMP/does-not-exist" >/dev/null 2>&1
check "missing directory fails" 1 "$?"
"$PE" --reset-all -m 0 "$LIB" </dev/null >/dev/null 2>&1
check "--reset-all without mkv files fails" 1 "$?"

# --- nothing leaked into the real config -------------------------------------------
check "no key file written" "" "$(find "$TMP/config" -type f 2>/dev/null)"

printf '%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
