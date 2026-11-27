#!/bin/sh
# Tokyo-3-Core (Q8): install netcat-traditional, serve a fixed reply on each port (normal condition before protection)
export DEBIAN_FRONTEND=noninteractive
PATH=/usr/sbin:/sbin:$PATH
command -v nc.traditional >/dev/null || { apt-get update -qq && apt-get install -y -qq netcat-traditional; }
# serve PORT REPLY: answer every visitor with REPLY, then close; the loop waits for the next one; skipped if the port is already open
serve() {
  netstat -ltn | grep -q ":$1 " || nohup sh -c "while :; do echo '$2' | nc.traditional -l -p $1 -q 1; done" >/dev/null 2>&1 &
}
serve 80 "Welcome to $(hostname)"
serve 8080 "syifa imutz"
