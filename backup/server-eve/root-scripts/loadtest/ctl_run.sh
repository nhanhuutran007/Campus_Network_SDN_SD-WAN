#!/bin/bash
# ctl_run.sh <ten> <node> <settle> <hold> <cua_so> : tat controller roi bat lai, do 2 luong 5 goi/giay qua overlay.
# Chay tach khoi SSH de node luon duoc bat lai ke ca khi may do ngoai mat ket noi.
name=$1; node=$2; settle=$3; hold=$4; win=$5
D=/root/loadtest/ctl/$name; mkdir -p $D; cd /root/loadtest
ip netns exec lt_c200 python3 icmp_probe.py 10.3.1.1 $win > $D/s300.json 2>$D/err1 &
p1=$!
ip netns exec lt_c200 python3 icmp_probe.py 10.5.1.1 $win > $D/s500.json 2>$D/err2 &
p2=$!
date +%s.%N > $D/t_begin
sleep $settle
if [ "$node" != "0" ]; then
  date +%s.%N > $D/t_stop
  /root/stopn.sh $node > $D/stop.log 2>&1
  date +%s.%N > $D/t_stopped
  sleep $hold
  date +%s.%N > $D/t_start
  /root/startn.sh $node > $D/start.log 2>&1
  date +%s.%N > $D/t_started
fi
wait $p1 $p2
touch $D/done
