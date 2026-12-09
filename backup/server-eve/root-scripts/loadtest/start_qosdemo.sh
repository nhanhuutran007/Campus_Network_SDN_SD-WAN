#!/bin/bash
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
exec >>/root/loadtest/start_qosdemo.log 2>&1
s 26 27 61 32 35 34 33
sleep 120
s 29 42 37
sleep 30
s 30 40 39
echo "=== $(date -u +%H:%M:%S) XONG"
