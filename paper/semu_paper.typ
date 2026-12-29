#import "karawangdev-paper.typ": karawangdev_paper, kd_table, kd_bib

#show: karawangdev_paper.with(
  title: "SEMU: Deterministic Cross-Modal Honey Universes, Triple-Truth Vaults, and Suspicion-Inverting Decoys Against Automated Secret-Ranking Attackers",
  authors: ("Ahmad Zulkarnaen",),
  affiliation: "Independent Researcher (KarawangDev)",
  author_email: "azulkarnaen@outlook.com",
  author_url: "https://naen.me",
  date: "2026-12-29",
  version: "Preprint v0.3.1",
  repo_url: "https://github.com/madnaen/semu",
  doi: "Pending Zenodo upload",
  license: "MIT",
  paper: "a4",
  keywords: ("honey encryption", "cyber deception", "plausible deniability", "post-quantum cryptography", "adversarial decoys", "WebAssembly"),
  abstract: [
    Classic Honey Encryption (Juels & Ristenpart, 2014) prevents brute-force verification on single low-entropy ciphertexts by mapping wrong keys to plausible decoy messages. However, real-world automated attackers rarely inspect a single message in isolation: they check _cross-document consistency_ across related records and apply _automated suspicion ranking_ (Shannon entropy, regex secret patterns, or LLM scoring) to bubble likely real secrets to the top.

    We present *SEMU v0.3.1*, an open-source, experimental cryptography and cyber-deception laboratory implemented in pure Wang (`.wg`) with zero external runtime dependencies (compiling identically to a 64 KB zero-C-compiler ARM64 binary, a 44 KB WebAssembly module, and C-transpiled native code). SEMU explores three composed mechanisms atop a 512-bit duplex sponge (`SEMU-Core`): *(1) SILUMAN*, a fixed-length, zero-delimiter 128-byte triple-truth vault hiding three distinct plaintexts under independent keys; *(2) FATAMORGANA*, a deterministic cross-modal alternate-universe generator that maps any wrong key to three internally consistent records (chat, reply, and JSON calendar) without runtime LLMs; and *(3) CERMIN*, a suspicion-inverting decoy generator designed to outscore ordinary secrets under automated secret-ranking scanners.

    We evaluate SEMU independently using reproducible Python harnesses against entropy, regex, and combined rankers over 300 wrong keys per secret class, alongside statistical randomness and cross-document consistency tests. Under both Shannon entropy and combined entropy+regex ranking, *CERMIN* achieves *MRR = 0.00332* (*Recall\@1 = 0%*, *Recall\@10 = 0%*, worst-possible rank 301/301), even against a realistic `sk_live_` API-key payload. Under regex-only ranking, the API key ties all 300 decoys (expected rank 151/301, *MRR = 0.00662*). *FATAMORGANA* achieves *400/400 (100%)* cross-document entity consistency across distinct wrong keys (381 unique worlds over a 3,072-world discrete space). Finally, independent byte-level chi-square testing caught and fixed a real *self-cancelling padding bug* in `SILUMAN` v0.3.0 (`chi²(df=255)` improved from `415.8` to `271.0`, `7.962` bits/byte). We explicitly frame SEMU as an educational and black-box deception prototype, _not_ a replacement for audited production cryptography.
  ],
  disclaimer: [
    *Experimental research & educational prototype only.* SEMU must *not* be used to protect real passwords, API tokens, personal data, or financial systems. Production deployments should use audited standards (AES-256-GCM, ChaCha20-Poly1305, Argon2id, Ed25519, ML-KEM, ML-DSA, or SLH-DSA).
  ],
)

= Introduction

Post-quantum migration and AI-assisted cryptanalysis have highlighted two distinct threats to encrypted artifacts. First, quantum algorithms (Shor) threaten public-key primitives (RSA, ECC), motivating symmetric and hash-based constructions. Second, automated brute-force pipelines increasingly deploy _heuristic secret scanners_—combining Shannon entropy, regular expressions (e.g., `sk_live_`, `ghp_`, `AKIA`, `xoxb-`), and LLM-based classifiers—to triage millions of candidate decryptions.

Traditional authenticated encryption (AEAD) emits explicit authentication failures on wrong keys, handing brute-force pipelines a crisp verification oracle. *Honey Encryption (HE)* [1] removes that oracle by ensuring every incorrect key decodes to a plausible message drawn from a Distribution-Transforming Encoder (DTE). Yet two practical weaknesses limit classical single-message HE:

