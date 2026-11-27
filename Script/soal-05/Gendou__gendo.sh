#!/bin/sh
# Gendou firewall: Q4 NAT + Q5 default deny. Safe to re-run.
IN=10.88.0.0/16
iptables -P INPUT ACCEPT
iptables -P FORWARD ACCEPT
iptables -F INPUT
iptables -F FORWARD
iptables -t nat -F POSTROUTING
iptables -t nat -A POSTROUTING -s $IN -o eth0 -j MASQUERADE
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -s $IN ! -i eth0 -j ACCEPT
iptables -A INPUT -i eth0 -p udp --sport 67 --dport 68 -j ACCEPT
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -s $IN ! -i eth0 -o eth0 -j ACCEPT
iptables -A FORWARD -s $IN -d $IN ! -i eth0 -j ACCEPT
iptables -P INPUT DROP
iptables -P FORWARD DROP
