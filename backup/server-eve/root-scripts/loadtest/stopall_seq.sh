#!/bin/bash
# Tat lab theo thu tu nguoc coldstart.sh, tung node mot (stopn.sh cho tung node tat han). Log: /root/loadtest/stop_seq.log
exec >>/root/loadtest/stop_seq.log 2>&1
echo "##### stop tuan tu $(date -u +%F' '%T)"
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/stopn.sh "$@"; }
s 11 43 44 45 46 48 49 50 51 54
s 62 63 75 55 56 57 58 59 60 10
s 65 23 67
s 31 41 38
s 30 40 39
s 29 42 37
s 14 15 16 17 19 20 21 18 73
s 72 22 13 25
s 70 69
s 68 66
s 5 8
s 9
s 28 6
s 2
s 1
s 24 3 4 7 76 77
s 26 27 61 32 35 34 33
echo "=== $(date -u +%H:%M:%S) XONG"
touch /root/loadtest/stop_seq.done
