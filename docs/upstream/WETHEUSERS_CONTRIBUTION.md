# Independent Reference Implementation & Upstream Contribution Brief for We the Users

## Status & Relationship

**Omega Commons** (Interplane git mirror: `git clone` `interplane.io/drakestapleton/omega-commons.git`, verified ref [HEAD](https://interplane.io/drakestapleton/omega-commons.git/HEAD), mirrored at [github.com/drakestapleton/omega-commons](https://github.com/drakestapleton/omega-commons)) is an **independent Pure Seeded Omega (`.om`) reference implementation** authored by M. Drake Stapleton and contributors, inspired in part by the essays, Declaration draft, and personal data firewall skill published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)).

Omega Commons is **not** affiliated with, endorsed by, or formally adopted by We the Users unless its maintainers explicitly choose to adopt it.

## Multi-License Preservation & Attribution

We the Users specifies three distinct licenses across its published materials; Omega Commons preserves every distinction and attribution:

- **Documents & Constitutional Essays:** `CC BY-SA 4.0` (John Melonakos / We the Users)
- **Code:** `Apache-2.0` (We the Users)
- **Personal Data Firewall Skill (`wetheusers.ai/skill`):** `CC BY 4.0` (We the Users)
- **Omega Commons first-party code & proofs:** `Apache-2.0 WITH LLVM-exception` (see [LICENSE](../../LICENSE) and [NOTICE](../../NOTICE)).

## What This Reference Implementation Contributes

1. **Executable Personal Data Firewall Companion (`wtu-guard` / `shadow_engine guard-file`):**
   - Translates the prose prompt rules of the We the Users Personal Data Firewall skill (`CC BY 4.0`) into a zero-dependency, statically audited native binary (`src/shadow/shadow_engine.om`) that gates outbound file reads against six-region Digital Shadow rules, purpose-bound expiring revocable Ed25519 grants, unilateral redacted self-export (anti-hostage protection), and transitive derived-data zeroization (`LOCAL_ZEROIZED_ONLY`).
2. **Constitutional Traceability Matrix (`specs/CONSTITUTIONAL_SPEC.tsv`):**
   - Maps 18 constitutional guarantees across M0 through M7 to exact source clauses, formal invariants, enforcement modules, adversarial negative controls, Evidentia `OMEV02` zero-axiom proofs, and explicit limitations.
3. **Executable Constitutional Primitives (Pure Seeded OM-2 + Evidentia `OMEV02`):**
   - **M1 (`OCSH01`):** Digital Shadow custody, relational consent lifecycle, key rotation, incapacity sunset stewardship, and derived-data lineage.
   - **M2 (`OCFD01`):** Three-tier federalism charter floor, protected-rights upgrade ratchet (`rc=74`), due-process severance, sovereignty-preserving fork (no auto-copy of shadows or keys), and cross-fork claim/vote/balance non-duplication.
   - **M3 (`OCEC01`):** Settlement-specific 39-column blinded Goldilocks `F_{p^2}` STARK AIR (`base_field_bits=64`, `extension_degree=2`, `challenge_field=F_p2`, `queries=67`, `blowup=8`, `grinding=20`, `proven_johnson_bits=120.5`, `conjectured_soundness_bits=128.0`, `96` OS-CSPRNG randomizers/col, `256`-bit salted Merkle leaves) proving value conservation, authorized wages, cumulative investor caps, permanent claim extinction, equal flat dividends, overflow safety, and non-duplicate accounts over nonredeemable synthetic `OCU_SYNTH` units.
   - **M4 (`OCFS01`):** Privacy-Preserving Federated Statistics (128-bit HES v1.1 `ring_degree=4096`, `log2_q=108` 3-custodian additive threshold BFV, OS `/dev/urandom`, separated Ed25519 custodian keys, `2^60` smudged partial decryptions, 3-slot radix-1024 overflow-safe counters, quorum `K>=5`, population `P>=500`, overlap differencing guard, and `(epsilon<=1.000, delta=10^-6)` budget ceiling).
   - **M5 (`OCID01`):** Multi-device custody, per-device revocation, forward-secure key rotation, constant-time `GF(2^8)` `k`-of-`n` guardian Shamir recovery with zero Commonwealth override (`rc=77`), portable Community membership, and trust-domain unique-seat nullifiers (with global unique personhood kept explicitly `UNRESOLVED_EXTERNAL_BOUNDARY`).
   - **M6/M9 (`OCOI01`):** Versioned Open Intelligence (`OMPL01`/`OMPP01`), canonical 96-byte Omega Tile (`OM3C01`, verified against `tile_cert_apple.om3c01` and `tile_cert_grace.om3c01`), and Bazinga (`OMZA01`) bridge with an unbounded byte-exact streaming default-deny public replication firewall (`rc=78` on `OCSH01`/`OMPP01`/`OMSS01`/`OMVT01`/`OMMB01`), unified authoritative signed consent in compute credit, and end-to-end Bazinga blob replication + independent `OMEV02` replay for all 9 proof slabs.

## Explicit Pre-Production & Scope Boundaries

- **Evidence-tier honesty:** Capabilities are strictly separated into `MODEL_PROVED` (narrow abstract `Nat` and Boolean `OMEV02 --no-axioms` model theorems), `IMPLEMENTED` (Pure Seeded OM-2), `HOST_VERIFIED` (`a64macos` + `a64linux`), `INTEGRATION_VERIFIED` (`M8`/`M9` multi-process persistent dual-slot stores, canonical `OM3C01`/`OMPL01`/`OMPP01` fixtures, shared cross-fork privacy ceilings, derived settlement roots, and live `zinga` blob roundtrip + replay for all 9 slabs), and **`EXTERNALLY_AUDITED=NO` (`NOT_RUN`)**. See [LIMITATIONS_AND_TRUST.md](../../specs/LIMITATIONS_AND_TRUST.md).
- **Synthetic qualification only:** All identities, personal data, Community counts, and `OCU_SYNTH` accounting units are synthetic and nonredeemable.
- **Independent review required:** Cryptography (`OCEC01` STARK soundness & witness hiding, `OCFS01` threshold BFV & differential privacy, variable-time `ed25519.om`), and economic/legal structures require independent external audit before handling real sensitive human data or redeemable value.
- **Upstream PR held pending operator review:** This contribution package is staged cleanly in-repo and intentionally held (not yet submitted upstream) so Drake can review M9 results before sharing or opening a focused PR to `wetheusers-ai/wetheusers`.

## Agent Attribution & Provenance

- **Author:** M. Drake Stapleton (sole-author engineering direction, architecture approval, and constitutional amendments).
- **AI Assistance Disclosure:** Implementation, test harnesses, Evidentia `OMEV02` proofs, and dual-host qualification runs were prepared with Google Antigravity (`Gemini`) under Drake's explicit 14 Mandatory Constitutional Engineering Amendments, verified independently via pinned `omc` compilers (`omc.lock`), `omega-inspector --strict`, `evidentia_kernel_v2 --no-axioms`, `receipt-lint-cli.js`, and `SHA256SUMS.txt` across Apple Silicon (`a64macos`) and DGX Spark (`a64linux`).
