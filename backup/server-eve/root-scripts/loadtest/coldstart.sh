#!/bin/bash
# Bat lai lab sau khi server khoi dong lai, theo thu tu phu thuoc. Ghi /root/loadtest/coldstart.log
s(){ echo "=== $(date -u +%H:%M:%S) $*"; /root/startn.sh "$@"; }
exec >>/root/loadtest/coldstart.log 2>&1
s 26 27 61 32 35 34 33
sleep 120
s 24 3 4 7 76 77
sleep 45
s 1
sleep 90
s 2
sleep 45
s 28 6
sleep 30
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
s 29 42 37
sleep 30
s 30 40 39
sleep 30
s 31 41 38
sleep 30
s 65 23 67
sleep 30
s 62 63 75 55 56 57 58 59 60 10
s 11 43 44 45 46 48 49 50 51 54
echo "=== $(date -u +%H:%M:%S) XONG"
touch /root/loadtest/coldstart.done
