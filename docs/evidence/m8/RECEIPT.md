# Milestone 8 (M8) Evidence Receipt: Independent Hardening & Operational Qualification

- **Subsystem:** Full-Stack Operational Hardening, False-Pass Regression Repair, Persistent Multi-Process Lifecycle & Live Bazinga Replication (`M0`..`M8`)
- **Evidentia Proof:** [m8_operational_hardening.evp](../../../proofs/m8_operational_hardening.evp) -> [m8_operational_hardening.omev2](../../../proofs/m8_operational_hardening.omev2)
- **Evidence Tier Separation:** `MODEL_PROVED` (`8/8` `OMEV02 --no-axioms` slabs), `IMPLEMENTED` (`8/8` Pure Seeded OM-2 units `CLEAN`), `HOST_VERIFIED` (`a64macos` & `a64linux`), `INTEGRATION_VERIFIED` (multi-process persistent lifecycle + live `zinga` TCP sync), **`EXTERNALLY_AUDITED=NO` (`NOT_RUN`)**
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only host qualification)
- **x86_64 Linux Emulation Scope:** `NOT_RUN`

## Machine-Readable Hardening Summary

- `audit_false_pass_a_altered_root=FIXED_RC64_REGRESSION_LOCKED`
- `audit_false_pass_b_duplicate_clause=FIXED_RC65_REGRESSION_LOCKED`
- `omev2_slabs_independently_replayed=8_of_8_axiom_mask_0`
- `m8_omev2_root=3f84b25abef08328b62562ffb4fefa5c01ca4dc3ee43f2cd06858b955c6e4a78`
- `persistent_signed_consent=PASS_6_NEG_CONTROLS`
- `two_commonwealth_fork_crash_restart=PASS_7_NEG_CONTROLS`
- `external_chained_stark_settlement=PASS_2_EPOCHS_2_NEG_CONTROLS`
- `base_field_bits=64`
- `challenge_field="F_{p^2}"`
- `extension_degree=2`
- `queries=67`
- `blowup=8`
- `grinding=20`
- `proven_johnson_bits=120.5`
- `conjectured_soundness_bits=128.0`
- `persistent_signed_privacy_ledger_cross_fork=PASS_4_NEG_CONTROLS`
- `ring_degree=4096`
- `log2_q=108`
- `real_ompl01_ompp01_om3c01_dup_credit=PASS_3_NEG_CONTROLS`
- `payload_bazinga_firewall_and_live_zinga_tcp=PASS_3_NEG_CONTROLS`
- `externally_audited=NO_NOT_RUN`
- `gpu_scope=NOT_RUN`
- `x86linux_scope=NOT_RUN`

## Verified Controls (Dual-Host `a64macos` + `a64linux`)

| Control Group | Expected | Result |
| --- | --- | --- |
| M7-REG-A: Altered `m6-proof-root` in `omc.lock` -> `omega_commons status` | `rc=64` (kills Audit False Pass A) | PASS |
| M7-REG-B: Duplicated `C0.1` replacing `C0.2` -> `omega_commons status` | `rc=65` (kills Audit False Pass B) | PASS |
| Independent `evidentia_kernel_v2 --no-axioms --require-root` replay across all 8 `.omev2` slabs | `8/8 PASS` (`axiom_mask=0`) + broken `rc=76` + tamper `rc=74` | PASS |
| M8-2: Authoritative `OCSH01` signed grants (`guard-signed`), key rotation & revocation (zero caller-supplied perms/expiry) | Positive allow + 6 negative controls (`rc=61/62/63/64/67`) | PASS |
| M8-3: Real two-Commonwealth persistent stores, crash/interrupted `migrate-begin` -> restart `migrate-commit`, cross-fork nullifiers | Positive fork/recovery + 7 negative controls (`rc=75/76/77/78`) | PASS |
| M8-4: External chained `epoch1.tsv` -> `epoch2.tsv` blinded `OCEC01` STARK prove & independent statement verify | Positive chained epochs + cap overpay (`rc=66`) + wrong `prev_root` (`rc=62`) | PASS |
| M8-5: Ed25519-signed persistent privacy-budget ledger across restarts & Commonwealth forks | Positive live 3-custodian BFV queries + 4 negative controls (`rc=73/74/79`) | PASS |
| M8-6: Byte-exact `OMPL01` + 196-byte `OMPP01` + 96-byte `OM3C01` + signed `OCSH01` -> persistent credit ledger | Credit `250 OCU_SYNTH` + dup-credit handoff refusal (`rc=79`) + revoked worker (`rc=72`) + tampered activation (`rc=74`) | PASS |
| M8-7: Payload-level Bazinga `OMZA01` firewall + live `zinga` two-store loopback TCP replication (`serve` -> `sync` -> `verify`) | Blocks `OCSH01`/`OMPP01`/smuggled marker (`rc=78`); live `zinga` sync & verify PASS | PASS |
| M8-8: Sovereign Identity `3`-of-`5` guardian Shamir recovery + final `omega_commons status` | PASS (`18` unique clauses, `8/8` roots & slab SHA-256) | PASS |

## Explicit Limitations

- **External cryptographic & privacy audit pending (`EXTERNALLY_AUDITED=NO`):** While all 8 `OMEV02` model slabs pass independent zero-axiom replay and all multi-process controls pass on both native hosts, external third-party review of the STARK (`OCEC01`), threshold BFV/DP (`OCFS01`), variable-time `ed25519.om`, and economic/legal structures has not yet occurred.
- **Synthetic floor only:** All identities, data, and `OCU_SYNTH` units are synthetic and nonredeemable.
- **External contribution held:** No upstream PR has been opened on `wetheusers-ai/wetheusers`.
