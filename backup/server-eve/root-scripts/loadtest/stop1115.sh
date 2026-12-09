#!/bin/bash
# 15/11: tra lab ve trang thai truoc phien do (chi con cum SD-WAN): go namespace/relay, tat cac node da bat boi start1115.sh
exec >/root/loadtest/stop1115.log 2>&1
cd /root/loadtest
pkill -f "nsrelay.py 18080"
python3 sdn_stress_test.py down
for n in c300 c400 c500; do ip link del v_$n 2>/dev/null; ip netns del lt_$n 2>/dev/null; done
for id in 43 44 14 15 16 17 19 20 21 18 73 63 55 56 37 25 13 22 72 69 70 66 68 8 5 9 2 1 7 4 3 24 33; do
  /root/stopn.sh $id | head -1
  sleep 2
done
echo "netns: $(ip netns list | tr '\n' ' ')"
echo "con chay: $(ps -eo args | grep -E 'wrapper' | grep -v grep | grep -oE '\-D [0-9]+' | awk '{print $2}' | sort -n | uniq | tr '\n' ' ')"
echo "load $(cut -d' ' -f1-3 /proc/loadavg)"
touch /root/loadtest/stop1115.done
