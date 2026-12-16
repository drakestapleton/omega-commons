# OCOI01-BRIDGE-V1: Open Intelligence & Sovereign Intelligence Constitutional Bridge

- **Magic:** `OCOI01`
- **Protocol ID:** `OCOI01-BRIDGE-V1`
- **Owner repo:** `omega-commons`
- **Status:** `ACTIVE` (upon M6 dual-host gate pass and registry activation)
- **Clauses:** `C6.1`, `C6.2` in [CONSTITUTIONAL_SPEC.tsv](CONSTITUTIONAL_SPEC.tsv)
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only wire-contract qualification; hardware qualification remains bound to separate silicon receipts)

## 1. Architecture: Omega Commons as the Constitutional Layer of Open Intelligence

`OCOI01-BRIDGE-V1` connects Omega Commons to the surrounding Sovereign Intelligence stack strictly through **independently versioned wire contracts** (zero tight source coupling across sibling repositories):

| Ecosystem Component | Wire Magic(s) | Role Under `OCOI01-BRIDGE-V1` | Replication Policy on `OMZA01` |
| --- | --- | --- | --- |
| **Open Intelligence** | `OMPL01`, `OMPP01` | Pooled inference job intake (`OMPL01`) and private pipeline activations (`OMPP01`) | `OMPP01` **HARD-BLOCKED** (`rc=78`); private prompts/activations never enter public replication |
| **Omega Tile GPU** | `OM3C01` | 96-byte resource & stage certificate (`tile_digest`, `hardware_scope`, `xid_delta=0`) | Public digest allowed; does NOT prove remote physical silicon execution |
| **Bazinga** | `OMZA01` | Content-addressed replication of signed public governance charters, proofs, and audit digests | Allowlist firewall (`OCFD01`, `OCSPEC`, `OCEC01`, `OHCS01`, `OHCN01`, `OMVT01`, `OMMB01`, `OMEV02`, `OMRC01`); fails closed (`rc=52`) on diverged frontiers |
| **SI-2** | `OCOI01` epoch tag | Pure-contract distributed coordination metadata | Public metadata only |
| **Open Humanity** | `OHCS01`, `OHCN01` | Public consent schemas and civic participation records | Public schemas allowed |
| **Omega Mandate** | `OMVT01`, `OMSS01`, `OMMB01` | Quorum governance voting (`OMVT01`/`OMMB01`) and threshold recovery (`OMSS01`) | `OMVT01`/`OMMB01` tallies allowed; raw `OMSS01` secret shares **HARD-BLOCKED** (`rc=78`) |
| **Evidentia** | `OMEV02` | Independently replayable constitutional proofs (`--no-axioms`) | Public proof slabs allowed |
| **Interplane** | `OMRC01` | Public source provenance and SHA-256 verified release capsules | Public release receipts allowed |
| **Omega Commons** | `OCSPEC`, `OCSH01`, `OCFD01`, `OCEC01`, `OCFS01`, `OCID01` | Ownership, Digital Shadow consent, federalism, settlement, stats, and sovereign identity | `OCSH01` private shadows and raw `OCID01` secrets **HARD-BLOCKED** (`rc=78`) |

## 2. Constitutional Compute Admission (`src/bridge/oi_bridge.om`)

Before crediting any synthetic `OCU_SYNTH` accounting units toward `OCEC01` settlement, `oi_bridge.om` enforces four mandatory checks:
1. Valid `OMPL01` v1 pooled compute job frame (`rc=71` on bad magic/version).
2. Active, non-revoked `OCID01` member seat (`rc=72` on revoked/inactive member).
3. Valid, non-expired, purpose-bound (`PURPOSE_INFERENCE`), Ed25519-signed `OCSH01` consent grant (`rc=73` on missing, expired, wrong-purpose, or forged consent).
4. Valid 96-byte `OM3C01` Omega Tile stage certificate with verified SHA-256 self-digest and `xid_delta == 0` (`rc=74` on invalid digest, bad magic, or non-zero XID fault).

## 3. Bazinga Public Replication Firewall & Monotonic Finality (`src/bridge/bazinga_bridge.om`)

- **Default-Deny Public Replication Firewall:** Any attempt to push `OCSH01` personal shadow records, `OMPP01` private inference activations, raw `OMSS01` shares, or unlisted magics onto `OMZA01` public replication fails closed with `rc=78` (`OI_ERR_PRIVATE_LEAK_BLOCKED`).
- **Authoritative Settlement Epoch Finality Sequencer:** Because Bazinga fails closed (`rc=52`) on diverged frontiers, `bazinga_bridge.om` enforces a 3-of-3 Ed25519 quorum-signed monotonic finality chain (`epoch == last_epoch + 1`, `prev_hash == last_hash`, matching `chain_id`).
  - Diverged Bazinga frontier blocks uncertified merge (`rc=52`).
  - Skipped or replayed epoch rejected (`rc=75`).
  - Conflicting fork finality for an already-finalized epoch rejected (`rc=76`).
  - Missing or forged quorum finality signature rejected (`rc=77`).

## 4. Explicit Limitations

- Verifying an `OM3C01` tile certificate confirms local digest integrity and `xid_delta=0` metadata; it does NOT remotely attest physical GPU silicon execution (hardware qualification remains bound to dedicated silicon receipts).
- All `OCU_SYNTH` compute credits emitted by `oi_bridge.om` are synthetic, nonredeemable accounting units pending external economic and legal review.
