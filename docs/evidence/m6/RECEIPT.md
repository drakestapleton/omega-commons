# Milestone 6 (M6) Evidence Receipt: OCOI01-BRIDGE-V1

- **Subsystem:** Open Intelligence, Omega Tile & Bazinga Constitutional Bridge (`OCOI01-BRIDGE-V1`)
- **Clauses Activated:** `C6.1`, `C6.2` in [CONSTITUTIONAL_SPEC.tsv](../../../specs/CONSTITUTIONAL_SPEC.tsv)
- **Implementation:** Pure Seeded OM-2 ([bazinga_bridge.om](../../../src/bridge/bazinga_bridge.om), [oi_bridge.om](../../../src/bridge/oi_bridge.om))
- **Evidentia Proof:** [m6_oi_integration.evp](../../../proofs/m6_oi_integration.evp) -> [m6_oi_integration.omev2](../../../proofs/m6_oi_integration.omev2)
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only dual-host wire-contract qualification across Apple Silicon `a64macos` and DGX Spark `a64linux`; `OM3C01` checks metadata/digest integrity and `XID_DELTA=0` only)

## Machine-Readable Summary

- `bridge_protocol=OCOI01-BRIDGE-V1`
- `compute_gate=OMPL01_plus_OCID01_plus_OCSH01_plus_OM3C01`
- `accounting_unit=OCU_SYNTH_NONREDEEMABLE`
- `bazinga_firewall=DEFAULT_DENY_PRIVATE_RC78`
- `finality_quorum=3_of_3_monotonic_ed25519`
- `gpu_scope=NOT_RUN`
- `omev2_root=7d24a7d7c35c54ed534996f4d0f4f30d593608b6eeee7080abeb3f66e7a88f63`
- `omev2_axiom_mask=0`

## Verified Controls (Dual-Host `a64macos` + `a64linux`)

| Control | Expected | Result |
| --- | --- | --- |
| `omega-inspector scan --strict --json` | `CLEAN` (`rc=0`) | PASS |
| Positive 1: Valid `OMPL01` + active `OCID01` + signed `OCSH01` consent + 96-byte `OM3C01` cert (`xid_delta=0`) -> `250 OCU_SYNTH` | `rc=0` | PASS |
| Positive 2: Bazinga `OMZA01` firewall admits public `OCFD01`, `OCEC01`, `OMEV02` | `rc=0` | PASS |
| Positive 3: 3-of-3 quorum-signed monotonic settlement finality (`epoch 1 -> 2`) | `rc=0` | PASS |
| Neg 1-2: Unconsented / wrong-purpose or expired `OCSH01` prompt | `rc=73` (`OI_ERR_NO_CONSENT`) | PASS |
| Neg 3: Revoked `OCID01` member | `rc=72` (`OI_ERR_REVOKED_MEMBER`) | PASS |
| Neg 4-5: Tampered `OM3C01` digest or non-zero `XID_DELTA=31` | `rc=74` (`OI_ERR_BAD_TILE_CERT`) | PASS |
| Neg 6-8: `OCSH01` shadow, `OMPP01` private activation, `OMSS01` share, or unlisted magic on `OMZA01` | `rc=78` (`OI_ERR_PRIVATE_LEAK_BLOCKED`) | PASS |
| Neg 9: Fork equivocation (re-finalizing epoch 2) & weak 2-of-3 quorum | `rc=76` & `rc=77` | PASS |
| Neg 10: Diverged Bazinga frontier fails closed | `rc=52` (`OI_ERR_BAZINGA_DIVERGED`) | PASS |
| Proof replay + broken proof + tampered `.omev2` | `PASS` (`axiom_mask=0`), `rc=76`, `rc=74` | PASS |

## Explicit Limitations

- Verifying an `OM3C01` certificate checks local wire-format SHA-256 integrity and `XID_DELTA=0` metadata only; it does NOT remotely prove physical GPU silicon execution.
- All `OCU_SYNTH` units are synthetic, nonredeemable accounting units.
- Sibling `open-intelligence` repository was kept untouched; integration is strictly via versioned wire contracts.
