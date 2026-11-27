#!/bin/bash
OK="10.88.4.58,10.88.4.66,10.88.4.67,10.88.4.68,10.88.3.130"
iptables -C INPUT -p tcp -m multiport --dports 5000,5001 -s $OK -j ACCEPT 2>/dev/null || \
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -s $OK -j ACCEPT
iptables -C INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset 2>/dev/null || \
iptables -A INPUT -p tcp -m multiport --dports 5000,5001 -j REJECT --reject-with tcp-reset
