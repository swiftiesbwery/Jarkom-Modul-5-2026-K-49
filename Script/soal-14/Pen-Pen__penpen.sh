#!/bin/bash
PILOT_START="01:00"
PILOT_STOP="09:00"
PILOT_DAYS="Mon,Tue,Wed,Thu,Fri"
STAF_START="10:00"
STAF_STOP="16:00"

PILOT_IPS="10.88.4.66,10.88.4.67,10.88.4.68,10.88.3.130"
STAF_IPS="10.88.4.74,10.88.4.75"
DUMMY_IPS="10.88.4.50,10.88.4.51,10.88.4.102"

iptables -N PENPEN 2>/dev/null || iptables -F PENPEN
iptables -A PENPEN -s $DUMMY_IPS -j DROP
iptables -A PENPEN -s $PILOT_IPS -m time --timestart $PILOT_START --timestop $PILOT_STOP --weekdays $PILOT_DAYS -j ACCEPT
iptables -A PENPEN -s $PILOT_IPS -j DROP
iptables -A PENPEN -s $STAF_IPS -m time --timestart $STAF_START --timestop $STAF_STOP -j ACCEPT
iptables -A PENPEN -s $STAF_IPS -j DROP
iptables -A PENPEN -j RETURN

iptables -C INPUT -p icmp --icmp-type echo-request -j PENPEN 2>/dev/null || iptables -I INPUT 1 -p icmp --icmp-type echo-request -j PENPEN
iptables -C INPUT -p tcp --dport 80 -j PENPEN 2>/dev/null || iptables -I INPUT 1 -p tcp --dport 80 -j PENPEN
