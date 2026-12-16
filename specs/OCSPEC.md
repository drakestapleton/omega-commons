# `OCSPEC` (`OCSPEC01-RIGHTS-V1`): Constitutional Specification & Traceability Manifest

Registered in `aien-architecture-mv/registry/MAGIC_REGISTRY.tsv` under `OCSPEC` / `OCSPEC01-RIGHTS-V1`.

## Purpose

`OCSPEC` binds the human-readable Covenant clauses (`specs/CONSTITUTIONAL_SPEC.tsv`) and canonical magic registry snapshot (`specs/MAGIC_REGISTRY_SNAPSHOT.tsv`) into a deterministic, tamper-evident binary manifest capsule verified by `src/spec/spec_gate.om`.

## Binary Wire Layout (`OCSPEC01-RIGHTS-V1`, 128 bytes fixed header)

All integers are unsigned little-endian. Unknown version, bad magic, trailing bytes, or digest mismatch fail closed (`rc=61` or `rc=65`).

| Offset | Bytes | Field | Validation |
| ---: | ---: | :--- | :--- |
| 0 | 6 | `magic` | ASCII `OCSPEC` |
| 6 | 2 | `version` | `1` (u16 LE) |
| 8 | 4 | `total_clauses` | Count of parsed data rows in `CONSTITUTIONAL_SPEC.tsv` (`>= 1`) |
| 12 | 4 | `active_clauses` | Count of `ACTIVE` rows (`>= 1`) |
| 16 | 4 | `planned_clauses` | Count of `PLANNED` rows |
| 20 | 4 | `registry_rows` | Count of parsed rows in `MAGIC_REGISTRY_SNAPSHOT.tsv` (`>= 1`) |
| 24 | 8 | `flags` | Bit 0: `synthetic_only=1`; Bits 1..63: `0` (unknown bits refused) |
| 32 | 32 | `spec_sha256` | SHA-256 of exact `specs/CONSTITUTIONAL_SPEC.tsv` bytes |
| 64 | 32 | `registry_sha256` | SHA-256 of exact `specs/MAGIC_REGISTRY_SNAPSHOT.tsv` bytes |
| 96 | 32 | `manifest_sha256` | SHA-256 of ASCII `OCSPEC01-RIGHTS-V1` concatenated with bytes `[0..96)` |

## Fail-Closed Exit Codes (`src/spec/spec_gate.om`)

| Exit Code | Meaning |
| ---: | :--- |
| `0` | Specification, registry uniqueness, all `ACTIVE` clause obligations, and `OCSPEC` manifest digest verified |
| `60` | Usage or file I/O error |
| `61` | Manifest capsule format, magic, flag, length, or SHA-256 digest tamper detected |
| `62` | An `ACTIVE` clause is missing a required obligation (`source_clause`, `formal_invariant`, `enforcement_point`, `impl_module`, `negative_control`, or `explicit_limitations`) |
| `63` | Duplicate `clause_id` detected |
| `64` | Unregistered wire magic or duplicate/colliding magic or domain tag in registry snapshot |
| `65` | Malformed TSV header, wrong column count (`!= 10` for spec, `!= 7` for registry), or unknown clause status |
| `69` | Compiler SHA-256 pin mismatch (enforced by build/gate wrapper against `omc.lock`) |
