#!/bin/bash
cd /root/loadtest; rm -f s4.done s4.stopped
for x in "s200 42" "s300 40" "s400 41"; do set -- $x
  python3 hc.py > hc.last 2>&1; tail -1 hc.last | grep -q "KET LUAN: OK" || { tail -1 hc.last > s4.stopped; exit 1; }
  python3 branch_failover_test.py --gap 30 --name $1-vedge2-mat --src $1 --dst 8.8.8.8 --taps vunl0_$2_1,vunl0_$2_2,vunl0_$2_3 --reps 2 --hold 90 >> s4.log 2>&1
done
python3 hc.py > hc.last 2>&1; echo XONG > s4.done
