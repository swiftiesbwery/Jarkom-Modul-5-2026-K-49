#!/bin/bash
# (bagian soal 15 dari tokyo3.sh)
ipt() { iptables -C "$@" 2>/dev/null || iptables -A "$@"; }
ipt INPUT -p icmp --icmp-type echo-request -m limit --limit 5/second --limit-burst 5 -j ACCEPT
ipt INPUT -p icmp --icmp-type echo-request -j DROP
