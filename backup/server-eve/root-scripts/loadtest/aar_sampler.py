#!/usr/bin/env python3
"""aar_sampler.py out.csv secs : moi giay dem goi overlay di VAO vEdge1-S100 tren tung nhan,
tach goi thoai EF (DSCP 46 duoc chep ra header ngoai cua duong ham) va goi khac. Chay tren server EVE."""
import collections, subprocess, sys, threading, time

out, secs = sys.argv[1], float(sys.argv[2])
cnt = collections.Counter()
lock = threading.Lock()


def run(tap, name):
    # chi lay goi di vao vEdge (inbound tren tap = host -> VM), co -v de doc truong tos
    p = subprocess.Popen(['tcpdump', '-l', '-nni', tap, '-Q', 'out', '-v', 'udp and greater 150'],
                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, universal_newlines=True)
    for l in p.stdout:
        if 'tos 0x' in l and 'proto UDP' in l:
            k = 'ef' if 'tos 0xb8' in l else 'other'
            with lock:
                cnt[(name, k)] += 1


for tap, name in (('vunl0_28_3', 'mpls'), ('vunl0_28_4', 'inet')):
    threading.Thread(target=run, args=(tap, name), daemon=True).start()
f = open(out, 'w')
f.write('t,mpls_ef,mpls_other,inet_ef,inet_other\n')
t0 = time.time()
while time.time() - t0 < secs:
    time.sleep(1)
    with lock:
        c = dict(cnt)
        cnt.clear()
    f.write('%.2f,%d,%d,%d,%d\n' % (time.time(), c.get(('mpls', 'ef'), 0), c.get(('mpls', 'other'), 0),
                                    c.get(('inet', 'ef'), 0), c.get(('inet', 'other'), 0)))
    f.flush()
