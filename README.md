# SEMU

Experimental post-quantum & anti-AI mirage cryptography lab written in 100% pure [Wang](https://github.com/karawangdev/wang) (`.wg`) — zero external dependencies, zero C compiler required (`wang_ir` emits a **33 KB** native ARM64 Mach-O binary; `wangc` builds with `cc -O3` at bit-exact parity).

> **WARNING: Experimental research prototype only.**
> **DO NOT** use `SEMU` to protect real passwords, production data, private keys, or financial transactions. Roll-your-own cryptography is built here strictly to test ideas, run Red-Team vs Blue-Team attacks, and learn.

## What's in v0.2

1. **`SEMU-Core` (512-bit = `16 × u32` permutation)**
   Now uses **native Wang bitwise operators** (`&`, `|`, `^`, `~`, `<<`, `>>`) instead of algebraic bit-by-bit loops — boosting zero-cc ARM64 throughput from **2.0 MB/s** (`v0.1`) to **~92.5 MB/s** (`45.4×` faster!). Compares 3 modes head-to-head:
   - `ARX` — Add-Rotate-Xor quarter-rounds with asymmetric round constants.
   - `ARX+chi` — adds Keccak-style nonlinear CA row step (`a ^ (~b & c)`).
   - `ARX+chi+Trop` — adds a non-abelian **Tropical semiring** (`min`, `+`) twist inside each round.
2. **Upgraded Red Team** (160 trials per config, strong Murmur3/SplitMix32 reference PRNG)
   - **SAC** (Strict Avalanche Criterion — ideal: `50.0%`).
   - **Monobit Bias** (ideal: `50.0%`).
   - **Chi-Square Nibble Uniformity** (16 buckets — ideal around `15.0`).
   - **Differential Bit Probe** (max bias on output bits from 1-bit input flips — ideal: `0.0%`).
   - **2-Layer Integer MLP Distinguisher** (8 → 6 hard-tanh → 1, ideal: `50.0%` coin flip).
3. **`SEMU-Forge` (Multi-Generation Evolution)**
   Runs 4 evolutionary generations of rotation tuple `(r0, r1, r2, r3)` mutations against the full Red Team.
4. **`SEMU-Beacon` (Bounded-Storage Simulator)**
   Demonstrates information-theoretic secrecy against memory-bound adversaries (`10%`, `25%`, `50%` RAM of a 256 KB public beacon).
5. **`SEMU-Honey` (Rich Indonesian DTE Mirage)**
   Three **4,096-entry** Distribution-Transforming Encoders (`tx`, `chat`, `json`). Decrypting with a wrong key produces a plausible Indonesian transaction, dev chat, or JSON config — zero errors, zero brute-force oracle.
6. **`SEMU-AEAD` (Duplex Sponge Encrypt/Decrypt)**
   512-bit duplex sponge (`rate=32B`, `capacity=32B`, `tag=128b`) with constant-time tag check and hex CLI packet format `<nonce>:<ct>:<tag>`.
7. **`SEMU-Sign` (Mini WOTS+-Style Hash-Based One-Time Signature)**
   Pure symmetric hash chains (`8 × 4-bit` nibbles, chain length 16) built on top of `SEMU-Sponge` — no RSA/ECC. *(Educational miniature only; real WOTS+ uses 256-bit security and checksum chains.)*

## Run & CLI Usage

Requires `wang_ir` / `wangc` built from [`karawangdev/wang`](https://github.com/karawangdev/wang) (`nekat` @ `bb6ee98`+ with native bitwise ops).

```bash
# Build native ARM64 zero-cc binary (~35 KB code)
wang_ir src/semu.wg -o semu
codesign --force --sign - semu   # macOS ARM64

# Build WebAssembly (.wasm, ~32 KB)
wang_ir src/semu.wg --target=wasm -o semu.wasm

# Or build via wangc (cc -O3, bit-exact parity)
wangc build src/semu.wg -o semu

# Easiest way to use: interactive terminal menu
./semu ui

# Run full v0.2 lab demo
./semu

# Interactive CLI subcommands
./semu hash "hello semu"
./semu enc "Transfer Rp 5jt buat server" --key "kopi-susu"
./semu dec "<nonce:ct:tag>" --key "kopi-susu"
./semu honey-enc 2047 --key "mantap" --nonce 12345
./semu honey-dec 789 --key "salah-key" --nonce 12345 --fmt json
./semu sign "Kontrak Riset SEMU" --seed "seed-ku"
./semu verify "Kontrak Riset SEMU" --sig "<sig>" --pk "<pk>"
```

## Measured Output (v0.2, Apple Silicon ARM64)

```text
=== [1] SEMU-Core Upgraded Red Team (SAC / Monobit / Chi2 / Diff / 2-Layer MLP) ===
  ARX          r=1  SAC=38.9%  ones=50.2%  chi2=9.4   diff=32.5%  MLP=53.1%  fit=735
  ARX+chi      r=1  SAC=45.3%  ones=50.3%  chi2=23.6  diff=18.8%  MLP=51.2%  fit=376
  ARX+chi+Trop r=1  SAC=46.7%  ones=50.0%  chi2=23.6  diff=18.8%  MLP=55.0%  fit=404
  ---
  ARX          r=2  SAC=50.0%  ones=50.2%  chi2=18.4  diff=6.3%   MLP=49.3%  fit=87
  ARX+chi      r=2  SAC=49.8%  ones=49.9%  chi2=14.2  diff=1.8%   MLP=53.1%  fit=89
  ARX+chi+Trop r=2  SAC=50.2%  ones=50.2%  chi2=14.6  diff=1.2%   MLP=48.1%  fit=60
  ---
  ARX          r=4  SAC=49.8%  ones=49.6%  chi2=12.0  diff=3.2%   MLP=48.7%  fit=78
  ARX+chi      r=4  SAC=49.8%  ones=49.8%  chi2=10.8  diff=2.5%   MLP=51.8%  fit=79
  ARX+chi+Trop r=4  SAC=50.1%  ones=50.1%  chi2=16.6  diff=5.6%   MLP=50.0%  fit=64

=== [2] SEMU-Forge: Multi-Gen Evolution vs Red Team (Mode 2, r=1) ===
  gen#0 base  rot=(16,12,8,7) fit=365
  gen#4 elite rot=(13,6,8,9)  fit=217

=== [3] SEMU-Beacon: Bounded-Storage Simulator ===
  Beacon: 65536 words (256 KB) | Samples: 64 | Alice==Bob: MATCH
  Attacker RAM=10% (25 KB) -> missing 55/64 words -> 1760 bits unrecoverable
  Attacker RAM=50% (128 KB) -> missing 30/64 words -> 960 bits unrecoverable

=== [4] SEMU-Honey: Rich Indonesian DTE Mirage (4096 spaces x 3 formats) ===
  [tx]   TRUE   : Deposit Rp 8jt -> Vendor Cloud via QRIS Bisnis [SELESAI] ref#C9
  [tx]   WRONG1 : Transfer Rp 8jt -> Server Prod via QRIS Bisnis [DIJADWALKAN] ref#B4
  [chat] TRUE   : Bima: "sudah push backup database malam ini, tolong cek ya" (URGENT)
  [chat] WRONG1 : Sari: "minta review branch staging malam ini, udah lulus tes" (OK)
  [json] TRUE   : {"env":"prod-id","host":"db.internal","port":9000,"mode":"primary","ttl":30,"tls":false}
  [json] WRONG1 : {"env":"sandbox","host":"api.karawang.dev","port":6379,"mode":"primary","ttl":120,"tls":true}

=== [5] SEMU-AEAD: Duplex Sponge Encrypt/Decrypt (rate=32B, tag=128b) ===
  True key : Rahasia eksperimen SEMU v0.2 - pure Wang!
  Wrong key: [AUTH FAILED: wrong key or tampered ciphertext]
  Tampered : [AUTH FAILED: wrong key or tampered ciphertext]

=== [6] SEMU-Sign: WOTS+-style Hash-Based One-Time Signature (mini) ===
  PubRoot  : 5779b413526a2dae9f8d6712366a99bc
  Verify OK: VALID
  Tampered : REJECTED
```

### Benchmark (4-round Mode 2, 64 bytes/perm, 50,000 perms)

| Version / Compiler | Throughput |
|---|---:|
| `v0.1` (`wang_ir` ARM64, algebraic XOR) | `33,333 perms/s` (`2.03 MB/s`) |
| `v0.2` (`wang_ir` WASM in Node.js, `32 KB`) | **`510,204 perms/s` (`31.1 MB/s`)** |
| `v0.2` (`wang_ir` ARM64 zero-cc, native bitwise) | **`943,396 – 1,515,151 perms/s` (`57.6 – 92.5 MB/s`)** |
| `v0.2` (`wangc` `cc -O3`, native bitwise) | **`1,612,903 – 4,545,454 perms/s` (`98.4 – 277.4 MB/s`)** |

## Honest Caveats

- All statistical tests here are small educational probes (`160` trials) — passing them does **not** prove cryptographic security against real differential/linear/algebraic cryptanalysis.
- `SEMU-Sign` is a miniature WOTS demo without checksum chains or full 256-bit parameters; signing two different messages with the same seed would leak the private chain keys.
- `SEMU-AEAD` does not use a CSPRNG for default nonces (it hashes `time_ms() + msg`), so pass an explicit unique `--nonce <16-hex>` when experimenting with repeatability.
- `SEMU v0.2` compiles and runs cleanly across **all 3 backends** — `wang_ir` ARM64 zero-cc, `wang_ir` WebAssembly (`32 KB`), and `wangc` (`cc -O3`) — with **0 output diffs**.
- In standalone headless `.wasm`, `args_count()`, `arg()`, and `input()` are stubbed to `0`/`""` (so `.wasm` runs the full demo automatically; use `semu ui` on native ARM64/`wangc` for the interactive menu).

## License

MIT — see [LICENSE](LICENSE).
