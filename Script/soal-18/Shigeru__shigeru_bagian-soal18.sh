#!/bin/bash
UP_IF=$(ip -o -4 addr show | awk '/10\.88\.4\.158\//{print $2}')
TERMINAL=10.88.4.56/29
ipt() { iptables -C "$@" 2>/dev/null || iptables -A "$@"; }
ipt FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ipt FORWARD -i $UP_IF -s $TERMINAL -p icmp --icmp-type echo-request -j ACCEPT
ipt FORWARD -i $UP_IF -j DROP
