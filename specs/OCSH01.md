# `OCSH01` (`OCSH01-SHADOW-V1`): Six-Region Digital Shadow, Relational Consent & Derived Lineage

Registered in `aien-architecture-mv/registry/MAGIC_REGISTRY.tsv` under `OCSH01` / `OCSH01-SHADOW-V1`.

## 1. Six Digital Shadow Regions (Bitmask)

| Bit | Constant | Region | Default Custody |
| ---: | :--- | :--- | :--- |
| `1` | `SH_REG_MAKE` | What you make (writings, code, photos) | Individual |
| `2` | `SH_REG_DO` | What you do (searches, clicks, activity) | Individual (opt-in share) |
| `4` | `SH_REG_ARE` | What you are / where you are (location, health, biometrics) | Individual (highest sensitivity) |
| `8` | `SH_REG_INFERRED` | What is inferred about you (scores, profiles) | Subject visibility & consent |
| `16` | `SH_REG_RELATIONAL` | Between you and another (messages, shared ties) | Joint stewardship (anti-hostage) |
| `32` | `SH_REG_SAID_ABOUT` | What others say about you | Author + subject reply |

## 2. Purpose Bitmask

| Bit | Constant | Meaning |
| ---: | :--- | :--- |
| `1` | `SH_PURP_SELF_EXPORT` | Unilateral redacted self-export (portable exit; never peer-vetoable) |
| `2` | `SH_PURP_JOINT_SHARE` | Unredacted multi-party / third-party disclosure |
| `4` | `SH_PURP_AI_TRAIN` | Model training or fine-tuning |
| `8` | `SH_PURP_DERIVED` | Creating derived summary, embedding, cache, or backup |
| `16` | `SH_PURP_POOL` | Opt-in Community compute pool inclusion |

## 3. Complete Relational Consent Lifecycle (`C1.1`, `C1.2`, `C1.3`)

- **Purpose-bound, expiring, revocable grants:** Every `OCSH01` grant (`kind=2`) binds `record_id`, `grantor_pk`, `grantee_pk`, `region_mask`, `purpose_mask`, `issued_epoch`, `expiry_epoch`, and `policy_sha256` under an RFC 8032 Ed25519 signature (`"OCSH01-GRANT-V1" || body`). Expired grants (`now_epoch > expiry_epoch`) fail closed (`rc=62`).
- **Anti-hostage relational rule:** A participant on a `SH_REG_RELATIONAL` record can ALWAYS execute `SH_PURP_SELF_EXPORT` (unilateral redacted self-export, where counterparty-authored segments are redacted) even if a hostile peer refuses to co-sign or files a dispute freeze. By contrast, unredacted `SH_PURP_JOINT_SHARE` or `SH_PURP_AI_TRAIN` requires active, unexpired, unwithdrawn co-signatures from ALL participants (resolved through any signed `KEY_ROT_LINK` rotation chain) AND zero active `DISPUTE_FREEZE`.
- **Consent withdrawal (`WITHDRAW`):** Any participant (or a designated `steward_pk` strictly when `now_epoch >= last_active_epoch + sunset_epochs` for incapacity/death) may sign a withdrawal atom (`kind=3`). Withdrawal immediately revokes non-local disclosure from `effective_epoch` onward and transitively marks every descendant in the **Derived-Data Lineage DAG** (`SUMMARY`, `EMBEDDING`, `CACHE`, `BACKUP`) as `REVOKED_TOMBSTONED` while physically zeroizing local payload bytes (`cpufence` wipe).
- **Personal Data Firewall (`wtu-guard`):** Scans outbound payloads for unredacted PEM private keys (`BEGIN PRIVATE KEY`), bearer/API tokens (`sk-`, `ghp_`, `AKIA`), and local user home paths (`/Users/`, `/home/`), rejecting leaks fail-closed (`rc=67`).

## 4. Explicit Limitations (Mandatory Disclosure)

1. Local zeroization and lineage-DAG revocation (`LOCAL_ZEROIZED_ONLY`) enforce deletion on compliant local and Community stores only; they **cannot prove physical erasure** of data already copied to non-compliant external systems or dissolved into external model weights.
2. Variable-time Ed25519 signing/verification (`src/vendor/ed25519.om`, `src/vendor/ed_sign.om`) has **not** undergone constant-time side-channel audit; sign only on owner-controlled hosts.
3. All qualification uses synthetic identities and synthetic personal data fixtures.

## 5. Fail-Closed Exit Codes

| Exit Code | Condition |
| ---: | :--- |
| `0` | Allowed / verification passed |
| `60` | Usage or I/O error |
| `61` | Invalid `OCSH01` wire format or Ed25519 signature failure |
| `62` | Grant expired (`now_epoch > expiry_epoch`) |
| `63` | Requested purpose or shadow region outside grant bitmask |
| `64` | Consent withdrawn (`WITHDRAW`) or contested record under `DISPUTE_FREEZE` for third-party/AI use |
| `65` | Missing relational co-signature for unredacted joint disclosure or AI training |
| `66` | Derived artifact poisoned by revoked/tombstoned ancestor in lineage DAG (`LOCAL_ZEROIZED_ONLY`) |
| `67` | Personal Data Firewall hit (secret, key, token, or user path detected on outbound payload) |
| `68` | Unauthorized steward invocation prior to incapacity sunset threshold |
