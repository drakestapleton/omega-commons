# Constitutional Limitations, Trust Boundaries, and Qualification Scope

This document is mandatory under Milestone 0 (`C0.1`, `C0.3`) and cannot be omitted from any release. Every cryptographic, economic, identity, governance, and audit boundary below is stated plainly using five strictly separated evidence labels:

- **`MODEL_PROVED`:** Narrow abstract `Nat` arithmetic or Boolean state-machine theorem checked from an empty environment by `evidentia_kernel_v2 --no-axioms` on an `.omev2` proof slab. Does NOT by itself prove full-implementation cryptographic soundness, concurrent writer safety, constant-time execution, or OS security.
- **`IMPLEMENTED`:** Pure Seeded OM-2 (`.om`) source compiled with pinned `omc.lock` and audited via `omega-inspector scan`.
- **`HOST_VERIFIED`:** Unit selftests and adversarial negative controls executed natively on both Apple Silicon (`a64macos`) and DGX Spark Grace ARMv9 CPU (`a64linux`).
- **`INTEGRATION_VERIFIED`:** Multi-process operational qualification with independent producers and consumers, dual-slot crash-safe persistent disk stores (verified under mid-write truncation/corruption), derived settlement root verification, shared cross-fork privacy-budget partitioning, independent per-Community TSV inputs, canonical Omega Tile `OM3C01` & Open Intelligence `OMPL01`/`OMPP01` fixtures, and byte-exact Bazinga `zinga admit`/`serve`/`sync`/retrieve/replay of all 9 `OMEV02` slabs (`M9`).
- **`EXTERNALLY_AUDITED`:** Independent third-party cryptographic, privacy, economic, or legal review. Currently **`NO` (`NOT_RUN`) across every subsystem**.

## 1. Nonredeemable Synthetic Qualification Floor

- All identities, shadows, Communities, and Commonwealth treasuries exercised during qualification (`M0` through `M9`) are **synthetic test fixtures**.
- All economic settlements use **nonredeemable synthetic accounting units (`OCU_SYNTH`)**. Nothing in `omega-commons` creates, markets, or distributes a regulated security, money-transmission rail, or redeemable token. Legal structure (securities, antitrust, cooperative tax, and data protection counsel) lies outside software verification.

## 2. Five-Tier Status Matrix & Cryptographic Scope

| Subsystem | `MODEL_PROVED` (`OMEV02 --no-axioms`) | `IMPLEMENTED` | `HOST_VERIFIED` (`a64macos` + `a64linux`) | `INTEGRATION_VERIFIED` (`M8`/`M9`) | `EXTERNALLY_AUDITED` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **M0/M7 Release Spec & Validator (`OCSPEC`)** | Schema, exact-root, no-dup & binding model laws (`m0`, `m8`, `m9`) | `spec_gate.om`, `main.om` | PASS (`18/18` unique clauses + exact milestone/magic/module bindings, `9/9` exact roots + slab SHA-256) | PASS (strict attribution + all validator regressions blocked) | `NO` (`NOT_RUN`) |
| **M1 Digital Shadow & Signed Consent (`OCSH01`)** | Consent, revocation & lineage state laws (`m1`, `m8`) | `shadow_engine.om` | PASS (rejects empty purpose/region masks `rc=63`) | PASS (persistent signed `OCSH01` grants, key rotation, revocation, unified with compute credit) | `NO` (`NOT_RUN`) |
| **M2 Federalism & Forking (`OCFD01`)** | Floor, ratchet, no-auto-copy, dual-slot recovery & nullifier laws (`m2`, `m8`, `m9`) | `federal_engine.om` | PASS | PASS (two persistent dual-slot stores, interrupted-write truncation recovery, cross-fork nullifiers) | `NO` (`NOT_RUN`) |
| **M3 Settlement STARK (`OCEC01`)** | Conservation, extinction, derived-root & parameter-floor model laws (`m3`, `m9`) | `gl_field.om`, `settle_stark.om` | PASS (`base_field_bits=64`, `challenge_field="F_{p^2}"`, `extension_degree=2`, `queries=67`, `blowup=8`, `grinding=20`, `conjectured_soundness_bits=128.0`, `proven_johnson_bits=120.5`) | PASS (external chained Epoch 1 -> Epoch 2 TSV proofs with derived `curr_root` enforcement, rejecting invented roots `rc=62`) | `NO` (`NOT_RUN`) |
| **M4 Federated Statistics (`OCFS01`)** | Quorum, overlap, cross-fork budget assoc (`Nat`), radix-1024 & 3-of-3 model laws (`m4`, `m8`, `m9`) | `thresh_bfv.om`, `privacy_budget.om` | PASS (`ring_degree=4096`, `log2_q=108` HES v1.1 128-bit floor; rejects `log2_q=0`, non-pow2 `N`, `eps=0`) | PASS (dual-slot signed ledger, atomic cross-fork ceiling split `400+300+300=1000`, independent per-Community TSV, truncation recovery) | `NO` (`NOT_RUN`) |
| **M5 Sovereign Identity (`OCID01`)** | Revocation, Shamir quorum & no-override laws (`m5`) | `guardian_recover.om`, `sovid_core.om` | PASS (`3`-of-`5` constant-time `GF(2^8)` Shamir; rejects `0/0`, `1/1`, undefined roles) | PASS (multi-process persistent dual-slot `OCIDST` store, device enroll/revoke/auth, guardian split/recover, truncation recovery; zero `selftest` calls in M8/M9 gates) | `NO` (`NOT_RUN`) |
| **M6/M8/M9 Open Intelligence, Tile & Bazinga Bridge (`OCOI01`)** | Canonical Tile, Bazinga no-truncation, vault/hold block & duplicate-credit laws (`m6`, `m8`, `m9`) | `bazinga_bridge.om`, `oi_bridge.om` | PASS (`OMVT01`/`OMMB01` & malformed `pflag` blocked `rc=78`) | PASS (canonical `tile_cert_apple.om3c01` & `tile_cert_grace.om3c01`, unified signed consent in `credit-job`, dual-slot credit crash recovery, all `9/9` `.omev2` slabs filtered, replicated via live `zinga` TCP sync, retrieved from receiving store & replayed byte-for-byte) | `NO` (`NOT_RUN`) |

