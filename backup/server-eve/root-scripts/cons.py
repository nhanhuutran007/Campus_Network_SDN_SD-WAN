# chay tren host EVE: python3 cons.py <port> <file lenh>  (moi dong: lenh; "#wait N" doi N giay; "#raw X" gui khong \r)
import socket, sys, time, re
port = int(sys.argv[1]); lines = open(sys.argv[2]).read().split('\n')
s = socket.create_connection(('127.0.0.1', port), 10); s.settimeout(0.3)
def drain(idle=1.2, maxw=30, until=None):
    buf = b''; t0 = time.time(); last = time.time()
    while time.time() - t0 < maxw:
        try:
            d = s.recv(65536)
            if d:
                # tra loi telnet IAC
                out = b''; i = 0
                while i < len(d):
                    if d[i] == 255 and i + 2 < len(d) and d[i+1] in (251, 252, 253, 254):
                        i += 3; continue
                    out += bytes([d[i]]); i += 1
                buf += out; last = time.time()
                if until and re.search(until, buf.decode('latin1')): break
            elif d == b'': break
        except socket.timeout:
            pass
        if time.time() - last > idle and not until: break
    return buf.decode('latin1', 'replace')
sys.stdout.write(drain(0.8, 3))
for ln in lines:
    if ln.startswith('#wait '):
        sys.stdout.write(drain(float(ln.split()[1]), float(ln.split()[1]) + 1)); continue
    if ln.startswith('#until '):
        _, sec, pat = ln.split(' ', 2); sys.stdout.write(drain(1, float(sec), pat)); continue
    if ln.startswith('#raw '):
        s.sendall(ln[5:].encode().decode('unicode_escape').encode('latin1')); sys.stdout.write(drain(1, 5)); continue
    s.sendall(ln.encode() + b'\r'); sys.stdout.write(drain(1.2, 40))
sys.stdout.flush()
