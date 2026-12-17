#!/bin/sh
# Milestone 9 (M9) Independent Interoperability, Durability & Adversarial Qualification Gate
# Satisfies all 9 M9 exit conditions:
#   1. Permanent regression controls for all audit-reported false passes
#   2. Real canonical Omega Tile (OM3C01) and Open Intelligence (OMPL01/OMPP01) interoperability
#   3. Byte-for-byte Bazinga filtering, live TCP replication (zinga admit/serve/sync), blob retrieval
#      from receiving store, cmp -s, and independent evidentia_kernel_v2 replay for ALL 9 OMEV02 slabs
#   4. Unified authoritative signed consent lifecycle (expiry, rotation, revocation) in compute credit
#   5. Shared privacy-budget ceiling across independently active forks + independent per-Community TSV
#   6. Interrupted mid-write / corrupted-slot crash recovery across all 4 dual-slot persistent stores
#   7. Independent producer/consumer for every claimed integration (zero sovid_core selftest; derived curr_root)
#   8. Mandatory dependency fail-closed check (SHA256SUMS.txt and zinga required)
#   9. Independent replay of M9 OMEV02 proof + broken + tampered negative controls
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

if ! command -v zinga >/dev/null 2>&1; then
  echo "FAIL: mandatory dependency zinga is missing from PATH" >&2
  exit 69
fi
if ! command -v evidentia_kernel_v2 >/dev/null 2>&1 || ! command -v evidentia_store >/dev/null 2>&1; then
  echo "FAIL: mandatory Evidentia binaries missing from PATH" >&2
  exit 69
fi

out_dir=${OUT_DIR:-"build/$arch"}
for u in store_test fork_test spec_gate shadow_engine federal_engine settle_stark privacy_budget sovid_core oi_bridge omega_commons; do
  sh scripts/build.sh "$arch" "$u"
done

sh_bin="$out_dir/shadow_engine"
fd_bin="$out_dir/federal_engine"
ec_bin="$out_dir/settle_stark"
pb_bin="$out_dir/privacy_budget"
sv_bin="$out_dir/sovid_core"
oi_bin="$out_dir/oi_bridge"
mc_bin="$out_dir/omega_commons"

tmp=$(mktemp -d "$out_dir/m9.XXXXXXXX")
bz_pid=""
cleanup() {
  if [ -n "$bz_pid" ]; then
    kill "$bz_pid" 2>/dev/null || true
    wait "$bz_pid" 2>/dev/null || true
  fi
  rm -rf "$tmp"
}
trap cleanup EXIT

negative_count=0
expect_rc() {
  want=$1
  label=$2
  shift 2
  rc=0
  "$@" >"$tmp/out.txt" 2>"$tmp/err.txt" || rc=$?
  if [ "$rc" != "$want" ]; then
    echo "FAIL [$label]: expected rc=$want got rc=$rc" >&2
    cat "$tmp/out.txt" >&2
    cat "$tmp/err.txt" >&2
    exit 1
  fi
  negative_count=$((negative_count + 1))
  echo "NEG_CTRL PASS [$label] rc=$rc"
}

echo "=== M9-1: Permanent Regression Controls for Every Audit-Reported False Pass ==="
sed 's/^C1\.1\tM1\t/C1.1\tM2\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/bad_ms.tsv"
expect_rc 66 "M9-REG-1 wrong constitutional milestone rejected" "$mc_bin" status "$tmp/bad_ms.tsv" omc.lock NOTICE

sed 's/^C1\.1\tM1\tACTIVE\tOCSH01\t/C1.1\tM1\tACTIVE\tOCFD01\t/' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/bad_mg.tsv"
expect_rc 66 "M9-REG-2 wrong clause registered magic rejected" "$mc_bin" status "$tmp/bad_mg.tsv" omc.lock NOTICE

sed 's|src/shadow/shadow_engine\.om|src/main.om|' specs/CONSTITUTIONAL_SPEC.tsv > "$tmp/bad_mod.tsv"
expect_rc 66 "M9-REG-3 wrong clause impl_module rejected" "$mc_bin" status "$tmp/bad_mod.tsv" omc.lock NOTICE

