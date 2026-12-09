#!/bin/bash
cd /root/loadtest
sleep 20
P="ip netns exec lt_s500 python3 icmp_probe.py 10.2.60.241 110"
$P > /tmp/new.json & A=$!
$P --same-id > /tmp/same.json & B=$!
sleep 15; TC=$(date +%s.%N); ip link set vunl0_65_2 down; sleep 70; TU=$(date +%s.%N); ip link set vunl0_65_2 up
wait $A $B
python3 - <<PY
import json
tc,tu=$TC,$TU
for n in ("new","same"):
    d=json.load(open("/tmp/%s.json"%n)); rx=d["rx"]
    gaps=sorted(((b[1]-a[1],round(a[1]-tc,1),round(b[1]-tc,1)) for a,b in zip(rx,rx[1:])),reverse=True)[:3]
    print(n,"sent",d["sent"],"recv",d["recv"],"gap:",[(round(g,1),x,y) for g,x,y in gaps], "khoi phuc sau",round(tu-tc,1))
PY
