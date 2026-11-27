#!/bin/bash
iptables -t nat -C PREROUTING -s 10.88.4.58 -d 10.88.4.82 -p tcp -j DNAT --to-destination 10.88.3.194 2>/dev/null || \
iptables -t nat -A PREROUTING -s 10.88.4.58 -d 10.88.4.82 -p tcp -j DNAT --to-destination 10.88.3.194
