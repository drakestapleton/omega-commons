# Milestone 9 (M9) Verification Receipt: Independent Interoperability, Durability & Adversarial Qualification

- **Milestone:** `M9` (Independent Interoperability, Durability & Adversarial Qualification)
- **Status:** `HOST_VERIFIED` + `INTEGRATION_VERIFIED` (`a64macos` + `a64linux`); `EXTERNALLY_AUDITED=NO` (`NOT_RUN`)
- **Hardware Scope:** `gpu_scope=NOT_RUN`, `x86linux=NOT_RUN` (CPU-only native Apple Silicon `a64macos` and DGX Spark Grace ARMv9 `a64linux`)
- **Upstream Contribution Status:** `HELD` in [WETHEUSERS_CONTRIBUTION.md](../../upstream/WETHEUSERS_CONTRIBUTION.md) (not submitted externally)
- **Prior Claim Withdrawal:** Earlier M6/M8 `OM3C01` Tile interoperability PASS (which used an incompatible `xid_delta=0` field at offset 16) is explicitly withdrawn and superseded by M9 canonical 96-byte `OM3C01` qualification matching `omega-mv/gpu/tile/budget.om` and `open-intelligence/src/gpu/tile.om`.

## 1. Exit Condition Closure Matrix (`9/9`)

| # | M9 Exit Condition | Mechanical Fix & Verification Gate | Verdict |
| :--- | :--- | :--- | :--- |
| 1 | Permanent regression controls for all audit false passes | `M9-REG-1..19` in [gate_m9.sh](../../../scripts/gate_m9.sh): wrong milestone/magic/module (`rc=66`), keyword-only attribution (`rc=63`), `0/0` & `1/1` recovery (`rc=71`), undefined recovery roles `0`/`9` (`rc=73`), invalid BFV zero modulus bit-length/non-power-of-two degree `5000`/malformed (`rc=76`), zero/malformed `eps` (`rc=79`), empty purpose/region masks (`rc=63`), malformed/out-of-range `pflag` (`rc=78`), `OMVT01` local vault & `OMMB01` budget hold hard-blocked (`rc=78`) | `HOST_VERIFIED` |
| 2 | Canonical Omega Tile (`OM3C01`) & Open Intelligence (`OMPL01`/`OMPP01`) interop | Canonical 96-byte fixtures [tile_cert_apple.om3c01](../../../tests/fixtures/tile_cert_apple.om3c01) & [tile_cert_grace.om3c01](../../../tests/fixtures/tile_cert_grace.om3c01) (`peak>0 && peak<=avail` at offset 16, `spills==0` at offset 24, FNV-1a checksum at offset 88) verified by `oi_bridge verify-tile`, bound via `bind-ompp01`, and credited via `credit-job`; legacy zero-peak & tampered checksum rejected (`rc=74`) | `INTEGRATION_VERIFIED` |
| 3 | Every proof survives filter, Bazinga replication, retrieval & replay byte-for-byte | Replaced 65,500B fixed buffer in `oi_bridge filter-bazinga` with unbounded `enlarge`-backed streaming. All `9/9` `.omev2` slabs (including 107,968B M1 and 358,928B M4) filtered, `cmp -s` checked, admitted via `zinga admit`, replicated over live TCP `zinga serve`/`zinga sync`, retrieved from `store_b/blobs/<sha256>`, `cmp -s` verified, and replayed via `evidentia_kernel_v2 --verify-v2 --no-axioms --require-root` | `INTEGRATION_VERIFIED` |
| 4 | Signed consent & compute credit share one authoritative lifecycle | `oi_bridge credit-job` verifies Ed25519 signature, pool purpose bit `16`, non-zero region, `cur_ep <= expiry`, `OCSHRT` key rotation, and `OCSHRV` signed revocation (`M9-CONS-1..3` all rejected `rc=73`) | `INTEGRATION_VERIFIED` |
| 5 | Privacy expenditure bounded across active forks + independent per-Community inputs | `privacy_budget fork-ledger` atomically partitions remaining `eps_max_milli` across parent & child (`400 + 300 + 300 = 1000`, further spend on either branch `rc=79`); `run-query-file` ingests independent per-Community TSV rows matching `cohort_mask` exactly | `INTEGRATION_VERIFIED` |
| 6 | Persistent stores survive interrupted mid-write crashes & restart | Dual-slot A/B versioned ping-pong stores across `federal_engine` (`4508B`), `privacy_budget` (`860B`), `oi_bridge` (`4220B`), and `sovid_core` (`6940B`); `M9-CRASH-1..5` verify mid-write truncation recovery from intact prior slot and fail-closed rejection on dual corruption | `INTEGRATION_VERIFIED` |
| 7 | Independent producer/consumer for every claimed integration | Zero `sovid_core selftest` calls in `gate_m8.sh`/`gate_m9.sh` (replaced by multi-process persistent `OCIDST` CLI); `settle_stark prove-ext`/`verify-ext` enforce derived `curr_root = SHA-256("OCEC01-STATE-V1" || ...)` rejecting caller-invented roots (`rc=62`) | `INTEGRATION_VERIFIED` |
| 8 | Missing mandatory dependencies block overall qualification PASS | [gate_all.sh](../../../scripts/gate_all.sh) unconditionally requires `docs/evidence/SHA256SUMS.txt` (`rc=68`), `zinga` (`rc=69`), and `evidentia_*` (`rc=69`) before running `M0..M9` | `HOST_VERIFIED` |
| 9 | Honest evidence labels & proof scope | Reconciled [LIMITATIONS_AND_TRUST.md](../../../specs/LIMITATIONS_AND_TRUST.md), [OCOI01.md](../../../specs/OCOI01.md), [README.md](../../../README.md), [CONSTITUTIONAL_SPEC.tsv](../../../specs/CONSTITUTIONAL_SPEC.tsv), and [WETHEUSERS_CONTRIBUTION.md](../../upstream/WETHEUSERS_CONTRIBUTION.md) | `HOST_VERIFIED` |

