#!/usr/bin/env python3
"""abr_sampler.py out.csv secs : moi giay dem goi overlay vEdge1-S100 GUI DI tren tung nhan, tach theo DSCP header ngoai:
thoai EF (0xb8), web AF21 (0x48, iperf3 --tos 72), con lai. Chay tren server EVE."""
import collections, subprocess, sys, threading, time

out, secs = sys.argv[1], float(sys.argv[2])
cnt = collections.Counter(); lock = threading.Lock()


def run(tap, name):
    # -Q in tren tap = goi tu VM (vEdge) di ra nha cung cap
    p = subprocess.Popen(['tcpdump', '-l', '-nni', tap, '-Q', 'in', '-v', 'udp and greater 100'],
                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, universal_newlines=True)
    for l in p.stdout:
        if 'tos 0x' in l and 'proto UDP' in l:
            k = 'ef' if 'tos 0xb8' in l else ('web' if 'tos 0x48' in l else 'other')
            with lock:
                cnt[(name, k)] += 1


for tap, name in (('vunl0_28_3', 'mpls'), ('vunl0_28_4', 'inet')):
    threading.Thread(target=run, args=(tap, name), daemon=True).start()
f = open(out, 'w')
f.write('t,mpls_ef,mpls_web,mpls_other,inet_ef,inet_web,inet_other\n')
t0 = time.time()
while time.time() - t0 < secs:
    time.sleep(1)
    with lock:
        c = dict(cnt); cnt.clear()
    f.write('%.2f,%d,%d,%d,%d,%d,%d\n' % (time.time(), c.get(('mpls', 'ef'), 0), c.get(('mpls', 'web'), 0), c.get(('mpls', 'other'), 0),
                                          c.get(('inet', 'ef'), 0), c.get(('inet', 'web'), 0), c.get(('inet', 'other'), 0)))
    f.flush()
