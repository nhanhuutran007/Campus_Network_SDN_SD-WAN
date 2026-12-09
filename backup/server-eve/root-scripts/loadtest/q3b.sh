#!/bin/bash
cd /root/loadtest
TAP=vunl0_28_3
( sleep 300; tc qdisc del dev $TAP root 2>/dev/null ) </dev/null >/dev/null 2>&1 &
( sleep 30; date +%s.%N > q3b_on; tc qdisc add dev $TAP root netem delay 200ms; sleep 150; date +%s.%N > q3b_off; tc qdisc del dev $TAP root ) </dev/null >/dev/null 2>&1 &
python3 qos_probe.py run lt_q200 lt_q100 10.1.3.6 240 Q3b-AAR-S100-tre200ms 0 600 > q3b.out 2>&1
touch q3b.done
