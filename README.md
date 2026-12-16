# Omega Commons

**The constitutional, rights, governance, and economic settlement layer for Open Intelligence.**

## What This Unlocks

Open Intelligence connects computers into private, no-account-server compute pools. **Omega Commons** is the constitutional counterpart to that pool: a Pure Seeded Omega (`.om`) and Evidentia (`OMEV02`) system designed so individuals hold their own digital shadow, communities set local rules within an auditable floor, early builders get repaid up to a hard cap without turning into permanent landlords, and every participant retains a cryptographically enforceable exit.

> **Status & Scope (Milestone 0 landed; Milestones 1 through 7 in progress):** Only **Milestone 0 (`M0`: Constitutional Specification & Traceability Gate, `OCSPEC01-RIGHTS-V1`)** is verified today. All downstream milestones (`M1` Digital Shadow custody, `M2` sovereignty-preserving federalism and forking, `M3` settlement-specific arithmetic proofs, `M4` privacy-preserving federated statistics, `M5` sovereign identity and guardian recovery, `M6` Open Intelligence constitutional bridge, and `M7` unified release) are `PLANNED` (`NOT_RUN`) and not yet implemented. All qualification uses synthetic identities, synthetic personal data, and nonredeemable accounting units (`OCU_SYNTH`).

## Reproduce Milestone 0

Requires the pinned Pure Seeded Omega compiler (`omc.lock`), `omega-inspector`, `evidentia_store`, `evidentia_kernel_v2`, and GNU `timeout`:

```sh
sh scripts/gate_m0.sh native
```

This builds `src/spec/spec_gate.om` (`OCSPEC01-RIGHTS-V1`), runs `omega-inspector scan --strict --json`, verifies all 18 rows of [specs/CONSTITUTIONAL_SPEC.tsv](specs/CONSTITUTIONAL_SPEC.tsv) against [specs/MAGIC_REGISTRY_SNAPSHOT.tsv](specs/MAGIC_REGISTRY_SNAPSHOT.tsv), emits and verifies a 128-byte `OCSPEC` manifest capsule, replays [proofs/m0_traceability.omev2](proofs/m0_traceability.omev2) with `evidentia_kernel_v2 --no-axioms --require-root`, and exercises 9 mandatory fail-closed negative controls (missing limitations, missing negative control, duplicate clause ID, unregistered magic, colliding `OMZK01` magic, tampered `OCSPEC` manifest, broken `OMEV02` theorem, tampered `OMEV02` bytes, and mismatched compiler pin).

## Milestone Progress (`Effect: 12% (1 of 8)`)

| Milestone | Wire Contract | Status | Verified Artifact |
| :--- | :--- | :--- | :--- |
| **M0: Constitutional Spec & Traceability Gate** | `OCSPEC` (`OCSPEC01-RIGHTS-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m0/RECEIPT.md](docs/evidence/m0/RECEIPT.md) |
| **M1: Digital Shadow Custody & Relational Lifecycle** | `OCSH01` (`OCSH01-SHADOW-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M2: Sovereignty-Preserving Federalism & Forking** | `OCFD01` (`OCFD01-FEDERAL-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M3: Settlement Proof AIR, Capped Returns & Flat Dividends** | `OCEC01` (`OCEC01-SETTLE-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M4: Privacy-Preserving Federated Statistics** | `OCFS01` (`OCFS01-FEDSTAT-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M5: Sovereign Identity, Multi-Device Custody & Guardian Recovery** | `OCID01` (`OCID01-SOVID-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M6: Open Intelligence & SI Ecosystem Bridge** | `OCOI01` (`OCOI01-BRIDGE-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M7: End-to-End Qualification & Upstream Reference Package** | `OCSPEC` | `PLANNED` (`NOT_RUN`) | Pending |

## Independent Implementation & Attribution

Omega Commons is an independent Pure Seeded Omega implementation authored by M. Drake Stapleton and contributors, inspired in part by the constitutional essays and Declaration draft published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)). Omega Commons is not affiliated with or formally adopted by We the Users unless explicitly adopted by its maintainers. See [NOTICE](NOTICE), [LICENSE](LICENSE), and [specs/LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md).
