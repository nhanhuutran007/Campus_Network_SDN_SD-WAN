#!/bin/bash
# Dot 3: do lai packet-in, qua tuong lua va tu chi nhanh toi dich vu Site 100 khi host khoe
cd /root/loadtest
rm -f s3.done s3.stopped
guard(){
  python3 hc.py > hc.last 2>&1
  tail -1 hc.last | grep -q "KET LUAN: OK" || { echo "dung truoc $1: $(tail -1 hc.last)" > s3.stopped; exit 1; }
  echo "$(date -u +%H:%M:%S) truoc $1: $(head -1 hc.last)" >> s3.log
}
ST="python3 sdn_stress_test.py"
python3 node_sampler.py tai-dk 330 &
guard macflood
$ST macflood a1 --rates 1,50,200,500,1000 --time 20 >> s3.log 2>&1
sleep 20
guard dmz
$ST path a1 dmz --tcp-repeat 3 --time 20 --rates 0.05,0.1,0.2,0.5 >> s3.log 2>&1
sleep 20
guard chinhanh-dmz
$ST path s200 dmz --tcp-repeat 3 --time 20 --port 443 --rates 0.05,0.1,0.5 >> s3.log 2>&1
sleep 10
$ST path s500 dmz --tcp-repeat 3 --time 20 --port 443 --rates 0.05,0.1,0.5 >> s3.log 2>&1
guard ket-thuc
echo XONG > s3.done
