import sys, time, telnetlib, subprocess, re

def run(cmd):
    return subprocess.check_output(['bash', '-lc', cmd], stderr=subprocess.STDOUT).decode(errors='replace')

print('=== qemu node 9 (SDN_CONTROLLER) serial/console ===')
pid = run("pgrep -f 'name SDN_CONTROLLER' | head -1").strip()
print('pid', pid)
if pid:
    cl = run('cat /proc/%s/cmdline | tr "\\0" " "' % pid)
    for tok in cl.split():
        if any(k in tok for k in ('serial', 'telnet', 'vnc', 'chardev', 'mon')):
            print('  opt:', tok)
    print('ports cua pid:', run("ss -tlnp 2>/dev/null | grep 'pid=%s' | awk '{print $4}'" % pid).replace('\n', ' '))

print('\n=== NODE 3 Core-SW1 (IOL telnet 32771) ===')
try:
    t = telnetlib.Telnet('127.0.0.1', 32771, timeout=15)
    time.sleep(1); t.write(b'\r\n'); time.sleep(1); t.read_very_eager()
    out = b''
    for cmd in [b'', b'terminal length 0', b'show running-config | include hostname|vlan 99|interface Vlan',
                b'show vlan brief', b'show interfaces status 2>/dev/null', b'show version | include uptime']:
        t.write(cmd + b'\r\n'); time.sleep(1.8); out += t.read_very_eager()
    t.close()
    print(out.decode(errors='replace')[-1400:])
except Exception as e:
    print('telnet loi:', e)
