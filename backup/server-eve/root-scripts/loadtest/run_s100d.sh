#!/bin/bash
# Do lai Internet Site 100 (VLAN 10 -> 8.8.8.8) sau khi them SLA+track tren FW-ASAv (10/11/2026).
cd /root/loadtest
exec >>/root/loadtest/s100_fo4.log 2>&1
f(){ python3 branch_failover_test.py "$@"; }
f --src v10 --dst 8.8.8.8 --name s100t-nen --baseline 60
f --src v10 --dst 8.8.8.8 --name s100t-v1-mat --taps vunl0_28_1,vunl0_28_3,vunl0_28_4 --reps 3 --hold 90
f --src v10 --dst 8.8.8.8 --name s100t-v1-2transport --taps vunl0_28_3,vunl0_28_4 --reps 3 --hold 90
f --src v10 --dst 8.8.8.8 --name s100t-v1-internet --taps vunl0_28_4 --reps 3 --hold 60
f --src farm --dst 10.2.60.241 --name s100t-farm-v1-internet --taps vunl0_28_4 --reps 2 --hold 60
echo "=== XONG $(date -u +%H:%M:%S)"
touch /root/loadtest/s100_fo4.done