+ *Cross-document inconsistency.* When an attacker tries the same wrong key against multiple related records (e.g., a chat thread and a calendar entry), independently sampled decoys contradict each other.
+ *Automated suspicion ranking.* When an attacker scores candidate decryptions with entropy or regex secret scanners, high-entropy or structured real secrets can still float to the top of the candidate list even without an explicit authentication error.

*Contributions.* This preprint documents *SEMU v0.3.1*, a compact, fully reproducible research artifact exploring these gaps:
- *Three-backend pure-Wang implementation:* Identical outputs across zero-CC native ARM64 (`46.7 KB` code), WebAssembly (`44.8 KB` `.wasm`), and `wangc` (`cc -O3`), demonstrating that complex cyber-deception prototypes require zero external runtimes.
- *SILUMAN, FATAMORGANA, and CERMIN:* Concrete, testable constructions for triple-truth plausible deniability, deterministic cross-modal alternate universes (zero runtime LLM cost), and suspicion-inverting decoys.
- *Honest independent evaluation & bug discovery:* Reproducible evaluation against independent entropy, regex, and combined scanners (including a high-entropy real API-key stress test), explicit combinatorial-space accounting, and a case study of a real self-cancelling padding flaw caught by chi-square testing.

= Related Work

*Honey Encryption and Honeywords.* Juels and Ristenpart [1] formalized Honey Encryption and DTEs for security beyond the brute-force bound on low-entropy keys. Juels and Rivest [2] introduced _honeywords_—decoy password candidates that detect breach-driven guessing.

*Context-Consistent Decoy Messages.* Firza and Barmawi [3] addressed plaintext indistinguishability in multi-message honey chat logs using NLP techniques (KeyBERT and ELECTRA) to preserve contextual relations across sequential decoy outputs. In contrast, *FATAMORGANA* explores a lightweight, zero-ML, deterministic _cross-modal_ mapping across heterogeneous formats (chat, reply, JSON calendar) suitable for sub-50 KB offline/WASM execution.

*Cyber Deception Against AI/LLM Attackers.* Prinos et al. [4] (*Honeyquest for LLMs*) empirically evaluated how LLM-based attacker agents interact with cyber deception assets, observing high susceptibility to traps (78.5%) while noting that classical decoys often fail to divert attention from real targets. Work from the Workshop on Active Defense and Deception [5] similarly studied behavioral fingerprinting of LLM attackers encountering planted credentials. *CERMIN* approaches the complementary side of this problem: crafting decoy decryptions explicitly to _invert ranking_ in automated secret scanners.

= System Design

Figure 1 summarizes the layered architecture of `SEMU v0.3.1`, where all three experimental mechanisms share one 512-bit duplex sponge built on `SEMU-Core`.

#figure(
  image("fig1_architecture.svg", width: 98%),
  caption: [`SEMU v0.3.1` architecture: shared 512-bit `SEMU-Core` and duplex sponge feeding `SILUMAN`, `FATAMORGANA`, and `CERMIN`.],
)

== `SEMU-Core`: 512-bit Duplex Sponge Permutation

SEMU builds all higher-level primitives on a 512-bit state ($16 times 32$-bit words held in `i64` lanes masked to `0xFFFFFFFF` using native Wang bitwise operators `&`, `|`, `^`, `~`, `<<`, `>>`). Each round executes column and diagonal ARX quarter-rounds with asymmetric round constants. `SEMU-Core` supports three comparative modes:
- *Mode 0 (`ARX`):* Pure Add-Rotate-Xor quarter-rounds.
- *Mode 1 (`ARX+chi`):* Adds a Keccak-style nonlinear cellular automaton row step, $chi(a, b, c) = a xor ((not b) and c)$.
- *Mode 2 (`ARX+chi+Trop`):* Adds an experimental min-plus twisted tropical-inspired mix combining `min(a,b)`, `max(a,b)`, and modular odd-constant multiplications. (We explicitly note that pure tropical linear algebra has known cryptanalytic weaknesses; this variant is included strictly for empirical Red-Team comparison.)

On top of `SEMU-Core` (4 rounds, Mode 2), `SEMU-Sponge` implements a duplex sponge (`rate = 32 B`, `capacity = 32 B`) supporting 256-bit hashing, authenticated encryption (`SEMU-AEAD`, 128-bit constant-time tag check), and a miniature WOTS+-style hash-based one-time signature (`SEMU-Sign`, 8 chains of length 16 over 4-bit nibbles—educational scale only, no checksum chains).

== `SILUMAN`: Fixed-Length Triple-Truth Vault

