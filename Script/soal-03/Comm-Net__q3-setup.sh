#!/bin/sh
# Q3 temporary test setup for Comm-Net (runtime only). Run after every node restart.
IF=$(ls /sys/class/net | grep -v '^lo$' | head -1)
ip link set $IF down
ip link set $IF address 02:42:c9:5c:14:01
ip link set $IF up
ip addr replace 10.88.2.2/24 dev $IF
ip route replace default via 10.88.2.1
