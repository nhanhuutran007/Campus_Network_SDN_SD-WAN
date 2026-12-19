#!/bin/bash
# demo_abr.sh : demo SD-WAN 3 buoc (01/12/2026) - luong tu Site 100 (vEdge1-S100, 2 nhan) sang Site 200.
#   B1 dinh tuyen theo ung dung: day chinh sach len vSmart -> thoai (EF) di mpls, web (TCP 443) di biz-internet
#   B2 tu dong du phong: cat han nhan mpls -> thoai sang biz-internet; noi lai -> thoai ve mpls
#   B3 chon duong dong: mpls mat goi 10 % (vi pham SLA_REALTIME <= 2 %) -> thoai sang biz-internet; het loi -> ve mpls
# Moc (giay): 35 day chinh sach | 130 cat mpls | 190 noi lai | 250 mpls mat 10 % | 320 het loi | 380 ket thuc
# Moi thay doi deu tu go khi ket thuc (ke ca Ctrl+C): chinh sach vSmart, poll-interval vEdge1-S100, netem, namespace.
set -u
cd /root/loadtest || exit 1
SECS=${SECS:-380}
TAG="abr-$(date +%m%d-%H%M)"
BR=vnet0_47; TAPV=vunl0_28_3
EV=/root/loadtest/abr_events.log; TP=/root/loadtest/abr_taps.csv
NS_UP=0; POL_ON=0; POLL_ON=0; FW37=0; T0=$(date +%s)
say()  { printf '\n\033[1;36m==== %s ====\033[0m\n' "$*"; }
note() { printf '\033[0;33m%s\033[0m\n' "$*"; }
ev()   { echo "$(date +%s) $*" >> $EV; printf '\033[1;35m  [t=%3ds] %s\033[0m\n' "$(( $(date +%s) - T0 ))" "$*"; }
at()   { local w=$(( T0 + $1 - $(date +%s) )); [ $w -gt 0 ] && sleep $w; }
TAPS() { ls /sys/class/net/$BR/brif; }
netem(){ for t in $(TAPS); do tc qdisc replace dev $t root netem "$@"; done; }
clr()  { for t in $(TAPS); do tc qdisc del dev $t root 2>/dev/null; done; }
ef_on(){ timeout 2 tcpdump -nni $1 -Q in 'udp and (ip[1] & 0xfc) == 0xb8 and greater 100' 2>/dev/null | wc -l; }
voice_on() { a=$(ef_on vunl0_28_3); b=$(ef_on vunl0_28_4); [ "$a" -ge "$b" ] && echo mpls || echo biz-internet; }
cleanup() {
  trap - EXIT INT TERM
  say "TRA LAB VE NHU CU"
  clr; echo "  netem da go tren lien ket mpls"
  pkill -f abr_sampler.py 2>/dev/null; pkill -f 'iperf3 -c 10.2.200.10' 2>/dev/null
  [ "$POL_ON" = 1 ] && python3 abr_cfg.py vsmart off
  [ "$POLL_ON" = 1 ] && python3 abr_cfg.py s100 off
  if [ "$NS_UP" = 1 ]; then
    ip link del v1_q200 2>/dev/null; ip link del v2_q200 2>/dev/null; ip netns del lt_q200 2>/dev/null
    ip link del v1_q100 2>/dev/null; ip netns del lt_q100 2>/dev/null
    [ "$FW37" = 1 ] && { /root/startn.sh 37 >/dev/null; echo "  Brand-FW node 37: da bat lai"; }
  fi
  echo "  Ket qua: qos.jsonl (nhan $TAG), $TP, $EV"
}

say "KIEM TRA TRUOC KHI CHAY (do $SECS s)"
for n in 28 29 34; do ss -tln | grep -q ":$((32768+n)) " || { echo "node $n chua chay"; exit 1; }; done
[ -n "${VEDGE_PW:-}" ] && [ -n "${VSMART_PW:-}" ] || { echo "can VEDGE_PW (vEdge Site 100) va VSMART_PW"; exit 1; }
export VEDGE_PW VSMART_PW
python3 abr_cfg.py vsmart snap > /root/loadtest/abr_vsmart_truoc.txt || exit 1
grep -q preferred-color /root/loadtest/abr_vsmart_truoc.txt && { echo "AAR_LAN da co preferred-color - dung lai"; exit 1; }
echo "  vSmart: AAR_LAN goc da luu (abr_vsmart_truoc.txt), chua co preferred-color."
python3 abr_cfg.py s100 show || exit 1
echo "  Lien ket mpls cua vEdge1-S100: $(TAPS | tr '\n' ' ')"
trap cleanup EXIT
trap 'exit 130' INT TERM

