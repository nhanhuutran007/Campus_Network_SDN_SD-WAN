#!/bin/bash
# 15/11: bat vManage + ha tang Site 100 + node 72 de deploy va kiem tra NetOps Bot
exec >/root/loadtest/start1115b.log 2>&1
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
s 33 72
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
echo "=== $(date -u +%H:%M:%S) XONG load $(cut -d' ' -f1-3 /proc/loadavg)"
touch /root/loadtest/start1115b.done
