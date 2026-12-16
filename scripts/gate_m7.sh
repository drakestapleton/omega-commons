#!/bin/sh
# Milestone 7 (M7) Verification Gate: Hardened Release Validator, 18/18 Unique Clauses, Exact Roots & Attribution
set -eu
cd "$(dirname "$0")/.."

arch=${1:-native}
if [ "$arch" = native ]; then
  case "$(uname -sm)" in
    'Darwin arm64') arch=a64macos ;;
    'Linux aarch64') arch=a64linux ;;
    *) echo "Unsupported host" >&2; exit 64 ;;
  esac
fi

out_dir=${OUT_DIR:-"build/$arch"}
sh scripts/build.sh "$arch" omega_commons
bin="$out_dir/omega_commons"
tmp=$(mktemp -d "$out_dir/m7.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M7 Positive Control 1: Hardened Release Validator (18 Unique Clauses + 8 Exact Roots + 8 Slab SHA-256) ==="
timeout -k 10 30 "$bin" version
timeout -k 10 30 "$bin" status

echo "=== M7 Positive Control 2: Multi-License We the Users Attribution Check ==="
timeout -k 10 30 "$bin" verify-attribution NOTICE
timeout -k 10 30 "$bin" verify-attribution docs/upstream/WETHEUSERS_CONTRIBUTION.md

expect_rc() {
  want=$1
  label=$2
  shift 2
  rc=0
  "$@" >"$tmp/out.txt" 2>"$tmp/err.txt" || rc=$?
  if [ "$rc" != "$want" ]; then
    echo "FAIL negative control [$label]: expected rc=$want got rc=$rc" >&2
    cat "$tmp/err.txt" >&2
    exit 1
  fi
  echo "NEG_CTRL PASS [$label] rc=$rc"
}

echo "=== M7 Regression & Negative Controls (Includes Both Reproduced Audit False Passes) ==="
printf 'Incomplete notice without required attribution.\n' > "$tmp/bad_notice.txt"
expect_rc 63 "M7-NC-1 stripped We the Users attribution" timeout -k 10 30 "$bin" verify-attribution "$tmp/bad_notice.txt"

sed 's/\tACTIVE\t/\tPLANNED\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/planned_spec.tsv"
expect_rc 62 "M7-NC-2 unactivated PLANNED clause blocks release" timeout -k 10 30 "$bin" status "$tmp/planned_spec.tsv" omc.lock NOTICE

grep -v '^m6-proof-root ' omc.lock > "$tmp/missing_root.lock"
expect_rc 64 "M7-NC-3 missing pinned OMEV02 proof root blocks release" timeout -k 10 30 "$bin" status specs/CONSTITUTIONAL_SPEC.tsv "$tmp/missing_root.lock" NOTICE

sed 's/^m6-proof-root 7d/m6-proof-root 7e/' omc.lock > "$tmp/altered_m6.lock"
expect_rc 64 "M7-REG-A altered M6 proof root rejected (audit false-pass A fixed)" timeout -k 10 30 "$bin" status specs/CONSTITUTIONAL_SPEC.tsv "$tmp/altered_m6.lock" NOTICE

sed 's/^C0\.2\t/C0.1\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/dup_c01.tsv"
expect_rc 65 "M7-REG-B duplicate C0.1 replacing C0.2 rejected (audit false-pass B fixed)" timeout -k 10 30 "$bin" status "$tmp/dup_c01.tsv" omc.lock NOTICE

grep -v '^C0\.2	' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/missing_c02.tsv"
expect_rc 62 "M7-NC-4 missing required clause C0.2 rejected" timeout -k 10 30 "$bin" status "$tmp/missing_c02.tsv" omc.lock NOTICE

sed 's/\tOCEC01\t/\tOMZK01\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/bad_magic.tsv"
expect_rc 66 "M7-NC-5 colliding OMZK01 magic rejected" timeout -k 10 30 "$bin" status "$tmp/bad_magic.tsv" omc.lock NOTICE

echo "M7 GATE PASS arch=$arch positives=2 negative_controls=7"
