#!/usr/bin/env python3
"""aar_vedge.py show|on|off : chu ky do SLA (bfd app-route) tren vEdge1-S200 (node 29), chay tren server EVE.
on  : poll-interval 10000 ms, multiplier 2 (AAR phan ung trong ~10-20 s thay vi nhieu phut)
off : tra ve poll-interval 120000, bo multiplier (cau hinh goc cua do an)
Mat khau admin lay tu bien moi truong VEDGE_PW."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from scon import Con
from qos_vedge import show, cfg, commit

act = sys.argv[1] if len(sys.argv) > 1 else 'show'
con = Con(29, 32768)
did = con.login(os.environ['VEDGE_PW'])
try:
    if 'vEdge1-S200' not in con.cmd('show running-config system | include host-name', 30):
        raise SystemExit('node 29 khong phai vEdge1-S200')
    if act == 'on':
        cfg(con, ['bfd app-route poll-interval 10000', 'bfd app-route multiplier 2'])
        commit(con)
    elif act == 'off':
        cfg(con, ['bfd app-route poll-interval 120000', 'no bfd app-route multiplier'])
        commit(con)
    print('vEdge1-S200:', ' '.join(show(con, 'show running-config bfd app-route').split()))
finally:
    con.close(logout=did)
