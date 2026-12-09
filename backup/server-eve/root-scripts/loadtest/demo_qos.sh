#!/bin/bash
# demo_qos.sh [nhanh|day-du] : trinh dien do chat luong thoai/video qua overlay SD-WAN truoc hoi dong.
# Chay TREN server EVE-NG, trong thu muc chua qos_probe.py, qos_ns.sh, qos_vedge.py, qos_vedge1_s200.txt, scon.py
# (mac dinh /root/loadtest).
#
#   nhanh   (mac dinh, ~4 phut) : Q1 khong nghen -> Q2a nghen khong QoS. Khong sua cau hinh thiet bi nao.
#   day-du  (~6 phut)           : them Q2b: bat QoS tren vEdge1-S200, nghen lai, roi go QoS.
#
# Bien moi truong tuy chon: SECS (do dai moi phep do, mac dinh 60), NOPAUSE=1 (khong dung cho nhan Enter),
#                           BULK (so luong TCP lam nghen, mac dinh 4), VEDGE_PW (khong dat thi script hoi).
# Du dung giua chung (Ctrl+C) hay loi, script van go QoS (neu da bat), go namespace va bat lai Brand-FW 37, 39.
set -u
cd "$(dirname "$0")" || exit 1
DIR=$(pwd)
MODE=${1:-nhanh}
SECS=${SECS:-60}
BULK=${BULK:-4}
SRC=lt_q200; DST=lt_q300; DSTIP=10.3.200.10
TAG="demo-$(date +%m%d-%H%M)"
NS_UP=0; QOS_ON=0

say()  { printf '\n\033[1;36m==== %s ====\033[0m\n' "$*"; }
note() { printf '\033[0;33m%s\033[0m\n' "$*"; }
# VM=1: in loi nhac thao tac tren vManage (nguoi quay man hinh vManage lam theo)
cue() { [ "${VM:-0}" = 1 ] && printf '\n\033[1;35m  [vManage] BAY GIO: %s\033[0m\n\a' "$*"; return 0; }
cue_later() { [ "${VM:-0}" = 1 ] || return 0; ( sleep "$1"; cue "$2" ) & }
pause() {
  if [ -n "${PAUSE_SECS:-}" ]; then echo "  >> $1 ..."; sleep "$PAUSE_SECS"; return; fi   # che do ghi video
  [ "${NOPAUSE:-0}" = 1 ] || read -r -p "  >> Nhan Enter de $1 ..." _
}

cleanup() {
  trap - EXIT INT TERM
  say "TRA LAB VE NHU CU"
  if [ "$QOS_ON" = 1 ]; then
    python3 "$DIR/qos_vedge.py" off || note "!! Go QoS LOI - dan tay khoi GO trong qos_vedge1_s200.txt"
    cue "Real Time > Policy QoS Scheduler Information > Refresh  (No data = DA GO QoS). Xong phan vManage, co the dung quay."
  fi
  if [ "$NS_UP" = 1 ]; then
    bash "$DIR/qos_ns.sh" down >/dev/null
    for fw in 37 39; do
      for k in $(seq 1 60); do ss -tln | grep -q ":$((32768+fw)) " && break; sleep 1; done
      if ss -tln | grep -q ":$((32768+fw)) "; then echo "  Brand-FW node $fw: da bat lai"
      else note "!! Brand-FW node $fw chua len - bat tay tren GUI EVE-NG"; fi
    done
  fi
  echo "  Ket qua luu o /root/loadtest/qos.jsonl (nhan $TAG-*)."
  note "  Nho kiem tra: may tram Site 200/300 nhan DHCP va ping Server Farm (Brand-FW can ~2-3 phut de khoi dong)."
}

# ---------- kiem tra truoc, chua dong vao gi ----------
say "KIEM TRA TRUOC KHI CHAY ($MODE, moi phep do $SECS s)"
for f in qos_probe.py qos_ns.sh qos_vedge.py qos_vedge1_s200.txt scon.py; do
  [ -f "$DIR/$f" ] || { echo "Thieu $DIR/$f"; exit 1; }
done
[ "$DIR" = /root/loadtest ] || note "Canh bao: qos_probe.py goi chinh no o /root/loadtest/qos_probe.py - nen chep vao /root/loadtest."
command -v iperf3 >/dev/null || { echo "Thieu iperf3 tren server"; exit 1; }
[ -x /root/stopn.sh ] && [ -x /root/startn.sh ] || { echo "Thieu /root/stopn.sh hoac /root/startn.sh"; exit 1; }
for n in 29 30 40 42; do
  ss -tln | grep -q ":$((32768+n)) " || { echo "vEdge node $n chua chay - bat lab truoc"; exit 1; }
done
if [ "$MODE" = day-du ]; then
  if [ -z "${VEDGE_PW:-}" ]; then read -r -s -p "  Mat khau admin vEdge1-S200: " VEDGE_PW; echo; fi
  export VEDGE_PW
  python3 "$DIR/qos_vedge.py" check || exit 1
fi
echo "  OK."

trap cleanup EXIT
trap 'exit 130' INT TERM

