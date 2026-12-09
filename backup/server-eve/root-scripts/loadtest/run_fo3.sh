#!/bin/bash
# Phan con lai cua chuoi failover: co chot chan suc khoe truoc moi kich ban va nhip tim ghi xuong dia
cd /root/loadtest
rm -f fo3.done fo3.stopped
(while true; do echo "$(date -u +%H:%M:%S) $(cut -d' ' -f1-3 /proc/loadavg) $(free -g | awk 'NR==2{print $3}')G" >> hb.log; sync hb.log; sleep 5; done) &
HB=$!
trap 'kill $HB 2>/dev/null' EXIT
guard(){
  python3 hc.py > hc.last 2>&1
  if ! tail -1 hc.last | grep -q "KET LUAN: OK"; then
    sleep 180
    python3 hc.py > hc.last 2>&1
    if ! tail -1 hc.last | grep -q "KET LUAN: OK"; then
      echo "dung truoc $1: $(tail -1 hc.last)" > fo3.stopped
      exit 1
    fi
  fi
  echo "$(date -u +%H:%M:%S) truoc $1: $(head -1 hc.last)" >> fo3.log
}
run(){ guard "$1"; python3 branch_failover_test.py --gap 30 --name "$@" >> fo3.log 2>&1; }
run s200-vedge1-mat --src s200 --dst 10.3.90.241 --taps vunl0_29_1,vunl0_29_3,vunl0_29_4 --reps 2
run s300-vedge1-mat --src s300 --dst 10.2.60.241 --taps vunl0_30_1,vunl0_30_2,vunl0_30_3 --reps 2
run s400-vedge1-mat --src s400 --dst 10.2.60.241 --taps vunl0_31_1,vunl0_31_2,vunl0_31_3 --reps 2
run s500-internet --src s500 --dst 8.8.8.8 --taps vunl0_23_1 --reps 3 --hold 90
run s200-internet --src s200 --dst 8.8.8.8 --taps vunl0_42_1 --reps 3 --hold 90
run s300-internet --src s300 --dst 8.8.8.8 --taps vunl0_40_1 --reps 3 --hold 90
run s400-internet --src s400 --dst 8.8.8.8 --taps vunl0_41_1 --reps 3 --hold 90
run s500-vedge2-mat --src s500 --dst 8.8.8.8 --taps vunl0_23_1,vunl0_23_2 --reps 3 --hold 90
guard ket-thuc
echo XONG > fo3.done
