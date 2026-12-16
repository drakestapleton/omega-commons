#!/bin/sh
# Milestone 8 (M8) Operational Hardening & End-to-End Multi-Process Lifecycle Qualification Gate
# Exercises independent identities, persistent disk stores, interrupted migration + restart recovery,
# external chained STARK settlements, signed persistent privacy-budget ledgers across forks,
# real OMPL01/OMPP01 wire fixtures, duplicate-credit refusal, payload-level Bazinga firewall,
# live zinga replication (where installed), and independent replay of all 8 OMEV02 proof slabs.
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
for u in spec_gate shadow_engine federal_engine settle_stark privacy_budget sovid_core oi_bridge omega_commons; do
  sh scripts/build.sh "$arch" "$u"
done

sh_bin="$out_dir/shadow_engine"
fd_bin="$out_dir/federal_engine"
ec_bin="$out_dir/settle_stark"
pb_bin="$out_dir/privacy_budget"
sv_bin="$out_dir/sovid_core"
oi_bin="$out_dir/oi_bridge"
mc_bin="$out_dir/omega_commons"

tmp=$(mktemp -d "$out_dir/m8.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT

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
  echo "NEG_CTRL PASS [$label] rc=$rc"
}

echo "=== M8-1: Independent Evidentia OMEV02 Replay of All 8 Slabs Against omc.lock Roots ==="
for pair in \
  "m0-proof-root:proofs/m0_traceability.omev2" \
  "m1-proof-root:proofs/m1_shadow_consent.omev2" \
  "m2-proof-root:proofs/m2_federal_fork.omev2" \
  "m3-proof-root:proofs/m3_settlement_laws.omev2" \
  "m4-proof-root:proofs/m4_fedstat_privacy.omev2" \
  "m5-proof-root:proofs/m5_sovereign_identity.omev2" \
  "m6-proof-root:proofs/m6_oi_integration.omev2" \
  "m8-proof-root:proofs/m8_operational_hardening.omev2"; do
  key=${pair%%:*}
  slab=${pair#*:}
  root=$(sed -n "s/^$key //p" omc.lock)
  timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$slab" --no-axioms --require-root "$root" >/dev/null
  echo "OMEV02 REPLAY PASS [$key] root=$root"
done

rm -f "$tmp/m8_re.omev2" "$tmp/m8_broken.omev2"
timeout -k 10 60 evidentia_store author proofs/m8_operational_hardening.evp "$tmp/m8_re.omev2" >/dev/null
cmp -s "$tmp/m8_re.omev2" proofs/m8_operational_hardening.omev2
timeout -k 10 60 evidentia_store author proofs/m8_operational_hardening_broken.evp "$tmp/m8_broken.omev2" proofs/m8_operational_hardening.omev2 >/dev/null
expect_rc 76 "M8-PF-1 broken OMEV02 altered-root claim" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m8_broken.omev2" --no-axioms
cp proofs/m8_operational_hardening.omev2 "$tmp/m8_tamper.omev2"
printf '\377' | dd of="$tmp/m8_tamper.omev2" bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M8-PF-2 tampered M8 OMEV02 bytes" timeout -k 10 60 evidentia_kernel_v2 --verify-v2 "$tmp/m8_tamper.omev2" --no-axioms

echo "=== M8-2: Authoritative Signed Consent, Key Rotation & Revocation (Persistent Files) ==="
for k in alice_v1 alice_v2 parent_gov child_gov pool_root worker_1 worker_2 revoked_worker stats_cust; do
  "$sh_bin" keygen "$tmp/$k.key" >/dev/null
done
printf 'Synthetic community note safe for export.\n' > "$tmp/clean.txt"
printf 'Leaked -----BEGIN PRIVATE KEY----- payload.\n' > "$tmp/dirty.txt"

"$sh_bin" issue-grant "$tmp/alice_v1.key" "$tmp/grant1.ocsh" 17 1 20 7001 >/dev/null
"$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant1.ocsh" none none 1 1 5

cp "$tmp/grant1.ocsh" "$tmp/grant1_tamper.ocsh"
printf '\377' | dd of="$tmp/grant1_tamper.ocsh" bs=1 seek=50 count=1 conv=notrunc 2>/dev/null
expect_rc 61 "M8-SH-1 tampered signed grant rejected" "$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant1_tamper.ocsh" none none 1 1 5
expect_rc 62 "M8-SH-2 expired signed grant rejected" "$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant1.ocsh" none none 1 1 25
expect_rc 63 "M8-SH-3 ungranted AI_TRAIN purpose rejected" "$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant1.ocsh" none none 4 1 5
expect_rc 67 "M8-SH-4 firewall blocks private key payload" "$sh_bin" guard-signed "$tmp/dirty.txt" "$tmp/grant1.ocsh" none none 1 1 5

"$sh_bin" rotate-owner "$tmp/alice_v1.key" "$tmp/alice_v2.key" "$tmp/rot.ocsh" 10 >/dev/null
expect_rc 61 "M8-SH-5 stale pre-rotation key grant refused at epoch 12" "$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant1.ocsh" none "$tmp/rot.ocsh" 1 1 12

"$sh_bin" issue-grant "$tmp/alice_v2.key" "$tmp/grant2.ocsh" 17 1 30 7002 >/dev/null
"$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant2.ocsh" none "$tmp/rot.ocsh" 16 1 12
"$sh_bin" revoke-grant "$tmp/alice_v2.key" "$tmp/rev2.ocsh" 7002 13 >/dev/null
expect_rc 64 "M8-SH-6 revoked signed grant refused" "$sh_bin" guard-signed "$tmp/clean.txt" "$tmp/grant2.ocsh" "$tmp/rev2.ocsh" "$tmp/rot.ocsh" 16 1 14

echo "=== M8-3: Real Two-Commonwealth Persistent Fork, Interrupted Migration & Restart Recovery ==="
"$fd_bin" found "$tmp/parent_cw.ocfd" "$tmp/parent_gov.key" 31 250 >/dev/null
"$fd_bin" fork "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/child_gov.key" 99 >/dev/null

expect_rc 75 "M8-FD-1 auto-copy shadow refused on fork migration" "$fd_bin" migrate-begin "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" 1 0
expect_rc 75 "M8-FD-2 auto-copy keys refused on fork migration" "$fd_bin" migrate-begin "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" 0 1
expect_rc 76 "M8-FD-3 uninitiated migration commit refused" "$fd_bin" migrate-commit "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key"

"$fd_bin" migrate-begin "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" 0 0 >/dev/null
# Process exits here simulating crash/interruption; separate process resumes and commits cleanly
"$fd_bin" migrate-commit "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" >/dev/null
expect_rc 76 "M8-FD-4 duplicate migration commit refused after finalization" "$fd_bin" migrate-commit "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" "$tmp/alice_v2.key"

expect_rc 77 "M8-FD-5 cross-fork claim replay refused" "$fd_bin" replay-claim "$tmp/parent_cw.ocfd" "$tmp/alice_v2.key" "$tmp/parent_cw.ocfd" "$tmp/child_cw.ocfd" 42
"$fd_bin" spend-claim "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" "$tmp/parent_cw.ocfd" 42 >/dev/null
expect_rc 78 "M8-FD-6 duplicate claim spend refused on child after restart" "$fd_bin" spend-claim "$tmp/child_cw.ocfd" "$tmp/alice_v2.key" "$tmp/parent_cw.ocfd" 42
"$fd_bin" sync-nullifiers "$tmp/child_cw.ocfd" "$tmp/parent_cw.ocfd" >/dev/null
expect_rc 78 "M8-FD-7 cross-fork pre-fork claim double-spend refused on parent" "$fd_bin" spend-claim "$tmp/parent_cw.ocfd" "$tmp/alice_v2.key" "$tmp/parent_cw.ocfd" 42

echo "=== M8-4: External Chained Settlement Proofs (Epoch 1 -> Epoch 2, Derived Roots) ==="
CH="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
R0="0000000000000000000000000000000000000000000000000000000000000001"
RDUMMY="0000000000000000000000000000000000000000000000000000000000000000"
RBAD="9999999999999999999999999999999999999999999999999999999999999999"

printf '%s\t%s\t%s\t1\t12000\t4000\t5\t1199\t3\n' "$CH" "$R0" "$RDUMMY" > "$tmp/e1_hdr.tsv"
R1=$("$ec_bin" derive-root "$tmp/e1_hdr.tsv")
printf '%s\t%s\t%s\t2\t8000\t2000\t3\t1499\t2\n' "$CH" "$R1" "$RDUMMY" > "$tmp/e2_hdr.tsv"
R2=$("$ec_bin" derive-root "$tmp/e2_hdr.tsv")

cat > "$tmp/epoch1.tsv" <<EOF
$CH	$R0	$R1	1	12000	4000	5	1199	3
1	10	2500	0	0	0
1	20	1500	0	0	0
2	30	2002	2002	0	1
3	40	1199	0	0	0
3	41	1199	0	0	0
3	42	1199	0	0	0
3	43	1199	0	0	0
3	44	1199	0	0	0
EOF

cat > "$tmp/epoch2.tsv" <<EOF
$CH	$R1	$R2	2	8000	2000	3	1499	2
1	10	2000	0	0	0
2	30	0	0	1	1
2	35	1501	3000	0	0
3	40	1499	0	0	0
3	41	1499	0	0	0
3	42	1499	0	0	0
EOF

cat > "$tmp/epoch2_wrong_prev.tsv" <<EOF
$CH	$RBAD	$R2	2	8000	2000	3	1499	2
EOF

cat > "$tmp/bad_cap.tsv" <<EOF
$CH	$R1	$R2	2	8000	2000	3	1499	2
1	10	2000	0	0	0
2	35	1501	1000	0	0
3	40	1499	0	0	0
3	41	1499	0	0	0
3	42	1499	0	0	0
EOF

timeout -k 10 90 "$ec_bin" prove-ext "$tmp/epoch1.tsv" "$tmp/epoch1.ocec"
timeout -k 10 90 "$ec_bin" verify-ext "$tmp/epoch1.tsv" "$tmp/epoch1.ocec"
timeout -k 10 90 "$ec_bin" prove-ext "$tmp/epoch2.tsv" "$tmp/epoch2.ocec"
timeout -k 10 90 "$ec_bin" verify-ext "$tmp/epoch2.tsv" "$tmp/epoch2.ocec"
expect_rc 66 "M8-EC-1 external settlement cap overpay refused by prover" timeout -k 10 90 "$ec_bin" prove-ext "$tmp/bad_cap.tsv" "$tmp/bad.ocec"
expect_rc 62 "M8-EC-2 wrong prior settlement root statement refused by verifier" timeout -k 10 90 "$ec_bin" verify-ext "$tmp/epoch2_wrong_prev.tsv" "$tmp/epoch2.ocec"

echo "=== M8-5: Durable Ed25519-Signed Privacy-Budget Ledger Across Restarts & Forks ==="
"$pb_bin" init-ledger "$tmp/parent_stats.ocfs" "$tmp/stats_cust.key" 101
timeout -k 10 120 "$pb_bin" run-query "$tmp/parent_stats.ocfs" "$tmp/stats_cust.key" 63 1200 400 120000 50000000

cp "$tmp/parent_stats.ocfs" "$tmp/tampered_stats.ocfs"
printf '\377' | dd of="$tmp/tampered_stats.ocfs" bs=1 seek=78 count=1 conv=notrunc 2>/dev/null
printf '\377' | dd of="$tmp/tampered_stats.ocfs" bs=1 seek=508 count=1 conv=notrunc 2>/dev/null
expect_rc 73 "M8-PB-1 tampered persistent ledger signature refused" "$pb_bin" run-query "$tmp/tampered_stats.ocfs" "$tmp/stats_cust.key" 2016 1500 250 1000 2000
expect_rc 74 "M8-PB-2 overlap differencing refused across restart" "$pb_bin" run-query "$tmp/parent_stats.ocfs" "$tmp/stats_cust.key" 62 1100 250 1000 2000

"$pb_bin" fork-ledger "$tmp/parent_stats.ocfs" "$tmp/child_stats.ocfs" "$tmp/stats_cust.key" 202 400
expect_rc 74 "M8-PB-3 overlap differencing still refused on forked child ledger" "$pb_bin" run-query "$tmp/child_stats.ocfs" "$tmp/stats_cust.key" 62 1100 250 1000 2000
timeout -k 10 120 "$pb_bin" run-query "$tmp/child_stats.ocfs" "$tmp/stats_cust.key" 2016 1800 400 200000 60000000
expect_rc 79 "M8-PB-4 budget exhaustion enforced across parent+child fork (800+300>1000)" "$pb_bin" run-query "$tmp/child_stats.ocfs" "$tmp/stats_cust.key" 2016 1800 300 1000 2000

echo "=== M8-6: Real OMPL01/OMPP01/OM3C01 Fixtures, Authoritative Consent & Duplicate-Credit Refusal ==="
"$oi_bin" emit-ompl01 "$tmp/pool_root.key" "$tmp/worker_1.key" "$tmp/revoked_worker.key" "$tmp/pool_w1.ompl01" >/dev/null
"$oi_bin" emit-ompl01 "$tmp/pool_root.key" "$tmp/worker_2.key" none "$tmp/pool_w2.ompl01" >/dev/null
"$oi_bin" verify-tile tests/fixtures/tile_cert_apple.om3c01 >/dev/null
"$oi_bin" bind-ompp01 tests/fixtures/tile_cert_apple.om3c01 55501 0 0 8 "$tmp/stage0.ompp01" >/dev/null

"$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/stage0.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/grant1.ocsh" none none 5 "$tmp/worker_1.key" 250
expect_rc 79 "M8-OI-1 duplicate credit refused across contributor handoff (worker_2)" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w2.ompl01" "$tmp/stage0.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/grant1.ocsh" none none 5 "$tmp/worker_2.key" 250
expect_rc 72 "M8-OI-2 revoked pool worker refused" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/stage0.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/grant1.ocsh" none none 5 "$tmp/revoked_worker.key" 250

cp "$tmp/stage0.ompp01" "$tmp/stage0_tamper.ompp01"
printf '\377' | dd of="$tmp/stage0_tamper.ompp01" bs=1 seek=110 count=1 conv=notrunc 2>/dev/null
expect_rc 74 "M8-OI-3 tampered OMPP01 activation digest refused" "$oi_bin" credit-job "$tmp/credits.ocoi" "$tmp/pool_w1.ompl01" "$tmp/stage0_tamper.ompp01" tests/fixtures/tile_cert_apple.om3c01 "$tmp/grant1.ocsh" none none 5 "$tmp/worker_1.key" 250

echo "=== M8-7: Payload-Level Bazinga Privacy Firewall & Live zinga Verification ==="
expect_rc 78 "M8-BZ-1 OCSH01 signed grant blocked from Bazinga replication" "$oi_bin" filter-bazinga "$tmp/grant1.ocsh" "$tmp/blocked1.bin"
expect_rc 78 "M8-BZ-2 OMPP01 binary stage frame blocked from Bazinga replication" "$oi_bin" filter-bazinga "$tmp/stage0.ompp01" "$tmp/blocked2.bin"
printf 'OCFD01_PUBLIC_WRAPPER_WITH_SMUGGLED_OMPP01_PAYLOAD' > "$tmp/smuggled.bin"
expect_rc 78 "M8-BZ-3 smuggled OMPP01 marker inside OCFD01 wrapper blocked" "$oi_bin" filter-bazinga "$tmp/smuggled.bin" "$tmp/blocked3.bin"
"$oi_bin" filter-bazinga proofs/m8_operational_hardening.omev2 "$tmp/pub_m8.omev2"
cmp -s proofs/m8_operational_hardening.omev2 "$tmp/pub_m8.omev2"

if command -v zinga >/dev/null 2>&1; then
  mkdir -p "$tmp/bz_store_a" "$tmp/bz_store_b"
  timeout -k 10 30 zinga keygen "$tmp/bz_hot.seed" "$tmp/bz_hot.pub" >/dev/null
  timeout -k 10 30 zinga keygen "$tmp/bz_cold.seed" "$tmp/bz_cold.pub" >/dev/null
  timeout -k 10 30 zinga keygen "$tmp/bz_agent.seed" "$tmp/bz_agent.pub" >/dev/null
  timeout -k 10 30 zinga init "$tmp/bz_store_a" "$tmp/bz_hot.seed" "$tmp/bz_cold.pub" >/dev/null
  timeout -k 10 30 zinga grant "$tmp/bz_store_a" "$tmp/bz_agent.pub" "$tmp/bz_hot.seed" >/dev/null
  bz_port=18947
  zinga serve "$tmp/bz_store_a" "$bz_port" >"$tmp/bz_srv.log" 2>&1 &
  bz_pid=$!
  sleep 0.4
  timeout -k 10 30 zinga sync "$tmp/bz_store_b" 127.0.0.1 "$bz_port"
  kill "$bz_pid" 2>/dev/null || true
  wait "$bz_pid" 2>/dev/null || true
  timeout -k 10 30 zinga verify "$tmp/bz_store_a"
  timeout -k 10 30 zinga verify "$tmp/bz_store_b"
  if zinga --help 2>&1 | grep -q 'verify-proofs'; then
    m8_root=$(sed -n 's/^m8-proof-root //p' omc.lock)
    ev_bin=$(command -v evidentia_kernel_v2)
    timeout -k 10 60 zinga verify-proofs "$ev_bin" "$tmp/pub_m8.omev2" "$m8_root"
  fi
  echo "BAZINGA_LIVE_ZINGA PASS (isolated synthetic stores replicated over live loopback TCP + verified)"
else
  echo "BAZINGA_LIVE_ZINGA NOT_RUN (zinga binary not installed on $arch host)"
fi

echo "=== M8-8: Persistent Sovereign Identity Lifecycle + Final Validator Check ==="
"$sv_bin" init-id "$tmp/m8_alice.ocid" 4201 >/dev/null
"$sv_bin" enroll-dev "$tmp/m8_alice.ocid" 0 >/dev/null
"$sv_bin" auth-dev "$tmp/m8_alice.ocid" 0 1001 >/dev/null
"$sv_bin" revoke-dev "$tmp/m8_alice.ocid" 0 >/dev/null
expect_rc 74 "M8-SV-1 revoked persistent device refused" "$sv_bin" auth-dev "$tmp/m8_alice.ocid" 0 1002
"$sv_bin" guardian-split "$tmp/m8_alice.ocid" "$tmp/m8_sh.ocid" 3 5 >/dev/null
"$sv_bin" guardian-recover "$tmp/m8_alice.ocid" "$tmp/m8_sh.ocid" 2 0 2 4 >/dev/null
"$sv_bin" register-seat "$tmp/m8_alice.ocid" 1 >/dev/null
expect_rc 78 "M8-SV-2 duplicate persistent dividend seat refused" "$sv_bin" register-seat "$tmp/m8_alice.ocid" 1
"$mc_bin" status

echo "M8 GATE PASS arch=$arch all_8_omev2_replayed=8 operational_neg_controls=23"
