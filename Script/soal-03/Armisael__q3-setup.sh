#!/bin/sh
# Q3 temporary test setup for Armisael (runtime only). Run after every node restart.
IF=$(ls /sys/class/net | grep -v '^lo$' | head -1)
ip link set $IF down
ip link set $IF address 02:42:c9:5c:13:a3
ip link set $IF up
ip addr replace 10.88.4.83/29 dev $IF
ip route replace default via 10.88.4.81
