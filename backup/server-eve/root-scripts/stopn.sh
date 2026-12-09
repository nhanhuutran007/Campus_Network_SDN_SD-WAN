#!/bin/bash
# stopn.sh id... : stop Campus lab nodes (tenant 0) one at a time; waits until the node's process is gone
LAB="/opt/unetlab/labs/TranHuuNhan-PKT/Campus Network SDN SD-WAN.unl"
T=/opt/unetlab/tmp/0/ecf7c5b8-8c91-4616-953e-10b367b388e6
alive(){ for p in $(pgrep -f "qemu-system|i86bi|vpcs"); do [ "$(readlink /proc/$p/cwd 2>/dev/null)" = "$T/$1" ] && return 0; done; return 1; }
for id in "$@"; do
  if ! alive $id; then echo "$id already stopped"; continue; fi
  /opt/unetlab/wrappers/unl_wrapper -a stop -T 0 -F "$LAB" -D $id >/dev/null 2>&1
  for i in $(seq 1 30); do alive $id || break; sleep 1; done
  alive $id && echo "$id STILL RUNNING" || echo "$id stopped"
done
echo "remaining: $(for p in $(pgrep -f 'qemu-system|i86bi|vpcs'); do readlink /proc/$p/cwd; done | grep -c $T)"
