# OCOI01-BRIDGE-V1: Open Intelligence & Sovereign Intelligence Constitutional Bridge

- **Magic:** `OCOI01`
- **Protocol ID:** `OCOI01-BRIDGE-V1`
- **Owner repo:** `omega-commons`
- **Status:** `ACTIVE` (canonical M9 interoperability verified on `a64macos` and `a64linux`)
- **Clauses:** `C6.1`, `C6.2` in [CONSTITUTIONAL_SPEC.tsv](CONSTITUTIONAL_SPEC.tsv)
- **GPU Silicon Scope:** `NOT_RUN` (CPU-only wire-contract qualification; hardware qualification remains bound to separate silicon receipts)

## 1. Architecture: Omega Commons as the Constitutional Layer of Open Intelligence

`OCOI01-BRIDGE-V1` connects Omega Commons to the surrounding Sovereign Intelligence stack strictly through **independently versioned wire contracts** (zero tight source coupling across sibling repositories):

| Ecosystem Component | Wire Magic(s) | Role Under `OCOI01-BRIDGE-V1` | Replication Policy on `OMZA01` |
| --- | --- | --- | --- |
| **Open Intelligence** | `OMPL01`, `OMPP01` | Pooled inference job intake (`OMPL01`) and private pipeline activations (`OMPP01`) | `OMPP01` **HARD-BLOCKED** (`rc=78`); private prompts/activations never enter public replication |
| **Omega Tile GPU** | `OM3C01` | Canonical 96-byte Tile certificate matching `omega-mv/gpu/tile/budget.om` and `open-intelligence/src/gpu/tile.om` (`version=1, obs_mask=1, cert_kind=3, op_id>0, flags=15, peak>0 && peak<=avail` at offset 16, `spills==0` at offset 24, `chip_tag!=0` at offset 80, FNV-1a 64-bit checksum at offset 88) | Public certificate bytes allowed; does NOT prove remote physical silicon execution |
| **Bazinga** | `OMZA01` | Content-addressed replication of signed public governance charters, proofs, and audit digests via unbounded streaming `filter-bazinga` | Strict allowlist firewall (`OCFD01`, `OCSPEC`, `OCEC01`, `OHCS01`, `OHCN01`, `OMEV02`, `OMRC01`); fails closed (`rc=52`) on diverged frontiers |
| **SI-2** | `OCOI01` epoch tag | Pure-contract distributed coordination metadata | Public metadata only |
| **Open Humanity** | `OHCS01`, `OHCN01` | Public consent schemas and civic participation records | Public schemas allowed |
| **Omega Mandate** | `OMVT01`, `OMMB01`, `OMSS01` | Encrypted local vault (`OMVT01`), atomic budget coordinator hold (`OMMB01`), threshold secret shares (`OMSS01`) | All three (`OMVT01`, `OMMB01`, `OMSS01`) **HARD-BLOCKED** (`rc=78`) from public `OMZA01` replication (corrected in M9 from earlier misclassified allowlist entries) |
| **Evidentia** | `OMEV02` | Independently replayable constitutional proofs (`--no-axioms`) | Public proof slabs allowed byte-for-byte with zero truncation |
| **Interplane** | `OMRC01` | Public source provenance and SHA-256 verified release capsules | Public release receipts allowed |
| **Omega Commons** | `OCSPEC`, `OCSH01`, `OCFD01`, `OCEC01`, `OCFS01`, `OCID01` | Ownership, Digital Shadow consent, federalism, settlement, stats, and sovereign identity | `OCSH01` private shadows and raw `OCID01` secrets **HARD-BLOCKED** (`rc=78`) |

## 2. Constitutional Compute Admission (`src/bridge/oi_bridge.om`)

