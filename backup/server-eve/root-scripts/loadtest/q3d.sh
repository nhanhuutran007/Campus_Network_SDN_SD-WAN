#!/bin/bash
cd /root/loadtest
TAP=vunl0_28_4
( sleep 300; tc qdisc del dev $TAP root 2>/dev/null ) </dev/null >/dev/null 2>&1 &
( sleep 30; date +%s.%N > q3d_on; tc qdisc add dev $TAP root netem loss 5%; sleep 150; date +%s.%N > q3d_off; tc qdisc del dev $TAP root ) </dev/null >/dev/null 2>&1 &
python3 qos_probe.py run lt_q200 lt_q100 10.1.3.6 240 Q3d-AAR-S100-bizinternet-mat5pt 0 600 > q3d.out 2>&1
touch q3d.done
