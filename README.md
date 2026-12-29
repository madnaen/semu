# SEMU

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25745696.svg)](https://doi.org/10.5281/zenodo.25745696)
[![Preprint](https://img.shields.io/badge/preprint-KarawangDev%20Journal-047857)](https://journal.karawangdev.com/)

Experimental post-quantum & anti-AI mirage cryptography lab written in 100% pure [Wang](https://github.com/karawangdev/wang) (`.wg`) — zero external dependencies, zero C compiler required. Compiles identically across **native ARM64 zero-cc** (`46 KB` code, `~64 KB` binary), **WebAssembly** (`44 KB` `.wasm`), and **`wangc`** (`cc -O3`).

**Preprint (v0.3.1):** *SEMU: Deterministic Cross-Modal Honey Universes, Triple-Truth Vaults, and Suspicion-Inverting Decoys Against Automated Secret-Ranking Attackers* — DOI: [`10.5281/zenodo.25745696`](https://doi.org/10.5281/zenodo.25745696) | [KarawangDev Journal](https://journal.karawangdev.com/)

> **WARNING: Experimental research & learning lab only.**
> **DO NOT** use `SEMU` to protect real passwords, API keys, personal data, production systems, or financial transactions. For real security, use audited standards such as AES-256-GCM, ChaCha20-Poly1305, Argon2id, Ed25519, ML-KEM, ML-DSA, or SLH-DSA.

## Features (v0.3.0)

1. **`SEMU-Core`** — 512-bit (`16 × u32`) permutation built on native Wang bitwise ops (`&`, `|`, `^`, `~`, `<<`, `>>`), comparing 3 round modes head-to-head: `ARX`, `ARX+chi`, and `ARX+chi+Trop`.
2. **Red Team** — SAC, Monobit bias, Chi-square nibble uniformity, Differential bit probe, and a 2-layer integer MLP distinguisher (`8 -> 6 -> 1`) against a Murmur3/SplitMix32 baseline.
3. **`SEMU-Forge`** — multi-generation evolutionary rotation search (`r0, r1, r2, r3`) against the Red Team.
4. **`SEMU-Beacon`** — Bounded-Storage simulator for RAM-limited adversaries (`10%`, `25%`, `50%` of a 256 KB beacon).
5. **`SEMU-Honey`** — English Honey Mirage decoys in 4 distinct everyday styles (`chat`, `note`, `tx`, `json`, 4,096 templates each).
6. **`SEMU-AEAD`** — Duplex Sponge hash & authenticated encryption (`rate=32B`, `capacity=32B`, 128-bit constant-time tag).
7. **`SEMU-Sign`** — miniature WOTS+-style hash-based one-time signature built solely on `SEMU-Sponge`.
8. **`SILUMAN`** — *Triple-Truth Plausible-Deniability Vault*: one opaque 128-byte (256-hex, zero-delimiter) packet hides **3 real distinct messages** under 3 independent keys. Opening evaluates all 3 fixed slots every time (no early exit) and drops non-matching keys straight into `CERMIN` bait.
9. **`FATAMORGANA`** — *Coherent Alternate-Universe Graph*: every wrong key derives a world seed yielding 3 cross-consistent documents (`chat`, `reply`, `json` calendar) with matching people, event, time, place, and item.
10. **`CERMIN`** — *Adversarial Anti-AI Bait Trap*: wrong keys generate high-scoring fake secrets (`sk_live_`, `ghp_`, `AKIA`, `xoxb-`) that average **`99/100`** on a heuristic AI secret-scanner, burying a boring real secret (`14/100`) at rank **`#201 of 201`**.

## Install

### Via `krwg-tap` (`kw`)
```sh
kw install semu
```

### Build from source
Requires `wang_ir` or `wangc` from [`karawangdev/wang`](https://github.com/karawangdev/wang) (`a926487`+ with native bitwise ops and WASM `__rt_strbyte`/`__rt_vec_clone`).

```sh
# Native ARM64 zero-cc binary (~48 KB)
wang_ir src/semu.wg -o semu
codesign --force --sign - semu   # macOS ARM64

# WebAssembly module (~34 KB)
wang_ir src/semu.wg --target=wasm -o semu.wasm

# Or via wangc (cc -O3, bit-exact parity)
wangc build src/semu.wg -o semu
```

## Quick Start

### Interactive Terminal Menu (recommended)
```sh
semu ui
```
Provides a guided menu (`[1]`–`[7]`) with session reuse:
- `[1]` Hash 256-bit
- `[2]` Encrypt message (AEAD)
- `[3]` Decrypt message (AEAD — press Enter to reuse last packet)
- `[4]` Honey Mirage (enter any real message + key, test wrong guesses across `chat`, `note`, `tx`, or `json`)
- `[5]` Sign message (mini WOTS+)
- `[6]` Verify signature (press Enter to reuse last message/`pk`/`sig`)
- `[7]` Run full lab demo & benchmark
- `[8]` **SILUMAN** (pack 3 real secrets into 1 opaque 128B blob + test keys)
- `[9]` **FATAMORGANA** (enter any key to explore its coherent 3-doc alternate world)
- `[10]` **CERMIN** (score your secret vs 200 AI-bait decoys)

### Direct CLI
```sh
semu                                           # full v0.3.0 lab demo & benchmark
semu hash "hello world"                        # 256-bit digest
semu enc "secret text" --key "my-key"          # Duplex Sponge AEAD encrypt
semu dec "<nonce:ct:tag>" --key "my-key"       # decrypt (rejects wrong key / tamper)
semu honey-enc 2047 --key "coffee" --nonce 42  # encode DTE code 0..4095
semu honey-dec 123 --key "guess" --nonce 42 --fmt chat
semu sign "document" --seed "one-time-seed"    # outputs pk= and sig=
semu verify "document" --sig "<sig>" --pk "<pk>"
semu siluman-open "<256-hex>" --key "my-key"   # open Triple-Truth SILUMAN blob
semu world "any-key"                           # 3-doc FATAMORGANA universe
semu cermin "Buy bread tomorrow" --key "real"  # 200-guess CERMIN AI-trap test
```

## Sample Output & Benchmarks (Apple Silicon ARM64)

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

=== [4] SEMU-Honey: English DTE Mirage (4096 spaces x 4 formats) ===
  [chat] TRUE   : Liam: Stopping by the corner bakery tomorrow morning, text me when here :)
  [chat] WRONG1 : Liam: Heading over to the corner bakery tomorrow morning, bring a jacket (on my way)
  [note] TRUE   : Errand: Pick up the dentist appointment on Monday (downtown) [low]
  [tx]   TRUE   : Deposit $640.00 -> Savings Vault via Wire [COMPLETED] ref#C39
  [json] TRUE   : {"env":"prod-us","host":"auth.internal","port":9000,"mode":"primary","ttl":30,"tls":false}
```

### v0.3.0 Highlights (3-Way Parity: ARM64 == WASM == `wangc`)

```text
=== [7] SILUMAN: Triple-Truth Vault (1 opaque 128B blob, 3 real keys) ===
  key='pub'    : Grocery list: milk and eggs
  key='work'   : Staging notes: dev only
  key='real'   : Meet at pier 9 at 21:00
  key='hacker' : {"env":"prod-us","SECRET_KEY":"sk_live_TPdkwuKIUFqr83Wl","status":"CONFIDENTIAL","PROD":true}

=== [8] FATAMORGANA: Coherent Alternate-Universe Graph ===
  [World A: key='wrong-alpha']
    doc0: Maya -> Nadia: Can we move lunch meetup to 4:15 PM at Cafe North?
    doc1: Nadia -> Maya: Confirmed for 4:15 PM at Cafe North. I will bring the charger.
    doc2: {"event":"lunch meetup","from":"Maya","to":"Nadia","time":"4:15 PM","place":"Cafe North","item":"the charger"}

=== [9] CERMIN: Adversarial Anti-AI Bait Trap (200 wrong guesses) ===
  Real msg     : "Buy bread tomorrow" (AI suspicion score = 14/100)
  Sample bait  : {"env":"billing","SECRET_KEY":"xoxb-3nYRSzWNmvm5zh6b","status":"CONFIDENTIAL","PROD":true}
  Avg bait     : 99/100 across 200 wrong keys
  False alarms : 200/200 wrong keys OUTSCORED the real secret!
  Real rank    : #201 of 201 (buried under AI bait)
```

### Throughput (4-round Mode 2, 64 bytes/perm, 50,000 perms)

| Build | Throughput | Size |
|---|---:|---:|
| `v0.1` (`wang_ir` ARM64, algebraic XOR) | `33,333 perms/s` (`2.03 MB/s`) | `22 KB` code |
| `v0.2` (`wang_ir` WASM in Node.js) | **`510,204 perms/s` (`31.1 MB/s`)** | **`34 KB` `.wasm`** |
| `v0.3` (`wang_ir` WASM in Node.js) | **`~510k perms/s`** | **`44 KB` `.wasm`** |
| `v0.3` (`wang_ir` ARM64 zero-cc) | **`943,396 perms/s` (`57.6 MB/s`)** | **`46 KB` code** |
| `v0.2/v0.3` (`wangc` `cc -O3`) | **`1,612,903 – 4,545,454 perms/s` (`98.4 – 277.4 MB/s`)** | native |

## Honest Caveats

- Every component here is inspired by established cryptographic ideas (ChaCha20/ARX, Keccak/Ascon duplex sponge, Honey Encryption, Bounded-Storage, WOTS+ hash-based signatures, ML distinguishers, and experimental tropical twists) combined into a compact pure-Wang lab.
- Statistical Red-Team checks (`160` trials) are educational probes — passing them does **not** prove cryptographic security.
- Free-text Honey Mirage in menu `[4]` falls back to template decoys when AEAD tag verification fails (great for zero-oracle UX demos, not full information-theoretic DTE).
- `SEMU-Sign` is a miniature WOTS demo without checksum chains or 256-bit parameters; **never reuse a seed across two messages**.
- `SEMU-AEAD` hashes `time_ms() + msg` for default nonces (not a CSPRNG); pass an explicit unique `--nonce <16-hex>` for deterministic tests.
- Headless `.wasm` stubs `args_count()`, `arg()`, and `input()` to `0`/`""` (automatically runs the demo); use `semu ui` on native ARM64/`wangc` for the interactive menu.

## License

MIT — see [LICENSE](LICENSE).
