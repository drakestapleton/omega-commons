#!/bin/sh
# Milestone 7 (M7) Verification Gate: Unified CLI, 18/18 Clause Activation, Attribution & Release Check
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

echo "=== M7 Positive Control 1: Unified CLI Version & Full 18/18 Status ==="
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

echo "=== M7 Negative Controls ==="
printf 'Incomplete notice without required attribution.\n' > "$tmp/bad_notice.txt"
expect_rc 63 "M7-NC-1 stripped We the Users attribution" timeout -k 10 30 "$bin" verify-attribution "$tmp/bad_notice.txt"

sed 's/\tACTIVE\t/\tPLANNED\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/planned_spec.tsv"
expect_rc 62 "M7-NC-2 unactivated PLANNED clause blocks release" timeout -k 10 30 "$bin" status "$tmp/planned_spec.tsv" omc.lock NOTICE

grep -v '^m6-proof-root ' omc.lock > "$tmp/missing_root.lock"
expect_rc 64 "M7-NC-3 missing pinned OMEV02 proof root blocks release" timeout -k 10 30 "$bin" status specs/CONSTITUTIONAL_SPEC.tsv "$tmp/missing_root.lock" NOTICE

echo "M7 GATE PASS arch=$arch positives=2 negative_controls=3"
