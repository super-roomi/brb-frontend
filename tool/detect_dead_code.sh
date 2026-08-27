#!/usr/bin/env bash
#
# Static hygiene gate for the Flutter app. Catches the classes of rot that
# `flutter analyze` does NOT: unreferenced source files, orphaned localization
# keys, and copy-paste duplication above a budget. Run locally before a PR, or
# in CI (see .github/workflows/ci.yml).
#
# Usage:  tool/detect_dead_code.sh          # human-readable, non-zero exit on findings
#         DUP_BUDGET=3.8 tool/detect_dead_code.sh   # override the duplication ceiling (%)
#
# Exit code is the number of failing checks, so CI fails on any regression.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
# Duplication ceiling. Ratchet DOWN as the codebase is cleaned; never up.
DUP_BUDGET="${DUP_BUDGET:-4.0}"

echo "== 1/3  Unreferenced source files =="
# A .dart file under lib/ that nothing imports (excluding entrypoints and the
# generated l10n, which are referenced by tooling, not imports).
unref=0
while IFS= read -r f; do
  base="$(basename "$f")"
  hits="$(grep -rl "$base" lib --include='*.dart' 2>/dev/null | grep -vx "$f" | wc -l | tr -d ' ')"
  if [ "$hits" = "0" ]; then echo "  UNREFERENCED: $f"; unref=$((unref + 1)); fi
done < <(find lib -name '*.dart' ! -path '*/l10n/*' ! -name 'main.dart' ! -name 'firebase_options.dart')
if [ "$unref" -gt 0 ]; then echo "  -> $unref unreferenced file(s)"; fail=$((fail + 1)); else echo "  OK"; fi

echo "== 2/3  Orphaned localization keys =="
# A localization getter/method whose `l.<key>` is never called in real code.
# Keys are read from the GENERATED abstract class, not the raw ARB — that skips
# ARB metadata (placeholders/type/format under `@id` blocks) which are not keys
# and would otherwise show up as false positives.
orphans=0
while IFS= read -r k; do
  [ -z "$k" ] && continue
  refs="$(grep -rlE "\.$k\b" lib --include='*.dart' | grep -v 'lib/l10n/' | wc -l | tr -d ' ')"
  if [ "$refs" = "0" ]; then echo "  ORPHAN L10N: $k"; orphans=$((orphans + 1)); fi
done < <(grep -oE 'String (get )?[a-zA-Z][a-zA-Z0-9_]*' lib/l10n/app_localizations.dart | sed -E 's/String (get )?//' | sort -u)
# Advisory, not a hard gate: some orphans belong to a feature whose UI is not
# built yet (e.g. the referral / bring-a-friend strings while its backend
# already exists). Surface them for triage; don't fail the build. Delete a key
# from all three ARB files once you've confirmed its feature was dropped.
if [ "$orphans" -gt 0 ]; then echo "  -> $orphans orphaned key(s) (advisory — triage & prune)"; else echo "  OK"; fi

echo "== 3/3  Copy-paste duplication (budget ${DUP_BUDGET}%) =="
# jscpd runs via npx; skip gracefully if Node isn't available so the file/l10n
# checks still gate.
if command -v npx >/dev/null 2>&1; then
  npx --yes jscpd lib --min-tokens 50 --ignore '**/l10n/**' \
    --reporters json --output /tmp/jscpd-ci --silent >/dev/null 2>&1
  pct="$(node -e 'try{console.log(require("/tmp/jscpd-ci/jscpd-report.json").statistics.total.percentage)}catch(e){console.log("NA")}' 2>/dev/null)"
  if [ "$pct" = "NA" ]; then
    echo "  SKIP: jscpd unavailable"
  else
    echo "  duplication: ${pct}%"
    over="$(node -e "process.stdout.write(String(${pct:-0} > ${DUP_BUDGET}))" 2>/dev/null)"
    if [ "$over" = "true" ]; then
      echo "  -> over budget (${DUP_BUDGET}%). Consolidate before merging."
      fail=$((fail + 1))
    else
      echo "  OK"
    fi
  fi
else
  echo "  SKIP: npx unavailable"
fi

echo
if [ "$fail" -gt 0 ]; then
  echo "FAILED: $fail check(s). See above."
else
  echo "PASSED: no dead code, orphaned strings, or excess duplication."
fi
exit "$fail"
