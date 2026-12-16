#!/bin/sh
# Milestone 3 (M3) Verification Gate: OCEC01-SETTLE-V1 Blinded F_{p^2} Settlement STARK + OMEV02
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
sh scripts/build.sh "$arch" settle_stark
bin="$out_dir/settle_stark"
tmp=$(mktemp -d "$out_dir/m3.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M3 Positive Control 1: 39-Col Blinded Settlement STARK Selftest + 10 Adversarial Cheats ==="
timeout -k 10 120 "$bin" selftest

echo "=== M3 Positive Control 2: Separate Process Prove -> Standalone Zero-State Verify ==="
timeout -k 10 90 "$bin" prove "$tmp/epoch7.ocec"
timeout -k 10 90 "$bin" verify "$tmp/epoch7.ocec"

echo "=== M3 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m3-proof-root //p' omc.lock)
rm -f "$tmp/m3.omev2"
timeout -k 10 60 evidentia_store author proofs/m3_settlement_laws.evp "$tmp/m3.omev2"
cmp -s "$tmp/m3.omev2" proofs/m3_settlement_laws.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m3_settlement_laws.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M3 Proof Negative Controls ==="
rm -f "$tmp/m3_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m3_settlement_laws_broken.evp "$tmp/m3_broken.omev2" proofs/m3_settlement_laws.omev2 >/dev/null
expect_rc 76 "M3-NC-1 broken OMEV02 extinct drip allowed" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m3_broken.omev2" --no-axioms

cp proofs/m3_settlement_laws.omev2 "$tmp/m3_tamper.omev2"
printf '\377' | dd of="$tmp/m3_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M3-NC-2 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m3_tamper.omev2" --no-axioms

echo "M3 GATE PASS arch=$arch positives=3 internal_neg=10 proof_neg=2"
