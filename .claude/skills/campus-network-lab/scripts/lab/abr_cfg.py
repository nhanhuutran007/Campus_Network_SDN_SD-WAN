#!/usr/bin/env python3
"""abr_cfg.py <thiet bi> <hanh dong> : cau hinh tam cho demo "dinh tuyen theo ung dung" (01/12/2026). Chay tren server EVE.
  vsmart snap|on|off|show : vSmart (node 34) - AAR_LAN: seq 20 (thoai DSCP 46) them preferred-color mpls;
                            seq 15 moi: TCP dich 443 (web) preferred-color biz-internet. off = go dung hai thay doi nay.
  s100 on|off|show        : vEdge1-S100 (node 28) - bfd app-route poll-interval 10000 x 2 (goc 120000).
Mat khau lay tu bien moi truong VSMART_PW / VEDGE_PW."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from scon import Con
from qos_vedge import show, cfg, commit

dev, act = sys.argv[1], sys.argv[2]
P = 'policy app-route-policy AAR_LAN vpn-list VPN_LAN '
if dev == 'vsmart':
    con = Con(34, 32768); did = con.login(os.environ['VSMART_PW']); host = 'vsmart'
else:
    con = Con(28, 32768); did = con.login(os.environ['VEDGE_PW']); host = 'vEdge1-S100'
try:
    if host not in con.cmd('show running-config system | include host-name', 30):
        raise SystemExit('sai thiet bi: khong thay host-name ' + host)
    if dev == 'vsmart':
        if act == 'snap':
            print(show(con, 'show running-config policy app-route-policy AAR_LAN'))
        elif act == 'on':
            cfg(con, [P + 'sequence 15 match protocol 6',
                      P + 'sequence 15 match destination-port 443',
                      P + 'sequence 15 action count AAR_WEB_DEMO',
                      P + 'sequence 15 action sla-class SLA_BUSINESS fallback-to-best-path',
                      P + 'sequence 15 action sla-class preferred-color biz-internet',
                      P + 'sequence 20 action sla-class preferred-color mpls'])
            commit(con)
        elif act == 'off':
            cfg(con, ['no ' + P + 'sequence 15',
                      'no ' + P + 'sequence 20 action sla-class',
                      P + 'sequence 20 action sla-class SLA_REALTIME fallback-to-best-path'])
            commit(con)
        if act in ('on', 'off', 'show'):
            o = show(con, 'show running-config policy app-route-policy AAR_LAN')
            print('\n'.join(l for l in o.splitlines() if any(k in l for k in ('sequence 1', 'sequence 20', 'preferred', 'destination-port 443', 'protocol 6', 'AAR_WEB_DEMO', 'AAR_VOICE'))))
    else:
        if act == 'on':
            cfg(con, ['bfd app-route poll-interval 10000', 'bfd app-route multiplier 2']); commit(con)
        elif act == 'off':
            cfg(con, ['bfd app-route poll-interval 120000', 'no bfd app-route multiplier']); commit(con)
        print(host + ':', ' '.join(show(con, 'show running-config bfd app-route').split()))
finally:
    con.close(logout=did)
