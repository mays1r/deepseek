#!/bin/sh
while true; do
    read _ u n s i w irq sirq st _ < /proc/stat
    t1=$((u+n+s+i+w+irq+sirq+st)); i1=$i
    sleep 1
    read _ u n s i w irq sirq st _ < /proc/stat
    t2=$((u+n+s+i+w+irq+sirq+st)); i2=$i
    dt=$((t2-t1)); di=$((i2-i1))
    if [ "$dt" -gt 0 ]; then cpu=$(( (dt-di)*100/dt )); else cpu=0; fi
    mem_total=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
    mem_avail=$(awk '/MemAvailable/ {print $2}' /proc/meminfo)
    mem=$(awk "BEGIN {printf \"%.0f\", (1 - $mem_avail/$mem_total)*100}")
    printf '{"cpu": %d, "mem": %d}\n' "$cpu" "$mem"
done
