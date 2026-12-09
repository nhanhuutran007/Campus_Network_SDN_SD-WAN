#!/bin/bash
# diag_s100.sh <ten> <tap,tap> : cat, ping Farm -> S200, dem echo request/reply tren cac cong LAN trong luc cat. Khong doi cau hinh.
name=$1; IFS=, read -ra TAPS <<< "$2"
D=/root/loadtest/diag/$name; rm -rf $D; mkdir -p $D; cd $D
FILTER="icmp and host 10.2.60.241"
ip netns exec lt_farm ping -n -i 0.2 -W 1 -c 450 10.2.60.241 > ping.txt 2>&1 &
sleep 15
date +%s.%N > t_cut
for t in "${TAPS[@]}"; do ip link set $t down; done
sleep 30
# Cua so bat goi: tu giay 30 toi 60 sau khi cat, luc da qua moi timer OSPF/BFD
for t in vunl0_28_1 vunl0_6_2 vunl0_29_1 vunl0_42_2; do
  timeout 30 tcpdump -nn -l -i $t "$FILTER" > cap_$t.txt 2>/dev/null &
done
sleep 31
for t in "${TAPS[@]}"; do ip link set $t up; done
date +%s.%N > t_up
wait
for t in vunl0_28_1 vunl0_6_2 vunl0_29_1 vunl0_42_2; do
  echo "$t request=$(grep -c 'echo request' cap_$t.txt) reply=$(grep -c 'echo reply' cap_$t.txt)"
done | tee counts.txt
tail -2 ping.txt | tee -a counts.txt
touch done
