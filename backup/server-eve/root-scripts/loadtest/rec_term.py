#!/usr/bin/env python3
"""rec_term.py <out.jsonl> : doc stdin, ghi tung doan dau ra kem moc thoi gian (giay tu luc bat dau).

Dung de ghi lai mot phien terminal roi dung thanh video:  lenh 2>&1 | python3 -u rec_term.py rec.jsonl
Moi dong JSON: [t, "doan van ban"]; dong cuoi: [t, null] khi ket thuc. Van in ra stdout nhu binh thuong.
"""
import json
import os
import sys
import time

out = open(sys.argv[1], "w")
t0 = time.time()
while True:
    d = os.read(0, 4096)
    t = round(time.time() - t0, 3)
    if not d:
        out.write(json.dumps([t, None]) + "\n")
        break
    s = d.decode("utf-8", "replace")
    out.write(json.dumps([t, s]) + "\n")
    out.flush()
    sys.stdout.write(s)
    sys.stdout.flush()
out.close()
