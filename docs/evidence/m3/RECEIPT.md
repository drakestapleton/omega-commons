# Milestone 3 (`M3`) Verification Receipt: `OCEC01-SETTLE-V1`

- **Date (UTC):** 2026-12-16
- **Scope:** Settlement-specific 39-column, 51-constraint Goldilocks `F_{p^2}` blinded ZK-STARK prover and standalone zero-state verifier (`src/economy/gl_field.om`, `src/economy/settle_stark.om`) over nonredeemable synthetic accounting units (`OCU_SYNTH`), plus native zero-axiom Evidentia `OMEV02` proof (`proofs/m3_settlement_laws.evp`).
- **Qualification Boundary:** Host CPU only (`a64macos` Apple Silicon & `a64linux` DGX Spark Grace CPU; physical silicon verdict `NOT_RUN`). Synthetic nonredeemable `OCU_SYNTH` accounting units only.
- **Verdict:** `PASS` (`3/3` positive controls, `10/10` adversarial economic/cryptographic mutants, `2/2` proof negative controls, `0` axioms, `omega-inspector --strict CLEAN` on both hosts).

## Four Separately Reported Cryptographic Properties (Amendment #4)

| Property | Observed Value | Exact Parameters |
| :--- | :--- | :--- |
| **`proven_johnson_bits`** | `120.5` | `base_field_bits=64`, `challenge_field="F_{p^2}"`, `extension_degree=2`, `blowup_factor=8` (`D=2048`, `deg(Q)<256`), `fri_queries=67`, `pow_grinding_bits=20` |
| **`conjectured_soundness_bits`** | `128.0` | `min(128, 67 * 3 + 20) = 128.0` (capped by `log2(p^2) = 128.0`) |
| **`proof_verified`** | `PASS` | Standalone zero-state `settle_stark verify` on `304,126`-byte `OCEC01` proof file (`rc=0`) |
| **`zk_blinded`** | `true` | `96` independent `/dev/urandom` OS-CSPRNG randomizers per column (`96 > 67 queries + 2 OOD = 69`) + 256-bit OS-CSPRNG per-leaf Merkle salts |

Machine-readable summary: `base_field_bits=64 challenge_field="F_{p^2}" extension_degree=2 blowup_factor=8 fri_queries=67 pow_grinding_bits=20 proven_johnson_bits=120.5 conjectured_soundness_bits=128.0 zk_blinded=true proof_verified=PASS`

## Pinned `OMEV02` Proof Hashes

| Artifact | Value / SHA-256 |
| :--- | :--- |
| `proofs/m3_settlement_laws.omev2` `slab_merkle_root` | `7fd0468bb55ac28553c2f58d609e084b70880a0a69afa8166f2c8132a4736dc3` |
| `proofs/m3_settlement_laws.omev2` `payload_sha256` | `7c61ecd136b917b28eb2bb221f465bcddabd2a4b5d587c4edb1f527b7b8da7cf` |
| `evidentia_kernel_v2` axiom policy | `axiom_mask=0 declared_axioms=NONE` (`12/12` theorems proved) |

## Executed Adversarial Negative Controls (`12/12` on Both Hosts)

- `NC-1`: Cross-fork `chain_id` proof replay refused (`rc=62`)
- `NC-2`: Weak query downgrade (`67 -> 36`) refused (`rc=76`)
- `NC-3`: Unblinded flag downgrade (`zk_blinded 1 -> 0`) refused (`rc=76`)
- `NC-4`: Tampered 20-bit PoW nonce refused (`rc=77`)
- `NC-5`: Tampered salted Merkle sibling byte refused (`rc=64`)
- `NC-6`: Post-cap extinct investor `+1 OCU_SYNTH` drip cheat rejected by STARK verifier
- `NC-7`: Uneven citizen flat-share (`1251` vs `1250`) cheat rejected by STARK verifier
- `NC-8`: `mod p` underflow cap overpay (`1001 > cap_rem=1000`) cheat rejected by 20-bit boolean range constraints
- `NC-9`: Duplicate account ID (`100 == 100`) cheat rejected by 8-bit strict monotonic account-ID constraints
- `NC-10`: Unauthorized builder wage (`+100`) cheat rejected by STARK verifier
- `M3-NC-1`: Broken `OMEV02` proof allowing extinct investor drip refused (`rc=76`)
- `M3-NC-2`: 1-byte tampered `OMEV02` proof refused (`rc=74`)

## Explicit Limits

- Operates over nonredeemable synthetic accounting units (`OCU_SYNTH`, range-checked `< 2^20` per settlement slack) pending independent cryptographic and legal review.
- Computational zero-knowledge assumes SHA-256 Random Oracle commitment hiding and healthy OS `/dev/urandom` entropy.
