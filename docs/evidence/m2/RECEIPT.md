# Milestone 2 (`M2`) Verification Receipt: `OCFD01-FEDERAL-V1`

- **Date (UTC):** 2026-12-16
- **Scope:** Three-tier federalism charter floor (`FD_FLOOR_ALL=0x1f`, `FD_MAX_FEE_BPS=500`), protected-rights upgrade ratchet (`rc=74`), Ed25519 due-process Community severance receipts, sovereignty-preserving Commonwealth forking (refusing automatic private shadow or key copying, requiring explicit `fork_chain_id`-bound Individual authorization), cross-fork claim/vote/balance nullifier non-duplication, and native zero-axiom Evidentia `OMEV02` proof (`proofs/m2_federal_fork.evp`).
- **Qualification Boundary:** Host CPU only (`a64macos` Apple Silicon & `a64linux` DGX Spark Grace CPU; physical silicon verdict `NOT_RUN`). Synthetic identities and nonredeemable `OCU_SYNTH` accounting units only.
- **Verdict:** `PASS` (`2/2` positive controls, `10/10` internal adversarial controls, `2/2` proof negative controls, `0` axioms, `omega-inspector --strict CLEAN` on both hosts).

## Pinned Artifacts & Proof Hashes

| Artifact | Value / SHA-256 |
| :--- | :--- |
| `proofs/m2_federal_fork.omev2` `slab_merkle_root` | `936833dad0f649b48403a5cda3d97b33b451fab12af02ca2af2e0741f1bfb498` |
| `proofs/m2_federal_fork.omev2` `payload_sha256` | `281123510fe83d5b5164803d350173f49a2c080483676fc3477c05beacb57fd0` |
| `evidentia_kernel_v2` axiom policy | `axiom_mask=0 declared_axioms=NONE` (`10/10` theorems proved) |
| `omega-inspector` scan verdict | `CLEAN` (`rc=0`, `decl_after_fn=0`, `unbounded_while=0`, `reg_over=0`) |

## Executed Negative Controls (`12/12` on Both Hosts)

- `NC-1`: Community charter missing `FD_FLOOR_EXIT` refused (`rc=71`)
- `NC-2`: Community charter exceeding `500` bps fee cap refused (`rc=71`)
- `NC-3`: Commonwealth upgrade dropping `FD_FLOOR_CUSTODY` refused by ratchet (`rc=74`)
- `NC-4`: Commonwealth upgrade raising fee cap `500 -> 550` refused by ratchet (`rc=74`)
- `NC-5`: Skipped upgrade epoch (`1 -> 3`) refused (`rc=72`)
- `NC-6`: Fork with `auto_copy_shadows=1` refused (`rc=75`, Amendment #7)
- `NC-7`: Fork with `auto_copy_keys=1` refused (`rc=75`, Amendment #7)
- `NC-8`: Tampered / unauthorized Individual migration signature refused (`rc=76`, Amendment #7)
- `NC-9`: Fork-B claim replayed on Parent Chain A refused (`rc=77`, Amendment #8)
- `NC-10`: Duplicate spend of pre-fork claim nullifier refused (`rc=78`, Amendment #8)
- `M2-NC-1`: Broken `OMEV02` proof allowing auto-copy shadows refused (`rc=76`)
- `M2-NC-2`: 1-byte tampered `OMEV02` proof refused (`rc=74`)

## Explicit Limits

- Enforces declared constitutional floor bits, opt-in migration signatures, and chain-bound nullifiers; substantive speech norms and legal entity structure lie outside software verification.
- Single-epoch cross-fork finality quorum sequencing integrates with Bazinga in Milestone 6 (`M6`).