## 2. Native Evidentia `OMEV02` Proof Verification (`MODEL_PROVED`)

- **Source:** [m9_interop_durability.evp](../../../proofs/m9_interop_durability.evp) (`31` declarations, `0` goals, `axiom_mask=0`, `declared_axioms=NONE`)
- **Slab:** [m9_interop_durability.omev2](../../../proofs/m9_interop_durability.omev2) (`36,044` bytes)
- **Slab Merkle Root:** `201c040df01ca8111ef9976fc62998e6febadf3fda58152bf5f657dff55424c8`
- **Slab SHA-256:** `1f0962abd72bfc2f57c6a78f2c750407c23762844f22006861439ca31745f505`
- **Model Scope Honesty:** Proves abstract `Nat` associativity of cross-fork budget partitioning (`M9.forkBudgetAssoc`) and abstract Boolean admission/dual-slot recovery laws (`M9.zeroPeakTileRefused`, `M9.spillingTileRefused`, `M9.truncatedProofRefused`, `M9.vaultHoldLeakRefused`, `M9.slot1CrashRecovers`, `M9.slot0CrashRecovers`, `M9.bothSlotsCorruptRefused`, `M9.inventedCurrRootRefused`, `M9.missingSumsBlocksPass`, `M9.missingZingaBlocksPass`). Concrete binary execution, TCP Bazinga sync, and truncated-file recovery are verified empirically by `gate_m9.sh`.
- **Negative Controls:**
  - Broken proof ([m9_interop_durability_broken.evp](../../../proofs/m9_interop_durability_broken.evp)): rejected by `evidentia_kernel_v2 --no-axioms` with `rc=76`.
  - Tampered byte at offset 40: rejected by `evidentia_kernel_v2 --no-axioms` with `rc=74`.

