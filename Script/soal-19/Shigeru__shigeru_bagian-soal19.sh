#!/bin/bash
# (bagian soal 19 dari shigeru.sh)
ARM=10.88.4.83
iptables -C FORWARD -s $ARM -j DROP 2>/dev/null || iptables -I FORWARD 1 -s $ARM -j DROP
iptables -C FORWARD -d $ARM -j DROP 2>/dev/null || iptables -I FORWARD 1 -d $ARM -j DROP
iptables -C INPUT   -s $ARM -j DROP 2>/dev/null || iptables -I INPUT 1 -s $ARM -j DROP
iptables -C OUTPUT  -d $ARM -j DROP 2>/dev/null || iptables -I OUTPUT 1 -d $ARM -j DROP