### Important Proof-Scope & Cryptographic Qualifications

- **Withdrawal of prior M6/M8 Tile interop claim:** Earlier M6/M8 commits used a synthetic `OM3C01` layout with `xid_delta=0` at offset 16 that conflicted with canonical `omega-mv/gpu/tile/budget.om` and `open-intelligence/src/gpu/tile.om` (which require `peak > 0` at offset 16). That earlier Tile interoperability PASS was withdrawn and replaced in M9 with canonical 96-byte `OM3C01` fixtures (`tests/fixtures/tile_cert_apple.om3c01`, `tests/fixtures/tile_cert_grace.om3c01`) verified byte-for-byte including FNV-1a 64-bit checksum.
- **What `OMEV02` proves vs. does NOT prove:** Each `.omev2` proof checks exact abstract `Nat` arithmetic and Boolean state-machine laws of the constitutional model. The `120.5`-bit Johnson soundness, `128.0`-bit conjectured soundness, computational witness hiding (`96` `/dev/urandom` randomizers + `256`-bit salted Merkle leaves under SHA-256 Random Oracle assumptions), 3-custodian additive threshold BFV smudging (`2^60`), `(epsilon <= 1.000, delta = 10^-6)` differential privacy claims, and OS-level crash/concurrency behavior are **implemented and host/integration-tested**, NOT formally mechanized in `OMEV02` and NOT yet independently externally audited.
- **Not "zero-leak":** `OCFS01` implements **Privacy-Preserving Federated Statistics**, not absolute zero-leak anonymity. Independent external cryptographic and privacy review is required before processing any real sensitive human data.
- **Variable-time Ed25519:** Vendored `ed25519.om` is variable-time and has not undergone constant-time side-channel audit; `GF(2^8)` Shamir arithmetic in `guardian_recover.om` is constant-time.
- **Persistence concurrency model:** Dual-slot A/B versioned stores protect against torn/truncated mid-write crashes on single-writer sequential processes. Multi-writer concurrent filesystem locking (`flock`/distributed consensus) is outside the local single-file store scope and remains the responsibility of an outer coordinator or Bazinga/Flow sequencer.

## 3. Identity, Consent & Deletion Boundaries

- **Global unique human personhood (`UNRESOLVED_EXTERNAL_BOUNDARY`):** `M5` (`OCID01`) enforces duplicate-seat prevention within a declared Community trust domain only. Global biometric-free proof of unique human personhood across unrelated untrusted domains remains **explicitly unresolved**.
- **Deletion and derived data (`M1`, `OCSH01`):** Local `cpufence` zeroization and lineage-DAG revocation prevent compliant local and Community nodes from using withdrawn shadows or derived caches, but prove **`LOCAL_ZEROIZED_ONLY`** and **cannot prove physical erasure** of data already exfiltrated to non-compliant external hosts or dissolved into external model weights.
- **Relational speech & moderation:** Cryptographic consent separates unilateral redacted self-export from co-signed unredacted joint disclosure, but substantive speech disputes remain human governance questions.

## 4. Hardware & Platform Scope

- **Physical GPU silicon qualification (`NOT_RUN`):** Host CPU compilation and canonical `OM3C01` wire-contract checks never constitute physical GPU silicon qualification. Physical GPU silicon execution is explicitly **`NOT_RUN`** in this release.
- **x86_64 Linux emulation (`NOT_RUN`):** Native dual-host qualification covers Apple Silicon (`a64macos`) and DGX Spark Grace ARMv9 CPU (`a64linux`); `x86linux` emulation is **`NOT_RUN`**.
