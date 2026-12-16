# Constitutional Limitations, Trust Boundaries, and Qualification Scope

This document is mandatory under Milestone 0 (`C0.1`, `C0.3`) and cannot be omitted from any release. Every cryptographic, economic, identity, and governance boundary below is stated plainly so no downstream consumer mistakes a prototype or simulated accounting system for a production financial or global identity deployment.

## 1. Nonredeemable Synthetic Qualification Floor

- All identities, shadows, Communities, and Commonwealth treasuries exercised during qualification (`M0` through `M7`) are **synthetic test fixtures**.
- All economic settlements use **nonredeemable synthetic accounting units (`OCU_SYNTH`)**. Nothing in `omega-commons` creates, markets, or distributes a regulated security, money-transmission rail, or redeemable token. Legal structure (securities, antitrust, cooperative tax, and data protection counsel) lies outside software verification.

## 2. Cryptographic & Proof Scope

- **Native proofs (`OMEV02`, `--no-axioms`):** Every `.evp` proof establishes the exact algebraic or state-machine theorem checked by `evidentia_kernel_v2`. A formal proof does not establish side-channel resistance, OS kernel integrity, hardware honesty, or correspondence to unverified code paths; executable correspondence tests and negative controls are kept separate and explicit.
- **Settlement STARK (`OCEC01`, planned `M3`, status `NOT_RUN`):** Required minimum parameter floor when implemented: `base_field_bits=64`, `challenge_field="F_{p^2}"`, `extension_degree=2`, `queries>=67`, `pow_grinding_bits=20`, `conjectured_soundness_bits=128`, `proven_johnson_bits=120.5`. Receipts must report proven Johnson soundness, conjectured soundness, standalone verification status, and computational zero-knowledge hiding (polynomial blinding + 256-bit salted Merkle leaves under SHA-256 Random Oracle assumptions) separately.
- **Privacy-Preserving Federated Statistics (`OCFS01`, planned `M4`, status `NOT_RUN`):** Required minimum parameter floor when implemented: threshold BFV at `ring_degree=4096` (`N=4096`), `log2_q=108` (`<= 109` HES v1.1 128-bit bound), `/dev/urandom` entropy, separated Ed25519 custodian signing keys, multi-slot overflow-checked counters, and `(epsilon, delta)` query budgeting. This is **not** an absolute zero-leak guarantee, and independent external cryptographic review is required before processing real sensitive human data.
- **Variable-time crypto note:** Where pure-OM-2 Ed25519 or finite-field helpers are reused from upstream Omega units, constant-time side-channel audit status is reported explicitly per module rather than assumed.

## 3. Identity, Consent & Deletion Boundaries

- **Global unique human personhood:** `M5` (`OCID01`) enforces duplicate-seat prevention within a declared Community web-of-trust domain only. Global biometric-free proof of unique personhood across billions of strangers remains **explicitly unresolved**.
- **Deletion and derived data (`M1`, `OCSH01`):** Local `cpufence` zeroization and lineage-DAG revocation prevent compliant local and Community nodes from using withdrawn shadows or derived caches, but **cannot prove physical erasure** of data already exfiltrated to non-compliant external hosts or dissolved into external model weights.
- **Relational speech & moderation:** Cryptographic consent separates unilateral redacted self-export from co-signed unredacted joint disclosure, but substantive speech disputes and cross-Community harms remain human governance questions.

## 4. Ecosystem & Forking Boundaries

- **Bazinga replication (`OMZA01`):** Public governance records and audit digests may replicate over Bazinga; personal shadows (`OCSH01`) and private inference activations (`OMPP01`) are hard-rejected at the public replication boundary. Financial settlement ordering requires a monotonic quorum-signed epoch finality certificate, not bare conflict-free replication.
- **Physical silicon qualification (`NOT_RUN`):** Host CPU compilation and simulator checks never constitute physical GPU hardware qualification; physical silicon claims remain `NOT_RUN` here and are bound to separate hardware receipts with `XID_DELTA=0`.
