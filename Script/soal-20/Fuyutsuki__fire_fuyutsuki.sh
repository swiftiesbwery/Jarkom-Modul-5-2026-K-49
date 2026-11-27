#!/bin/bash
ip route replace default via 10.88.4.145
ip route replace 10.88.3.192/27 via 10.88.4.126
ip route replace 10.88.4.72/29 via 10.88.4.154
