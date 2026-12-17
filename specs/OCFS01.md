# OCFS01-FEDSTAT-V1: Privacy-Preserving Federated Statistics

- **Magic:** `OCFS01`
- **Protocol ID:** `OCFS01-FEDSTAT-V1`
- **Owner repo:** `omega-commons`
- **Status:** `ACTIVE` (upon M4 dual-host gate pass and registry activation)
- **Clauses:** `C4.1`, `C4.2` in [CONSTITUTIONAL_SPEC.tsv](CONSTITUTIONAL_SPEC.tsv)

## 1. Honest Claim Boundary (No "Zero-Leak" Claims)

This subsystem implements **Privacy-Preserving Federated Statistics**, NOT "zero-leak" or absolute anonymity.

1. Threshold BFV encryption protects individual Community ciphertexts in transit and during homomorphic aggregation against any coalition of fewer than `M = 3` custodians.
2. Exact aggregate statistics can still leak information across repeated or overlapping queries even when encrypted during aggregation. Therefore `OCFS01` layers quorum (`K_min >= 5`), minimum aggregate population (`P_min >= 500`), cohort overlap differencing rejection (`0 < |S delta S_prev| <= 2`), custodian-contributed encrypted discrete symmetric noise, and an epoch `(epsilon, delta)` privacy budget ceiling on top of threshold BFV.
3. Privacy guarantees are bounded statistical `(epsilon, delta)` protections under the declared noise model and honest-majority/non-colluding custodian assumptions.
4. **External audit gate:** Independent cryptographic and statistical privacy review is required before processing any real sensitive human data. All M4 qualification uses synthetic Community counts only.

## 2. Cryptographic Floor (128-bit HES v1.1 Threshold BFV)

| Parameter | Value | Requirement / Notes |
| --- | --- | --- |
| Ring degree `N` | `4096` (`ring_degree=4096`) | HES v1.1 128-bit floor (`N >= 4096` enforced; `N < 4096` rejected with `rc=76`) |
| Ciphertext modulus `Q = q1 * q2` | `q1 = 18014389378342913`, `q2 = 18014386157068289` | `log2_q=108` (`107.999998 <= 109` HES v1.1 128-bit bound) |
| Plaintext modulus `t` | `65537` | Exact integer BFV decode `floor((t*V + floor(Q/2)) / Q) mod t` |
| Threshold custodians | `M = 3` (`3`-of-`3` additive threshold) | `pk0 = sum_i (-a*s_i + e_i)`, joint secret `S = sum_i s_i` never materialized |
| Entropy source | OS `/dev/urandom` via `csprng_sys.om` | Deterministic `--seed` refused in live mode (`rc=75`) |
| Signing custody | Independent Ed25519 key per custodian | Separate 256-bit OS entropy seed per custodian, never shared with BFV `s_i` |
| Partial decryption smudging | Uniform `[-2^60, 2^60]` per custodian | `3 * 2^60 << floor((Q/2 - (t-1))/t) ~ 2^91` (`>37` bits noise drowning over 62 sums) |

## 3. Overflow-Safe Multi-Slot Radix-1024 Counter Encoding

To eliminate 16-bit `mod 65537` plaintext wraparound:
- Each logical counter `x in [0, 2^30 - 1]` (`1,073,741,823`) is encoded into 3 consecutive BFV polynomial slots `(x_0, x_1, x_2)` in base `R = 1024`:
  - `x_0 = x & 1023`, `x_1 = (x >> 10) & 1023`, `x_2 = (x >> 20) & 1023`.
- Up to `K_max = 62` Communities may participate in one aggregate (`K > 62` or `x >= 2^30` fails closed with `rc=78`).
- Each of `M = 3` custodians contributes encrypted discrete symmetric noise `eta_i = Binomial(64, 1/2) - 32` shifted by `+256` (`[224, 288]`) on slot 0.
- Worst-case slot sum is `62 * 1023 + 3 * 511 = 64,959 < 65,537 = t` (strictly `< t` with zero modular wraparound).
- Reconstructed integer total after threshold decryption: `total = s_0 + 1024 * s_1 + 1048576 * s_2 - 768` (clamped at 0 for non-negative count reporting).

## 4. Query Privacy & Budget Ledger (`privacy_budget.om`)

| Policy Check | Floor / Rule | Failure Exit Code |
| --- | --- | --- |
| Live entropy check | OS `/dev/urandom` required; deterministic seed refused | `rc=75` (`FS_ERR_WEAK_ENTROPY`) |
| HES 128-bit parameter floor | `N >= 4096` and `log2(Q) <= 109` | `rc=76` (`FS_ERR_WEAK_PARAM`) |
| Quorum floor | `K >= 5` distinct Communities | `rc=71` (`FS_ERR_QUORUM`) |
| Minimum aggregate population | `P >= 500` total participants across cohort | `rc=72` (`FS_ERR_MIN_POP`) |
| Overlap / differencing guard | Reject any query where `0 < popcount(mask ^ prev_mask) <= 2` | `rc=74` (`FS_ERR_OVERLAP_DIFF`) |
| Epoch privacy budget ceiling | `spent_milli + cost_milli <= 1000` (`epsilon <= 1.000`, `delta = 10^-6`) | `rc=79` (`FS_ERR_BUDGET_EXHAUSTED`) |
| Counter & cohort overflow guard | `x_c <= 2^30 - 1` and `K <= 62` | `rc=78` (`FS_ERR_OVERFLOW`) |
| Custodian quorum & signatures | All 3 distinct custodian Ed25519 signatures required on keygen, noise, and partial decryptions | `rc=73` (`FS_ERR_CUSTODIAN_SIG`) |

## 5. Independent Verification & Negative Controls

- Evidentia proof: `proofs/m4_fedstat_privacy.evp` -> `proofs/m4_fedstat_privacy.omev2` verified with `evidentia_kernel_v2 --verify-v2 ... --no-axioms --require-root`.
- Negative proof control: `proofs/m4_fedstat_privacy_broken.evp` must fail compilation/verification (`rc=76`).
- Runtime negative controls in `scripts/gate_m4.sh` verify rejection of:
  1. Deterministic seed in live mode (`rc=75`)
  2. Weak BFV parameters `N=1024` or `log2(Q)=120` (`rc=76`)
  3. Below-quorum cohort `K=3 < 5` (`rc=71`)
  4. Below-minimum population `P=200 < 500` (`rc=72`)
  5. Overlapping differencing attack `S` vs `S \ {c}` (`rc=74`)
  6. Exhausted epoch privacy budget `epsilon > 1.000` (`rc=79`)
  7. Plaintext counter overflow `x >= 2^30` and `K=63 > 62` (`rc=78`)
  8. Missing 3rd custodian (`2`-of-`3`), duplicate custodian, or forged custodian signature (`rc=73`)
  9. Tampered partial decryption polynomial (`rc=73`)

## Fork recovery

Use one writer per ledger family. The parent reserves bytes 350 through 365 of the signed slot for a pending fork. Zero means idle. The reservation identifies the child community, quota and output path by the first 16 bytes of SHA-256 with the first bit set. The digest input is the little-endian pair of 64-bit community and quota values followed by the path bytes.

Use a fresh child path. A failed child preflight leaves the parent unchanged. The writer reserves the quota in both parent copies, publishes the child without replacement and clears the reservation. A definite child publication failure restores the earlier image. If interrupted, retry the same command from the same working directory before using either ledger. An identical child already on disk is accepted on retry. Other forks and spending on a pending parent are refused. Keep both paths stable during recovery. This protocol assumes a single local writer and a filesystem supporting atomic rename and directory sync.
