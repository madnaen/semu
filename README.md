# SEMU

Experimental post-quantum & anti-AI mirage cryptography lab written in 100% pure [Wang](https://github.com/karawangdev/wang) (`.wg`) — zero external dependencies, zero C compiler required (`wang_ir` emits a **22 KB** native ARM64 binary or a **16.8 KB** `.wasm` module).

> **WARNING: Experimental research prototype only.**
> **DO NOT** use `SEMU` to protect real passwords, production data, private keys, or financial transactions. Roll-your-own cryptography is built here strictly to test ideas, run Red-Team vs Blue-Team attacks, and learn.

## What Makes SEMU Different

Instead of relying on a single mathematical hardness assumption (like RSA/ECC) or error-producing decryption (where attackers immediately know when a guess fails), `SEMU` combines 4 unconventional layers in one lab:

1. **`SEMU-Core` (512-bit = `16 × u32` permutation)**
   Branch-free, lookup-table-free algebraic primitives (`a ^ b = a + b - 2*a*b`) comparing 3 modes head-to-head:
   - `ARX` — pure Add-Rotate-Xor quarter-rounds with asymmetric round constants.
   - `ARX+chi` — adds Keccak-style 1-line cellular automaton nonlinearity (`a ^ (~b & c)`).
   - `ARX+chi+Trop` — adds a non-abelian **Tropical semiring** (`min`, `+`) twist inside each round.
2. **`SEMU-Forge` (Co-Evolving Red-Team vs Blue-Team)**
   Attacks every variant with:
   - **SAC** (Strict Avalanche Criterion — ideal: `50.0%` bits flipped per 1-bit input flip).
   - **Monobit Bias** (ideal: `50.0%` ones).
   - **AI Distinguisher** (online perceptron trained to separate `SEMU(r)` output from a full 32-bit baseline PRNG — ideal: `50.0%` coin flip).
   - **Blue-Team rotation evolution** selects candidate `(r0, r1, r2, r3)` tuples that minimize deviation from ideal randomness.
3. **`SEMU-Beacon` (Bounded-Storage Simulator)**
   Demonstrates information-theoretic secrecy against an adversary with limited RAM (`10%`, `25%`, `50%` of a 256 KB public random beacon) — missing words remain unrecoverable even with infinite quantum/AI compute.
4. **`SEMU-Honey` (Honey Encryption + DTE Mirage)**
   Uses a structured **Distribution-Transforming Encoder (DTE)** over 1,024 plausible Indonesian operational messages. Decrypting with a wrong key produces a credible decoy message instead of garbage or an error — removing the brute-force oracle.

## Run Locally

Requires `wang_ir` from [`karawangdev/wang`](https://github.com/karawangdev/wang) (v0.5.0+).

```bash
# Native ARM64 zero-cc binary (~22 KB)
wang_ir src/semu.wg -o semu --opt
codesign --force --sign - semu   # macOS ARM64
./semu

# WebAssembly (.wasm, ~16.8 KB)
wang_ir src/semu.wg --target=wasm -o semu.wasm
```

## Sample Output (v0.1, Apple Silicon ARM64 `wang_ir`)

```text
=== [1] SEMU-Core Comparison (Red-Team: SAC / Monobit / AI Perceptron) ===
  ARX           r=1  SAC=34.6%  ones=50.3%  AI_acc=54.1%  fit=509
  ARX+chi       r=1  SAC=42.7%  ones=50.1%  AI_acc=52.0%  fit=241
  ARX+chi+Trop  r=1  SAC=44.2%  ones=50.1%  AI_acc=59.3%  fit=269
  ---
  ARX           r=2  SAC=50.0%  ones=49.7%  AI_acc=57.2%  fit=78
  ARX+chi       r=2  SAC=49.2%  ones=49.5%  AI_acc=51.0%  fit=44
  ARX+chi+Trop  r=2  SAC=49.1%  ones=50.3%  AI_acc=60.4%  fit=137
  ---
  ARX           r=4  SAC=49.7%  ones=49.7%  AI_acc=54.1%  fit=56
  ARX+chi       r=4  SAC=50.2%  ones=49.9%  AI_acc=52.0%  fit=28
  ARX+chi+Trop  r=4  SAC=50.1%  ones=49.2%  AI_acc=54.1%  fit=60

=== [2] SEMU-Forge: Blue-Team Rotation Evolution (Mode 2, r=1) ===
  WINNER: cand#5 rot=(15,11,7,5) fit=102  (baseline fit=232)

=== [3] SEMU-Beacon: Bounded-Storage Simulator ===
  Beacon: 65536 words (256 KB) | Samples: 64 | Alice==Bob: MATCH
  Attacker RAM=10% (25 KB) -> missing 60/64 words -> 1920 bits unrecoverable
  Attacker RAM=25% (64 KB) -> missing 50/64 words -> 1600 bits unrecoverable
  Attacker RAM=50% (128 KB) -> missing 29/64 words -> 928 bits unrecoverable

=== [4] SEMU-Honey: Honey Encryption + DTE Mirage ===
  Original : Deposit Rp 8jt -> Tim Desain via Transfer Bank [SELESAI]
  Cipher   : <872> (space=1024 plausible messages)
  [TRUE KEY ] Deposit Rp 8jt -> Tim Desain via Transfer Bank [SELESAI]
  [WRONG #1] Transfer Rp 25jt -> Tim Desain via VA Mandiri [SELESAI]
  [WRONG #2] Transfer Rp 25jt -> Vendor Cloud via Transfer Bank [TERVERIFIKASI]
  [WRONG #3] Tarik Rp 250rb -> Vendor Cloud via QRIS Bisnis [MENUNGGU]
  [WRONG #4] Tarik Rp 8jt -> Tim Desain via Transfer Bank [SELESAI]
  [WRONG #5] Transfer Rp 25jt -> Vendor Cloud via BI-FAST [DIJADWALKAN]

=== [5] SEMU-512 Benchmark (4-round Mode 2, 64 bytes/perm) ===
  500 perms in 15 ms -> 33333 perms/s (2083 KB/s) [digest0=1154326508]
```

## Honest Notes from v0.1

- Adding the Tropical twist accelerated **1-round** avalanche (`34.6% → 44.2%`), **but** at `r=2` and `r=4`, `ARX+chi` beat `ARX+chi+Trop` on the perceptron distinguisher (`51.0%` / `52.0%` vs `60.4%` / `54.1%`) — illustrating why exotic nonlinear twists must always be tested against Red-Team distinguishers instead of assumed stronger.
- The first run also caught a classic ML-distinguisher bug: capping the reference PRNG to 29 bits let the perceptron hit `100%` accuracy just by reading bit 31.
- `wang_ir` emits both native ARM64 Mach-O and `.wasm` cleanly; `wangc` compatibility is tracked for a follow-up fix.

## Roadmap

- Add **native bitwise ops** (`^`, `&`, `|`, `<<`, `>>`) support or fast packed 8-bit/64-bit lanes for huge throughput gains.
- Stronger **Red-Team attacks**: multi-layer MLP distinguisher, differential trail search, chi-square independence, and byte-level serial correlation.
- **SEMU-Sponge Duplex AEAD** and **WOTS+/Merkle hash-based signatures** on top of `SEMU-Core`.
- **Memory-hard KDF** (`Argon2id`-style) + **Mini-LWE** key exchange experiment.
- Richer **DTE** grammars (natural text / JSON config / logs) for `SEMU-Honey`.

## License

MIT — see [LICENSE](LICENSE).
