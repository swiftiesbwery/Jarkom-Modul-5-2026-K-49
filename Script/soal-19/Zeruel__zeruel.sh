#!/bin/bash
iptables -C INPUT  -s 10.88.4.83 -j DROP 2>/dev/null || iptables -I INPUT 1  -s 10.88.4.83 -j DROP
iptables -C OUTPUT -d 10.88.4.83 -j DROP 2>/dev/null || iptables -I OUTPUT 1 -d 10.88.4.83 -j DROP
