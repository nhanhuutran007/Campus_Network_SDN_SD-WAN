#!/bin/bash
cd /root/loadtest
B="python3 branch_failover_test.py"
# nen: 3 dich cung luc de tim mat goi Site 500 nam o dau
$B --name s500-nen --src s500 --dst 10.2.60.241 --baseline 300 &
$B --name s500-nen --src s500 --dst 10.1.90.10 --baseline 300 &
$B --name s500-nen --src s500 --dst 10.5.1.2 --baseline 300 &
$B --name s200-nen --src s200 --dst 10.3.90.241 --baseline 300 &
wait
$B --name s500-mpls --src s500 --dst 10.2.60.241 --taps vunl0_65_2 --reps 5
$B --name s500-vedge1-mat --src s500 --dst 10.2.60.241 --taps vunl0_65_1,vunl0_65_2 --reps 3
$B --name s500-internet --src s500 --dst 8.8.8.8 --taps vunl0_23_1 --reps 3 --hold 90
$B --name s500-vedge2-mat --src s500 --dst 8.8.8.8 --taps vunl0_23_1,vunl0_23_2 --reps 3 --hold 90
$B --name s300-internet --src s300 --dst 8.8.8.8 --taps vunl0_40_1 --reps 3 --hold 90
$B --name s400-internet --src s400 --dst 8.8.8.8 --taps vunl0_41_1 --reps 3 --hold 90
echo XONG > /root/loadtest/fo.done