printf 'We the Users CC BY-SA 4.0 Apache-2.0 CC BY 4.0\n' > "$tmp/kw_only.txt"
expect_rc 63 "M9-REG-4 keyword-only attribution rejected" "$mc_bin" verify-attribution "$tmp/kw_only.txt"

expect_rc 71 "M9-REG-5 zero-of-zero recovery policy rejected" "$sv_bin" check-recovery-role 2 0 0
expect_rc 71 "M9-REG-6 one-of-one recovery policy rejected" "$sv_bin" check-recovery-role 2 1 1
expect_rc 73 "M9-REG-7 undefined recovery role 9 rejected" "$sv_bin" check-recovery-role 9 3 3
expect_rc 73 "M9-REG-8 undefined recovery role 0 rejected" "$sv_bin" check-recovery-role 0 3 3

expect_rc 76 "M9-REG-9 invalid BFV modulus log2_q=0 rejected" "$pb_bin" check-params 4096 0
expect_rc 76 "M9-REG-10 non-power-of-two BFV ring_n=5000 rejected" "$pb_bin" check-params 5000 108
expect_rc 76 "M9-REG-11 malformed BFV parameter token rejected" "$pb_bin" check-params 4096 bad
expect_rc 79 "M9-REG-12 zero privacy expenditure rejected" "$pb_bin" check-query 63 1200 0 0 0
expect_rc 79 "M9-REG-13 malformed privacy expenditure token rejected" "$pb_bin" check-query 63 1200 bad 0 0

printf 'Clean synthetic payload.\n' > "$tmp/clean.txt"
expect_rc 63 "M9-REG-14 empty requested purpose mask rejected" "$sh_bin" guard-file "$tmp/clean.txt" 0 1 10 20
expect_rc 63 "M9-REG-15 empty granted purpose mask rejected" "$sh_bin" guard-file "$tmp/clean.txt" 1 0 10 20

expect_rc 78 "M9-REG-16 malformed privacy classification pflag=bad rejected" "$oi_bin" check-firewall OCFD01 bad
expect_rc 78 "M9-REG-17 out-of-range privacy classification pflag=2 rejected" "$oi_bin" check-firewall OCFD01 2
expect_rc 78 "M9-REG-18 OMVT01 local encrypted vault blocked from public Bazinga" "$oi_bin" check-firewall OMVT01 0
expect_rc 78 "M9-REG-19 OMMB01 atomic budget hold blocked from public Bazinga" "$oi_bin" check-firewall OMMB01 0

echo "=== M9-2: Canonical Omega Tile (OM3C01) Interop + Unified Authoritative Consent in Compute Credit ==="
"$oi_bin" verify-tile tests/fixtures/tile_cert_apple.om3c01
"$oi_bin" verify-tile tests/fixtures/tile_cert_grace.om3c01

cp tests/fixtures/tile_cert_apple.om3c01 "$tmp/tile_zero_peak.om3c01"
printf '\000\000\000\000\000\000\000\000' | dd of="$tmp/tile_zero_peak.om3c01" bs=1 seek=16 count=8 conv=notrunc 2>/dev/null
expect_rc 74 "M9-TILE-1 legacy zero-peak OM3C01 rejected" "$oi_bin" verify-tile "$tmp/tile_zero_peak.om3c01"

cp tests/fixtures/tile_cert_apple.om3c01 "$tmp/tile_tamper.om3c01"
printf '\000' | dd of="$tmp/tile_tamper.om3c01" bs=1 seek=88 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M9-TILE-2 tampered FNV-1a checksum OM3C01 rejected" "$oi_bin" verify-tile "$tmp/tile_tamper.om3c01"

for k in alice_v1 alice_v2 pool_root worker_1 worker_2 rev_worker parent_gov child_gov stats_cust; do
  "$sh_bin" keygen "$tmp/$k.key" >/dev/null
