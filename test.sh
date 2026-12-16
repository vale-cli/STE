#!/bin/sh
#
# Two checks. Each rule carries its cases in a `tests:` block, run in
# isolation by `vale test`, which with `--coverage` also requires every rule
# to fire in some case. Then a maintenance page in each format is checked
# under the config the README gives and compared to a golden file, and its
# rewrite in fixtures/clean/ is required to produce nothing at all.
#
# The rewrite is the load-bearing half. A Vale rule that matches nothing
# loads, runs, and reports success, so "no alerts" only means something when
# a paired fixture proves the rules fire.
#
# STEDictionary reads a dictionary the user supplies. Here it is the sample
# list in fixtures/dictionary, which holds the words the fixtures use and
# no part of any specification.
#
# `./test.sh -u` rewrites the golden files instead of comparing.
set -eu

update=0
[ "${1:-}" = "-u" ] && update=1
status=0

root=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

vale=${VALE:-vale}

cp -R "$root/STE/styles" "$work/styles"
mkdir -p "$work/styles/config/scripts" "$work/styles/config/vocabularies"
python3 "$root/STE/styles/STEDictionary/dictionary.py" "$root/fixtures/dictionary/words.txt" \
	> "$work/styles/config/scripts/ste_words.tengo"
cp -R "$root/fixtures/vocabularies/Sample" "$work/styles/config/vocabularies/Sample"
sed "s|^StylesPath = .*|StylesPath = $work/styles|" "$root/.vale.ini" > "$work/.vale.ini"
mkdir -p "$root/testdata"

# The in-source cases.
(cd "$work" && "$vale" test --coverage styles/STE styles/STEDictionary) || status=1

# Alerts that share a line and column come back in whatever order the checks
# ran, and that order is not part of the contract. Sorting compares the set.
run() { # <fixture path, relative to root> -> alerts on stdout, sorted
	(cd "$root" && "$vale" --config "$work/.vale.ini" --output=line --no-global "$1" 2>&1 || true) |
		sort -t: -k2,2n -k3,3n -k4,4
}

for f in page.md page.adoc page.rst words.md; do
	golden=$root/testdata/$f.txt
	got=$(run "fixtures/$f")
	if [ "$update" -eq 1 ]; then
		printf '%s\n' "$got" > "$golden"
	elif [ ! -f "$golden" ]; then
		echo "FAIL $f: no golden file; run ./test.sh -u"
		status=1
	elif [ "$got" != "$(cat "$golden")" ]; then
		echo "FAIL $f"
		printf '%s\n' "$got" | diff -u "$golden" - || true
		status=1
	else
		echo "ok   $f ($(printf '%s' "$got" | grep -c . || true) alerts)"
	fi

	clean=$(run "fixtures/clean/$f")
	if [ -n "$clean" ]; then
		echo "FAIL clean/$f: the rewrite still violates the style"
		printf '%s\n' "$clean"
		status=1
	else
		echo "ok   clean/$f (clean)"
	fi
done

[ "$update" -eq 1 ] && echo "golden files rewritten"
exit $status