say "B0. Dung hai dau do"
note "  Site 100: may gui 10.1.3.6 sau vEdge1-S100 (ge0/2 = mpls, ge0/3 = biz-internet)."
note "  Site 200: namespace mang IP cong cua Brand-FW, may nhan 10.2.200.10."
NS_UP=1
if ss -tln | grep -q ":$((32768+37)) "; then FW37=1; /root/stopn.sh 37 >/dev/null 2>&1; fi
ip netns add lt_q200
ip link add v1_q200 type veth peer name e1 netns lt_q200; ip link add v2_q200 type veth peer name e2 netns lt_q200
ip link set v1_q200 master vnet0_63 up; ip link set v2_q200 master vnet0_64 up
ip netns exec lt_q200 sh -c "ip link set lo up; ip link set e1 up; ip link set e2 up; sysctl -qw net.ipv4.conf.all.rp_filter=0
  ip addr add 10.2.1.1/30 dev e1; ip addr add 10.2.1.5/30 dev e2; ip addr add 10.2.200.10/32 dev lo; ip route add default via 10.2.1.2 dev e1"
ip netns add lt_q100
ip link add v1_q100 type veth peer name e1 netns lt_q100; ip link set v1_q100 master vnet0_110 up
ip netns exec lt_q100 sh -c "ip link set lo up; ip link set e1 up; ip addr add 10.1.3.6/29 dev e1; ip route add default via 10.1.3.2"
POLL_ON=1; python3 abr_cfg.py s100 on || exit 1
note "  Chu ky do SLA tren vEdge1-S100: 10 s x 2 (cau hinh goc 120 s) de thay buoc 3 trong vai chuc giay."
echo -n "  Cho overlay thong S100 -> S200 "
for k in $(seq 1 40); do ip netns exec lt_q100 ping -c1 -W1 10.2.200.10 >/dev/null 2>&1 && break; echo -n .; sleep 2; done; echo
ip netns exec lt_q100 ping -c3 10.2.200.10 | tail -2
( sleep $((SECS+120)); clr ) >/dev/null 2>&1 &
echo "  Dong ho an toan: netem tu go sau $((SECS+120)) s du script bi ngat."

say "LUONG DO LIEN TUC $SECS s: thoai EF (UDP, 50 goi/s) + web (TCP 443, 300 kbit/s)"
: > $EV
ip netns exec lt_q200 iperf3 -s -p 443 -D >/dev/null 2>&1
python3 abr_sampler.py $TP $((SECS+5)) &
T0=$(date +%s); ev "START - chinh sach goc: chi yeu cau dat SLA, khong ghim nhan"
python3 qos_probe.py run lt_q100 lt_q200 10.2.200.10 "$SECS" "$TAG" 0 64 > /tmp/abr_probe.out 2>&1 &
PP=$!
ip netns exec lt_q100 iperf3 -c 10.2.200.10 -p 443 -b 300K --tos 72 -t $((SECS + 2)) > /tmp/abr_web.out 2>&1 &
at 30; ev "Ban dau: thoai di nhan $(voice_on)"
at 35; ev "B1. Day chinh sach len vSmart: thoai -> mpls, web 443 -> biz-internet"
POL_ON=1; python3 abr_cfg.py vsmart on | sed 's/^/      /'
ev "vSmart commit xong - chinh sach tu phan phoi toi cac vEdge"
at 100; ev "Sau B1: thoai di nhan $(voice_on)"
at 130; netem loss 100%; ev "B2. CAT HAN nhan mpls (mat 100 % ca hai chieu)"
at 160; ev "Sau 30 s: thoai di nhan $(voice_on)"
at 190; clr; ev "Noi lai nhan mpls"
at 235; ev "Sau 45 s: thoai di nhan $(voice_on)"
at 250; netem loss 10%; ev "B3. Nhan mpls mat goi 10 % (vuot nguong SLA_REALTIME 2 %)"
at 290; ev "Sau 40 s: thoai di nhan $(voice_on)"
at 320; clr; ev "Het loi tren mpls"
at 370; ev "Sau 50 s: thoai di nhan $(voice_on)"
wait $PP; ev "END"
pkill -f 'iperf3 -s -p 443' 2>/dev/null
say "KET QUA DO"
cat /tmp/abr_probe.out
