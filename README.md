# Omega Commons

**The constitutional, rights, governance, and economic settlement layer for Open Intelligence.**

## What This Unlocks

Open Intelligence connects computers into private, no-account-server compute pools. **Omega Commons** is the constitutional counterpart to that pool: a Pure Seeded Omega (`.om`) and Evidentia (`OMEV02`) system designed so individuals hold their own digital shadow, communities set local rules within an auditable floor, early builders get repaid up to a hard cap without turning into permanent landlords, and every participant retains a cryptographically enforceable exit.

> **Status & Scope (Milestones 0 through 3 landed; Milestones 4 through 7 in progress):** **M0 (`OCSPEC01-RIGHTS-V1`)**, **M1 (`OCSH01-SHADOW-V1`)**, **M2 (`OCFD01-FEDERAL-V1`)**, and **M3 (`OCEC01-SETTLE-V1` 39-column blinded Goldilocks `F_{p^2}` settlement proof, `120.5b` proven Johnson soundness, `128.0b` conjectured)** are verified across Apple Silicon (`a64macos`) and DGX Spark Linux (`a64linux`). Milestones `M4` through `M7` remain `PLANNED` (`NOT_RUN`). All qualification uses synthetic identities, synthetic personal data, and nonredeemable accounting units (`OCU_SYNTH`).

## Reproduce Milestones 0 through 3

Requires the pinned Pure Seeded Omega compiler (`omc.lock`), `omega-inspector`, `evidentia_store`, `evidentia_kernel_v2`, and GNU `timeout`:

```sh
sh scripts/gate_m0.sh native
sh scripts/gate_m1.sh native
sh scripts/gate_m2.sh native
sh scripts/gate_m3.sh native
```

## Milestone Progress (`Effect: 50% (4 of 8)`)

| Milestone | Wire Contract | Status | Verified Artifact |
| :--- | :--- | :--- | :--- |
| **M0: Constitutional Spec & Traceability Gate** | `OCSPEC` (`OCSPEC01-RIGHTS-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m0/RECEIPT.md](docs/evidence/m0/RECEIPT.md) |
| **M1: Digital Shadow Custody & Relational Lifecycle** | `OCSH01` (`OCSH01-SHADOW-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m1/RECEIPT.md](docs/evidence/m1/RECEIPT.md) |
| **M2: Sovereignty-Preserving Federalism & Forking** | `OCFD01` (`OCFD01-FEDERAL-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m2/RECEIPT.md](docs/evidence/m2/RECEIPT.md) |
| **M3: Settlement Proof AIR, Capped Returns & Flat Dividends** | `OCEC01` (`OCEC01-SETTLE-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m3/RECEIPT.md](docs/evidence/m3/RECEIPT.md) |
| **M4: Privacy-Preserving Federated Statistics** | `OCFS01` (`OCFS01-FEDSTAT-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M5: Sovereign Identity, Multi-Device Custody & Guardian Recovery** | `OCID01` (`OCID01-SOVID-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M6: Open Intelligence & SI Ecosystem Bridge** | `OCOI01` (`OCOI01-BRIDGE-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M7: End-to-End Qualification & Upstream Reference Package** | `OCSPEC` | `PLANNED` (`NOT_RUN`) | Pending |

## Independent Implementation & Attribution

Omega Commons is an independent Pure Seeded Omega implementation authored by M. Drake Stapleton and contributors, inspired in part by the constitutional essays and Declaration draft published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)). Omega Commons is not affiliated with or formally adopted by We the Users unless explicitly adopted by its maintainers. See [NOTICE](NOTICE), [LICENSE](LICENSE), and [specs/LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md).
