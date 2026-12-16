# Constitutional Limitations, Trust Boundaries, and Qualification Scope

This document is mandatory under Milestone 0 (`C0.1`, `C0.3`) and cannot be omitted from any release. Every cryptographic, economic, identity, governance, and audit boundary below is stated plainly using five strictly separated evidence labels:

- **`MODEL_PROVED`:** Narrow algebraic or state-machine theorem checked from an empty environment by `evidentia_kernel_v2 --no-axioms` on an `.omev2` proof slab. Does NOT by itself prove full-implementation cryptographic soundness, constant-time execution, or OS security.
- **`IMPLEMENTED`:** Pure Seeded OM-2 (`.om`) source compiled with pinned `omc.lock` and passing `omega-inspector scan --strict --json` `CLEAN`.
- **`HOST_VERIFIED`:** Unit selftests and adversarial negative controls executed natively on both Apple Silicon (`a64macos`) and DGX Spark Grace ARMv9 CPU (`a64linux`).
- **`INTEGRATION_VERIFIED`:** Multi-process operational qualification with independent identities, persistent disk stores, interrupted migration + restart recovery, external chained STARK settlements, signed privacy ledgers across forks, real `OMPL01`/`OMPP01`/`OM3C01` wire fixtures, and live `zinga` loopback replication (`M8`).
- **`EXTERNALLY_AUDITED`:** Independent third-party cryptographic, privacy, economic, or legal review. Currently **`NO` (`NOT_RUN`) across every subsystem**.

## 1. Nonredeemable Synthetic Qualification Floor

- All identities, shadows, Communities, and Commonwealth treasuries exercised during qualification (`M0` through `M8`) are **synthetic test fixtures**.
- All economic settlements use **nonredeemable synthetic accounting units (`OCU_SYNTH`)**. Nothing in `omega-commons` creates, markets, or distributes a regulated security, money-transmission rail, or redeemable token. Legal structure (securities, antitrust, cooperative tax, and data protection counsel) lies outside software verification.

## 2. Five-Tier Status Matrix & Cryptographic Scope

| Subsystem | `MODEL_PROVED` (`OMEV02 --no-axioms`) | `IMPLEMENTED` | `HOST_VERIFIED` (`a64macos` + `a64linux`) | `INTEGRATION_VERIFIED` (`M8`) | `EXTERNALLY_AUDITED` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **M0/M7 Release Spec & Validator (`OCSPEC`)** | Schema & exact-root/no-dup model laws (`m0`, `m8`) | `spec_gate.om`, `main.om` | PASS (`18/18` unique clauses, `8/8` exact roots + slab SHA-256) | PASS (both M7 audit false-pass regressions killed) | `NO` (`NOT_RUN`) |
| **M1 Digital Shadow & Signed Consent (`OCSH01`)** | Consent, revocation & lineage state laws (`m1`, `m8`) | `shadow_engine.om` | PASS | PASS (persistent signed `OCSH01` grants, key rotation, revocation) | `NO` (`NOT_RUN`) |
| **M2 Federalism & Forking (`OCFD01`)** | Floor, ratchet, no-auto-copy & nullifier laws (`m2`, `m8`) | `federal_engine.om` | PASS | PASS (two persistent stores, crash/restart migration, cross-fork nullifiers) | `NO` (`NOT_RUN`) |
| **M3 Settlement STARK (`OCEC01`)** | Conservation, extinction & parameter-floor model laws (`m3`) | `gl_field.om`, `settle_stark.om` | PASS (`base_field_bits=64`, `challenge_field="F_{p^2}"`, `extension_degree=2`, `queries=67`, `blowup=8`, `grinding=20`, `conjectured_soundness_bits=128.0`, `proven_johnson_bits=120.5`) | PASS (external chained Epoch 1 -> Epoch 2 TSV proofs + zero-state verify) | `NO` (`NOT_RUN`) |
| **M4 Federated Statistics (`OCFS01`)** | Quorum, overlap, budget, radix-1024 & 3-of-3 model laws (`m4`, `m8`) | `thresh_bfv.om`, `privacy_budget.om` | PASS (`ring_degree=4096`, `log2_q=108` HES v1.1 128-bit floor) | PASS (signed persistent ledger across restarts & Commonwealth forks) | `NO` (`NOT_RUN`) |
| **M5 Sovereign Identity (`OCID01`)** | Revocation, Shamir quorum & no-override laws (`m5`) | `guardian_recover.om`, `sovid_core.om` | PASS (`3`-of-`5` constant-time `GF(2^8)` Shamir) | PASS | `NO` (`NOT_RUN`) |
| **M6/M8 Open Intelligence & Bazinga Bridge (`OCOI01`)** | Compute gate, Bazinga firewall & duplicate-credit laws (`m6`, `m8`) | `bazinga_bridge.om`, `oi_bridge.om` | PASS | PASS (real `OMPL01`/`OMPP01`/`OM3C01` fixtures, duplicate-credit refusal, live `zinga` TCP sync) | `NO` (`NOT_RUN`) |

### Important Proof-Scope & Cryptographic Qualifications

- **What `OMEV02` proves vs. does NOT prove:** Each `.omev2` proof checks exact algebraic and state-machine invariants of the constitutional model. The `120.5`-bit Johnson soundness, `128.0`-bit conjectured soundness, computational witness hiding (`96` `/dev/urandom` randomizers + `256`-bit salted Merkle leaves under SHA-256 Random Oracle assumptions), 3-custodian additive threshold BFV smudging (`2^60`), and `(epsilon <= 1.000, delta = 10^-6)` differential privacy claims are **implemented and host/integration-tested**, NOT formally mechanized in `OMEV02` and NOT yet independently externally audited.
- **Not "zero-leak":** `OCFS01` implements **Privacy-Preserving Federated Statistics**, not absolute zero-leak anonymity. Independent external cryptographic and privacy review is required before processing any real sensitive human data.
- **Variable-time Ed25519:** Vendored `ed25519.om` is variable-time and has not undergone constant-time side-channel audit; `GF(2^8)` Shamir arithmetic in `guardian_recover.om` is constant-time.

## 3. Identity, Consent & Deletion Boundaries

- **Global unique human personhood (`UNRESOLVED_EXTERNAL_BOUNDARY`):** `M5` (`OCID01`) enforces duplicate-seat prevention within a declared Community trust domain only. Global biometric-free proof of unique human personhood across unrelated untrusted domains remains **explicitly unresolved**.
- **Deletion and derived data (`M1`, `OCSH01`):** Local `cpufence` zeroization and lineage-DAG revocation prevent compliant local and Community nodes from using withdrawn shadows or derived caches, but prove **`LOCAL_ZEROIZED_ONLY`** and **cannot prove physical erasure** of data already exfiltrated to non-compliant external hosts or dissolved into external model weights.
- **Relational speech & moderation:** Cryptographic consent separates unilateral redacted self-export from co-signed unredacted joint disclosure, but substantive speech disputes remain human governance questions.

## 4. Hardware & Platform Scope

- **Physical GPU silicon qualification (`NOT_RUN`):** Host CPU compilation and wire-contract checks (`OM3C01` digest + `XID_DELTA=0` metadata) never constitute physical GPU silicon qualification. Physical GPU silicon execution is explicitly **`NOT_RUN`** in this release.
- **x86_64 Linux emulation (`NOT_RUN`):** Native dual-host qualification covers Apple Silicon (`a64macos`) and DGX Spark Grace ARMv9 CPU (`a64linux`); `x86linux` emulation is **`NOT_RUN`**.