## 3. All 9 `OMEV02` Slabs Replicated Over Live Bazinga TCP & Replayed

| Slab | Bytes | SHA-256 | `OMEV02` Merkle Root (`--no-axioms`) | Bazinga Roundtrip + Replay |
| :--- | ---: | :--- | :--- | :--- |
| `m0_traceability.omev2` | 46,736 | `a64a575f757032468ccb5c156c1a5e6086490b087bd477d7276145ecd99ce008` | `29d9a5dd10f076b7338ee907d9e7bd37e0b5dbb992991cff144096eef75f6b77` | `PASS` |
| `m1_shadow_consent.omev2` | 107,968 | `af2c25784612d4f4af8ca23d8fbe795df97b9de9c22813c0438ce93d73622b4e` | `50b5673977e02afedd0cf8f77041b69d057d18740885ad0dede8e69b78ffb5a3` | `PASS` |
| `m2_federal_fork.omev2` | 33,164 | `bb41e9e2035775d4e68866cbebc77974534ffc64b8bf286954ecdef2e5a6cfb7` | `936833dad0f649b48403a5cda3d97b33b451fab12af02ca2af2e0741f1bfb498` | `PASS` |
| `m3_settlement_laws.omev2` | 62,340 | `f07bcac68f72fab6590e384b69d6235d1e521443c853128bfc40f1e8a8f0126d` | `7fd0468bb55ac28553c2f58d609e084b70880a0a69afa8166f2c8132a4736dc3` | `PASS` |
| `m4_fedstat_privacy.omev2` | 358,928 | `bccce621408d5f17734f81e645eef00f1d5f68b7de24e4a2d5558c02762528f5` | `a88b71a4c066e539d6315f82a7c0b8610786a25c045a523bfddfebc1c8a2a451` | `PASS` |
| `m5_sovereign_identity.omev2` | 22,916 | `aa72b7c0836a5d26bcdefab8d5fb63a80f7e9c2ef0a1487abec24f0f656c073d` | `a202d3f15351d2842950ff4e4b5fed8b3833bbe6ebb15dd852d8d68f38ed1fed` | `PASS` |
| `m6_oi_integration.omev2` | 26,684 | `fc34a93abc22b7f9cbec9fa1c88505a03ef2f3ce1860e64f303d4579f9e721c5` | `7d24a7d7c35c54ed534996f4d0f4f30d593608b6eeee7080abeb3f66e7a88f63` | `PASS` |
| `m8_operational_hardening.omev2` | 43,604 | `0687f1e9701d0edf53e03cab6ab87bd4af74ff179463833b5424a266b1b63760` | `3f84b25abef08328b62562ffb4fefa5c01ca4dc3ee43f2cd06858b955c6e4a78` | `PASS` |
| `m9_interop_durability.omev2` | 36,044 | `1f0962abd72bfc2f57c6a78f2c750407c23762844f22006861439ca31745f505` | `201c040df01ca8111ef9976fc62998e6febadf3fda58152bf5f657dff55424c8` | `PASS` |

## 4. Cryptographic & Platform Floor Parameters (Unchanged, `EXTERNALLY_AUDITED=NO`)

- **Settlement STARK (`OCEC01`):** `base_field_bits=64`, `challenge_field="F_{p^2}"`, `extension_degree=2`, `queries=67`, `blowup=8`, `grinding=20`, `proven_johnson_bits=120.5`, `conjectured_soundness_bits=128.0`, `zk_blinded=true`, `blind_rand=96`.
- **Federated Statistics BFV (`OCFS01`):** `ring_degree=4096`, `log2_q=108` (`<= 109` HES v1.1 128-bit floor), `custodians=3`, `smudge_bits=60`, `radix=1024`.
- **Hardware & Audit Scope:** `gpu_scope=NOT_RUN`, `x86linux=NOT_RUN`, `EXTERNALLY_AUDITED=NO` (`NOT_RUN`).
