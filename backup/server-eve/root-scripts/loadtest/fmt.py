import sys,json
for l in sys.stdin:
    try: r=json.loads(l)
    except Exception: print(l.strip()); continue
    m=r.pop("mon"); print({k:v for k,v in r.items() if k not in("src","dst","ts","secs")}, {k:m.get(k) for k in("ctl_ping_sent","ctl_ping_recv","ctl_rtt_max","ryu_max","pktin_max","d1_mbps_max","host_max","rest_fail")})
