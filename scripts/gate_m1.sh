#!/bin/sh
# Milestone 1 (M1) Verification Gate: OCSH01-SHADOW-V1 + OMEV02 + guard-file CLI Controls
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
sh scripts/build.sh "$arch" shadow_engine
bin="$out_dir/shadow_engine"
tmp=$(mktemp -d "$out_dir/m1.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M1 Positive Control 1: Full 6-Region, Relational Lifecycle, KeyRot, Lineage Zeroization Selftest ==="
timeout -k 10 60 "$bin" selftest

echo "=== M1 Positive Control 2: wtu-guard Binary File Gate (Clean Payload) ==="
printf 'synthetic clean export: user meeting summary\n' > "$tmp/clean.txt"
timeout -k 10 30 "$bin" guard-file "$tmp/clean.txt" 2 6 15 20

echo "=== M1 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m1-proof-root //p' omc.lock)
rm -f "$tmp/m1.omev2"
timeout -k 10 60 evidentia_store author proofs/m1_shadow_consent.evp "$tmp/m1.omev2"
cmp -s "$tmp/m1.omev2" proofs/m1_shadow_consent.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m1_shadow_consent.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M1 CLI & Proof Negative Controls ==="
# CLI NC-1: Expired guard-file -> rc=62
expect_rc 62 "M1-CLI-1 expired grant" timeout -k 10 30 "$bin" guard-file "$tmp/clean.txt" 2 6 21 20

# CLI NC-2: Purpose mismatch (AI train 4 not in grant 2) -> rc=63
expect_rc 63 "M1-CLI-2 purpose mismatch" timeout -k 10 30 "$bin" guard-file "$tmp/clean.txt" 4 2 15 20

# CLI NC-3: Personal Data Firewall PEM key leak -> rc=67
printf 'oops -----BEGIN PRIVATE KEY-----\n' > "$tmp/leak_pem.txt"
expect_rc 67 "M1-CLI-3 firewall PEM key" timeout -k 10 30 "$bin" guard-file "$tmp/leak_pem.txt" 2 6 15 20

# CLI NC-4: Personal Data Firewall local user path leak -> rc=67
printf 'copied from /Users/synthetic/.env\n' > "$tmp/leak_path.txt"
expect_rc 67 "M1-CLI-4 firewall user path" timeout -k 10 30 "$bin" guard-file "$tmp/leak_path.txt" 2 6 15 20

# CLI NC-5: Broken OMEV02 proof (single-party joint AI allowed) -> rc=76
rm -f "$tmp/m1_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m1_shadow_consent_broken.evp "$tmp/m1_broken.omev2" proofs/m1_shadow_consent.omev2 >/dev/null
expect_rc 76 "M1-CLI-5 broken OMEV02 theorem" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m1_broken.omev2" --no-axioms

# CLI NC-6: Tampered OMEV02 proof bytes -> rc=74
cp proofs/m1_shadow_consent.omev2 "$tmp/m1_tamper.omev2"
printf '\377' | dd of="$tmp/m1_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M1-CLI-6 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m1_tamper.omev2" --no-axioms

echo "M1 GATE PASS arch=$arch positives=3 internal_neg=11 cli_proof_neg=6"
