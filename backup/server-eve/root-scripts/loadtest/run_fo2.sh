#!/bin/bash
cd /root/loadtest
B="python3 branch_failover_test.py --gap 20"
# MPLS cat tai vEdge1 moi chi nhanh
$B --name s500-mpls --src s500 --dst 10.2.60.241 --taps vunl0_65_2 --reps 5
$B --name s200-mpls --src s200 --dst 10.3.90.241 --taps vunl0_29_3 --reps 5
$B --name s300-mpls --src s300 --dst 10.2.60.241 --taps vunl0_30_1 --reps 3
$B --name s400-mpls --src s400 --dst 10.2.60.241 --taps vunl0_31_1 --reps 3
# mat han mot vEdge1 (moi cong du lieu)
$B --name s500-vedge1-mat --src s500 --dst 10.2.60.241 --taps vunl0_65_1,vunl0_65_2 --reps 3
$B --name s200-vedge1-mat --src s200 --dst 10.3.90.241 --taps vunl0_29_1,vunl0_29_3,vunl0_29_4 --reps 2
$B --name s300-vedge1-mat --src s300 --dst 10.2.60.241 --taps vunl0_30_1,vunl0_30_2,vunl0_30_3 --reps 2
$B --name s400-vedge1-mat --src s400 --dst 10.2.60.241 --taps vunl0_31_1,vunl0_31_2,vunl0_31_3 --reps 2
# Internet: cat tai vEdge2, ra qua MPLS
$B --name s500-internet --src s500 --dst 8.8.8.8 --taps vunl0_23_1 --reps 3 --hold 90
$B --name s200-internet --src s200 --dst 8.8.8.8 --taps vunl0_42_1 --reps 3 --hold 90
$B --name s300-internet --src s300 --dst 8.8.8.8 --taps vunl0_40_1 --reps 3 --hold 90
$B --name s400-internet --src s400 --dst 8.8.8.8 --taps vunl0_41_1 --reps 3 --hold 90
$B --name s500-vedge2-mat --src s500 --dst 8.8.8.8 --taps vunl0_23_1,vunl0_23_2 --reps 3 --hold 90
echo XONG > /root/loadtest/fo.done
