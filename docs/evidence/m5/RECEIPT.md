# Milestone 5 (M5) Evidence Receipt: OCID01-SOVID-V1

- **Subsystem:** Sovereign Identity, Multi-Device Custody & Guardian Recovery (`OCID01-SOVID-V1`)
- **Clauses Activated:** `C5.1`, `C5.2` in [CONSTITUTIONAL_SPEC.tsv](../../../specs/CONSTITUTIONAL_SPEC.tsv)
- **Implementation:** Pure Seeded OM-2 ([guardian_recover.om](../../../src/identity/guardian_recover.om), [sovid_core.om](../../../src/identity/sovid_core.om))
- **Evidentia Proof:** [m5_sovereign_identity.evp](../../../proofs/m5_sovereign_identity.evp) -> [m5_sovereign_identity.omev2](../../../proofs/m5_sovereign_identity.omev2)
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only dual-host qualification across Apple Silicon `a64macos` and DGX Spark `a64linux`)

## Machine-Readable Summary

- `shamir_field=GF256_poly_0x11b_constant_time`
- `guardian_threshold=3_of_5_verified`
- `entropy_source=os_dev_urandom_csprng`
- `commonwealth_recovery_override=FORBIDDEN_RC77`
- `unique_personhood_global=UNRESOLVED_EXTERNAL_BOUNDARY`
- `omev2_root=a202d3f15351d2842950ff4e4b5fed8b3833bbe6ebb15dd852d8d68f38ed1fed`
- `omev2_axiom_mask=0`

## Verified Controls (Dual-Host `a64macos` + `a64linux`)

| Control | Expected | Result |
| --- | --- | --- |
| `omega-inspector scan --strict --json` | `CLEAN` (`rc=0`) | PASS |
| Positive 1: Root identity + 2 devices enrolled/authenticated, device 0 revoked, device 1 stays active | `rc=0` | PASS |
| Positive 2: Constant-time `GF(2^8)` `3`-of-`5` guardian Shamir split + `{1, 3, 5}` recovery + forward-secure root key rotation (`epoch 1 -> 2`) + `cpufence` wipe | Exact 32-byte recovery | PASS |
| Positive 3: Portable membership Community A -> B + unique seats in trust domains 1 and 2 | `rc=0` | PASS |
| Neg 1: Revoked device 0 auth | `rc=74` (`ID_ERR_DEVICE_REVOKED`) | PASS |
| Neg 2: Forged device enrollment signature | `rc=73` (`ID_ERR_BAD_SIG`) | PASS |
| Neg 3: Below-threshold guardian recovery (`2`-of-`3`) | `rc=71` (`ID_ERR_BELOW_THRESHOLD`) | PASS |
| Neg 4: Duplicate guardian index `{0, 0, 2}` | `rc=72` (`ID_ERR_DUP_SHARE`) | PASS |
| Neg 5: Tampered guardian share byte | `rc=73` (`ID_ERR_BAD_SIG`) | PASS |
| Neg 6: Commonwealth unilateral recovery / rotation override | `rc=77` (`ID_ERR_COMMONWEALTH_OVERRIDE`) | PASS |
| Neg 7: Stale pre-rotation root key enrollment | `rc=76` (`ID_ERR_STALE_ROOT`) | PASS |
| Neg 8: Duplicate dividend seat in trust domain 1 (post-rotation) | `rc=78` (`ID_ERR_DUPLICATE_SEAT`) | PASS |
| Neg 9: Deterministic entropy in live Shamir split | `rc=75` (`ID_ERR_WEAK_ENTROPY`) | PASS |
| Neg 10: Tampered portable membership migration | `rc=73` (`ID_ERR_BAD_SIG`) | PASS |
| Proof replay + broken proof + tampered `.omev2` | `PASS` (`axiom_mask=0`), `rc=76`, `rc=74` | PASS |

## Explicit Limitations

- **Global unique human personhood (`UNRESOLVED_EXTERNAL_BOUNDARY`):** `OCID01` enforces at most one active dividend seat per verified identity within a declared Community trust domain; it does NOT solve global biometric-free proof of unique human personhood across unrelated untrusted domains.
- **Guardian collusion:** Any `>= k` colluding guardians can reconstruct the recovery secret; guardian independence is a human operational choice.
- **Ed25519 timing:** Vendored `ed25519.om` is variable-time; `GF(2^8)` Shamir arithmetic is constant-time.
