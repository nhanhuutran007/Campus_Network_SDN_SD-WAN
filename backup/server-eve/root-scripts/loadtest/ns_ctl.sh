#!/bin/bash
# ns_ctl.sh up|down : namespace do tam tren LAN vEdge1, dong vai cong outside Brand-FW (chi khi Brand-FW tat).
# name bridge ip gateway
SITES="c200 vnet0_63 10.2.1.1 10.2.1.2
c300 vnet0_75 10.3.1.1 10.3.1.2
c500 vnet0_100 10.5.1.1 10.5.1.2"
case "$1" in
up)
  echo "$SITES" | while read n br ip gw; do
    ip netns list | grep -qw "lt_$n" && { echo "$n da co"; continue; }
    ip netns add lt_$n
    ip link add v_$n type veth peer name e0 netns lt_$n
    ip link set v_$n master $br up
    ip netns exec lt_$n ip link set lo up
    ip netns exec lt_$n ip link set e0 up
    sleep 1
    # dia chi trong khi Brand-FW cua site dang tat (khong co cong console listen)
    case $n in c200) fw=37;; c300) fw=39;; c500) fw=67;; esac
    if ! ss -tln | grep -q ":$((32768+fw)) "; then
      ip netns exec lt_$n ip addr add $ip/30 dev e0
      ip netns exec lt_$n ip route add default via $gw
      echo "$n $ip ok tren $br"
    else
      echo "$n $ip DANG CO THIET BI DUNG - bo qua"
      ip link del v_$n; ip netns del lt_$n
    fi
  done
  ;;
down)
  echo "$SITES" | while read n br ip gw; do
    ip link del v_$n 2>/dev/null
    ip netns del lt_$n 2>/dev/null
    echo "$n da go"
  done
  ip netns list
  ;;
esac