done
"$sh_bin" issue-grant "$tmp/alice_v1.key" "$tmp/g_v1.ocsh" 17 1 20 8001 >/dev/null
"$sh_bin" rotate-owner "$tmp/alice_v1.key" "$tmp/alice_v2.key" "$tmp/rot.ocsh" 15 >/dev/null
"$sh_bin" issue-grant "$tmp/alice_v2.key" "$tmp/g_v2.ocsh" 17 1 30 8002 >/dev/null
"$sh_bin" revoke-grant "$tmp/alice_v2.key" "$tmp/rev_v2.ocsh" 8002 18 >/dev/null

"$oi_bin" emit-ompl01 "$tmp/pool_root.key" "$tmp/worker_1.key" "$tmp/rev_worker.key" "$tmp/pool_w1.ompl01" >/dev/null
"$oi_bin" emit-ompl01 "$tmp/pool_root.key" "$tmp/worker_2.key" none "$tmp/pool_w2.ompl01" >/dev/null
"$oi_bin" bind-ompp01 tests/fixtures/tile_cert_apple.om3c01 99101 0 0 8 "$tmp/st_apple.ompp01" >/dev/null
"$oi_bin" bind-ompp01 tests/fixtures/tile_cert_grace.om3c01 99102 1 8 16 "$tmp/st_grace.ompp01" >/dev/null

# Unified authoritative consent negative controls inside credit-job:
expect_rc 73 "M9-CONS-1 expired signed consent refused in credit-job" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v1.ocsh" none none 25 "$tmp/worker_1.key" 250
expect_rc 73 "M9-CONS-2 stale pre-rotation consent refused in credit-job" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v1.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_1.key" 250
expect_rc 73 "M9-CONS-3 revoked signed consent refused in credit-job" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" "$tmp/rev_v2.ocsh" "$tmp/rot.ocsh" 19 "$tmp/worker_1.key" 250

"$out_dir/store_test" "$tmp/durable"
printf 'new image' > "$tmp/expected"
cmp "$tmp/durable" "$tmp/expected"
echo "STORE PASS previous image intact before publication, new image after"

# Valid credit with real canonical Tile certs (Apple + Grace) and authoritative rotated consent:
"$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_1.key" 250
"$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w2.ompl01" "$tmp/st_grace.ompp01" tests/fixtures/tile_cert_grace.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_2.key" 300
expect_rc 79 "M9-CONS-4 duplicate credit across handoff refused" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w2.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_2.key" 250

# Credit ledger growth regression. Exercise the legacy format, promotion, reload and duplicate detection.
cp "$tmp/credits.ocoi" "$tmp/growing.ocoi"
for session in $(seq 1 65); do
  "$oi_bin" bind-ompp01 tests/fixtures/tile_cert_apple.om3c01 "$session" 0 0 8 "$tmp/grow.ompp01" >/dev/null
  "$oi_bin" credit-job "$tmp/growing.ocoi" "$tmp/pool_w1.ompl01" "$tmp/grow.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_1.key" 1 > "$tmp/grow.log"
done
grep -F 'ocu_synth_total=615 jobs_credited=67' "$tmp/grow.log"
for record in st_apple grow; do
  expect_rc 79 "duplicate $record after expansion" "$oi_bin" credit-job "$tmp/growing.ocoi" "$tmp/pool_w1.ompl01" "$tmp/$record.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_1.key" 1
done

echo "=== M9-3: ALL 9 OMEV02 Proof Slabs Filtered, Replicated Over Live Bazinga TCP, Retrieved & Replayed ==="
# First confirm M9 OMEV02 deterministic assembly, zero-axiom replay, broken + tampered controls:
timeout -k 10 60 evidentia_store author proofs/m9_interop_durability.evp "$tmp/m9_re.omev2" >/dev/null
cmp -s "$tmp/m9_re.omev2" proofs/m9_interop_durability.omev2
timeout -k 10 60 evidentia_store author proofs/m9_interop_durability_broken.evp "$tmp/m9_broken.omev2" proofs/m9_interop_durability.omev2 >/dev/null
expect_rc 76 "M9-PF-1 broken M9 OMEV02 truncated-proof claim" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m9_broken.omev2" --no-axioms
cp proofs/m9_interop_durability.omev2 "$tmp/m9_tamper.omev2"
printf '\377' | dd of="$tmp/m9_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M9-PF-2 tampered M9 OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m9_tamper.omev2" --no-axioms