# ---------- dung hai dau do ----------
say "B1. Thay Brand-FW Site 200, 300 bang hai network namespace"
note "  ASAv khong giay phep chi cho ~0,1 Mbit/s nen tam tat; namespace mang dung IP outside cua FW,"
note "  vEdge khong phai sua cau hinh. Hai dau do chung mot dong ho -> do duoc tre MOT CHIEU."
NS_UP=1
bash "$DIR/qos_ns.sh" up
ip netns list | grep -qw $SRC && ip netns list | grep -qw $DST || { echo "Khong tao duoc namespace"; exit 1; }
echo -n "  Cho overlay thong S200 -> S300 "
ok=0
for k in $(seq 1 30); do
  if ip netns exec $SRC ping -c1 -W1 $DSTIP >/dev/null 2>&1; then ok=1; break; fi
  echo -n "."; sleep 2
done
echo
[ $ok = 1 ] || { echo "  10.2.x -> $DSTIP khong ping duoc sau 60 s - dung lai"; exit 1; }
ip netns exec $SRC ping -c3 $DSTIP | tail -2

# ---------- Q1 ----------
say "B2. Q1 - Khong tai nen: thoai EF, video AF41, luong thuong BE"
note "  Ky vong: tre ~1 ms, mat 0 %, MOS ~4,4; DSCP toi dich: voice 184 (EF), video 136 (AF41), be 0."
pause "chay Q1 ($SECS s)"
cue "Tab Interface (Real Time, chi ge0/2): ghi hinh luu luong binh thuong (~1 Mbit/s)"
cue_later $((SECS/3)) "Real Time > Policy QoS Scheduler Information > Refresh  (No data = CHUA co QoS)"
cue_later $((SECS*2/3)) "Real Time > Interface Queue Stats (VPN 0, ge0/2) > Refresh  (chua co drop)"
python3 "$DIR/qos_probe.py" run $SRC $DST $DSTIP "$SECS" "$TAG-Q1-nen"

# ---------- Q2a ----------
say "B3. Q2a - WAN nghen ($BULK luong TCP iperf3), CHUA co QoS"
note "  Ky vong: ca ba lop mat ~22-25 %, MOS thoai ~2,5 - router doi xu thoai nhu moi luu luong khac."
pause "chay Q2a ($SECS s)"
cue "Chuyen ve Interface (Real Time): ge0/2 Tx se vot len ~3 Mbit/s khi nghen"
python3 "$DIR/qos_probe.py" run $SRC $DST $DSTIP "$SECS" "$TAG-Q2a-nghen-khongQoS" "$BULK"

# ---------- Q2b ----------
if [ "$MODE" = day-du ]; then
  say "B4. Bat QoS tren vEdge1-S200"
  note "  EF -> queue 0 (LLQ), AF41 -> queue 1 (50 %), con lai -> queue 2; shaping 1500 kbit/s tren cong MPLS."
  pause "bat QoS"
  QOS_ON=1
  python3 "$DIR/qos_vedge.py" on || exit 1
  cue "Real Time > Policy QoS Scheduler Information > Refresh  (thay SCH-VOICE 20 / SCH-VIDEO 50 / SCH-BULK 30)"

  say "B5. Q2b - WAN nghen, CO QoS"
  note "  Ky vong: thoai, video mat 0 %, MOS ~4,37; luong thuong ganh phan nghen (mat ~30 %, tre hang giay)."
  pause "chay Q2b ($SECS s)"
  cue_later $((SECS/6)) "Real Time > Interface Queue Stats (VPN 0, ge0/2) > Refresh  (queue 0, 1 khong drop; queue 2 co Tail Drop)"
  cue_later $((SECS*5/12)) "Real Time > Policy Access List Counters > Refresh  (VOICE_PKT, VIDEO_PKT)"
  cue_later $((SECS*7/12)) "Real Time > Interface Queue Stats > Refresh lan nua  (drop queue 2 tang, queue 0 van 0)"
  cue_later $((SECS*9/12)) "Interface (Real Time): ge0/2 Tx bi ep xuong ~1,5 Mbit/s (shaping)"
  python3 "$DIR/qos_probe.py" run $SRC $DST $DSTIP "$SECS" "$TAG-Q2b-nghen-coQoS" "$BULK"
fi

# ---------- bang so sanh ----------
say "TOM TAT"
python3 - "$TAG" <<'PY'
import json, sys
tag = sys.argv[1]
rows = [json.loads(l) for l in open('/root/loadtest/qos.jsonl') if tag in l]
print('%-28s %-6s %9s %9s %8s %6s' % ('phep do', 'lop', 'tre TB', 'jitter', 'mat %', 'MOS'))
for r in rows:
    for c in ('voice', 'video', 'be'):
        x = r['classes'][c]
        print('%-28s %-6s %7s ms %6s ms %8.2f %6s' % (r['label'].replace(tag + '-', ''), c, x['delay_avg_ms'],
              x['jitter_ms'], x['loss_pct'], x.get('mos', '')))
PY
# cleanup chay tu dong khi thoat
