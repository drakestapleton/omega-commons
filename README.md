# Omega Commons

**The constitutional, rights, governance, and economic settlement layer for Open Intelligence.**

## What This Unlocks

Think of **Open Intelligence** as the electrical grid connecting everyone's spare compute, and **Omega Commons** as the constitution, property title, and circuit breaker wired directly into that grid. Built 100% in Pure Seeded Omega (`.om`) with independently replayable Evidentia (`OMEV02`) zero-axiom proofs, Omega Commons gives individuals cryptographic custody over their own digital shadow, lets communities govern locally above an auditable rights floor, repays early builders and investors up to a hard cap before their claims permanently extinguish, splits surplus equally across verified members, and ensures every participant can walk away or fork without losing their data or keys.

> **Status & Scope (Pre-Production Synthetic Interoperability & Durability Qualification, `M0` through `M9` Verified on `a64macos` & `a64linux`):** All 10 milestones (`M0` through `M9`), all 18 unique constitutional clauses in [CONSTITUTIONAL_SPEC.tsv](specs/CONSTITUTIONAL_SPEC.tsv), all 7 registered wire contracts (`OCSPEC`, `OCSH01`, `OCFD01`, `OCEC01`, `OCFS01`, `OCID01`, `OCOI01`), and all 9 zero-axiom `OMEV02` proofs are dual-host verified across Apple Silicon (`a64macos`) and DGX Spark Linux (`a64linux`), including byte-for-byte Bazinga replication and independent replay of every proof slab (including 107,968-byte M1 and 358,928-byte M4) and canonical 96-byte Omega Tile (`OM3C01`) interoperability. All qualification uses synthetic identities, synthetic personal data, and nonredeemable synthetic accounting units (`OCU_SYNTH`). **`EXTERNALLY_AUDITED=NO` (`NOT_RUN`)**, physical GPU silicon execution is **`NOT_RUN`**, and `x86linux` emulation is **`NOT_RUN`**. See [LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md) for the full 5-tier evidence separation (`MODEL_PROVED` / `IMPLEMENTED` / `HOST_VERIFIED` / `INTEGRATION_VERIFIED` / `EXTERNALLY_AUDITED`).

## Reproduce All 10 Milestones (`M0` through `M9`) in One Command

Requires the pinned Pure Seeded Omega compiler (`omc.lock`), `omega-inspector`, `evidentia_store`, `evidentia_kernel_v2`, `zinga` (mandatory for full qualification), `docs/evidence/SHA256SUMS.txt` (mandatory), and GNU `timeout`:

```sh
sh scripts/gate_all.sh native
```

Missing `docs/evidence/SHA256SUMS.txt` (`rc=68`) or missing `zinga`/`evidentia_*` (`rc=69`) fails closed and blocks a qualification PASS.

## Milestone & Evidence-Tier Ledger (`Effect: 100% (10 of 10)`)

