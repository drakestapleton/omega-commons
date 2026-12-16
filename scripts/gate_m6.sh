#!/bin/sh
# Milestone 6 (M6) Verification Gate: OCOI01-BRIDGE-V1 Open Intelligence & Bazinga Constitutional Bridge + OMEV02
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
sh scripts/build.sh "$arch" oi_bridge
bin="$out_dir/oi_bridge"
tmp=$(mktemp -d "$out_dir/m6.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M6 Positive Control 1: Open Intelligence + Omega Tile + Bazinga Bridge Selftest (10 Internal Negatives) ==="
timeout -k 10 120 "$bin" selftest

echo "=== M6 Positive Control 2: CLI Public Governance Replication Allowlist ==="
timeout -k 10 30 "$bin" check-firewall OCFD01 0
timeout -k 10 30 "$bin" check-firewall OCEC01 0
timeout -k 10 30 "$bin" check-firewall OMEV02 0

echo "=== M6 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m6-proof-root //p' omc.lock)
rm -f "$tmp/m6.omev2"
timeout -k 10 60 evidentia_store author proofs/m6_oi_integration.evp "$tmp/m6.omev2"
cmp -s "$tmp/m6.omev2" proofs/m6_oi_integration.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m6_oi_integration.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M6 CLI & Proof Negative Controls ==="
expect_rc 78 "M6-NC-1 OCSH01 personal shadow blocked from OMZA01" timeout -k 10 30 "$bin" check-firewall OCSH01 0
expect_rc 78 "M6-NC-2 OMPP01 private inference activation blocked from OMZA01" timeout -k 10 30 "$bin" check-firewall OMPP01 0
expect_rc 78 "M6-NC-3 OMSS01 raw secret share blocked from OMZA01" timeout -k 10 30 "$bin" check-firewall OMSS01 0
expect_rc 78 "M6-NC-4 unknown/unlisted magic blocked fail-closed" timeout -k 10 30 "$bin" check-firewall XXXXXX 0

rm -f "$tmp/m6_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m6_oi_integration_broken.evp "$tmp/m6_broken.omev2" proofs/m6_oi_integration.omev2 >/dev/null
expect_rc 76 "M6-NC-5 broken OMEV02 private replication claim" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m6_broken.omev2" --no-axioms

cp proofs/m6_oi_integration.omev2 "$tmp/m6_tamper.omev2"
printf '\377' | dd of="$tmp/m6_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M6-NC-6 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m6_tamper.omev2" --no-axioms

echo "M6 GATE PASS arch=$arch positives=3 internal_neg=10 cli_proof_neg=6"
