import socket
for p in (80,):
  for i in range(3):
    s=socket.socket();s.settimeout(2)
    try: s.connect(('10.1.90.241',p)); print(p,'open')
    except Exception as e: print(p,type(e).__name__)
    s.close()