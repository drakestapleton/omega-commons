#!/bin/sh
# Milestone 4 (M4) Verification Gate: OCFS01-FEDSTAT-V1 Privacy-Preserving Federated Statistics + OMEV02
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
sh scripts/build.sh "$arch" privacy_budget
bin="$out_dir/privacy_budget"
tmp=$(mktemp -d "$out_dir/m4.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M4 Positive Control 1: 3-Custodian Threshold BFV + Privacy Budget Selftest (10 Internal Negatives) ==="
timeout -k 10 120 "$bin" selftest

echo "=== M4 Positive Control 2: CLI Parameter Floor & Policy Checks ==="
timeout -k 10 30 "$bin" check-params 4096 108
timeout -k 10 30 "$bin" check-query 63 1200 250 0 0

echo "=== M4 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m4-proof-root //p' omc.lock)
rm -f "$tmp/m4.omev2"
timeout -k 10 60 evidentia_store author proofs/m4_fedstat_privacy.evp "$tmp/m4.omev2"
cmp -s "$tmp/m4.omev2" proofs/m4_fedstat_privacy.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m4_fedstat_privacy.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M4 CLI & Proof Negative Controls ==="
expect_rc 76 "M4-NC-1 weak ring degree N=1024" timeout -k 10 30 "$bin" check-params 1024 54
expect_rc 71 "M4-NC-2 below-quorum cohort K=3" timeout -k 10 30 "$bin" check-query 7 1500 250 0 0
expect_rc 74 "M4-NC-3 differencing overlap S minus c" timeout -k 10 30 "$bin" check-query 62 1000 250 63 250
expect_rc 79 "M4-NC-4 exhausted privacy budget" timeout -k 10 30 "$bin" check-query 63 1200 600 0 500

rm -f "$tmp/m4_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m4_fedstat_privacy_broken.evp "$tmp/m4_broken.omev2" proofs/m4_fedstat_privacy.omev2 >/dev/null
expect_rc 76 "M4-NC-5 broken OMEV02 2-of-3 custodian claim" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m4_broken.omev2" --no-axioms

cp proofs/m4_fedstat_privacy.omev2 "$tmp/m4_tamper.omev2"
printf '\377' | dd of="$tmp/m4_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M4-NC-6 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m4_tamper.omev2" --no-axioms

echo "M4 GATE PASS arch=$arch positives=3 internal_neg=10 cli_proof_neg=6"
