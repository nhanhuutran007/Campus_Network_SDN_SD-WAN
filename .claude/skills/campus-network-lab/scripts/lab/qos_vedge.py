#!/usr/bin/env python3
"""qos_vedge.py check|on|off|status : bat/go QoS tren vEdge1-S200 qua console (chay TREN server EVE-NG, Python 3.5).

  check  : dang nhap, xac nhan vEdge chua co policy nao (dieu kien truoc khi bat), khong thay doi gi
  on     : nap khoi BAT trong qos_vedge1_s200.txt (cloud-qos, class-map, access-list, qos-scheduler, qos-map,
           shaping 1500 kbit/s tren ge0/2, access-list vao tren ge0/0) roi commit
  off    : go toan bo cau hinh tren, commit, kiem tra policy rong va ge0/2 het shaping
  status : in cau hinh QoS hien tai va bo dem hang doi

Mat khau admin cua vEdge lay tu bien moi truong VEDGE_PW (demo_qos.sh hoi mot lan), khong ghi trong file.
Node 29 = vEdge1-S200; cong console = 32768 + 128*EVE_TENANT + 29.
"""
import os
import re
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from scon import Con

NODE = int(os.environ.get("VEDGE_NODE", "29"))
BASE = 32768 + 128 * int(os.environ.get("EVE_TENANT", "0"))
CFG = os.path.join(HERE, "qos_vedge1_s200.txt")

OFF = [
    "no vpn 1 interface ge0/0 access-list QOS-CLASSIFY in",
    "no vpn 0 interface ge0/2 qos-map",
    "no vpn 0 interface ge0/2 shaping-rate",
    "no policy qos-map QOS-MAP",
    "no policy qos-scheduler SCH-VOICE",
    "no policy qos-scheduler SCH-VIDEO",
    "no policy qos-scheduler SCH-BULK",
    "no policy access-list QOS-CLASSIFY",
    "no policy class-map",
    "no policy cloud-qos-service-side",
    "no policy cloud-qos",
]


def on_lines():
    """Lay khoi giua '===== BAT =====' va '===== KIEM TRA', bo dong chu thich '!...' (giu dong ' !' thut le)."""
    out, take = [], False
    for l in open(CFG, encoding="utf-8").read().splitlines():
        if "===== BAT =====" in l:
            take = True
            continue
        if "===== KIEM TRA" in l:
            break
        if take and l.strip() and not l.startswith("!"):
            out.append(l.rstrip())
    return out


def clean(o, c):
    o = o.replace("\r", "")
    o = o.split(c, 1)[-1]
    return "\n".join(l for l in o.split("\n") if l.strip() and not re.search(r"# ?$", l))


def show(con, c, to=60):
    return clean(con.cmd(c + " | nomore", to), c + " | nomore")


def cfg(con, lines):
    """Vao config, go tung dong; gap loi cu phap thi abort (khong commit gi)."""
    con.cmd("config", 20, prompt=r"\(config\)# ?$")
    for l in lines:
        o = con.cmd(l, 20, prompt=r"\)# ?$")
        if re.search(r"syntax error|rror|Invalid|incomplete", o.split(l, 1)[-1]):
            con.send("abort\r")
            time.sleep(2)
            raise SystemExit("LOI CU PHAP o dong %r, da abort, vEdge khong doi:\n%s" % (l, o[-400:]))


def commit(con):
    con.send("commit and-quit\r")
    o = con.expect(r"Commit complete|No modifications|Aborted|rror|# ?$", 120)
    if "Aborted" in o or "rror" in o:
        con.send("abort\r")
        time.sleep(2)
        raise SystemExit("COMMIT LOI tren vEdge, da abort:\n" + o[-600:])
    time.sleep(3)
    con.send("\r")
    con.expect(r"# ?$", 20)


def policy_empty(con):
    return "No entries found" in show(con, "show running-config policy")


def main():
    act = sys.argv[1] if len(sys.argv) > 1 else "status"
    pw = os.environ.get("VEDGE_PW", "")
    if not pw:
        raise SystemExit("Chua dat bien moi truong VEDGE_PW (mat khau admin vEdge1-S200)")
    con = Con(NODE, BASE)
    did = con.login(pw)
    o = con.cmd("show running-config system | include host-name", 30)
    if "vEdge1-S200" not in o:
        raise SystemExit("Node %d khong phai vEdge1-S200: %r" % (NODE, o[-200:]))
    try:
        if act == "check":
            if not policy_empty(con):
                raise SystemExit("vEdge1-S200 DA CO policy -> khong bat QoS de tranh ghi de:\n"
                                 + show(con, "show running-config policy"))
            print("vEdge1-S200: chua co policy, san sang bat QoS")
        elif act == "on":
            if not policy_empty(con):
                if "QOS-MAP" in show(con, "show running-config policy"):
                    print("QoS da bat san, bo qua")
                    return
                raise SystemExit("vEdge1-S200 co policy khac, khong bat QoS")
            cfg(con, on_lines())
            commit(con)
            s = show(con, "show running-config vpn 0 interface ge0/2")
            if "QOS-MAP" not in s or "shaping-rate" not in s:
                raise SystemExit("Commit xong nhung ge0/2 chua co qos-map/shaping:\n" + s)
            print("QoS DA BAT tren vEdge1-S200 (EF->queue 0 LLQ, AF41->queue 1, con lai->queue 2, shaping 1500 kbit/s)")
        elif act == "off":
            cfg(con, OFF)
            commit(con)
            ok = policy_empty(con)
            s = show(con, "show running-config vpn 0 interface ge0/2")
            if not ok or "qos-map" in s or "shaping-rate" in s:
                raise SystemExit("GO CHUA SACH, kiem tra tay:\n" + show(con, "show running-config policy") + "\n" + s)
            print("QoS DA GO, vEdge1-S200 tro ve cau hinh goc (khong co policy)")
        elif act == "status":
            print(show(con, "show running-config policy"))
            print(show(con, "show running-config vpn 0 interface ge0/2"))
            print(show(con, "show interface queue"))
            print(show(con, "show policy access-list-counters"))
            print(show(con, "show policy qos-scheduler-info"))
        else:
            raise SystemExit(__doc__)
    finally:
        con.close(logout=did)


if __name__ == "__main__":
    main()