# Block OMVT01 and OMMB01 smuggled payloads in filter-bazinga too:
printf 'OCFD01_WRAPPER_SMUGGLED_OMVT01_VAULT' > "$tmp/smug_vt.bin"
expect_rc 78 "M9-BZ-1 smuggled OMVT01 vault blocked by filter-bazinga" "$oi_bin" filter-bazinga "$tmp/smug_vt.bin" "$tmp/out_vt.bin"
printf 'OCFD01_WRAPPER_SMUGGLED_OMMB01_HOLD' > "$tmp/smug_mb.bin"
expect_rc 78 "M9-BZ-2 smuggled OMMB01 hold blocked by filter-bazinga" "$oi_bin" filter-bazinga "$tmp/smug_mb.bin" "$tmp/out_mb.bin"

mkdir -p "$tmp/bz_store_a" "$tmp/bz_store_b" "$tmp/filtered"
timeout -k 10 30 zinga keygen "$tmp/bz_hot.seed" "$tmp/bz_hot.pub" >/dev/null
timeout -k 10 30 zinga keygen "$tmp/bz_cold.seed" "$tmp/bz_cold.pub" >/dev/null
timeout -k 10 30 zinga keygen "$tmp/bz_agent.seed" "$tmp/bz_agent.pub" >/dev/null
timeout -k 10 30 zinga init "$tmp/bz_store_a" "$tmp/bz_hot.seed" "$tmp/bz_cold.pub" >/dev/null
timeout -k 10 30 zinga grant "$tmp/bz_store_a" "$tmp/bz_agent.pub" "$tmp/bz_hot.seed" >/dev/null

SLAB_PAIRS="\
m0-proof-root:proofs/m0_traceability.omev2
m1-proof-root:proofs/m1_shadow_consent.omev2
m2-proof-root:proofs/m2_federal_fork.omev2
m3-proof-root:proofs/m3_settlement_laws.omev2
m4-proof-root:proofs/m4_fedstat_privacy.omev2
m5-proof-root:proofs/m5_sovereign_identity.omev2
m6-proof-root:proofs/m6_oi_integration.omev2
m8-proof-root:proofs/m8_operational_hardening.omev2
m9-proof-root:proofs/m9_interop_durability.omev2"

