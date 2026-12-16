#!/bin/sh
# Milestone 0 (M0) Verification Gate: OCSPEC01-RIGHTS-V1 + OMEV02 + 8 Adversarial Controls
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
sh scripts/build.sh "$arch" spec_gate
bin="$out_dir/spec_gate"
tmp=$(mktemp -d "$out_dir/m0.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

echo "=== M0 Positive Control 1: Spec Check + OCSPEC Manifest Emit ==="
timeout -k 10 60 "$bin" check specs/CONSTITUTIONAL_SPEC.tsv specs/MAGIC_REGISTRY_SNAPSHOT.tsv --emit "$tmp/m0.ocspec"
test "$(wc -c < "$tmp/m0.ocspec" | tr -d ' ')" = 128

echo "=== M0 Positive Control 2: OCSPEC Manifest Verify ==="
timeout -k 10 60 "$bin" verify-manifest "$tmp/m0.ocspec" specs/CONSTITUTIONAL_SPEC.tsv specs/MAGIC_REGISTRY_SNAPSHOT.tsv

echo "=== M0 Positive Control 3: Native Evidentia OMEV02 Replay (--no-axioms) ==="
ev_root=$(sed -n 's/^m0-proof-root //p' omc.lock)
rm -f "$tmp/m0.omev2"
timeout -k 10 60 evidentia_store author proofs/m0_traceability.evp "$tmp/m0.omev2"
cmp -s "$tmp/m0.omev2" proofs/m0_traceability.omev2
timeout -k 10 60 evidentia_kernel_v2 --verify-v2 proofs/m0_traceability.omev2 --no-axioms --require-root "$ev_root"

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

echo "=== M0 Negative Controls (8 Mandatory Refusals) ==="
# NC-1: Missing explicit_limitations on ACTIVE clause -> rc=62
awk -F'\t' 'BEGIN{OFS="\t"} $1=="C0.1"{$10="-"} {print}' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/nc1.tsv"
expect_rc 62 "NC-1 missing explicit_limitations" timeout -k 10 30 "$bin" check "$tmp/nc1.tsv" specs/MAGIC_REGISTRY_SNAPSHOT.tsv

# NC-2: Missing negative_control on ACTIVE clause -> rc=62
awk -F'\t' 'BEGIN{OFS="\t"} $1=="C0.1"{$9="TBD"} {print}' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/nc2.tsv"
expect_rc 62 "NC-2 missing negative_control" timeout -k 10 30 "$bin" check "$tmp/nc2.tsv" specs/MAGIC_REGISTRY_SNAPSHOT.tsv

# NC-3: Duplicate clause_id -> rc=63
cp specs/CONSTITUTIONAL_SPEC.tsv "$tmp/nc3.tsv"
grep '^C0\.1	' specs/CONSTITUTIONAL_SPEC.tsv >> "$tmp/nc3.tsv"
expect_rc 63 "NC-3 duplicate clause_id" timeout -k 10 30 "$bin" check "$tmp/nc3.tsv" specs/MAGIC_REGISTRY_SNAPSHOT.tsv

# NC-4: Unregistered magic -> rc=64
awk -F'\t' 'BEGIN{OFS="\t"} $1=="C0.2"{$4="OCFAKE"} {print}' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/nc4.tsv"
expect_rc 64 "NC-4 unregistered magic" timeout -k 10 30 "$bin" check "$tmp/nc4.tsv" specs/MAGIC_REGISTRY_SNAPSHOT.tsv

# NC-5: Registry collision (duplicate OMZK01) -> rc=64
cp specs/MAGIC_REGISTRY_SNAPSHOT.tsv "$tmp/nc5_reg.tsv"
printf 'OMZK01\tOCEC01-COLLIDE-V1\tvariable\tomega-commons\tspecs/OCEC01.md\tRESERVED\tColliding magic test\n' >> "$tmp/nc5_reg.tsv"
expect_rc 64 "NC-5 colliding OMZK01 magic" timeout -k 10 30 "$bin" check specs/CONSTITUTIONAL_SPEC.tsv "$tmp/nc5_reg.tsv"

# NC-6: 1-byte tamper in OCSPEC manifest -> rc=61
cp "$tmp/m0.ocspec" "$tmp/nc6.ocspec"
printf '\001' | dd of="$tmp/nc6.ocspec" bs=1 seek=100 count=1 conv=notrunc 2>/dev/null
expect_rc 61 "NC-6 tampered OCSPEC manifest" timeout -k 10 30 "$bin" verify-manifest "$tmp/nc6.ocspec" specs/CONSTITUTIONAL_SPEC.tsv specs/MAGIC_REGISTRY_SNAPSHOT.tsv

# NC-7: Broken OMEV02 proof (missing negative_control admitted) -> rc=76
rm -f "$tmp/nc7.omev2"
timeout -k 10 60 evidentia_store author proofs/m0_traceability_broken.evp "$tmp/nc7.omev2" proofs/m0_traceability.omev2 >/dev/null
expect_rc 76 "NC-7 broken OMEV02 theorem" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/nc7.omev2" --no-axioms

# NC-8: Tampered OMEV02 proof bytes -> rc=74
cp proofs/m0_traceability.omev2 "$tmp/nc8.omev2"
printf '\377' | dd of="$tmp/nc8.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "NC-8 tampered OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/nc8.omev2" --no-axioms

echo "=== M0 Negative Control 9: Compiler Pin Refusal (rc=69) ==="
expect_rc 69 "NC-9 mismatched compiler pin" env OMC_MAC=/usr/bin/true OMC=/usr/bin/true sh scripts/build.sh "$arch" spec_gate

echo "M0 GATE PASS arch=$arch positives=3 negative_controls=9"
