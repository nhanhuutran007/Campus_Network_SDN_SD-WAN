#!/bin/bash
# 15/11: sau khi deploy bot, tat lai ha tang Site 100 + vManage (node 72 da tu tat bang shutdown trong Windows)
exec >/root/loadtest/stop1115b.log 2>&1
for id in 72 69 70 66 68 8 5 9 2 1 7 4 3 24 33; do
  /root/stopn.sh $id | head -1
  sleep 2
done
echo "con chay: $(ps -eo args | grep -E 'wrapper' | grep -v grep | grep -oE '\-D [0-9]+' | awk '{print $2}' | sort -n | uniq | tr '\n' ' ')"
echo "netns: $(ip netns list | wc -l); load $(cut -d' ' -f1-3 /proc/loadavg)"
touch /root/loadtest/stop1115b.done
