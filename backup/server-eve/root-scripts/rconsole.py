"""Chay TREN newVM: telnet console node, login (linux), gui lenh, in output. telnetlib (py3.10 con)."""
import sys, time, telnetlib, json, urllib.request

def api_port(nid):
    import subprocess
    out = subprocess.check_output(
        ['bash', '-lc',
         'C=/tmp/ck; curl -s -b $C "http://127.0.0.1/api/labs/TranHuuNhan-PKT/Campus%20Network%20SDN%20SD-WAN.unl/nodes/' + str(nid) + '"']).decode()
    d = json.loads(out)['data']
    return d.get('url', '')

def tn(port, kind, cmds, login=None, wait=2):
    t = telnetlib.Telnet('127.0.0.1', port, timeout=15)
    time.sleep(1); t.write(b'\r\n'); time.sleep(1)
    if login:
        t.read_very_eager()
        t.write(b'\r\n'); time.sleep(1)
        t.write(login[0].encode() + b'\r\n'); time.sleep(1.5)
        t.write(login[1].encode() + b'\r\n'); time.sleep(2.5)
    out = b''
    for cmd in cmds:
        t.write(cmd.encode() + b'\r\n'); time.sleep(wait)
        out += t.read_very_eager()
    t.close()
    return out.decode(errors='replace')

print('=== console port ===')
for nid in (9, 3):
    print('node', nid, '->', api_port(nid))

print('\n=== NODE 9 (SDN controller) Ryu ===')
p9 = int(api_port(9).rsplit(':', 1)[1])
out = tn(p9, 'linux', ['curl -s http://localhost:8080/stats/switches', 'echo RYU_END', 'ovs-vsctl --version 2>/dev/null | head -1'], login=('eve', 'eve'), wait=3)
print(out[-900:])

print('\n=== NODE 3 (Core-SW1 IOL) ===')
p3 = int(api_port(3).rsplit(':', 1)[1])
out = tn(p3, 'iol', ['', 'show running-config | include hostname', 'show vlan brief | include active', 'show ip interface brief | include up'], wait=2)
print(out[-900:])
