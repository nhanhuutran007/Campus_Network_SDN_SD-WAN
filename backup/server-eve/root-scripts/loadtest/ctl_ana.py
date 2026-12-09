#!/usr/bin/env python3
"""ctl_ana.py <ten> : tong hop mot lan do controller tu /root/loadtest/ctl/<ten>."""
import json, os, sys
name = sys.argv[1]
D = "/root/loadtest/ctl/" + name
def t(n):
    p = os.path.join(D, n)
    return float(open(p).read()) if os.path.exists(p) else None
ts = t("t_stop"); ta = t("t_start")
out = {"name": name, "hold": round(ta - ts, 1) if ts and ta else None}
for f in ("s300", "s500"):
    d = json.load(open(os.path.join(D, f + ".json")))
    rx = d["rx"]
    rtt = sorted(r[1] - r[0] for r in rx)
    gaps = [(round(a[0] - (ts or d["t0"]), 1), round(b[0] - a[0], 2)) for a, b in zip(rx, rx[1:]) if b[0] - a[0] > 1.0]
    def win(lo, hi):
        return sum(1 for r in rx if lo <= r[0] < hi)
    o = {"sent": d["sent"], "recv": d["recv"], "loss_pct": round(100.0 * (d["sent"] - d["recv"]) / d["sent"], 3) if d["sent"] else None,
         "rtt_med_ms": round(rtt[len(rtt) // 2] * 1000, 1) if rtt else None, "rtt_p95_ms": round(rtt[int(len(rtt) * .95)] * 1000, 1) if rtt else None,
         "gaps_gt1s": gaps}
    out[f] = o
print(json.dumps(out, ensure_ascii=False))