| Milestone | Wire Contract | `IMPLEMENTED` + `HOST_VERIFIED` + `INTEGRATION_VERIFIED` Scope | `EXTERNALLY_AUDITED` | Receipt |
| :--- | :--- | :--- | :--- | :--- |
| **M0: Constitutional Spec & Traceability** | `OCSPEC` | Machine-readable 18-clause rights matrix, zero-collision magic check, pinned `omc.lock` gate (`OMEV02` `axiom_mask=0`) | `NO` (`NOT_RUN`) | [m0/RECEIPT.md](docs/evidence/m0/RECEIPT.md) |
| **M1: Digital Shadow & Signed Consent** | `OCSH01` | 6-region shadow, authoritative signed binary `OCSH01` grants (rejecting empty masks `rc=63`), key rotation, revocation, anti-hostage self-export, Personal Data Firewall (`guard-signed`), lineage `cpufence` zeroization | `NO` (`NOT_RUN`) | [m1/RECEIPT.md](docs/evidence/m1/RECEIPT.md) |
| **M2: Sovereignty-Preserving Federalism** | `OCFD01` | Charter floor (`0x1f`, `<=500` bps), upgrade ratchet (`rc=74`), real two-Commonwealth dual-slot crash-safe stores, two-phase migration + mid-write truncation recovery, zero auto-copy, cross-fork nullifiers | `NO` (`NOT_RUN`) | [m2/RECEIPT.md](docs/evidence/m2/RECEIPT.md) |
| **M3: External Settlement STARK & Dividends** | `OCEC01` | 39-col blinded Goldilocks `F_{p^2}` STARK (`base_field_bits=64`, `extension_degree=2`, `challenge_field=F_p2`, `queries=67`, `blowup=8`, `grinding=20`, `proven_johnson_bits=120.5`, `conjectured_soundness_bits=128.0`) over externally supplied chained TSV settlements with derived `curr_root` enforcement (`rc=62` on invented roots) | `NO` (`NOT_RUN`) | [m3/RECEIPT.md](docs/evidence/m3/RECEIPT.md) |
| **M4: Privacy-Preserving Federated Statistics** | `OCFS01` | 128-bit HES v1.1 (`ring_degree=4096`, `log2_q=108`) 3-custodian additive threshold BFV, OS `/dev/urandom`, `2^60` smudging, 3-slot radix-1024 counters, dual-slot signed ledger, atomic cross-fork budget partitioning (`400+300+300=1000`), independent per-Community TSV inputs | `NO` (`NOT_RUN`) | [m4/RECEIPT.md](docs/evidence/m4/RECEIPT.md) |
| **M5: Sovereign Identity & Guardian Recovery** | `OCID01` | Dual-slot persistent multi-device custody/revocation CLI, key rotation, constant-time `GF(2^8)` `k`-of-`n` guardian Shamir recovery (`k>=2`, `rc=77` zero Commonwealth override, `rc=73` undefined role), trust-domain seat nullifiers | `NO` (`NOT_RUN`) | [m5/RECEIPT.md](docs/evidence/m5/RECEIPT.md) |
| **M6: Open Intelligence & Bazinga Bridge** | `OCOI01` | Canonical 96-byte Omega Tile (`OM3C01`), Open Intelligence (`OMPL01`/`OMPP01`), unified signed consent in `credit-job`, dual-slot credit ledger, unbounded streaming Bazinga firewall (`OMVT01`/`OMMB01` hard-blocked `rc=78`) | `NO` (`NOT_RUN`) | [m6/RECEIPT.md](docs/evidence/m6/RECEIPT.md) |
| **M7: Hardened Release Validator** | `OCSPEC` | Unified `omega_commons` CLI validating exact 64-hex proof roots (`9/9`), `.omev2` SHA-256 digests (`9/9`), exact 18 unique `ACTIVE` clauses with exact per-clause `(milestone, magic, impl_module)` bindings, and strict attribution | `NO` (`NOT_RUN`) | [m7/RECEIPT.md](docs/evidence/m7/RECEIPT.md) |
| **M8: Operational Hardening** | `OCSPEC`..`OCOI01` | End-to-end multi-process founding-to-fork-to-recovery lifecycle on persistent stores + live `zinga` TCP sync + independent `OMEV02` replays | `NO` (`NOT_RUN`) | [m8/RECEIPT.md](docs/evidence/m8/RECEIPT.md) |
| **M9: Interoperability, Durability & Adversarial Qualification** | `OCSPEC`..`OCOI01` | Kills all 19 audit false-pass regressions, verifies canonical Apple/Grace `OM3C01` Tile fixtures, proves byte-exact Bazinga filter/admit/sync/retrieve/replay for all `9/9` slabs (up to 358,928B), shared cross-fork privacy ceiling, derived settlement roots, dual-slot mid-write truncation recovery across all 4 stores, and fail-closed `gate_all.sh` | `NO` (`NOT_RUN`) | [m9/RECEIPT.md](docs/evidence/m9/RECEIPT.md) |

## Explicit Limitations

See [specs/LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md) for the complete 5-tier trust-model inventory. Key boundaries:
- `OMEV02` proofs establish narrow abstract `Nat` arithmetic and Boolean state-machine model properties; full cryptographic soundness, witness hiding, threshold custody, differential privacy, and multi-writer concurrency require independent external audit (`EXTERNALLY_AUDITED=NO`).
- Local wipe proves `LOCAL_ZEROIZED_ONLY` and cannot erase already-exfiltrated external copies or trained model weights.
- `OCFS01` provides bounded statistical `(epsilon, delta)` privacy-preserving federated statistics, NOT absolute "zero-leak" anonymity.
- Global biometric-free proof of unique human personhood across unrelated untrusted domains remains `UNRESOLVED_EXTERNAL_BOUNDARY`.
- `OCEC01` operates strictly on synthetic, nonredeemable `OCU_SYNTH` accounting units.

## Independent Implementation & Attribution

Omega Commons is an **independent Pure Seeded Omega implementation** authored by M. Drake Stapleton ([ORCID 0009-0002-6890-7111](https://orcid.org/0009-0002-6890-7111)) and contributors, inspired in part by the essays, Declaration draft, and Personal Data Firewall skill published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)). We preserve We the Users' three separate licenses (`CC BY-SA 4.0` docs, `Apache-2.0` code, `CC BY 4.0` skill) and describe Omega Commons strictly as an independent implementation unless formally adopted by We the Users. See [NOTICE](NOTICE), [LICENSE](LICENSE), and [docs/upstream/WETHEUSERS_CONTRIBUTION.md](docs/upstream/WETHEUSERS_CONTRIBUTION.md).