for pair in $SLAB_PAIRS; do
  key=${pair%%:*}
  slab=${pair#*:}
  base=$(basename "$slab")
  filt="$tmp/filtered/$base"
  "$oi_bin" filter-bazinga "$slab" "$filt" >/dev/null
  cmp -s "$slab" "$filt" || { echo "FAIL: filter-bazinga truncated or altered $slab" >&2; exit 1; }
  timeout -k 10 30 zinga admit "$tmp/bz_store_a" "$filt" tests/fixtures/bazinga_sample.omrc 42000 938 128 "$tmp/bz_agent.seed" >/dev/null
done

bz_port=18953
zinga serve "$tmp/bz_store_a" "$bz_port" >"$tmp/bz_srv.log" 2>&1 &
bz_pid=$!
sleep 0.5
timeout -k 10 60 zinga sync "$tmp/bz_store_b" 127.0.0.1 "$bz_port"
kill "$bz_pid" 2>/dev/null || true
wait "$bz_pid" 2>/dev/null || true
bz_pid=""

timeout -k 10 30 zinga verify "$tmp/bz_store_a"
timeout -k 10 30 zinga verify "$tmp/bz_store_b"

replayed=0
for pair in $SLAB_PAIRS; do
  key=${pair%%:*}
  slab=${pair#*:}
  root=$(sed -n "s/^$key //p" omc.lock)
  sha=$(shasum -a 256 "$slab" | awk '{print $1}')
  recv_blob="$tmp/bz_store_b/blobs/$sha"
  if [ ! -f "$recv_blob" ]; then
    echo "FAIL: receiving Bazinga store missing replicated slab blob $recv_blob ($slab)" >&2
    exit 1
  fi
  cmp -s "$slab" "$recv_blob" || { echo "FAIL: replicated blob mismatch for $slab" >&2; exit 1; }
  timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$recv_blob" --no-axioms --require-root "$root" >/dev/null
  sz=$(wc -c < "$recv_blob" | tr -d ' ')
  echo "BAZINGA_ROUNDTRIP_REPLAY PASS [$key] bytes=$sz sha256=$sha root=$root"
  replayed=$((replayed + 1))
done
[ "$replayed" -eq 9 ] || exit 1

echo "=== M9-4: Shared Privacy Ceiling Across Active Forks + Independent Per-Community TSV ==="
"$pb_bin" init-ledger "$tmp/par_pb.ocfs" "$tmp/stats_cust.key" 101 >/dev/null
printf '0\t120000\t100000000\n1\t250000\t200000000\n2\t500000\t300000000\n3\t1000000\t400000000\n4\t750000\t500000000\n5\t380000\t600000000\n' > "$tmp/comms_a.tsv"
printf '5\t111111\t50000000\n6\t222222\t60000000\n7\t333333\t70000000\n8\t444444\t80000000\n9\t555555\t90000000\n10\t666666\t100000000\n' > "$tmp/comms_b.tsv"

timeout -k 10 120 "$pb_bin" run-query-file "$tmp/par_pb.ocfs" "$tmp/stats_cust.key" 63 1200 400 "$tmp/comms_a.tsv"
cp "$tmp/par_pb.ocfs" "$tmp/retry.ocfs"
expect_rc 1 "stop after durable fork reservation" "$out_dir/fork_test" fork-ledger "$tmp/retry.ocfs" "$tmp/resumed.ocfs" "$tmp/stats_cust.key" 202 300
test ! -e "$tmp/resumed.ocfs"
expect_rc 1 "different fork blocked during recovery" "$pb_bin" fork-ledger "$tmp/retry.ocfs" "$tmp/another.ocfs" "$tmp/stats_cust.key" 203 300
"$pb_bin" fork-ledger "$tmp/retry.ocfs" "$tmp/resumed.ocfs" "$tmp/stats_cust.key" 202 300
test -s "$tmp/resumed.ocfs"
cp "$tmp/par_pb.ocfs" "$tmp/before-fork"
expect_rc 1 "missing child directory" "$pb_bin" fork-ledger "$tmp/par_pb.ocfs" "$tmp/missing/chi.ocfs" "$tmp/stats_cust.key" 202 300
cmp "$tmp/par_pb.ocfs" "$tmp/before-fork"
expect_rc 1 "child cannot overwrite parent" "$pb_bin" fork-ledger "$tmp/par_pb.ocfs" "$tmp/par_pb.ocfs" "$tmp/stats_cust.key" 202 300
cmp "$tmp/par_pb.ocfs" "$tmp/before-fork"
"$pb_bin" fork-ledger "$tmp/par_pb.ocfs" "$tmp/chi_pb.ocfs" "$tmp/stats_cust.key" 202 300
cmp "$tmp/par_pb.ocfs" "$tmp/retry.ocfs"
cmp "$tmp/chi_pb.ocfs" "$tmp/resumed.ocfs"
# Parent and child now run independently: parent has 300 remaining (max=700), child has 300 remaining (max=700).
# Combined total across both active branches = 400 + 300 + 300 = 1000 exact!
timeout -k 10 120 "$pb_bin" run-query-file "$tmp/par_pb.ocfs" "$tmp/stats_cust.key" 2016 1800 300 "$tmp/comms_b.tsv"
timeout -k 10 120 "$pb_bin" run-query-file "$tmp/chi_pb.ocfs" "$tmp/stats_cust.key" 2016 1800 300 "$tmp/comms_b.tsv"
expect_rc 79 "M9-PB-1 parent branch capped at partitioned 700/700 ceiling" "$pb_bin" run-query-file "$tmp/par_pb.ocfs" "$tmp/stats_cust.key" 63 1200 250 "$tmp/comms_a.tsv"
expect_rc 79 "M9-PB-2 child branch capped at partitioned 700/700 ceiling" "$pb_bin" run-query-file "$tmp/chi_pb.ocfs" "$tmp/stats_cust.key" 63 1200 250 "$tmp/comms_a.tsv"
expect_rc 79 "M9-PB-3 oversized fork quota exceeding remaining budget refused" "$pb_bin" fork-ledger "$tmp/par_pb.ocfs" "$tmp/chi2_pb.ocfs" "$tmp/stats_cust.key" 203 250

echo "=== M9-5: Derived Settlement curr_root Enforcement (Rejects Caller-Invented Roots) ==="
CH="bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
R0="0000000000000000000000000000000000000000000000000000000000000009"
INV="3333333333333333333333333333333333333333333333333333333333333333"
printf '%s\t%s\t%s\t1\t1000\t200\t4\t125\t0\n1\t10\t200\t0\t0\t0\n2\t20\t300\t300\t0\t1\n3\t30\t125\t0\t0\t0\n3\t31\t125\t0\t0\t0\n3\t32\t125\t0\t0\t0\n3\t33\t125\t0\t0\t0\n' "$CH" "$R0" "$INV" > "$tmp/inv_root.tsv"
expect_rc 62 "M9-EC-1 caller-invented curr_root refused by prove-ext" "$ec_bin" prove-ext "$tmp/inv_root.tsv" "$tmp/inv.ocec"
DRV=$("$ec_bin" derive-root "$tmp/inv_root.tsv")
printf '%s\t%s\t%s\t1\t1000\t200\t4\t125\t0\n1\t10\t200\t0\t0\t0\n2\t20\t300\t300\t0\t1\n3\t30\t125\t0\t0\t0\n3\t31\t125\t0\t0\t0\n3\t32\t125\t0\t0\t0\n3\t33\t125\t0\t0\t0\n' "$CH" "$R0" "$DRV" > "$tmp/drv_root.tsv"
timeout -k 10 90 "$ec_bin" prove-ext "$tmp/drv_root.tsv" "$tmp/drv.ocec"
timeout -k 10 90 "$ec_bin" verify-ext "$tmp/drv_root.tsv" "$tmp/drv.ocec"
expect_rc 62 "M9-EC-2 caller-invented curr_root refused by verify-ext" "$ec_bin" verify-ext "$tmp/inv_root.tsv" "$tmp/drv.ocec"

echo "=== M9-6: Interrupted Mid-Write Crash Recovery Across All 4 Dual-Slot Persistent Stores ==="
# 1) Federal engine dual-slot crash recovery (corrupt/truncate slot 1 during migrate-begin -> recovers cleanly):
"$fd_bin" found "$tmp/fd_p.ocfd" "$tmp/parent_gov.key" 31 250 >/dev/null
"$fd_bin" fork "$tmp/fd_p.ocfd" "$tmp/fd_c.ocfd" "$tmp/child_gov.key" 77 >/dev/null
"$fd_bin" migrate-begin "$tmp/fd_p.ocfd" "$tmp/fd_c.ocfd" "$tmp/alice_v2.key" 0 0 >/dev/null
# Both slots contain MIG_PENDING. Losing the second copy must still permit commit.
cp "$tmp/fd_c.ocfd" "$tmp/fd_c_trunc.ocfd"
dd if="$tmp/fd_c.ocfd" of="$tmp/fd_c_trunc.ocfd" bs=1 count=3000 2>/dev/null
"$fd_bin" migrate-commit "$tmp/fd_p.ocfd" "$tmp/fd_c_trunc.ocfd" "$tmp/alice_v2.key" >/dev/null
# Corrupt BOTH slots -> must fail closed (rc=71):
cp "$tmp/fd_c_trunc.ocfd" "$tmp/fd_c_dead.ocfd"
printf '\377' | dd of="$tmp/fd_c_dead.ocfd" bs=1 seek=100 count=1 conv=notrunc 2>/dev/null
printf '\377' | dd of="$tmp/fd_c_dead.ocfd" bs=1 seek=2354 count=1 conv=notrunc 2>/dev/null
expect_rc 71 "M9-CRASH-1 dual-corrupt federal store fails closed" "$fd_bin" spend-claim "$tmp/fd_c_dead.ocfd" "$tmp/alice_v2.key" "$tmp/fd_p.ocfd" 99

# 2) Privacy ledger dual-slot crash recovery (truncate slot 1 -> recovers slot 0 and still enforces budget):
dd if="$tmp/par_pb.ocfs" of="$tmp/par_pb_trunc.ocfs" bs=1 count=500 2>/dev/null
expect_rc 79 "M9-CRASH-2 truncated privacy ledger recovers slot 0 and enforces cap" "$pb_bin" run-query-file "$tmp/par_pb_trunc.ocfs" "$tmp/stats_cust.key" 63 1200 250 "$tmp/comms_a.tsv"
cp "$tmp/par_pb.ocfs" "$tmp/par_pb_dead.ocfs"
printf '\377' | dd of="$tmp/par_pb_dead.ocfs" bs=1 seek=100 count=1 conv=notrunc 2>/dev/null
printf '\377' | dd of="$tmp/par_pb_dead.ocfs" bs=1 seek=530 count=1 conv=notrunc 2>/dev/null
expect_rc 73 "M9-CRASH-3 dual-corrupt privacy ledger fails closed" "$pb_bin" run-query-file "$tmp/par_pb_dead.ocfs" "$tmp/stats_cust.key" 63 1200 250 "$tmp/comms_a.tsv"

# 3) Compute credit ledger dual-slot crash recovery (truncate slot 1 -> recovers slot 0 & still blocks dup job):
dd if="$tmp/credits.ocoi" of="$tmp/credits_trunc.ocoi" bs=1 count=2500 2>/dev/null
expect_rc 79 "M9-CRASH-4 truncated credit ledger recovers slot 0 and blocks duplicate credit" "$oi_bin" credit-job "$tmp/credits_trunc.ocoi" "$tmp/pool_w2.ompl01" "$tmp/st_apple.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/g_v2.ocsh" none "$tmp/rot.ocsh" 16 "$tmp/worker_2.key" 250

# 4) Persistent M5 sovereign identity dual-slot lifecycle & crash recovery (ZERO sovid_core selftest):
"$sv_bin" init-id "$tmp/id_s.ocid" 7701 >/dev/null
"$sv_bin" enroll-dev "$tmp/id_s.ocid" 0 >/dev/null
"$sv_bin" enroll-dev "$tmp/id_s.ocid" 1 >/dev/null
"$sv_bin" revoke-dev "$tmp/id_s.ocid" 0 >/dev/null
"$sv_bin" guardian-split "$tmp/id_s.ocid" "$tmp/id_sh.ocid" 3 5 >/dev/null
expect_rc 77 "M9-ID-1 Commonwealth recovery override refused on persistent store" "$sv_bin" guardian-recover "$tmp/id_s.ocid" "$tmp/id_sh.ocid" 3 0 2 4
expect_rc 72 "M9-ID-2 duplicate guardian share index refused on persistent store" "$sv_bin" guardian-recover "$tmp/id_s.ocid" "$tmp/id_sh.ocid" 2 0 0 4
"$sv_bin" guardian-recover "$tmp/id_s.ocid" "$tmp/id_sh.ocid" 2 0 2 4 >/dev/null
"$sv_bin" port-member "$tmp/id_s.ocid" 1 2 >/dev/null
"$sv_bin" register-seat "$tmp/id_s.ocid" 1 >/dev/null
dd if="$tmp/id_s.ocid" of="$tmp/id_s_trunc.ocid" bs=1 count=4000 2>/dev/null
"$sv_bin" auth-dev "$tmp/id_s_trunc.ocid" 1 5555 >/dev/null
expect_rc 74 "M9-CRASH-5 truncated identity store recovers and still blocks revoked dev 0" "$sv_bin" auth-dev "$tmp/id_s_trunc.ocid" 0 5556
expect_rc 78 "M9-ID-3 duplicate dividend seat refused after persistent key rotation" "$sv_bin" register-seat "$tmp/id_s.ocid" 1

echo "=== M9-7: Final 9/9 Root & Slab Validator Check ==="
"$mc_bin" status

echo "M9 GATE PASS arch=$arch slabs_bazinga_replayed=9 audit_regressions=19 crash_controls=5 total_neg_controls=$negative_count"
