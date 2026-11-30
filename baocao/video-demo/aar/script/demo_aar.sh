#!/bin/bash
# demo_aar.sh : trinh dien SD-WAN chuyen luong qua lai giua hai nhan mpls va biz-internet (30/11/2026).
# Luong: may Site 200 (lt_q200, thay Brand-FW 37) -> vEdge1-S200 -> overlay -> vEdge1-S100 (2 TLOC) -> lt_q100 10.1.3.6
# Thoai EF co AAR (SLA_REALTIME: tre <= 150 ms); luong thuong BE khong co AAR, dung de doi chung.
# Moc (giay): 45 tre 200 ms nhan A | 110 go | 150 tre 200 ms nhan B | 210 go | 240 cat han nhan dang dung | 290 noi lai
set -u
cd /root/loadtest || exit 1
SECS=${SECS:-330}
TAG="aar-$(date +%m%d-%H%M)"
TAP_MPLS=vunl0_28_3; TAP_INET=vunl0_28_4
EV=/root/loadtest/aar_events.log; TP=/root/loadtest/aar_taps.csv
NS_UP=0; POLL_ON=0; T0=$(date +%s)
say()  { printf '\n\033[1;36m==== %s ====\033[0m\n' "$*"; }
note() { printf '\033[0;33m%s\033[0m\n' "$*"; }
ev()   { echo "$(date +%s) $*" >> $EV; printf '\033[1;35m  [t=%3ds] %s\033[0m\n' "$(( $(date +%s) - T0 ))" "$*"; }
name() { [ "$1" = $TAP_MPLS ] && echo mpls || echo biz-internet; }
clr()  { tc qdisc del dev $TAP_MPLS root 2>/dev/null; tc qdisc del dev $TAP_INET root 2>/dev/null; }
at()   { local w=$(( T0 + $1 - $(date +%s) )); [ $w -gt 0 ] && sleep $w; }
cleanup() {
  trap - EXIT INT TERM
  say "TRA LAB VE NHU CU"
  clr; echo "  netem da go tren ca hai nhan"
  pkill -f aar_sampler.py 2>/dev/null
  [ "$POLL_ON" = 1 ] && python3 aar_vedge.py off
  if [ "$NS_UP" = 1 ]; then
    ip link del v1_q200 2>/dev/null; ip link del v2_q200 2>/dev/null; ip netns del lt_q200 2>/dev/null
    ip link del v1_q100 2>/dev/null; ip netns del lt_q100 2>/dev/null
    /root/startn.sh 37 >/dev/null; echo "  Brand-FW node 37: da bat lai"
  fi
  echo "  Ket qua: qos.jsonl (nhan $TAG), $TP, $EV"
}
# thoai dang o nhan nao: dem goi EF (DSCP chep ra header ngoai) di vao vEdge1-S100 tren tung tap trong 2 s
cnt_ef() { timeout 2 tcpdump -nni $1 -Q out 'udp and (ip[1] & 0xfc) == 0xb8 and greater 150' 2>/dev/null | wc -l; }
which_tap() { a=$(cnt_ef $TAP_MPLS); b=$(cnt_ef $TAP_INET); [ "$a" -ge "$b" ] && echo $TAP_MPLS || echo $TAP_INET; }

say "KIEM TRA TRUOC KHI CHAY (do $SECS s)"
for n in 28 29; do ss -tln | grep -q ":$((32768+n)) " || { echo "vEdge node $n chua chay"; exit 1; }; done
[ -n "${VEDGE_PW:-}" ] || { read -r -s -p "  Mat khau admin vEdge1-S200: " VEDGE_PW; echo; }
export VEDGE_PW
python3 aar_vedge.py show || exit 1
trap cleanup EXIT
trap 'exit 130' INT TERM

say "B1. Dung hai dau do va rut ngan chu ky do SLA"
note "  Site 200: namespace thay Brand-FW (ASAv khong giay phep ~0,1 Mbit/s); Site 100: may nhan 10.1.3.6 sau vEdge1-S100."
note "  vEdge1-S100 co 2 TLOC: ge0/2 = mpls, ge0/3 = biz-internet."
NS_UP=1
/root/stopn.sh 37 >/dev/null 2>&1
for k in $(seq 1 30); do ss -tln | grep -q ":$((32768+37)) " || break; sleep 1; done
ip netns add lt_q200
ip link add v1_q200 type veth peer name e1 netns lt_q200; ip link add v2_q200 type veth peer name e2 netns lt_q200
ip link set v1_q200 master vnet0_63 up; ip link set v2_q200 master vnet0_64 up
ip netns exec lt_q200 sh -c "ip link set lo up; ip link set e1 up; ip link set e2 up; sysctl -qw net.ipv4.conf.all.rp_filter=0
  ip addr add 10.2.1.1/30 dev e1; ip addr add 10.2.1.5/30 dev e2; ip addr add 10.2.200.10/32 dev lo; ip route add default via 10.2.1.2 dev e1"
ip netns add lt_q100
ip link add v1_q100 type veth peer name e1 netns lt_q100; ip link set v1_q100 master vnet0_110 up
ip netns exec lt_q100 sh -c "ip link set lo up; ip link set e1 up; ip addr add 10.1.3.6/29 dev e1; ip route add default via 10.1.3.2"
POLL_ON=1; python3 aar_vedge.py on || exit 1
note "  Chu ky do SLA tren vEdge1-S200: 10 s x 2 (cau hinh goc 120 s) de AAR phan ung trong vai chuc giay."
echo -n "  Cho overlay thong S200 -> S100 "
for k in $(seq 1 40); do ip netns exec lt_q200 ping -c1 -W1 10.1.3.6 >/dev/null 2>&1 && break; echo -n .; sleep 2; done; echo
ip netns exec lt_q200 ping -c3 10.1.3.6 | tail -2
( sleep $((SECS+90)); clr ) >/dev/null 2>&1 &
echo "  Dong ho an toan: netem tu go sau $((SECS+90)) s du script bi ngat."

say "B2. Luong do lien tuc $SECS s: thoai EF (co AAR) + luong thuong BE (khong AAR)"
: > $EV
python3 aar_sampler.py $TP $((SECS+5)) &
T0=$(date +%s); ev "START"
python3 qos_probe.py run lt_q200 lt_q100 10.1.3.6 "$SECS" "$TAG" 0 64 > /tmp/aar_probe.out 2>&1 &
PP=$!
at 40; A=$(which_tap); ev "Ban dau: thoai di nhan $(name $A)"
at 45; tc qdisc add dev $A root netem delay 200ms; ev "B3. Tiem tre 200 ms vao nhan $(name $A) - vuot nguong SLA_REALTIME 150 ms"
at 75; ev "Sau 30 s: thoai di nhan $(name $(which_tap))"
at 110; tc qdisc del dev $A root; ev "Go tre tren nhan $(name $A)"
at 146; B=$(which_tap)
at 150; tc qdisc add dev $B root netem delay 200ms; ev "B4. Tiem tre 200 ms vao nhan $(name $B)"
at 180; ev "Sau 30 s: thoai di nhan $(name $(which_tap))"
at 210; tc qdisc del dev $B root; ev "Go tre tren nhan $(name $B)"
at 236; C=$(which_tap)
at 240; tc qdisc add dev $C root netem loss 100%; ev "B5. CAT HAN nhan $(name $C) (mat 100 %)"
at 260; ev "Sau 20 s: thoai di nhan $(name $(which_tap))"
at 290; tc qdisc del dev $C root; ev "Noi lai nhan $(name $C)"
wait $PP; ev "END"
say "KET QUA DO"
cat /tmp/aar_probe.out
