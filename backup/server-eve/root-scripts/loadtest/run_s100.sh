#!/bin/bash
# Do RTO Site 100: cat that bang tap, luong Server Farm -> may tram S200 qua FW-ASAv va overlay.
cd /root/loadtest
exec >>/root/loadtest/s100_fo.log 2>&1
f(){ python3 branch_failover_test.py --src farm --dst 10.2.60.241 "$@"; }
f --name s100-nen --baseline 120
f --name s100-v1-mpls --taps vunl0_28_3 --reps 3 --hold 60
f --name s100-v1-internet --taps vunl0_28_4 --reps 3 --hold 60
f --name s100-v1-2transport --taps vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --name s100-v1-mat --taps vunl0_28_1,vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --name s100-mpls-ca2 --taps vunl0_28_3,vunl0_6_4 --reps 3 --hold 60
f --name s100-v2-mat --taps vunl0_6_2,vunl0_6_3,vunl0_6_4 --reps 3 --hold 60
echo "=== XONG $(date -u +%H:%M:%S)"
touch /root/loadtest/s100_fo.done
