#!/bin/bash
# 15/11: bat vManage + cum Site 100 + Site 200 de do 5 tieu chi (theo thu tu coldstart.sh)
exec >>/root/loadtest/start1115.log 2>&1
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
s 33
s 24 3 4 7
sleep 45
s 1
sleep 90
s 2
sleep 45
s 9
sleep 90
s 5 8
sleep 60
s 68 66
sleep 30
s 70 69
sleep 30
s 72 22 13 25
s 14 15 16 17 19 20 21 18 73
sleep 30
s 37
sleep 30
s 63 55 56 43 44
echo "=== $(date -u +%H:%M:%S) XONG load $(cut -d' ' -f1-3 /proc/loadavg)"
touch /root/loadtest/start1115.done
