#!/bin/sh
# Milestone 5 (M5) Verification Gate: OCID01-SOVID-V1 Sovereign Identity, Guardian Recovery + OMEV02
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
sh scripts/build.sh "$arch" sovid_core
bin="$out_dir/sovid_core"
tmp=$(mktemp -d "$out_dir/m5.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M5 Positive Control 1: Sovereign Identity + 3-of-5 Guardian Shamir Selftest (10 Internal Negatives) ==="
timeout -k 10 120 "$bin" selftest

echo "=== M5 Positive Control 2: CLI Unique-Seat & Guardian Role Checks ==="
timeout -k 10 30 "$bin" check-seat 1 0
timeout -k 10 30 "$bin" check-recovery-role 2 3 3

echo "=== M5 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m5-proof-root //p' omc.lock)
rm -f "$tmp/m5.omev2"
timeout -k 10 60 evidentia_store author proofs/m5_sovereign_identity.evp "$tmp/m5.omev2"
cmp -s "$tmp/m5.omev2" proofs/m5_sovereign_identity.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m5_sovereign_identity.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M5 CLI & Proof Negative Controls ==="
expect_rc 78 "M5-NC-1 duplicate dividend seat in same trust domain" timeout -k 10 30 "$bin" check-seat 1 1
expect_rc 77 "M5-NC-2 Commonwealth unilateral recovery override" timeout -k 10 30 "$bin" check-recovery-role 3 3 3
expect_rc 71 "M5-NC-3 below-threshold guardian quorum 2-of-3" timeout -k 10 30 "$bin" check-recovery-role 2 2 3

rm -f "$tmp/m5_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m5_sovereign_identity_broken.evp "$tmp/m5_broken.omev2" proofs/m5_sovereign_identity.omev2 >/dev/null
expect_rc 76 "M5-NC-4 broken OMEV02 Commonwealth override claim" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m5_broken.omev2" --no-axioms

cp proofs/m5_sovereign_identity.omev2 "$tmp/m5_tamper.omev2"
printf '\377' | dd of="$tmp/m5_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M5-NC-5 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m5_tamper.omev2" --no-axioms

echo "M5 GATE PASS arch=$arch positives=3 internal_neg=10 cli_proof_neg=5"
