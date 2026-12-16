# `OCEC01` (`OCEC01-SETTLE-V1`): Settlement-Specific Blinded `F_{p^2}` STARK, Capped Returns & Flat Dividends

Registered in `aien-architecture-mv/registry/MAGIC_REGISTRY.tsv` under `OCEC01` / `OCEC01-SETTLE-V1` (strictly distinct from `omega-halo`'s `OMZK01`).

## 1. Nonredeemable Synthetic Accounting Boundary (Amendment #11)

All balances, wages, caps, and citizen shares in `OCEC01` are **nonredeemable synthetic accounting units (`OCU_SYNTH`)** for constitutional verification and simulation only.

## 2. Explicit Separation of Four Security Properties (Amendment #4)

Every `OCEC01` verification receipt reports four distinct metrics separately:
1. **`proven_johnson_bits`**: Proven Johnson-bound FRI soundness `min(128, queries * 1.5 + grinding)`. Default and minimum admitted qualification mode is **`queries = 67`, `grinding = 20` (`pow_bits = 20`), `blowup = 8`** (`rho = 256 / 2048 = 1/8`), yielding **`proven_johnson_bits = 120.5`**. Any proof with `queries < 67` or `pow_bits < 20` is rejected fail-closed (`rc=76`).
2. **`conjectured_soundness_bits`**: Conjectured proximity-gap soundness `min(128, queries * 3 + pow_bits) = 128.0`, capped by the `F_{p^2}` extension field (`base_field_bits = 64`, `challenge_field = "F_{p^2}"`, `extension_degree = 2`, `log2(p^2) = 128.0`).
3. **`proof_verified`**: Independent zero-state verifier result (`PASS` / `FAIL`) checking canonical `< p` elements, domain separator `"OMEGA-COMMONS-STARK-SETTLE-V1"`, 20-bit PoW, Merkle paths, OOD DEEP-ALI identity, and 6-round FRI folding to degree `< 4`.
4. **`zk_blinded`**: Computational zero-knowledge hiding status. Every witness trace column `T_c(X)` (`N = 32` rows) is blinded as `T_c'(X) = T_c(X) + Z_H(X) * R_c(X)` using **`96` independent `/dev/urandom` OS-CSPRNG `F_p` randomizers** (`deg(T_c') <= 127`; `96 > 67 queries + 2 OOD evaluations = 69`), AND every Merkle leaf is hashed with a fresh **256-bit OS-CSPRNG salt** (`SHA-256("OCEC_LEAF_V1" || j || salt_j || cols...)`). Computational witness hiding holds under SHA-256 Random Oracle commitment hiding and healthy OS CSPRNG output.

## 3. Settlement-Specific Multi-Column AIR (`N = 32`, `D = 2048`, Max Constraint Degree `= 2`)

All constraints evaluate over Goldilocks `F_p` (`p = 2^64 - 2^32 + 1`), lifted to `F_{p^2} = F_p[x]/(x^2 - 7)` for Fiat-Shamir challenges:

1. **Row-type 1-hot exclusivity:** `b_wage`, `b_cap`, `b_cit`, and `b_pad = 1 - b_wage - b_cap - b_cit` each satisfy `b*(1-b) = 0`.
2. **Revenue conservation:** `treasury[0] = gross_revenue`, `treasury[t+1] = treasury[t] - payout[t]`, `treasury[31] - payout[31] = dust_carry_out`, and `b_pad * payout = 0`.
3. **Builder wage authorization:** `wage_acc[0] = 0`, `wage_acc[t+1] = wage_acc[t] + b_wage * payout`, and `wage_acc[31] + b_wage[31]*payout[31] = auth_wage_total`.
4. **Cumulative investor cap limits:** On cap rows (`b_cap = 1`), `cap_after = cap_rem - payout` is constrained to `[0, 2^20 - 1]` via 20 boolean bit columns (`bit_k * (1 - bit_k) = 0`, `slack = sum(2^k * bit_k)`), proving `payout <= cap_rem` over integers with zero `mod p` wraparound.
5. **Permanent claim extinction:** `ext_prev*(1 - ext_prev) = 0`, `ext_next*(1 - ext_next) = 0`, `ext_prev * payout = 0`, `ext_prev * (1 - ext_next) = 0`, and `ext_next * (cap_rem - b_cap * payout) = 0`.
6. **Equal citizen distribution & exact rounding:** `b_cit * (payout - flat_share) = 0`, `cit_cnt[0] = 0`, `cit_cnt[t+1] = cit_cnt[t] + b_cit`, `cit_cnt[31] + b_cit[31] = seat_count`, and row 31 checks `seat_count - 1 - dust_carry_out` via the 20-bit range decomposition (`0 <= dust_carry_out < seat_count`).
7. **Duplicate-payment prevention:** Strictly increasing `acct_id` across consecutive active rows (`acct_id[t+1] - acct_id[t] - 1 = sum_{k=0}^{7} 2^k * id_bit_k`, `id_bit_k*(1 - id_bit_k) = 0`), forcing `acct_id[t+1] > acct_id[t]`.
8. **Epoch & cross-fork continuity:** Fiat-Shamir absorbs `"OMEGA-COMMONS-STARK-SETTLE-V1"`, `fork_chain_id[32]`, `epoch`, `prev_settlement_root[32]`, `curr_settlement_root[32]`, and all public totals before deriving any challenge.

## 4. Fail-Closed Exit Codes

| Exit Code | Condition |
| ---: | :--- |
| `0` | Proof generated / independently verified (`proven_johnson_bits=120.5`, `conjectured_soundness_bits=128.0`, `zk_blinded=true`) |
| `60` | Format or I/O error |
| `61` | Non-canonical field element (`>= p`) |
| `62` | Public statement, chain ID, or epoch root mismatch |
| `63` | Out-of-domain (OOD) DEEP-ALI algebraic constraint violation |
| `64` | Salted Merkle authentication path mismatch |
| `65` | FRI folding or final degree `< 4` violation |
| `66` | Prover witness invalid (conservation, cap, extinction, rounding, overflow, or duplicate account violated) |
| `76` | Weak parameter floor (`queries < 67`, `pow_bits < 20`, `ext_deg < 2`, or `zk_blinded == 0`) |
| `77` | 20-bit PoW or Fiat-Shamir transcript mismatch |
