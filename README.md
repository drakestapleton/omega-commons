# Omega Commons

**The constitutional, rights, governance, and economic settlement layer for Open Intelligence.**

## What This Unlocks

Think of **Open Intelligence** as the electrical grid connecting everyone's spare compute, and **Omega Commons** as the constitution, property title, and circuit breaker wired directly into that grid. Built 100% in Pure Seeded Omega (`.om`) with independently replayable Evidentia (`OMEV02`) zero-axiom proofs, Omega Commons gives individuals cryptographic custody over their own digital shadow, lets communities govern locally above an auditable rights floor, repays early builders and investors up to a hard cap before their claims permanently extinguish, splits surplus equally across verified members, and ensures every participant can walk away or fork without losing their data or keys.

> **Status & Scope (Pre-Production Synthetic Qualification, 8 of 8 Milestones Verified on `a64macos` & `a64linux`):** All 8 milestones (`M0` through `M7`), all 18 constitutional clauses in [CONSTITUTIONAL_SPEC.tsv](specs/CONSTITUTIONAL_SPEC.tsv), all 7 registered wire contracts (`OCSPEC`, `OCSH01`, `OCFD01`, `OCEC01`, `OCFS01`, `OCID01`, `OCOI01`), and all 7 zero-axiom `OMEV02` proofs are dual-host verified on Apple Silicon (`a64macos`) and DGX Spark Linux (`a64linux`). All qualification uses synthetic identities, synthetic personal data, and nonredeemable synthetic accounting units (`OCU_SYNTH`). GPU silicon execution and `x86linux` emulation are explicitly `NOT_RUN` in this CPU-only release. Independent external cryptographic, privacy, economic, and legal review is required before handling real sensitive human data or redeemable value.

## Reproduce All 8 Milestones in One Command

Requires the pinned Pure Seeded Omega compiler (`omc.lock`), `omega-inspector`, `evidentia_store`, `evidentia_kernel_v2`, and GNU `timeout`:

```sh
sh scripts/gate_all.sh native
```

## Milestone & Constitutional Proof Ledger (`Effect: 100% (8 of 8)`)

