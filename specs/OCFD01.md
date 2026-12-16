# `OCFD01` (`OCFD01-FEDERAL-V1`): Three-Tier Federalism, Anti-Capture Ratchet & Sovereign Forking

Registered in `aien-architecture-mv/registry/MAGIC_REGISTRY.tsv` under `OCFD01` / `OCFD01-FEDERAL-V1`.

## 1. Three-Tier Constitutional Floor (`C2.1`)

Every Community charter and Commonwealth revision carries a `floor_flags` bitmask and a `fee_bps` ceiling:

| Bit | Constant | Mandatory Floor Guarantee |
| ---: | :--- | :--- |
| `1` | `FD_FLOOR_EXIT` | Individual unilateral exit always enabled |
| `2` | `FD_FLOOR_CUSTODY` | Digital shadow custody defaults to the Individual |
| `4` | `FD_FLOOR_OPTIN_AI` | Purpose-bound, opt-in AI training consent only |
| `8` | `FD_FLOOR_BUDGET` | Transparent Commonwealth and Community wage budgets |
| `16` | `FD_FLOOR_FORK` | Open, forkable protocol and Covenant |

- `FD_FLOOR_ALL = 31` (`0x1f`): all five floor bits MUST be set.
- `FD_MAX_FEE_BPS = 500` (`5.00%`): hard ceiling on Commonwealth operational fee.
- **Protected-Rights Upgrade Ratchet (`rc=74`):** A Commonwealth protocol upgrade from `(parent_epoch, parent_floor, parent_max_fee)` to `(cand_epoch, cand_floor, cand_max_fee)` is admitted ONLY when `cand_epoch == parent_epoch + 1`, `(cand_floor & parent_floor) == parent_floor`, `cand_max_fee <= parent_max_fee`, and the governance Ed25519 signature verifies. Dropping any protected citizen right or creeping the fee ceiling fails closed (`rc=74`).
- **Due-Process Community Severance:** When a Community breaches the floor, the Commonwealth issues an Ed25519-signed severance receipt (`"OCFD01-SEVER-V1" || community_id || breach_code || evidence_sha256 || epoch`), preserving Individual exit rights cleanly.

## 2. Sovereignty-Preserving Forkability (`C2.2`, Amendment #7)

When a Community or coalition forks away from a Commonwealth at `fork_epoch`:
- Mints `fork_chain_id = SHA-256("OCFD01-FORK-V1" || parent_chain_id || fork_epoch || new_charter_sha256 || coalition_root_pk)`.
- **Zero Automatic Shadow or Key Copying:** Setting `auto_copy_shadows != 0` or `auto_copy_keys != 0` fails closed (`rc=75`). Private shadows (`OCSH01`) and private keys NEVER migrate automatically on a fork.
- **Explicit Individual Sovereignty:** Each Individual chooses independently via an Ed25519 signature over `"OCFD01-MIGRATE-V1" || user_pk || parent_chain_id || fork_chain_id || choice_code`:
  - `FD_CHOICE_STAY = 1`
  - `FD_CHOICE_MIGRATE = 2` (opt-in personal migration to `fork_chain_id`)
  - `FD_CHOICE_EXIT_ALL = 3` (always permitted unilaterally without Community or Commonwealth permission)

## 3. Cross-Fork Claim, Vote & Balance Non-Duplication (`C2.3`, Amendment #8)

Every financial claim (`OCU_SYNTH`), governance vote, and settlement balance binds to `(origin_chain_id, active_chain_id, claim_id, owner_pk)` and derives a unique nullifier `SHA-256("OCFD01-NULL-V1" || origin_chain_id || claim_id || owner_pk)`:
- Submitting a Fork-A claim/vote/balance against Fork-B (`active_chain_id != current_chain_id`) fails closed (`rc=77`).
- Re-spending an already-used nullifier (or duplicating a pre-fork balance across both parent and fork without a single-branch finality burn-and-claim certificate) fails closed (`rc=78`).

## 4. Fail-Closed Exit Codes

| Exit Code | Condition |
| ---: | :--- |
| `0` | Verification passed |
| `60` | Usage or I/O error |
| `61` | Ed25519 signature verification failed |
| `71` | Community charter violates constitutional floor bits or fee ceiling |
| `72` | Invalid epoch progression (`cand_epoch != parent_epoch + 1`) |
| `74` | Protected-rights upgrade ratchet violation (weakened citizen floor or fee-cap creep) |
| `75` | Forbidden automatic copying of private shadows or private keys during fork |
| `76` | Missing or invalid Individual Ed25519 migration authorization bound to `fork_chain_id` |
| `77` | Cross-fork chain ID mismatch on financial claim, ballot, or balance |
| `78` | Duplicate nullifier spend or cross-fork balance duplication attempted |
