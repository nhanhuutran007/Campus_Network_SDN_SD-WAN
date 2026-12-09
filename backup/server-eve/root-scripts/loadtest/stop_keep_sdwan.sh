#!/bin/bash
for id in 11 43 44 45 46 48 49 50 51 54 14 15 16 17 19 20 21 18 73 10 62 63 75 55 56 57 58 59 60 37 39 38 67 25 13 22 72 69 70 66 68 8 5 9 2 1 76 77 7 4 3 24; do
  /root/stopn.sh $id | head -1
  sleep 2
done
touch /root/loadtest/stop.done
