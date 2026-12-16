# Omega Commons

**The constitutional, rights, governance, and economic settlement layer for Open Intelligence.**

## What This Unlocks

Open Intelligence connects computers into private, no-account-server compute pools. **Omega Commons** is the constitutional counterpart to that pool: a Pure Seeded Omega (`.om`) and Evidentia (`OMEV02`) system designed so individuals hold their own digital shadow, communities set local rules within an auditable floor, early builders get repaid up to a hard cap without turning into permanent landlords, and every participant retains a cryptographically enforceable exit.

> **Status & Scope (Milestones 0 through 2 landed; Milestones 3 through 7 in progress):** **Milestone 0 (`M0`: `OCSPEC01-RIGHTS-V1`)**, **Milestone 1 (`M1`: `OCSH01-SHADOW-V1`)**, and **Milestone 2 (`M2`: `OCFD01-FEDERAL-V1` three-tier federalism, anti-capture upgrade ratchet, sovereignty-preserving forking, and cross-fork claim non-duplication)** are verified across Apple Silicon (`a64macos`) and DGX Spark Linux (`a64linux`). Milestones `M3` through `M7` remain `PLANNED` (`NOT_RUN`). All qualification uses synthetic identities, synthetic personal data, and nonredeemable accounting units (`OCU_SYNTH`).

## Reproduce Milestones 0 through 2

Requires the pinned Pure Seeded Omega compiler (`omc.lock`), `omega-inspector`, `evidentia_store`, `evidentia_kernel_v2`, and GNU `timeout`:

```sh
sh scripts/gate_m0.sh native
sh scripts/gate_m1.sh native
sh scripts/gate_m2.sh native
```

## Milestone Progress (`Effect: 37% (3 of 8)`)

| Milestone | Wire Contract | Status | Verified Artifact |
| :--- | :--- | :--- | :--- |
| **M0: Constitutional Spec & Traceability Gate** | `OCSPEC` (`OCSPEC01-RIGHTS-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m0/RECEIPT.md](docs/evidence/m0/RECEIPT.md) |
| **M1: Digital Shadow Custody & Relational Lifecycle** | `OCSH01` (`OCSH01-SHADOW-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m1/RECEIPT.md](docs/evidence/m1/RECEIPT.md) |
| **M2: Sovereignty-Preserving Federalism & Forking** | `OCFD01` (`OCFD01-FEDERAL-V1`) | `VERIFIED` (`a64macos` & `a64linux`) | [docs/evidence/m2/RECEIPT.md](docs/evidence/m2/RECEIPT.md) |
| **M3: Settlement Proof AIR, Capped Returns & Flat Dividends** | `OCEC01` (`OCEC01-SETTLE-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M4: Privacy-Preserving Federated Statistics** | `OCFS01` (`OCFS01-FEDSTAT-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M5: Sovereign Identity, Multi-Device Custody & Guardian Recovery** | `OCID01` (`OCID01-SOVID-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M6: Open Intelligence & SI Ecosystem Bridge** | `OCOI01` (`OCOI01-BRIDGE-V1`) | `PLANNED` (`NOT_RUN`) | Pending |
| **M7: End-to-End Qualification & Upstream Reference Package** | `OCSPEC` | `PLANNED` (`NOT_RUN`) | Pending |

## Independent Implementation & Attribution

Omega Commons is an independent Pure Seeded Omega implementation authored by M. Drake Stapleton and contributors, inspired in part by the constitutional essays and Declaration draft published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)). Omega Commons is not affiliated with or formally adopted by We the Users unless explicitly adopted by its maintainers. See [NOTICE](NOTICE), [LICENSE](LICENSE), and [specs/LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md).
