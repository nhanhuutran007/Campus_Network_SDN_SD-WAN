#!/bin/bash
# startn.sh id... : start nodes of the Campus lab (tenant 0), clearing a stale .lock only when the console port is not listening
LAB="/opt/unetlab/labs/TranHuuNhan-PKT/Campus Network SDN SD-WAN.unl"
T=/opt/unetlab/tmp/0/ecf7c5b8-8c91-4616-953e-10b367b388e6
for id in "$@"; do
  p=$((32768+id))
  if ss -tln | grep -q ":$p "; then echo "$id already"; continue; fi
  [ -f $T/$id/.lock ] && rm -f $T/$id/.lock && echo "$id lock removed"
  /opt/unetlab/wrappers/unl_wrapper -a start -T 0 -F "$LAB" -D $id >/dev/null 2>&1
  sleep 2
  ss -tln | grep -q ":$p " && echo "$id started" || echo "$id NOT LISTENING"
done
