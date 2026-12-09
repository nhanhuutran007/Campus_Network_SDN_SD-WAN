#!/bin/bash
cd /root/loadtest
TAP=vunl0_28_4
( sleep 300; tc qdisc del dev $TAP root 2>/dev/null ) </dev/null >/dev/null 2>&1 &
( sleep 30; date +%s.%N > q3c_on; tc qdisc add dev $TAP root netem delay 200ms; sleep 150; date +%s.%N > q3c_off; tc qdisc del dev $TAP root ) </dev/null >/dev/null 2>&1 &
python3 qos_probe.py run lt_q200 lt_q100 10.1.3.6 240 Q3c-AAR-S100-bizinternet-tre200ms 0 600 > q3c.out 2>&1
touch q3c.done
