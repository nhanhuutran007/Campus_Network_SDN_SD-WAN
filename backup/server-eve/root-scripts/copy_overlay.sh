#!/bin/bash
set -u
H1=10.215.28.26
SSH="sshpass -f /root/.h1pw ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@$H1"
U=ecf7c5b8-8c91-4616-953e-10b367b388e6
SRC=/opt/unetlab/tmp/6/$U
DST=/opt/unetlab/tmp/0/$U
mkdir -p $DST
echo "=== BAT DAU COPY OVERLAY $(date) ==="
NODES=$($SSH "ls $SRC")
for n in $NODES; do
  sz_src=$($SSH "du -sb $SRC/$n 2>/dev/null | cut -f1")
  if [ -d "$DST/$n" ]; then
    sz_dst=$(du -sb "$DST/$n" 2>/dev/null | cut -f1)
    if [ "$sz_src" = "$sz_dst" ] && [ -n "$sz_src" ]; then echo "[skip] node $n ($sz_src B)"; continue; fi
  fi
  echo "[copy] node $n ($sz_src B) $(date +%H:%M:%S)"
  rm -rf "$DST/$n"
  $SSH "tar -C $SRC --sparse -cf - '$n'" | tar -C $DST --sparse -xf - && echo "[ok] node $n $(date +%H:%M:%S)" || echo "[FAIL] node $n"
done
echo "=== XONG COPY OVERLAY $(date) ==="
du -sh $DST
ls $DST | wc -l
