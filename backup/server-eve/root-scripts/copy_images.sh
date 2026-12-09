#!/bin/bash
set -u
H1=10.215.28.26
SSH="sshpass -f /root/.h1pw ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@$H1"
QSRC=/opt/unetlab/addons/qemu; QDST=/opt/unetlab/addons/qemu
IMGS="asav-9-20-2-2 linux-ubuntu-18.04-server linux-ubuntu-ovs-16p vios-adventerprisek9-m.SPA.157-3.M3 vtbond-20.10.1 vtedge-20.10.1 vtmgmt-20.10.1 vtsmart-20.10.1 win-7-x86-IPCC-WSAlicensed winserver-S2012-R2-x64"
mkdir -p $QDST
echo "=== BAT DAU COPY IMAGE $(date) ==="
for i in $IMGS; do
  if [ -d "$QDST/$i" ] && [ -n "$(ls -A "$QDST/$i" 2>/dev/null)" ]; then echo "[skip] $i"; continue; fi
  echo "[copy] $i ... $(date +%H:%M:%S)"
  $SSH "tar -C $QSRC --sparse -cf - '$i'" | tar -C $QDST --sparse -xf - && echo "[ok] $i $(date +%H:%M:%S)" || echo "[FAIL] $i"
done
mkdir -p /opt/unetlab/addons/iol/bin
echo "[copy] IOL bins"
$SSH "tar -C /opt/unetlab/addons/iol/bin -cf - i86bi_linux_l2-adventerprisek9-ms.SSA.high_iron_20190423.bin i86bi_linux_l2-ipbasek9-ms.high_iron_aug9_2017b.bin iourc" | tar -C /opt/unetlab/addons/iol/bin -xf - && echo "[ok] iol bins" || echo "[FAIL] iol bins"
/opt/unetlab/wrappers/unl_wrapper -a fixpermissions >/dev/null 2>&1
echo "=== XONG COPY IMAGE $(date) ==="
du -sh $QDST/* 2>/dev/null | tail -20
