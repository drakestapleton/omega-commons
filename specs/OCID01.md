# OCID01-SOVID-V1: Sovereign Identity, Multi-Device Custody & Guardian Recovery

- **Magic:** `OCID01`
- **Protocol ID:** `OCID01-SOVID-V1`
- **Owner repo:** `omega-commons`
- **Status:** `ACTIVE` (upon M5 dual-host gate pass and registry activation)
- **Clauses:** `C5.1`, `C5.2` in [CONSTITUTIONAL_SPEC.tsv](CONSTITUTIONAL_SPEC.tsv)

## 1. Explicit Trust-Model Boundary (Unresolved Global Personhood)

- **Trust-domain duplicate-seat prevention:** Within any declared Community trust domain `D`, `OCID01` computes a deterministic domain-separated seat nullifier `SHA256("OCID01-SEAT-V1" || trust_domain_id || identity_root_id)` anchored to the immutable `identity_root_id` (not the rotatable signing key). This prevents a verified identity from claiming two dividend or voting seats in domain `D`, even across multiple devices or after root key rotation.
- **Unresolved external boundary (`UNRESOLVED_EXTERNAL_BOUNDARY`):** Global biometric-free proof of unique human personhood across arbitrary strangers (preventing one human from creating unrelated identities in separate untrusted domains without coercive biometric/state ID) is **explicitly unresolved** and out of scope for `OCID01`. Communities declare their own local human-attestation trust domain policy.
- **Guardian collusion risk:** In `k`-of-`n` guardian recovery, a coalition of `>= k` colluding guardians can reconstruct the recovery secret; selecting independent guardians is a human operational responsibility.

## 2. Cryptographic & Lifecycle Controls

| Capability | Mechanism | Failure Exit Code |
| --- | --- | --- |
| Multi-device enrollment | Root-signed Ed25519 device certificates (up to 16 devices/identity) | `rc=73` (`ID_ERR_BAD_SIG`) |
| Per-device revocation | Root-signed revocation bitmask; revoked device auth rejected immediately while sibling devices stay active | `rc=74` (`ID_ERR_DEVICE_REVOKED`) |
| Forward-secure key rotation | Monotonic `rot_epoch` handoff (`old_root` or `k`-of-`n` guardian recovery); stale pre-rotation root keys refused | `rc=76` (`ID_ERR_STALE_ROOT`) |
| `k`-of-`n` Guardian Shamir recovery | Constant-time `GF(2^8)` (poly `0x11b`) over OS `/dev/urandom` coefficients + per-share SHA-256 commitment + Ed25519 guardian signatures + `cpufence` wipe | `rc=71` (`< k`), `rc=72` (dup `x_i`), `rc=73` (tamper/sig), `rc=75` (det seed) |
| Zero Commonwealth custody | Any recovery or key-rotation request bearing `ROLE_COMMONWEALTH` or unilateral governance override fails closed | `rc=77` (`ID_ERR_COMMONWEALTH_OVERRIDE`) |
| Membership portability | Signed Community A attestation + Individual root signature transfers membership to Community B preserving device custody | `rc=73` (`ID_ERR_BAD_SIG`) |
| Trust-domain unique seat | Immutable-ID seat nullifier table per declared trust domain; duplicate seat refused across devices and rotations | `rc=78` (`ID_ERR_DUPLICATE_SEAT`) |

## 3. Independent Verification & Negative Controls

- Evidentia proof: `proofs/m5_sovereign_identity.evp` -> `proofs/m5_sovereign_identity.omev2` verified with `evidentia_kernel_v2 --verify-v2 ... --no-axioms --require-root`.
- Negative proof control: `proofs/m5_sovereign_identity_broken.evp` fails verification (`rc=76`).
- Runtime controls in `scripts/gate_m5.sh` exercise 3 positive workflows, 10 internal adversarial negative controls, plus CLI and proof negative controls on both Apple Silicon (`a64macos`) and DGX Spark (`a64linux`).
