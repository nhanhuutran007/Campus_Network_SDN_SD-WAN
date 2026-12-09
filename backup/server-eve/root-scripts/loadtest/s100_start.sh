#!/bin/bash
# Bat cum toi thieu de do RTO Site 100 (theo thu tu coldstart.sh)
exec >>/root/loadtest/s100_start.log 2>&1
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
/root/loadtest/ns_ctl.sh down
s 24 3 4 7 76 77
sleep 45
s 1
sleep 90
s 2
sleep 45
s 37 63 55
echo "=== $(date -u +%H:%M:%S) XONG"
touch /root/loadtest/s100_start.done