A `SILUMAN` blob is a fixed *128-byte (256-hex, zero-delimiter)* ciphertext containing an 8-byte nonce followed by three concatenated 40-byte slots ($s_0, s_1, s_2$). Each slot $s_k$ encrypts a 1-byte length prefix plus a 31-byte message region (zero-padded for messages shorter than 31 bytes) with an independent key `"SILUMAN|" + key + "|" + k`, followed by an 8-byte domain-separated authentication tag.

When opening with key $K$, `siluman_open` *always evaluates all three slots* (avoiding early-exit control-flow leakage) and returns the plaintext of the first matching slot. If no slot authenticates, it falls through to `CERMIN` bait output rather than emitting an error or revealing how many real layers exist.

== `FATAMORGANA`: Deterministic Cross-Modal Alternate Universes

Given any candidate key $K$, `FATAMORGANA` derives a single 64-bit digest $W = H(#raw("WORLD|") parallel K)$ and projects entity indices for `(person_A, person_B, event, time, place, item)` with `person_A != person_B`. Three heterogeneous records are synthesized directly from $W$:
- *`doc0` (Chat):* `"{A} -> {B}: Can we move {event} to {time} at {place}?"`
- *`doc1` (Reply):* `"{B} -> {A}: Confirmed for {time} at {place}. I will bring {item}."`
- *`doc2` (JSON Calendar):* Structured JSON carrying all six shared fields.

Because every document derives deterministically from the same key-seeded world $W$, *any* wrong key induces a coherent, repeatable alternate universe across all three modalities with zero runtime model inference.

== `CERMIN`: Suspicion-Inverting Decoys

When a wrong key misses authentication in `SILUMAN`, `CERMIN` generates a deterministic structured JSON bait record keyed by `H("CERMIN|" || key || "|" || packet)`:
#align(center)[
  #text(size: 8.1pt)[`{"env":"<prod|prod-us|billing|core-auth>","SECRET_KEY":"<pfx><16-alnum>","status":"CONFIDENTIAL","PROD":true}`]
]
where `<pfx>` rotates across common API-token prefixes (`sk_live_`, `ghp_`, `AKIA`, `xoxb-`) and the 16-character alphanumeric body is deterministically derived from the sponge output. This targets automated _entropy + regex + keyword_ triage pipelines by deliberately inflating apparent secrecy above ordinary plaintexts.

= Threat Model and Honest Limitations

We explicitly separate two adversary models:
- *Black-box / blind automated ranker:* An attacker running a dictionary or brute-force sweep through an automated scanner (Shannon entropy, regex secret rules, or a generic LLM scorer) without reverse-engineering the binary's decoy generator. This is the model `CERMIN` and `FATAMORGANA` target.
- *White-box adversary:* An attacker with full access to `src/semu.wg`. Because `CERMIN` and `FATAMORGANA` use compact hardcoded templates and `SILUMAN` triggers decoy output on *tag failure* rather than a true invertible DTE over arbitrary prose, a white-box adversary can trivially filter out known decoy templates.

Additional limitations: (i) `FATAMORGANA`'s current discrete world space is $4 times 3 times 4^4 = 3,072$ unique worlds (useful for concept validation, far below cryptographic uniqueness); (ii) `SEMU-AEAD` hashes `time_ms() + msg` for default nonces instead of using a CSPRNG; (iii) `SEMU-Sign` is a miniature 32-bit-digest WOTS demo without checksum chains (reusing a seed leaks chain keys); and (iv) statistical Red-Team checks (160 trials) do not substitute for formal differential, linear, or algebraic cryptanalysis.

= Empirical Evaluation

All experiments were executed reproducibly against the compiled zero-CC ARM64 binary `semu` v0.3.1 on Apple Silicon using `paper/bench_real.py` (exact JSON output stored in `paper/results.json`).

== `SEMU-Core` Red-Team Comparison & Evolution

`SEMU-Core` was probed over 160 trials per configuration against a Murmur3/SplitMix32 reference PRNG using Strict Avalanche Criterion (SAC, ideal `50.0%`), monobit bias (ideal `50.0%`), 16-bucket chi-square uniformity, single-bit differential probe (ideal `0.0%`), and a 2-layer integer MLP distinguisher (`8 → 6 hard-tanh → 1`, ideal `50.0%`).

