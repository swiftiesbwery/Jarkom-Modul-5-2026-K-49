#!/bin/bash
# (bagian soal 16 dari tokyo3.sh)
for p in 22 23 3306; do
  iptables -C INPUT -s 10.88.4.51 -p tcp --dport $p -j LOG --log-prefix "SCANNERV: " 2>/dev/null || iptables -I INPUT 1 -s 10.88.4.51 -p tcp --dport $p -j LOG --log-prefix "SCANNERV: "
  iptables -C INPUT -s 10.88.4.51 -p tcp --dport $p -j REJECT --reject-with tcp-reset 2>/dev/null || iptables -I INPUT 2 -s 10.88.4.51 -p tcp --dport $p -j REJECT --reject-with tcp-reset
done
