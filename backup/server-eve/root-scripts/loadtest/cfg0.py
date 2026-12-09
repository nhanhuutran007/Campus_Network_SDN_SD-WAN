"""cfg0.py <unl> : dat config="0" cho node 6 va 28 (vEdge Site 100), sua o muc byte."""
import re, sys
p = sys.argv[1]
raw = open(p, 'rb').read()
out = raw
for nid in (6, 28):
    pat = re.compile(rb'(<node id="%d" [^>]*?)config="1"' % nid)
    out, n = pat.subn(rb'\1config="0"', out)
    print(nid, 'doi', n)
    assert n == 1
open(p, 'wb').write(out)
print('config="1":', out.count(b'config="1"'), 'bytes', len(raw), '->', len(out))
