#!/bin/bash
# namespace dong vai cong outside Brand-FW (dang tat) tren LAN vEdge1 Site 300 / 400, roi do tai WAN
mk(){ n=$1; br=$2; ip=$3; gw=$4; fw=$5
  ss -tln | grep -q ":$((32768+fw)) " && { echo "$n: Brand-FW dang chay, bo qua"; return 1; }
  ip netns list | grep -qw "lt_$n" && return 0
  ip netns add lt_$n
  ip link add v_$n type veth peer name e0 netns lt_$n
  ip link set v_$n master $br up
  ip netns exec lt_$n ip link set lo up
  ip netns exec lt_$n ip link set e0 up
  ip netns exec lt_$n ip addr add $ip/30 dev e0
  ip netns exec lt_$n ip route add default via $gw
  ip netns exec lt_$n ethtool -K e0 tx off tso off gso off gro off >/dev/null
  ethtool -K v_$n tx off tso off gso off gro off >/dev/null
}
case "$1" in
up)
  mk c300 vnet0_75 10.3.1.1 10.3.1.2 39 && mk c400 vnet0_83 10.4.1.1 10.4.1.2 38
  sleep 2
  ip netns exec lt_c300 ping -q -c 5 -i 0.3 -W 2 10.4.1.1 | tail -2
  ;;
run)
  cd /root/loadtest && python3 bw_util.py wan c300 c400 10.4.1.1 "$2"
  ;;
down)
  for n in c300 c400; do ip link del v_$n 2>/dev/null; ip netns del lt_$n 2>/dev/null; done
  ip netns list | tr '\n' ' '
  ;;
esac
