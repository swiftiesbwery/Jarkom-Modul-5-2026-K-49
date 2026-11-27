#!/bin/sh
# Magi-Melchior (Q7): install iptables + netcat-traditional, listen on TCP 5000, log received messages to /root/received-<port>.log
export DEBIAN_FRONTEND=noninteractive
PATH=/usr/sbin:/sbin:$PATH
if ! command -v nc.traditional >/dev/null || ! command -v iptables >/dev/null; then
  apt-get update -qq && apt-get install -y -qq iptables netcat-traditional
fi
for p in 5000; do
  netstat -ltn | grep -q ":$p " || nohup sh -c "while :; do nc.traditional -l -p $p >> /root/received-$p.log; done" >/dev/null 2>&1 &
done
