#!/bin/bash
# Dot 2, chay sau chuoi failover: do nen, lap UDP, iperf lien site, lay mau CPU/RAM. Dung khi suc khoe bat thuong.
cd /root/loadtest
rm -f s2.done s2.stopped
until [ -f fo3.done ] || [ -f fo3.stopped ]; do sleep 20; done
[ -f fo3.stopped ] && { echo "chuoi failover da dung" > s2.stopped; exit 1; }
sleep 120
(while true; do echo "$(date -u +%H:%M:%S) $(cut -d' ' -f1-3 /proc/loadavg) $(free -g | awk 'NR==2{print $3}')G" >> hb.log; sync hb.log; sleep 5; done) &
HB=$!
trap 'kill $HB 2>/dev/null' EXIT
guard(){
  python3 hc.py > hc.last 2>&1
  if ! tail -1 hc.last | grep -q "KET LUAN: OK"; then
    sleep 180
    python3 hc.py > hc.last 2>&1
    if ! tail -1 hc.last | grep -q "KET LUAN: OK"; then
      echo "dung truoc $1: $(tail -1 hc.last)" > s2.stopped
      exit 1
    fi
  fi
  echo "$(date -u +%H:%M:%S) truoc $1: $(head -1 hc.last)" >> s2.log
}
ST="python3 sdn_stress_test.py"
BASE="python3 branch_failover_test.py --baseline 300"
guard s500-internet-sau-nat
python3 branch_failover_test.py --gap 30 --name s500-internet-sau-nat --src s500 --dst 8.8.8.8 --taps vunl0_23_1 --reps 3 --hold 90 >> s2.log 2>&1
# 1. Nen, lab khong co tai them: cung la mau CPU/RAM luc ranh
guard nen
python3 node_sampler.py nen 900 &
$BASE --name s500-s200-nen --src s500 --dst 10.2.60.241 >> s2.log 2>&1
$BASE --name s200-s300-nen --src s200 --dst 10.3.90.241 >> s2.log 2>&1
$BASE --name s500-farm-nen --src s500 --dst 10.1.90.10 >> s2.log 2>&1
wait %2 2>/dev/null
sleep 5
# 2. Lap UDP tren SDN: 3 lan moi muc, xen ke giua cac duong
python3 node_sampler.py tai-sdn 1500 &
SMP=$!
for i in 1 2 3; do
  guard udp-lan$i
  $ST path a1 a1b --tcp-repeat 1 --time 15 --rates 50,100,200,500 >> s2.log 2>&1
  sleep 20
  $ST path a1 a4 --tcp-repeat 1 --time 15 --rates 10,20,50,100 >> s2.log 2>&1
  sleep 20
  $ST path a1 farm --tcp-repeat 1 --time 15 --rates 5,20,50 >> s2.log 2>&1
  sleep 20
done
kill $SMP 2>/dev/null
# 3. Giua may tram cac site, qua Brand-FW va overlay
guard lien-site
python3 node_sampler.py tai-wan 900 &
SMP=$!
$ST path s200 s300 --tcp-repeat 3 --time 20 --rates 0.1,0.5,1,2 >> s2.log 2>&1
sleep 20
$ST path s500 s200 --tcp-repeat 3 --time 20 --rates 0.1,0.5,1,2 >> s2.log 2>&1
sleep 20
$ST path s300 s400 --tcp-repeat 3 --time 20 --rates 0.1,0.5,1,2 >> s2.log 2>&1
kill $SMP 2>/dev/null
guard ket-thuc
echo XONG > s2.done
