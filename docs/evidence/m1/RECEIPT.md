# Milestone 1 (`M1`) Verification Receipt: `OCSH01-SHADOW-V1`

- **Date (UTC):** 2026-12-16
- **Scope:** Six-region Digital Shadow custody, purpose-bound/expiring/revocable Ed25519 grants, anti-hostage relational consent (unilateral redacted self-export vs co-signed unredacted joint/AI disclosure), signed key-rotation continuity, incapacity sunset steward withdrawal, Personal Data Firewall (`wtu-guard` binary gate), derived-data lineage DAG `cpufence` local zeroization (`LOCAL_ZEROIZED_ONLY`), OS `/dev/urandom` entropy (`src/crypto/csprng_sys.om`), and native zero-axiom Evidentia `OMEV02` proof (`proofs/m1_shadow_consent.evp`).
- **Qualification Boundary:** Host CPU only (`a64macos` Apple Silicon & `a64linux` DGX Spark Grace CPU; physical silicon verdict `NOT_RUN`). Synthetic identities and synthetic personal data only.
- **Verdict:** `PASS` (`3/3` positive controls, `11/11` internal adversarial controls, `6/6` CLI and proof negative controls, `0` axioms, `omega-inspector --strict CLEAN` on both hosts).

## Pinned Artifacts & Proof Hashes

| Artifact | Value / SHA-256 |
| :--- | :--- |
| `proofs/m1_shadow_consent.omev2` `slab_merkle_root` | `50b5673977e02afedd0cf8f77041b69d057d18740885ad0dede8e69b78ffb5a3` |
| `proofs/m1_shadow_consent.omev2` `payload_sha256` | `02824f419d60f46676d767c953688ffbc4ad88e29a77b138eb74c7c082397e97` |
| `evidentia_kernel_v2` axiom policy | `axiom_mask=0 declared_axioms=NONE` (`10/10` theorems proved) |
| `omega-inspector` scan verdict | `CLEAN` (`rc=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`) |

## Executed Controls (`a64macos` & `a64linux`)

- **Positive controls:** OS `/dev/urandom` key generation; clean Personal Data Firewall pass; co-signed relational AI grant admission; anti-hostage unilateral redacted self-export succeeding under peer refusal AND dispute freeze; signed key-rotation continuity (`pk_a -> pk_a2`); steward withdrawal at incapacity sunset zeroizing all 4 lineage DAG nodes (`root -> summary -> embedding -> cache`); clean `guard-file` binary pass; independent `OMEV02` replay.
- **Negative controls (`17/17`):** Single-party joint export refused (`rc=65`), dispute freeze blocks third-party/AI (`rc=64`), expired grant refused (`rc=62`), wrong purpose refused (`rc=63`), wrong region refused (`rc=63`), withdrawn consent refused (`rc=64`), 1-bit signature tamper refused (`rc=61`), old key rejected post-rotation (`rc=61`), early steward before sunset refused (`rc=68`), revoked lineage blocks both joint and self-export (`rc=66`), PEM key / API key / `/Users/` path firewall hits (`rc=67`), broken `OMEV02` theorem (`rc=76`), tampered `OMEV02` bytes (`rc=74`).

## Explicit Limits

- `LOCAL_ZEROIZED_ONLY` guarantees local payload zeroization and revocation on compliant nodes; it **cannot prove physical erasure** of data already copied to external non-compliant hosts or dissolved into external model weights.
- Reused Ed25519 signing/verification (`src/vendor/ed25519.om`, `src/vendor/ed_sign.om`) is variable-time and has not undergone constant-time side-channel audit.
- Substantive human speech disputes on relational records remain a Community governance matter outside cryptographic consent.
