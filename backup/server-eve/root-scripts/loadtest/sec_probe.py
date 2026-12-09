
import socket, sys, errno
h, p = sys.argv[1], int(sys.argv[2])
s = socket.socket(); s.settimeout(2.0)
try:
    s.connect((h, p)); print("open")
except socket.timeout:
    print("filtered")
except OSError as e:
    print("closed" if e.errno == errno.ECONNREFUSED else "filtered")