Before crediting any synthetic `OCU_SYNTH` accounting units toward `OCEC01` settlement, `oi_bridge.om` enforces five mandatory checks on a dual-slot crash-safe credit ledger (`credits.ocoi`):
1. Valid `OMPL01` v1 pooled compute job frame (`rc=71` on bad magic/version/signature).
2. Active, non-revoked worker membership in `OMPL01` (`rc=72` on revoked/inactive worker).
3. Authoritative `OCSH01` Ed25519 signed consent grant sharing the M1 consent lifecycle: signature check, `SH_PURP_POOL` bit (`16`), non-zero region mask, `cur_ep <= expiry_ep`, key rotation `OCSHRT` stale-signer check, and signed `OCSHRV` revocation check (`rc=73` on any violation).
4. Canonical 96-byte `OM3C01` Omega Tile certificate verified byte-for-byte against `omega-mv/gpu/tile/budget.om` and `open-intelligence/src/gpu/tile.om` (`peak > 0 && peak <= avail`, `spills == 0`, FNV-1a 64-bit checksum over `[0..88)`) plus matching `OMPP01` stage hash binding (`rc=74` on invalid certificate, zero peak, spills, or tampered stage digest).
5. Freshness check on the dual-slot persistent credit ledger (`rc=79` on duplicate job credit across contributor handoff or restart).

## 3. Bazinga Public Replication Firewall & Monotonic Finality (`src/bridge/bazinga_bridge.om`)

- **Default-Deny Public Replication Firewall:** Any attempt to push `OCSH01` personal shadow records, `OMPP01` private inference activations, `OMSS01` secret shares, `OMVT01` local encrypted vaults, `OMMB01` atomic budget holds, malformed privacy flags, or unlisted magics onto `OMZA01` public replication fails closed with `rc=78` (`OI_ERR_PRIVATE_LEAK_BLOCKED`).
- **Unbounded Streaming Filter:** `oi_bridge filter-bazinga` reads the entire file via dynamically enlarged buffers and writes the exact byte count, preserving every `OMEV02` proof slab (including 107,968-byte M1 and 358,928-byte M4) byte-for-byte across `zinga admit`, live loopback TCP `zinga serve`/`zinga sync`, blob retrieval, and independent `evidentia_kernel_v2` replay.
- **Authoritative Settlement Epoch Finality Sequencer:** Because Bazinga fails closed (`rc=52`) on diverged frontiers, `bazinga_bridge.om` enforces a 3-of-3 Ed25519 quorum-signed monotonic finality chain (`epoch == last_epoch + 1`, `prev_hash == last_hash`, matching `chain_id`).

## 4. Explicit Limitations

- Earlier M6/M8 claims of `OM3C01` Tile interoperability using a synthetic `xid_delta == 0` field at offset 16 were incompatible with canonical `omega-mv/gpu/tile/budget.om` and `open-intelligence/src/gpu/tile.om` and were formally withdrawn and replaced in M9 with canonical `tests/fixtures/tile_cert_apple.om3c01` and `tests/fixtures/tile_cert_grace.om3c01`.
- Verifying an `OM3C01` tile certificate confirms canonical format and FNV-1a checksum integrity; it does NOT remotely attest physical GPU silicon execution (hardware qualification remains bound to dedicated silicon receipts).
- All `OCU_SYNTH` compute credits emitted by `oi_bridge.om` are synthetic, nonredeemable accounting units pending external economic and legal review.

## Local credit storage

Each single-writer save writes and syncs a private sibling, replaces the destination atomically and syncs the containing directory. The previous file remains readable until replacement. Both checksummed slots hold the new generation so a single damaged copy cannot rewind credit history.

Readers accept the original 2,110-byte OCOILD slots, including a complete first slot with a short second copy. After 64 IDs the internal OCOL02 format uses two equal slots. Each slot contains six tag bytes, the 64-bit little-endian generation, total and count, the 32-byte IDs and a trailing SHA-256 covering the preceding bytes. A malformed length or count is refused. Use the new reader after growth. Keep the previous ledger backup when upgrading. This is local storage for synthetic credits.
