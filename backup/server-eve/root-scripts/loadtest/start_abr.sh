#!/bin/bash
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
exec >>/root/loadtest/start_abr.log 2>&1
s 26 27 61 32 35 34 33
sleep 120
s 28 6 29 42
echo "=== $(date -u +%H:%M:%S) XONG"
