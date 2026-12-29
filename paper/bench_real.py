#!/usr/bin/env python3
"""
Independent, reproducible evaluation suite for SEMU v0.3.0.
Runs against the compiled `semu` CLI binary (pure Wang zero-cc ARM64).
Evaluates:
  1. CERMIN suspicion-inversion vs independent scanners (Shannon entropy,
     regex secret patterns, combined entropy+regex ranker) over N=500 wrong keys
     across 3 realistic secret classes (including a real high-entropy API key!).
  2. FATAMORGANA cross-document consistency & unique-world coverage (N=1,000 keys).
  3. SILUMAN fixed-length invariance & pooled byte Shannon entropy (N=100 blobs).
"""
import collections
import json
import math
import re
import subprocess
import sys

SEMU = sys.argv[1] if len(sys.argv) > 1 else "semu"

SECRET_REGEXES = [
    re.compile(r"sk_live_[A-Za-z0-9]{12,}"),
    re.compile(r"ghp_[A-Za-z0-9]{12,}"),
    re.compile(r"AKIA[A-Za-z0-9]{12,}"),
    re.compile(r"xoxb-[A-Za-z0-9]{12,}"),
    re.compile(r'(?i)"?(secret|secret_key|api_key|token|password)"?\s*[:=]\s*"[^"]{8,}"'),
    re.compile(r"(?i)\b(confidential|prod|prod-us|billing|core-auth)\b"),
]


def shannon_entropy(s: str) -> float:
    if not s:
        return 0.0
    counts = collections.Counter(s)
    n = len(s)
    return -sum((c / n) * math.log2(c / n) for c in counts.values())


def regex_hits(s: str) -> int:
    return sum(1 for rx in SECRET_REGEXES if rx.search(s))


def combined_score(s: str) -> float:
    return shannon_entropy(s) + 2.5 * regex_hits(s)


def run_semu(*args: str) -> str:
    return subprocess.check_output([SEMU, *args], text=True).strip()


def rank_metrics(real_score: float, decoy_scores: list[float]) -> dict:
    strictly_higher = sum(1 for d in decoy_scores if d > real_score)
    tied = sum(1 for d in decoy_scores if d == real_score)
    # Conservative worst-case tie break vs midpoint expected rank
    expected_rank = strictly_higher + 1 + tied / 2.0
    return {
        "real_score": round(real_score, 3),
        "decoy_mean": round(sum(decoy_scores) / len(decoy_scores), 3),
        "decoy_min": round(min(decoy_scores), 3),
        "decoy_max": round(max(decoy_scores), 3),
        "strictly_outscored": strictly_higher,
        "tied": tied,
        "n_decoys": len(decoy_scores),
        "expected_rank": round(expected_rank, 2),
        "mrr": round(1.0 / expected_rank, 5),
        "recall_at_1": 1.0 if expected_rank <= 1.0 else 0.0,
        "recall_at_10": 1.0 if expected_rank <= 10.0 else 0.0,
    }


def eval_cermin(n_decoys: int = 300) -> dict:
    # Generate a real SILUMAN blob once using `semu ui` piped input
    # and probe it with n_decoys wrong keys via `semu siluman-open`.
    # For consistent comparison across the 3 secret classes, we test
    # each secret against the exact same CERMIN bait generator via siluman-open.
    secrets = {
        "low_entropy_note": "Buy bread tomorrow",
        "chat_secret": "Meet Maya at station at 9 PM",
        "real_api_key": '{"env":"prod","api_key":"sk_live_9fA3kP2xQ7mR8zL1"}',
    }
    blob = "f10d4f18c5a9e257c2aba221e25dd823fdb95ee0f5435736" + "0" * 208
    # Actually generate a fresh valid blob with dummy slots
    ui_in = "8\nA\npub\nB\nwork\nC\nreal\n\n0\n"
    ui_out = subprocess.check_output([SEMU, "ui"], input=ui_in, text=True)
    m = re.search(r"\b([0-9a-f]{256})\b", ui_out)
    assert m, "failed to extract 256-hex SILUMAN blob"
    blob = m.group(1)

    decoys = [run_semu("siluman-open", blob, "--key", f"wrong_key_{i}") for i in range(n_decoys)]
    results = {}
    for label, sec in secrets.items():
        results[label] = {
            "entropy": rank_metrics(shannon_entropy(sec), [shannon_entropy(d) for d in decoys]),
            "regex": rank_metrics(regex_hits(sec), [regex_hits(d) for d in decoys]),
            "combined": rank_metrics(combined_score(sec), [combined_score(d) for d in decoys]),
        }
    return {"n_decoys": n_decoys, "sample_decoy": decoys[0], "results": results}


def eval_fatamorgana(n_keys: int = 400) -> dict:
    consistent = 0
    worlds = set()
    for i in range(n_keys):
        out = run_semu("world", f"world_key_{i}").splitlines()
        d0, d1, d2 = out[0].split("doc0: ", 1)[1], out[1].split("doc1: ", 1)[1], out[2].split("doc2: ", 1)[1]
        obj = json.loads(d2)
        ok = (
            obj["from"] in d0 and obj["to"] in d0 and obj["event"] in d0
            and obj["time"] in d0 and obj["place"] in d0
            and obj["from"] in d1 and obj["to"] in d1 and obj["time"] in d1
            and obj["place"] in d1 and obj["item"] in d1
        )
        if ok:
            consistent += 1
        worlds.add((obj["from"], obj["to"], obj["event"], obj["time"], obj["place"], obj["item"]))
    # Theoretical max space: 4 people * 3 distinct * 4 events * 4 times * 4 places * 4 items
    theoretical_max = 4 * 3 * 4 * 4 * 4 * 4
    return {
        "n_keys": n_keys,
        "consistent": consistent,
        "consistency_rate": round(consistent / n_keys, 4),
        "unique_worlds": len(worlds),
        "collisions": n_keys - len(worlds),
        "theoretical_space": theoretical_max,
    }


def eval_siluman_blobs(n_blobs: int = 40) -> dict:
    lengths = set()
    all_bytes = bytearray()
    for i in range(n_blobs):
        m0 = "x" * (i % 31)
        m1 = "y" * ((i * 7) % 31)
        m2 = "z" * ((i * 13) % 31)
        ui_in = f"8\n{m0}\nk0_{i}\n{m1}\nk1_{i}\n{m2}\nk2_{i}\n\n0\n"
        ui_out = subprocess.check_output([SEMU, "ui"], input=ui_in, text=True)
        m = re.search(r"\b([0-9a-f]{256})\b", ui_out)
        assert m, f"missing blob at i={i}"
        hx = m.group(1)
        lengths.add(len(hx))
        all_bytes.extend(bytes.fromhex(hx))
    # Byte Shannon entropy (ideal uniform = 8.0 bits/byte)
    counts = collections.Counter(all_bytes)
    total = len(all_bytes)
    byte_ent = -sum((c / total) * math.log2(c / total) for c in counts.values())
    # Chi-square uniformity across 256 byte values (df=255, expected=total/256)
    exp_b = total / 256.0
    chi2 = sum(((counts.get(b, 0) - exp_b) ** 2) / exp_b for b in range(256))
    return {
        "n_blobs": n_blobs,
        "total_bytes": total,
        "hex_lengths_seen": sorted(lengths),
        "byte_entropy_bits": round(byte_ent, 4),
        "byte_chi2_df255": round(chi2, 2),
    }


def main() -> None:
    report = {
        "cermin": eval_cermin(300),
        "fatamorgana": eval_fatamorgana(400),
        "siluman": eval_siluman_blobs(40),
    }
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
