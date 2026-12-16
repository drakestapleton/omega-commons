#!/bin/sh
# Milestone 2 (M2) Verification Gate: OCFD01-FEDERAL-V1 + OMEV02 + Adversarial Controls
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
sh scripts/build.sh "$arch" federal_engine
bin="$out_dir/federal_engine"
tmp=$(mktemp -d "$out_dir/m2.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M2 Positive Control 1: Federal Floor, Ratchet, Sovereign Fork & Cross-Fork Non-Dup Selftest ==="
timeout -k 10 60 "$bin" selftest

echo "=== M2 Positive Control 2: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m2-proof-root //p' omc.lock)
rm -f "$tmp/m2.omev2"
timeout -k 10 60 evidentia_store author proofs/m2_federal_fork.evp "$tmp/m2.omev2"
cmp -s "$tmp/m2.omev2" proofs/m2_federal_fork.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m2_federal_fork.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M2 Proof Negative Controls ==="
rm -f "$tmp/m2_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m2_federal_fork_broken.evp "$tmp/m2_broken.omev2" proofs/m2_federal_fork.omev2 >/dev/null
expect_rc 76 "M2-NC-1 broken OMEV02 auto-copy allowed" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m2_broken.omev2" --no-axioms

cp proofs/m2_federal_fork.omev2 "$tmp/m2_tamper.omev2"
printf '\377' | dd of="$tmp/m2_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M2-NC-2 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m2_tamper.omev2" --no-axioms

echo "M2 GATE PASS arch=$arch positives=2 internal_neg=10 proof_neg=2"
