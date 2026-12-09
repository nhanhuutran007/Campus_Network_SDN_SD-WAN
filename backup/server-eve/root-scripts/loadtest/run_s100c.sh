#!/bin/bash
# Phan 1: do lai mat vEdge1 sau khi them floating-conn tren FW-ASAv Site 100.
# Phan 2: do Internet cua Site 100 (VLAN 10 -> 8.8.8.8) khi mat vEdge1.
cd /root/loadtest
exec >>/root/loadtest/s100_fo3.log 2>&1
f(){ python3 branch_failover_test.py "$@"; }
f --src farm --dst 10.2.60.241 --name s100c-v1-mat --taps vunl0_28_1,vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --src farm --dst 10.2.60.241 --name s100c-v1-2transport --taps vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --src v10 --dst 8.8.8.8 --name s100i-nen --baseline 60
f --src v10 --dst 8.8.8.8 --name s100i-v1-mat --taps vunl0_28_1,vunl0_28_3,vunl0_28_4 --reps 3 --hold 90
f --src v10 --dst 8.8.8.8 --name s100i-v1-2transport --taps vunl0_28_3,vunl0_28_4 --reps 3 --hold 90
f --src v10 --dst 8.8.8.8 --name s100i-v1-internet --taps vunl0_28_4 --reps 3 --hold 60
echo "=== XONG $(date -u +%H:%M:%S)"
touch /root/loadtest/s100_fo3.done
