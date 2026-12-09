#!/bin/bash
cd /root/loadtest
# dung chuoi do, khoi phuc moi tap
for p in $(pgrep -f run_fo\.sh); do kill $p; done
for p in $(pgrep -x python3); do grep -qa branch_failover /proc/$p/cmdline && kill $p; done
for s in s500 s300 s400 s200; do for p in $(ip netns pids lt_$s); do kill $p; done; done
sleep 1
for t in vunl0_65_1 vunl0_65_2 vunl0_23_1 vunl0_23_2 vunl0_40_1 vunl0_41_1; do ip link set $t up; done
echo "chuoi da dung $(wc -l < failover.jsonl) ban ghi"; sleep 30
P="ip netns exec lt_s500 python3 icmp_probe.py 10.2.60.241 70"
$P > /tmp/new.json & A=$!
$P --same-id > /tmp/same.json & B=$!
sleep 15; TC=$(date +%s.%N); ip link set vunl0_65_2 down; sleep 40; TU=$(date +%s.%N); ip link set vunl0_65_2 up
wait $A $B
python3 - <<PY
import json
tc,tu=$TC,$TU
for n in ("new","same"):
    d=json.load(open("/tmp/%s.json"%n)); rx=d["rx"]
    gaps=sorted(((b[1]-a[1],round(a[1]-tc,1),round(b[1]-tc,1)) for a,b in zip(rx,rx[1:])),reverse=True)[:4]
    print(n,"sent",d["sent"],"recv",d["recv"],"gap lon nhat (giay, tu, den - so voi luc cat):",[(round(g,1),x,y) for g,x,y in gaps], "khoi phuc sau",round(tu-tc,1))
PY
