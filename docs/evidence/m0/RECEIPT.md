# Milestone 0 (`M0`) Verification Receipt: `OCSPEC01-RIGHTS-V1`

- **Date (UTC):** 2026-12-16
- **Scope:** Constitutional Specification, Clause-to-Code-to-Proof Traceability Gate (`src/spec/spec_gate.om`), Canonical Registry Reservation (`aien-architecture-mv@57201766bb0c9e4cdbd8d6a0aeae2e63a6c377db`), and Native Zero-Axiom Evidentia `OMEV02` Proof (`proofs/m0_traceability.evp`).
- **Qualification Boundary:** Host CPU only (`a64macos` Apple Silicon & `a64linux` DGX Spark Grace CPU; zero GPU hardware contact). Synthetic test fixtures and nonredeemable `OCU_SYNTH` accounting boundary only.
- **Verdict:** `PASS` (`3/3` positive controls, `9/9` negative controls, `0` axioms, `omega-inspector --strict CLEAN` on both hosts).

## Pinned Toolchains & Artifacts

| Artifact | SHA-256 |
| :--- | :--- |
| `a64macos` compiler (`~/.local/bin/omc`) | `31e72871859828e19493d7395b9c70ff52e6f318bf1a8739863536d1897e2a72` |
| `a64linux` compiler (`spark:~/.local/bin/omc`) | `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` |
| `evidentia_kernel_v2` (`a64macos`) | `c67e9f1498eeacaec47315fc9113022805a9ac28a2b9bdfdbd10fb4446554bdc` |
| `evidentia_kernel_v2` (`a64linux`) | `a660e71cdff2f96a90afdcac826ab643e9eb45d270e970b9facb5808020f60dc` |
| `specs/CONSTITUTIONAL_SPEC.tsv` | `118bf389d45db7a552a2346c906cf31dab9dca1aefc7e8c9429ea590fdc7a364` |
| `specs/MAGIC_REGISTRY_SNAPSHOT.tsv` | `ddaf6071cbba9f8ac07b0acb39c6975402160d7f886f45213498b85a0c06f152` |
| `OCSPEC` manifest digest (bit-exact across both hosts) | `6004e2aa9b72a50d86dfed720627fc5dd373c6dbfe40a6f3946d5683723a17a9` |
| `proofs/m0_traceability.omev2` `slab_merkle_root` | `29d9a5dd10f076b7338ee907d9e7bd37e0b5dbb992991cff144096eef75f6b77` |
| `proofs/m0_traceability.omev2` `payload_sha256` | `89a64c846b0b5c61bfea22398d21f47d0e10221b52ce74d4fe4e939643c772ed` |

## Commands & Observed Results

1. **Apple Silicon (`a64macos`):**
   - Command: `sh scripts/gate_m0.sh a64macos`
   - Output: `M0 GATE PASS arch=a64macos positives=3 negative_controls=9`
   - Inspector: `verdict=CLEAN rc=0 functions=56 max_regs=12 reg_over=0 decl_after_fn=0 unbounded_while=0`
2. **DGX Spark Grace (`a64linux`, CPU-only):**
   - Command: `sh scripts/gate_m0.sh a64linux`
   - Output: `M0 GATE PASS arch=a64linux positives=3 negative_controls=9`
   - Evidentia replay: `OMEV02_KERNEL_V2_PASS profile=1 decls=27 slab_merkle_root=29d9a5dd10f076b7338ee907d9e7bd37e0b5dbb992991cff144096eef75f6b77 axiom_mask=0 declared_axioms=NONE`
3. **Executed Negative Controls (`9/9` Passed on Both Hosts):**
   - `NC-1` missing `explicit_limitations` on `ACTIVE` clause: `rc=62`
   - `NC-2` missing `negative_control` on `ACTIVE` clause: `rc=62`
   - `NC-3` duplicate `clause_id`: `rc=63`
   - `NC-4` unregistered wire magic (`OCFAKE`): `rc=64`
   - `NC-5` colliding `OMZK01` magic row in registry snapshot: `rc=64`
   - `NC-6` 1-byte tamper in 128-byte `OCSPEC` manifest: `rc=61`
   - `NC-7` broken `OMEV02` theorem (`proofs/m0_traceability_broken.evp`): `rc=76`
   - `NC-8` 1-byte tamper in `proofs/m0_traceability.omev2`: `rc=74`
   - `NC-9` mismatched compiler pin: `rc=69`

## Explicit Limits

- Verifies constitutional specification schema, unique registry assignment, `OCSPEC` capsule integrity, and finite-state traceability proof laws only.
- Milestones `M1` through `M7` are `PLANNED` (`NOT_RUN`); no runtime shadow custody, settlement proof, encrypted federated statistics, sovereign identity, or Open Intelligence bridge claim is made at `M0`.
- Physical silicon / accelerator verdict at `M0`: `NOT_RUN` (host CPU verification only).