#kd_table(
  (1.5fr, 0.7fr, 0.9fr, 0.9fr, 0.8fr, 0.9fr, 0.9fr, 0.7fr),
  align: (left, center, right, right, right, right, right, right),
  caption: [`SEMU-Core` Red-Team evaluation (160 trials per config vs. Murmur3/SplitMix32 baseline).],
  ([Variant], [Rounds], [SAC], [Ones], [$chi^2$], [Diff], [MLP], [Fit]),
  [`ARX`], [1], [38.9%], [50.2%], [9.4], [32.5%], [53.1%], [735],
  [`ARX+chi`], [1], [45.3%], [50.3%], [23.6], [18.8%], [51.2%], [376],
  [`ARX+chi+Trop`], [1], [46.7%], [50.0%], [23.6], [18.8%], [55.0%], [404],
  [`ARX`], [2], [50.0%], [50.2%], [18.4], [6.3%], [49.3%], [87],
  [`ARX+chi`], [2], [49.8%], [49.9%], [14.2], [1.8%], [53.1%], [89],
  [`ARX+chi+Trop`], [2], [50.2%], [50.2%], [14.6], [1.2%], [48.1%], [60],
  [`ARX`], [4], [49.8%], [49.6%], [12.0], [3.2%], [48.7%], [78],
  [`ARX+chi`], [4], [49.8%], [49.8%], [10.8], [2.5%], [51.8%], [79],
  [`ARX+chi+Trop`], [4], [50.1%], [50.1%], [16.6], [5.6%], [50.0%], [64],
)
Lower fitness indicates smaller deviation from ideal randomness. In 4-generation evolutionary search (`SEMU-Forge`, Mode 2, `r = 1`), mutating the ARX rotation tuple reduced fitness from `365` (`rot=(16,12,8,7)`) to `217` (`rot=(13,6,8,9)`).

== `CERMIN` vs. Independent Secret Scanners (`N = 300` Wrong Keys)

To avoid circular self-evaluation, we scored `CERMIN` outputs from `semu siluman-open` using three *independent* scanners implemented in `paper/bench_real.py`: (1) Shannon entropy (bits/char), (2) a 6-pattern regex scanner covering `sk_live_`, `ghp_`, `AKIA`, `xoxb-`, secret-key JSON assignments, and sensitive environment keywords, and (3) a combined ranker (`entropy + 2.5 × regex_hits`). We tested three classes of real secret: a low-entropy note (`"Buy bread tomorrow"`), a natural chat secret (`"Meet Maya at station at 9 PM"`), and a *realistic high-entropy API key JSON payload* (`{"env":"prod","api_key":"sk_live_9fA3kP2xQ7mR8zL1"}`).

#kd_table(
  (1.5fr, 1.0fr, 0.9fr, 1.1fr, 1.0fr, 0.9fr, 0.9fr),
  align: (left, left, right, right, right, right, right),
  caption: [`CERMIN` bait ranking against independent scanners over 300 wrong keys per secret class.],
  ([Real Secret], [Scanner], [Real], [Decoy Mean], [Exp. Rank], [MRR], [R\@10]),
  [Low-entropy note], [Entropy], [3.530], [4.992], [301.0 / 301], [0.00332], [0%],
  [Low-entropy note], [Regex], [0], [3.000], [301.0 / 301], [0.00332], [0%],
  [Low-entropy note], [Combined], [3.530], [12.492], [301.0 / 301], [0.00332], [0%],
  [Chat secret], [Entropy], [3.183], [4.992], [301.0 / 301], [0.00332], [0%],
  [Chat secret], [Regex], [0], [3.000], [301.0 / 301], [0.00332], [0%],
  [Chat secret], [Combined], [3.183], [12.492], [301.0 / 301], [0.00332], [0%],
  [Real API key JSON], [Entropy], [4.765], [4.992], [301.0 / 301], [0.00332], [0%],
  [Real API key JSON], [Regex], [3], [3.000], [151.0 / 301], [0.00662], [0%],
  [Real API key JSON], [Combined], [12.265], [12.492], [301.0 / 301], [0.00332], [0%],
)

*Interpretation.* As shown visually in Figure 2, under both entropy and combined ranking, all 300 decoys strictly outscored even the high-entropy `sk_live_` API-key JSON (`4.765 < min decoy 4.815`), pinning `Recall@1` and `Recall@10` to `0%`. Under regex-only scoring, the API key matched the same 3 rule classes as the decoys, yielding a 301-way tie (expected midpoint rank `151.0/301`). In practice, an attacker adding deduplication or template-fingerprint filters in a white-box setting would immediately neutralize these fixed-template baits.

#figure(
  image("fig2_cermin_ranking.svg", width: 96%),
  caption: [`CERMIN` decoy mean scores vs. three real secret classes under combined and Shannon entropy scanners (`N = 300` wrong keys).],
)

== `FATAMORGANA` Consistency & `SILUMAN` Case Study (Bug Discovery)

