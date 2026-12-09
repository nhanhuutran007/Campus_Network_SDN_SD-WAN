#!/bin/bash
# Do lai RTO Site 100 sau khi vEdge S100 redistribute OMP vao OSPF (vEdge1 metric 10, vEdge2 metric 100)
cd /root/loadtest
exec >>/root/loadtest/s100_fo2.log 2>&1
f(){ python3 branch_failover_test.py --src farm --dst 10.2.60.241 "$@"; }
f --name s100b-nen --baseline 120
f --name s100b-v1-mat --taps vunl0_28_1,vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --name s100b-v1-2transport --taps vunl0_28_3,vunl0_28_4 --reps 5 --hold 90
f --name s100b-v1-mpls --taps vunl0_28_3 --reps 3 --hold 60
f --name s100b-v2-mat --taps vunl0_6_2,vunl0_6_3,vunl0_6_4 --reps 3 --hold 60
echo "=== XONG $(date -u +%H:%M:%S)"
touch /root/loadtest/s100_fo2.done
