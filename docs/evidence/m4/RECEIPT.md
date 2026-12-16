# Milestone 4 (M4) Evidence Receipt: OCFS01-FEDSTAT-V1

- **Subsystem:** Privacy-Preserving Federated Statistics (`OCFS01-FEDSTAT-V1`)
- **Clauses Activated:** `C4.1`, `C4.2` in [CONSTITUTIONAL_SPEC.tsv](../../../specs/CONSTITUTIONAL_SPEC.tsv)
- **Implementation:** Pure Seeded OM-2 ([thresh_bfv.om](../../../src/stats/thresh_bfv.om), [privacy_budget.om](../../../src/stats/privacy_budget.om))
- **Evidentia Proof:** [m4_fedstat_privacy.evp](../../../proofs/m4_fedstat_privacy.evp) -> [m4_fedstat_privacy.omev2](../../../proofs/m4_fedstat_privacy.omev2)
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only host qualification across Apple Silicon `a64macos` and DGX Spark `a64linux`)

## Machine-Readable Cryptographic Summary

- `scheme=threshold_bfv_rlwe_additive_rns`
- `ring_degree=4096`
- `log2_q=108`
- `plaintext_modulus=65537`
- `security_floor=HES_v1_1_128bit`
- `custodians=3`
- `threshold_mode=3_of_3_additive_smudged`
- `smudge_bound_bits=60`
- `counter_encoding=3_slot_radix_1024_max_2pow30`
- `quorum_min=5`
- `population_min=500`
- `epoch_epsilon_max_milli=1000`
- `epoch_delta=1e-6`
- `omev2_root=a88b71a4c066e539d6315f82a7c0b8610786a25c045a523bfddfebc1c8a2a451`
- `omev2_axiom_mask=0`

## Verified Controls (Dual-Host `a64macos` + `a64linux`)

| Control | Expected | Result |
| --- | --- | --- |
| `omega-inspector scan --strict --json` | `CLEAN` (`rc=0`) | PASS |
| Positive 1: HES 128-bit floor (`N=4096`, `log2_q=108`), NTT-vs-schoolbook parity (`0`), OS `/dev/urandom` 3-custodian keygen | `rc=0` | PASS |
| Positive 2: 6-Community aggregate (`3,000,000` & `600,000,000` via 3-slot radix-1024) + 3-custodian encrypted discrete noise + `2^60` smudged 3-of-3 threshold decrypt | Exact match to `true_sum + cust_noise - 768` | PASS |
| Positive 3: Second non-differencing cohort (`sym_diff=10 > 2`, `P=1800`, `eps=250`) | `rc=0`, `eps_spent_milli=500` | PASS |
| Neg 1: Deterministic seed in live mode | `rc=75` (`FS_ERR_WEAK_ENTROPY`) | PASS |
| Neg 2-3: Weak `N=1024` or oversized `log2_q=120` | `rc=76` (`FS_ERR_WEAK_PARAM`) | PASS |
| Neg 4: Below-quorum cohort `K=3 < 5` | `rc=71` (`FS_ERR_QUORUM`) | PASS |
| Neg 5: Below-minimum population `P=200 < 500` | `rc=72` (`FS_ERR_MIN_POP`) | PASS |
| Neg 6: Differencing overlap `S` vs `S \ {c}` (`sym_diff=1`) | `rc=74` (`FS_ERR_OVERLAP_DIFF`) | PASS |
| Neg 7: Exhausted epoch privacy budget (`500 + 600 > 1000`) | `rc=79` (`FS_ERR_BUDGET_EXHAUSTED`) | PASS |
| Neg 8: Plaintext counter overflow (`2^30`) and `K=63 > 62` | `rc=78` (`FS_ERR_OVERFLOW`) | PASS |
| Neg 9: Missing 3rd custodian (`2`-of-`3`) | `rc=73` (`FS_ERR_CUSTODIAN_SIG`) | PASS |
| Neg 10: Tampered partial decryption polynomial | `rc=73` (`FS_ERR_CUSTODIAN_SIG`) | PASS |
| Proof replay: `evidentia_kernel_v2 --verify-v2 proofs/m4_fedstat_privacy.omev2 --no-axioms --require-root a88b71a4...` | `PASS`, `axiom_mask=0` | PASS |
| Broken proof (`m4_fedstat_privacy_broken.evp`) & tampered `.omev2` | `rc=76` & `rc=74` | PASS |

## Explicit Limitations & Claim Boundaries

- **Not "zero-leak":** Privacy guarantees are bounded statistical `(epsilon, delta)` protections under custodian-contributed discrete binomial noise and honest non-colluding custodian assumptions.
- **External audit prerequisite:** Independent external cryptographic and differential-privacy review is required before processing any real sensitive human data. All M4 runs use synthetic Community counts only.
- **Custodian collusion:** All 3 custodians colluding together can reconstruct the joint secret `S = s_0 + s_1 + s_2`; operational independence of custodians is an organizational requirement outside software enforcement.
- **Ed25519 timing:** Vendored `ed25519.om` is variable-time and has not undergone constant-time side-channel audit.