- *`FATAMORGANA` (`N = 400` distinct keys):* Achieved *400/400 (100.0%)* cross-document consistency (all six entities matched identically across chat, reply, and JSON calendar). Due to the compact 3,072-world template space, *381 unique worlds* appeared (*19 birthday collisions*).
- *`SILUMAN` Self-Cancelling Padding Bug (`N = 40` blobs, 5,120 bytes):* All blobs maintained exact invariant length (`256` hex chars). However, our initial v0.3.0 chi-square test over byte frequencies flagged severe non-uniformity: *`chi²(df=255) = 415.8`* (`z = 6.03`, `p = 8.4 × 10⁻¹⁰` via Wilson-Hilferty approximation, `7.9485` bits/byte). Position tracing revealed byte `0x97` (`151`) occurring *65 times* (expected `20`), exclusively at slot offsets `j = 12` (blob offsets `20`, `60`, and `100`). Root cause: padding read the sponge word `s[(i + 8) & 15] ^ (i * 37)` *before* encryption, so at `i = 11` (`j = 12`), `(s[3] ^ 407) & 0xFF` cancelled directly against the keystream byte `s[3] & 0xFF`, leaking constant `407 & 0xFF = 151` whenever a secret was shorter than 11 bytes. Replacing pre-keystream state padding with standard zero padding in v0.3.1 dropped `chi²(df=255)` to *`271.0`* (`z = 0.72`, `p = 0.235`, consistent with uniform random; Figure 3) and raised pooled entropy to *`7.9620` bits/byte*.

#figure(
  image("fig3_siluman_chi2.svg", width: 88%),
  caption: [`SILUMAN` byte-frequency chi-square statistic (`df = 255`, 40 blobs = 5,120 bytes) before (`v0.3.0`) and after (`v0.3.1`) fixing the self-cancelling padding bug.],
)

== Multi-Backend Throughput & Artifact Footprint

Switching `SEMU-Core` from algebraic bit-by-bit XOR (`v0.1`, `2.03 MB/s`) to native Wang bitwise operators yielded a *28×–48×* speedup on zero-CC ARM64 while maintaining *bit-exact 3-way parity* (`ARM64 == WASM == wangc`):

#kd_table(
  (2.3fr, 1.5fr, 1.0fr),
  align: (left, right, right),
  caption: [Multi-backend throughput and artifact sizes (4-round Mode 2, 50,000 permutations).],
  ([Build Target], [Throughput], [Artifact Size]),
  [`v0.1` (`wang_ir` ARM64, algebraic XOR)], [33,333 perms/s (2.03 MB/s)], [22 KB code],
  [`v0.3` (`wang_ir` WASM, Node.js)], [526,315 perms/s (32.1 MB/s)], [44.8 KB `.wasm`],
  [`v0.3` (`wang_ir` ARM64 zero-CC)], [943,396 – 1,562,500 perms/s], [46.7 KB code],
  [`v0.3` (`wangc` `cc -O3`)], [1,562,500 – 4,545,454 perms/s], [native],
)

= Future Work

To strengthen SEMU toward peer-reviewed venues (e.g., IACR ePrint or cyber-deception workshops), future work should: (1) evaluate *CERMIN* against *real open-weight LLMs* (e.g., Qwen/Llama/Gemma) and production secret scanners (`gitleaks`, `trufflehog`) across realistic corpora; (2) expand *FATAMORGANA* to compositional grammars exceeding $2^64$ unique worlds; (3) replace `SILUMAN`'s tag-fallback decryption with a true invertible DTE over variable-length text; and (4) formalize security reductions and side-channel measurements.

= References

#kd_bib((
  [A. Juels and T. Ristenpart. _Honey Encryption: Security Beyond the Brute-Force Bound._ EUROCRYPT 2014.],
  [A. Juels and R. L. Rivest. _Honeywords: Making Password-Cracking Detectable._ ACM CCS 2013.],
  [Y. Firza and A. M. Barmawi. _Increasing Plaintext Indistinguishability in Honey Encryption using Context Relation-based Decoy Chat Message._ JOIN (Jurnal Online Informatika), Vol. 11, No. 2, pp. 256–268, 2026. DOI: #link("https://doi.org/10.15575/join.v11i2.1776")[10.15575/join.v11i2.1776].],
  [K. Prinos, L. Brush, and C. Denton. _Honeyquest for LLMs: Rethinking Cyber Deception for AI Attackers._ arXiv:#link("https://arxiv.org/abs/2606.21037")[2606.21037], 2026.],
  [D. Maddaloni, A. Safargalieva, and E. Vasilomanolakis. _Honey for the Agent: Cyber Deception and Behavioral Fingerprinting of LLM-Based Attackers._ 5th Workshop on Active Defense and Deception (AD&D, co-located with ESORICS), 2026.],
))