| Milestone | Wire Contract | What It Enforces | Dual-Host Status (`a64macos` & `a64linux`) | Receipt |
| :--- | :--- | :--- | :--- | :--- |
| **M0: Constitutional Spec & Traceability** | `OCSPEC` (`OCSPEC01-RIGHTS-V1`) | Machine-readable 18-clause rights matrix, zero-collision magic check, pinned `omc.lock` gate | `PASS` (3 pos / 9 neg, `OMEV02` `axiom_mask=0`) | [m0/RECEIPT.md](docs/evidence/m0/RECEIPT.md) |
| **M1: Digital Shadow & Relational Consent** | `OCSH01` (`OCSH01-SHADOW-V1`) | 6-region shadow, expiring/revocable Ed25519 grants, anti-hostage self-export, Personal Data Firewall (`guard-file`), derived-data DAG `cpufence` zeroization | `PASS` (3 pos / 17 neg, `OMEV02` `axiom_mask=0`) | [m1/RECEIPT.md](docs/evidence/m1/RECEIPT.md) |
| **M2: Sovereignty-Preserving Federalism** | `OCFD01` (`OCFD01-FEDERAL-V1`) | Charter floor (`0x1f`, `<=500` bps), protected-rights upgrade ratchet (`rc=74`), severance, fork with zero auto-copy of shadows/keys, cross-fork nullifiers | `PASS` (2 pos / 12 neg, `OMEV02` `axiom_mask=0`) | [m2/RECEIPT.md](docs/evidence/m2/RECEIPT.md) |
| **M3: Settlement Proof AIR & Flat Dividends** | `OCEC01` (`OCEC01-SETTLE-V1`) | 39-col blinded Goldilocks `F_{p^2}` STARK (`base_field_bits=64`, `extension_degree=2`, `challenge_field=F_p2`, `queries=67`, `blowup=8`, `grinding=20`, `proven_johnson_bits=120.5`, `conjectured_soundness_bits=128.0`, `96` randomizers/col, `256`-bit salted Merkle) proving conservation, caps, permanent extinction, equal shares, overflow & duplicate safety | `PASS` (3 pos / 12 neg, `OMEV02` `axiom_mask=0`) | [m3/RECEIPT.md](docs/evidence/m3/RECEIPT.md) |
| **M4: Privacy-Preserving Federated Statistics** | `OCFS01` (`OCFS01-FEDSTAT-V1`) | 128-bit HES v1.1 (`ring_degree=4096`, `log2_q=108`) 3-custodian additive threshold BFV, OS `/dev/urandom`, separated Ed25519 keys, `2^60` smudging, 3-slot radix-1024 counters, `K>=5`, `P>=500`, overlap differencing guard, `(epsilon<=1.000, delta=10^-6)` ceiling | `PASS` (3 pos / 16 neg, `OMEV02` `axiom_mask=0`) | [m4/RECEIPT.md](docs/evidence/m4/RECEIPT.md) |
| **M5: Sovereign Identity & Guardian Recovery** | `OCID01` (`OCID01-SOVID-V1`) | Multi-device enrollment/revocation, forward-secure key rotation, constant-time `GF(2^8)` `k`-of-`n` guardian Shamir recovery (`rc=77` zero Commonwealth override), portable membership, trust-domain seat nullifier | `PASS` (3 pos / 15 neg, `OMEV02` `axiom_mask=0`) | [m5/RECEIPT.md](docs/evidence/m5/RECEIPT.md) |
| **M6: Open Intelligence & SI Ecosystem Bridge** | `OCOI01` (`OCOI01-BRIDGE-V1`) | Versioned `OMPL01`/`OMPP01`/`OM3C01` compute credit gate, Bazinga `OMZA01` default-deny private replication firewall (`rc=78`), 3-of-3 quorum monotonic finality sequencer | `PASS` (3 pos / 16 neg, `OMEV02` `axiom_mask=0`) | [m6/RECEIPT.md](docs/evidence/m6/RECEIPT.md) |
| **M7: Unified Qualification & Upstream Brief** | `OCSPEC` | Unified `omega_commons` CLI, 18/18 active clauses, 7/7 active magics, `SHA256SUMS.txt`, `receipt-lint`, and `We the Users` multi-license contribution brief | `PASS` (2 pos / 3 neg + full `gate_all.sh`) | [m7/RECEIPT.md](docs/evidence/m7/RECEIPT.md) |

## Explicit Limitations

See [specs/LIMITATIONS_AND_TRUST.md](specs/LIMITATIONS_AND_TRUST.md) for the complete trust-model inventory, including:
- Local wipe proves `LOCAL_ZEROIZED_ONLY` and cannot erase already-exfiltrated external copies or trained model weights.
- `OCFS01` provides bounded statistical `(epsilon, delta)` privacy-preserving federated statistics, NOT absolute "zero-leak" anonymity.
- Global biometric-free proof of unique human personhood across unrelated untrusted domains remains `UNRESOLVED_EXTERNAL_BOUNDARY`.
- `OCEC01` operates strictly on synthetic, nonredeemable `OCU_SYNTH` accounting units.
- Vendored `ed25519.om` is variable-time; external cryptographic review is required before production deployment.

## Independent Implementation & Attribution

Omega Commons is an **independent Pure Seeded Omega implementation** authored by M. Drake Stapleton and contributors, inspired in part by the essays, Declaration draft, and Personal Data Firewall skill published by John Melonakos and contributors at [We the Users](https://wetheusers.ai/) ([wetheusers-ai/wetheusers](https://github.com/wetheusers-ai/wetheusers)). We preserve We the Users' three separate licenses (`CC BY-SA 4.0` docs, `Apache-2.0` code, `CC BY 4.0` skill) and describe Omega Commons strictly as an independent implementation unless formally adopted by We the Users. See [NOTICE](NOTICE), [LICENSE](LICENSE), and [docs/upstream/WETHEUSERS_CONTRIBUTION.md](docs/upstream/WETHEUSERS_CONTRIBUTION.md).
